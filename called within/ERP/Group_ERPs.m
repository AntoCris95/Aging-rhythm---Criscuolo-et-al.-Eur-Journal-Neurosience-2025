
% Group-level ERP analyses
% Collapsing tones over sequence positions
% Performs both permutation tests as well as RM-ANOVA

% Load GroupData (4D matrix)

datadir = getSessDir(1);
outdir = fullfile(datadir.output, 'ERP');
load(fullfile(outdir, 'GroupData.mat'))

outdir = fullfile(datadir.output, 'Avg ERP');
if ~exist(outdir)
    mkdir(outdir)
end
saveName = fullfile(outdir, 'ERPs Peaks.mat');

% ERP peak extraction

fprintf('\nCreating ERPs\n')

if ~exist(saveName)
    
    % Define Time frame of interest
    
    fprintf('\nDefining time-windows and proceding to Peaks extraction\n')
    
    Comp = [-.1, .4];
    TimeInd = findWithin_AC(Comp, Time);
    
    TonesOI = [3,7];
    nReps = TonesOI(2)-TonesOI(1)+1; % a few tones in the auditory sequence
    StimRate = round(1/1.54,2);
    MFact = [TonesOI(1):TonesOI(2)]-1; % multiplicator factor
    
    % Pre-allocate ERP matrix
    
    SizeOI = size(GroupData);
    SizeOI(2) = nReps; SizeOI(end) = length(TimeInd);
    ERPs = nan(SizeOI);
    
    % Loop over tone positions
    
    for reps = 1:nReps
        
        % Define time-window of interest and extract timeseries
        
        TOF = Comp + StimRate*MFact(reps);
        TimeInd = findWithin_AC(TOF, Time);
        
        ERPs(:,reps,:,1:length(TimeInd)) = nanmean(GroupData(:,:,:,TimeInd),2);
        
    end
    
    
    % Save
    
    fprintf('\nAnd saving!\n')
    save(saveName, 'ERPs');
    
else
    load(saveName)
end



% Plot Averag ERP

figure; set(gcf, 'color', 'white'); hold on
Groups{1} = 1:19;
Groups{2} = 20:37;
GroupNames = {'HY', 'HO'};

Comp = [-.1, .4];
TimeInd = findWithin_AC(Comp, Time);
Time = Time(TimeInd);

[cb] = cbrewer('seq', 'Blues', 12);
cl(1, :) = cb(12, :);
cl(2, :) = cb(10, :);

Group_ERP = [];

for gg = 1:2
    
    Group_ERP{gg} = squeeze(nanmean(ERPs(Groups{gg},:,:,:),3));
    Group_ERP{gg} = Group_ERP{gg} - squeeze(nanmean(nanmean(nanmean(Group_ERP{gg}))));
    
    fig{gg} = make_ShadedPlots_AC(squeeze(nanmean(Group_ERP{gg})), Time, cl(gg,:));
end

v = vline(0);

xlabel('Time (s)')
ylabel('Amplitude uV')

legend([fig{1}.patch,fig{2}.patch, v], {'HY', 'HO', 'onset'});
legend boxoff
AdjAxes_AC


% Extract peaks and run stats

% Find peak, amplitude and latency for time-points of interest

% We focus on three ERP components:
% 1: P50. Draw a window of +- 30ms
% 2: N100. Draw a window of +- 30ms
% 3: P200. Draw a window of +- 30ms
% On 5 consecutive positions along the auditory sequence.

saveName = fullfile(outdir, 'ERP avgPeaks.mat');
saveName2 = fullfile(outdir, 'ERP PeaksVar.mat');

if ~exist(saveName2)
    
    % Define Time frame of interest
    
    fprintf('\nDefining time-windows and proceding to Peaks extraction\n')
    
    Comp = [.05, .1, .2]; % components
    ERP_Name = {'P50', 'N100', 'P200'};
    
    TimePad = 0.06 / 2; % extend the time-window for peak extraction
    
    % Loop over ERP components
    % Use dynamic field allocation
    
    AvgPeak = []; % This will store the matrix
    PeakVar = [];
    
    for gg = 1:2
        for ee = 1:length(Comp)
            
            % Define time-window of interest and extract peaks
            
            Event = Comp(ee);
            TOF = [Event-TimePad Event+TimePad];
            TimeInd = findWithin_AC(TOF, Time);
            
            % Mean Amp
            tmp = squeeze(nanmean(Group_ERP{gg}(:,:,TimeInd),3));
            [AvgPeak.(ERP_Name{ee}).MeanAmplitude{gg}] = tmp;
            
            % Variance in Mean Amp
            [PeakVar.(ERP_Name{ee}).Var_MeanAmplitude{gg}] = var(tmp')';
            
            if ee == 2
                
                % N100, search negative peak
                
                [tmp, Tpoint] = min(Group_ERP{gg}(:,:,TimeInd),[],3, 'omitnan');
                
                AvgPeak.(ERP_Name{ee}).PeakAmplitude{gg} = tmp;
                PeakVar.(ERP_Name{ee}).Var_PeakAmplitude{gg} = var(tmp')';
            else
                
                % P50, P200, search positive peak
                
                [tmp, Tpoint] = max(Group_ERP{gg}(:,:,TimeInd),[],3, 'omitnan');
                
                AvgPeak.(ERP_Name{ee}).PeakAmplitude{gg} = tmp;
                PeakVar.(ERP_Name{ee}).Var_PeakAmplitude{gg} = var(tmp')';
            end
            
            AvgPeak.(ERP_Name{ee}).PeakLatency{gg} = Time(TimeInd(Tpoint));
            PeakVar.(ERP_Name{ee}).Var_PeakLatency{gg} = var(Tpoint')';
            
        end
    end
    
    % Save
    
    fprintf('\nAnd saving!\n')
    save(saveName, 'AvgPeak');
    save(saveName2, 'PeakVar');
    
else
    load(saveName)
    load(saveName2)
end


% Prepare for plotting

% Will plot P50, N100 and P200 in three separate rows
% 3 separate figures for Peak amplitude, mean amplitude and latency

nFig = 3;

nrows = 3; % the three ERPs
ncols = 3; % the thee peak metrics
items = 1:nrows*ncols;

ERP_Name = {'P50', 'N100', 'P200'};
Labels = {'MeanAmp', 'PeakAmp', 'PeakLatency'};
Groups = {'HY', 'HO'};

for vars = 1:2
    
    if vars == 1
        Peak = AvgPeak;
    else
        Peak = PeakVar;
    end
    
    figure; fullScreenFig;
    if vars == 1
        set(gcf, 'name', 'Avg ERP')
    else
        set(gcf, 'name', 'Variance ERP')
    end
    
    n = 1;
    for rr = 1:nrows
        for cc = 1:ncols
            
            fieldOI = fieldnames(Peak.(ERP_Name{rr}));
            fieldOI = fieldOI{cc};
           
            HY2plot = []; HO2plot = [];

            HY2plot = Peak.(ERP_Name{rr}).(fieldOI){1};
            HO2plot = Peak.(ERP_Name{rr}).(fieldOI){2};

            if size(HO2plot,1) > size(HY2plot,1)
                HO2plot(end,:) = [];
            else
                HY2plot(end,:) = [];
            end

            tmp = [HY2plot(:), HO2plot(:)];
            
            subplot(nrows,ncols,items(n)); n = n+1;

            % Violin plots
%             fig = distributionPlot(tmp);
%             fixColors_violPlot(fig);

            % Box plots with dots
            boxplotdots_AC
            ylabel(sprintf('%s %s', ERP_Name{rr}, Labels{cc}))

            ylabel(sprintf('%s %s', ERP_Name{rr}, Labels{cc}))
            
            if vars == 2
%                 a = gca; a.YLim(2) = 800;
            elseif vars == 1 && cc == 3
                a = gca; a.YLim(2) = a.YLim(2)*1.5;
            end
            

            fname = sprintf('%s%s', ERP_Name{rr}, Labels{cc});
            if vars == 1
                method = 1;
            else
                method = 2;
            end
            runSTATS_AC
            
        end
    end
end


figs2save = fullfile(datadir.Fig2save, 'Avg ERP');
saveFigures_AC(figs2save); % close all

% Setup Repeated-measures ANOVA

saveName = fullfile(outdir, 'RManova.xlsx')

method = 3;
runSTATS_AC

% And save stats

saveName = fullfile(outdir, 'ERPs STATS.mat');
save(saveName, 'Stats', 'Stats2')





