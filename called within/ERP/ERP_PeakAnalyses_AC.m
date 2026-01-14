
function ERP_PeakAnalyses_AC

% Load GroupData (4D matrix)

datadir = getSessDir(1);
outdir = fullfile(datadir.output, 'ERP');
load(fullfile(outdir, 'GroupData.mat'))
saveName = fullfile(outdir, 'ERP Peaks.mat');

% ERP peak extraction

fprintf('\nCreating a Peak Matrix for Main Events\n')

if ~exist(saveName)
    
    Peak = []; % This will store the matrix
    
    % Find peak, amplitude and latency for time-points of interest
    
    % We focus on three ERP components:
    % 1: P50. Draw a window of +- 30ms
    % 2: N100. Draw a window of +- 30ms
    % 3: P200. Draw a window of +- 30ms
    % On 5 consecutive positions along the auditory sequence.
    
    % Define Time frame of interest
    
    fprintf('\nDefining time-windows and proceding to Peaks extraction\n')
    
    Events = [.05, .1, .2];
    ERP_Name = {'P50', 'N100', 'P200'};
    
    TonesOI = [3,7];
    nReps = TonesOI(2)-TonesOI(1)+1; % a few tones in the auditory sequence
    StimRate = round(1/1.54,2);
    MFact = [TonesOI(1):TonesOI(2)]; % multiplicator factor
    
    TimePad = 0.06 / 2; % extend the time-window for peak extraction
    
    % Loop over ERP components
    % Use dynamic field allocation
    
    for ee = 1:length(Events)
        for reps = 1:nReps
            
            % Define time-window of interest and extract peaks
            
            Event = Events(ee)+StimRate*MFact(reps);
            TOF = [Event-TimePad Event+TimePad];
            TimeInd = find(Time >= TOF(1) & Time <= TOF(2));
            
            [Peak.(ERP_Name{ee}).MeanAmplitude{reps}] = nanmean(GroupData(:,:,:,TimeInd),4);
            if ee == 2
                [Peak.(ERP_Name{ee}).PeakAmplitude{reps}, Tpoint] = min(GroupData(:,:,:,TimeInd),[],4, 'omitnan');
            else
                [Peak.(ERP_Name{ee}).PeakAmplitude{reps}, Tpoint] = max(GroupData(:,:,:,TimeInd),[],4, 'omitnan');
            end
            Peak.(ERP_Name{ee}).PeakLatency{reps} = Time(TimeInd(Tpoint)) - StimRate*MFact(reps);
            
        end
    end
    
    % Save
    
    fprintf('\nAnd saving!\n')
    save(saveName, 'Peak');
    
else
    load(saveName)
end


% Prepare for plotting

% Will plot P50, N100 and P200 in three separate rows
% In each row, the distribution along 5 positions of interest
% and comparing HY-HO

% 3 separate figures for Peak amplitude, mean amplitude and latency

nFig = 3;
nrows = 3;
HY_ind = 1:19;
HO_ind = 20:size(GroupData,1);
nReps = 5;

ERP_Name = {'P50', 'N100', 'P200'};
Labels = {'Mean Amp', 'Peak Amp', 'Peak Latency'};

for figs = 1:nFig 
    
    figure; fullScreenFig; 
    set(gcf, 'name', sprintf('ERP %s', Labels{figs}))
    
    for rr = 1:nrows
        
        fieldOI = fieldnames(Peak.(ERP_Name{rr}));
        fieldOI = fieldOI{figs};
        
        HY = []; HO = [];
        for reps = 1:nReps
            HY{reps} = nanmean(Peak.(ERP_Name{rr}).(fieldOI){reps}(HY_ind,:,:));
            HO{reps} = nanmean(Peak.(ERP_Name{rr}).(fieldOI){reps}(HO_ind,:,:));
            HY{reps} = HY{reps}(:); HO{reps} = HO{reps}(:);
        end
        
        tmp = [];
        tmp{1} = HY{1}; tmp{2} = HO{1};
        tmp{4} = HY{2}; tmp{5} = HO{2};
        tmp{7} = HY{3}; tmp{8} = HO{3};
        tmp{10} = HY{4}; tmp{11} = HO{4};
        tmp{13} = HY{5}; tmp{14} = HO{5};
        
        subplot(nrows,1,rr);
        fig = distributionPlot(tmp);
        fixColors_violPlot(fig);
        ylabel(sprintf('%s %s', ERP_Name{rr}, Labels{figs}))
        
    end
end
        

% Average Peaks & Variability

saveName = fullfile(outdir, 'ERP avgPeaks.mat');
saveName2 = fullfile(outdir, 'ERP PeaksVar.mat');

% ERP peak extraction

fprintf('\nCreating a new Peak Matrix for Main Events\n')

if ~exist(saveName)
    
    % Find peak, amplitude and latency for time-points of interest
    
    % We focus on three ERP components:
    % 1: P50. Draw a window of +- 30ms
    % 2: N100. Draw a window of +- 30ms
    % 3: P200. Draw a window of +- 30ms
    % On 5 consecutive positions along the auditory sequence.
    
    % Define Time frame of interest
    
    fprintf('\nDefining time-windows and proceding to Peaks extraction\n')
    
    Events = [.05, .1, .2];
    ERP_Name = {'P50', 'N100', 'P200'};
    
    TonesOI = [3,7];
    nReps = TonesOI(2)-TonesOI(1)+1; % a subset of tones along the sequence
    StimRate = round(1/1.54,2);
    MFact = [TonesOI(1):TonesOI(2)]; % multiplicator factor
    
    TimePad = 0.06 / 2; % extend the time-window for peak extraction
    
    % Loop over ERP components
    % Use dynamic field allocation
    
    AvgPeak = []; % This will store the matrix
    PeakVar = []; 
    
    for ee = 1:length(Events)
        for reps = 1:nReps
            
            % Define time-window of interest and extract peaks
            
            Event = Events(ee)+StimRate*MFact(reps);
            TOF = [Event-TimePad Event+TimePad];
            TimeInd = find(Time >= TOF(1) & Time <= TOF(2));
            
            [AvgPeak.(ERP_Name{ee}).MeanAmplitude{reps}] = squeeze(nanmean(nanmean(nanmean(GroupData(:,:,:,TimeInd),2),3),4));
            [PeakVar.(ERP_Name{ee}).Var_MeanAmplitude{reps}] = squeeze(var(nanmean(nanmean(GroupData(:,:,:,TimeInd),3),4),[],2));
            
            if ee == 2
                [AvgPeak.(ERP_Name{ee}).PeakAmplitude{reps}, Tpoint] = min(squeeze(nanmean(nanmean(GroupData(:,:,:,TimeInd),2),3)),[],2, 'omitnan');
                [m,Tpoints] = min(squeeze(nanmean(GroupData(:,:,:,TimeInd),3)),[],3, 'omitnan');
                [PeakVar.(ERP_Name{ee}).Var_PeakAmplitude{reps}] = var(min(squeeze(nanmean(GroupData(:,:,:,TimeInd),3)),[],3, 'omitnan'),[],2);
            else
                [AvgPeak.(ERP_Name{ee}).PeakAmplitude{reps}, Tpoint] = max(squeeze(nanmean(nanmean(GroupData(:,:,:,TimeInd),2),3)),[],2, 'omitnan');                
                [m,Tpoints] = max(squeeze(nanmean(GroupData(:,:,:,TimeInd),3)),[],3, 'omitnan');
                [PeakVar.(ERP_Name{ee}).Var_PeakAmplitude{reps}] = var(max(squeeze(nanmean(GroupData(:,:,:,TimeInd),3)),[],3, 'omitnan'),[],2);
            end
            AvgPeak.(ERP_Name{ee}).PeakLatency{reps} = Time(TimeInd(Tpoint)) - StimRate*MFact(reps);
            PeakVar.(ERP_Name{ee}).Var_PeakLatency{reps} = var(Tpoints,[],2);
            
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
% In each row, the distribution along 5 positions of interest
% and comparing HY-HO

% 3 separate figures for Peak amplitude, mean amplitude and latency

nFig = 3;
nrows = 3;
HY_ind = 1:19;
HO_ind = 20:size(GroupData,1);
nReps = 5;

ERP_Name = {'P50', 'N100', 'P200'};
Labels = {'Mean Amp', 'Peak Amp', 'Peak Latency'};

for vars = 1:2
    
    if vars == 1
        Peak = AvgPeak;
    else
        Peak = PeakVar;
    end
    
    for figs = 1:nFig
        
        figure; fullScreenFig;
        
        if vars == 1
        set(gcf, 'name', sprintf('Avg ERP %s', Labels{figs}))
        else
        set(gcf, 'name', sprintf('Variance ERP %s', Labels{figs}))
        end
        
        for rr = 1:nrows
            
            fieldOI = fieldnames(Peak.(ERP_Name{rr}));
            fieldOI = fieldOI{figs};
            
            HY = []; HO = [];
            for reps = 1:nReps
                HY{reps} = Peak.(ERP_Name{rr}).(fieldOI){reps}(HY_ind);
                HO{reps} = Peak.(ERP_Name{rr}).(fieldOI){reps}(HO_ind);
            end
            
            tmp = [];
            tmp{1} = HY{1}; tmp{2} = HO{1};
            tmp{4} = HY{2}; tmp{5} = HO{2};
            tmp{7} = HY{3}; tmp{8} = HO{3};
            tmp{10} = HY{4}; tmp{11} = HO{4};
            tmp{13} = HY{5}; tmp{14} = HO{5};
            
            subplot(nrows,1,rr);
            fig = distributionPlot(tmp);
            fixColors_violPlot(fig);
            ylabel(sprintf('%s %s', ERP_Name{rr}, Labels{figs}))
            
            if vars == 2
                a = gca; a.YLim(2) = 800;
            end
            
        end
    end
end

% Last figure averaging across tone positions
% & Stats


nrows = 3; % the three ERPs 
ncols = 3; % the thee peak metrics
items = 1:nrows*ncols;
nReps = 5;

HY_ind = 1:19;
HO_ind = 20:size(GroupData,1);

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
            
            HY = []; HO = [];
            for reps = 1:nReps
                HY(reps,:) = Peak.(ERP_Name{rr}).(fieldOI){reps}(HY_ind);
                HO(reps,:) = Peak.(ERP_Name{rr}).(fieldOI){reps}(HO_ind);
            end
            HY2plot = HY(:); HO2plot = HO(:);

            if length(HO2plot) > length(HY2plot)
            HY2plot(end+1:length(HO2plot)) = nan;
            else
            HO2plot(end+1:length(HY2plot)) = nan;
            end
            
            tmp = [HY2plot, HO2plot];
            
            subplot(nrows,ncols,items(n)); n = n+1;

            % Violin plots

%             fig = distributionPlot(tmp);
%             fixColors_violPlot(fig);


            % Box plots with dots
            boxplotdots_AC
            ylabel(sprintf('%s %s', ERP_Name{rr}, Labels{cc}))
            
            if vars == 2
                a = gca; a.YLim(2) = 800;
            elseif vars == 1 && cc == 3
                a = gca; a.YLim(2) = a.YLim(2)*1.5;
            end
            
            
            % Stats w permutation tests
            permutations = 1000;
            [p, obsdiff, effectsize] = permutationTest(nanmean(HY), nanmean(HO), permutations);
            
%             if p ~= 0 && p < .001
%                 p2show = 'p < .001';
%             else
%                 p2show = sprintf('p = %s', num2str(round(p,3)));
%             end
%             a = gca; a.YLim(2) = a.YLim(2)*1.2; 
%             text(a.XLim(2)*.4, a.YLim(2)*.7, p2show, 'fontsize', 12, 'fontweight', 'bold', 'color', 'c');
            
            if vars == 1
                Stats.(sprintf('%s%s', ERP_Name{rr}, Labels{cc})){1,1} = 'pvals'; Stats.(sprintf('%s%s', ERP_Name{rr}, Labels{cc})){1,2} = 'Obs Diff'; Stats.(sprintf('%s%s', ERP_Name{rr}, Labels{cc})){1,3} = 'Eff Size';
                Stats.(sprintf('%s%s', ERP_Name{rr}, Labels{cc})){2,1} = p; Stats.(sprintf('%s%s', ERP_Name{rr}, Labels{cc})){2,2} = obsdiff; Stats.(sprintf('%s%s', ERP_Name{rr}, Labels{cc})){2,3} = effectsize;
            else
                Stats2.(sprintf('%s%s', ERP_Name{rr}, Labels{cc})){1,1} = 'pvals'; Stats2.(sprintf('%s%s', ERP_Name{rr}, Labels{cc})){1,2} = 'Obs Diff'; Stats2.(sprintf('%s%s', ERP_Name{rr}, Labels{cc})){1,3} = 'Eff Size';
                Stats2.(sprintf('%s%s', ERP_Name{rr}, Labels{cc})){2,1} = p; Stats2.(sprintf('%s%s', ERP_Name{rr}, Labels{cc})){2,2} = obsdiff; Stats2.(sprintf('%s%s', ERP_Name{rr}, Labels{cc})){2,3} = effectsize;
            end
            
        end
    end
end


figs2save = fullfile(datadir.Fig2save, 'ERP');
saveFigures_AC(figs2save); close all

file2save = fullfile(outdir, 'ERP Stats Amp.xlsx');

fieldOI = fieldnames(Stats);
for ff = 1:length(fieldOI)
    writecell(Stats.(fieldOI{ff}), file2save, 'Sheet', fieldOI{ff});
end

file2save = fullfile(outdir, 'ERP Stats Var.xlsx');
for ff = 1:length(fieldOI)
    writecell(Stats2.(fieldOI{ff}), file2save, 'Sheet', fieldOI{ff});
end
        
        
        
        
        
        
