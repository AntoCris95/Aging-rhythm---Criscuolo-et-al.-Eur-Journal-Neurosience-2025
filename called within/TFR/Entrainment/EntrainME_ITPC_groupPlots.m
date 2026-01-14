

% Group plots: time series, phase angles and MVLs

% Set up and load

function EntrainME_ITPC_groupPlots(Groups, FqLab)

if ~exist('Groups', 'var')
    Groups = {1:18, 20:37};
end
if ~exist('FqLab', 'var')
    FqLab = input(sprintf('\nWhat fq-band to work on? e.g., ''Delta''\n'));
end

datadir = getSessDir(1);
outdir = fullfile(datadir.output, 'Entrainment ITPC', FqLab);
load(fullfile(outdir, sprintf('GroupData %s.mat', FqLab)));

fig2save = fullfile(datadir.Fig2save, 'ITPC', FqLab, 'Group plots');

StimFreq = 1.54; % Hz
ISO = round(1/StimFreq, 2);


NamesGroups = {'HY','HO'};

% Looping variables

row = 1; % counters

items = 7; % per fig, horizontally
rows = 1; % per fig

% colour palette
[cb] = cbrewer('seq', 'Blues', 12);
cl(1, :) = cb(12, :);
cl(2, :) = cb(10, :);

box_vals = [.15 .35 .40 .50];


% Here we go
% Preapre GA plots

figure; set(gcf, 'Name', 'Group plot ITPC', 'Position', [119 427 1650 328], 'Color', 'white');

% Prepare data to plot

Mean = nan([datadir.NSubj, size(PhaseCoh1.Mean{1}(:,3:end))]);
Peak = Mean; Lat = Mean;

for ff = 1:length(PhaseCoh1.Mean)

    idx = size(PhaseCoh1.Mean{ff});

    Mean(ff,1:idx(1),1:idx(2)) = PhaseCoh1.Mean{ff};
    Peak(ff,1:idx(1),1:idx(2)) = PhaseCoh1.PeakVal{ff};
    Lat(ff,1:idx(1),1:idx(2)) = PhaseCoh1.PeakLat{ff};
end

% Time = Time{1};
for gg = 1:length(Groups)

    data = Group_ITPC(Groups{gg},:,:);

    % Entrainment plots

    MEANdata = squeeze(nanmean(nanmean(data)));
    SEdata = squeeze(std(nanmean(data,2), 'omitnan')/sqrt(size(data,1)));

    subplot(rows,items,1:4);
    fig{gg} = shadedErrorBar(Time, MEANdata, SEdata); 
    fixColors(fig{gg}, cl(gg,:)); hold on;

    if gg == 2

        box off; AdjAxes_AC; xlabel('Time (s)');
        leg = legend([fig{1}.patch, fig{2}.patch], NamesGroups, 'location', 'northeast', 'fontsize', 9); legend boxoff
        leg.AutoUpdate = 'off';
        
        % Add lines

        TonesOI = 3:7; % STD
        TonesOI2 = 8:12; % post-DEV

        Onset = TonesOI*ISO - ISO; % pre-DEV
        Onset2 = TonesOI2*ISO - ISO; % post-DEV

        for oo = Onset
        xline(oo, 'color','blue','LineStyle','--'); % STD
        end
        xline(Onset2(1), 'color','green','LineStyle','--'); % DEV
        for oo = Onset2(2:end)
        xline(oo, 'color','red','LineStyle','--'); % post-DEV
        end

        a = gca; a.XLim = [-1 8];
    end


    % Plot distribution for extracted coh metrics

    % 1. Mean Coh at tone onset

    subplot(rows,items,5);

    data2use = squeeze(nanmean(Mean(Groups{gg},:,:),2));

    h1{gg} = raincloud_plot(data2use(:), 'box_on', 1, 'alpha', .7, 'color', cl(gg,:), ...
        'box_dodge', 1, 'box_dodge_amount', box_vals(gg), 'dot_dodge_amount', box_vals(gg), 'box_col_match', 1, 'density_type','ks', 'line_width', 2);

    a = gca; a.YLim(1) = -4; a.YAxis.TickValues(a.YAxis.TickValues < 0) = [];
    AdjAxes_AC; 

    if row == 1
        title('Mean Coh')
    end
    
    if gg == 2

        HY = squeeze(nanmean(Mean(Groups{1},:,:),2));
        HO = squeeze(nanmean(Mean(Groups{2},:,:),2));

        fname = 'Group_MeanCoh';

        method = 1;
        runSTATS_AC
        method = 2; vars = 1;
        runSTATS_AC
    end

    % 2. Coh Peak val at tone onset

    subplot(rows,items,6); hold on
    data2use = squeeze(nanmean(Peak(Groups{gg},:,:),2));
    
    h2 = raincloud_plot(data2use(:), 'box_on', 1, 'alpha', .7, 'color', cl(gg,:), ...
        'box_dodge', 1, 'box_dodge_amount', box_vals(gg), 'dot_dodge_amount', box_vals(gg), 'box_col_match', 1, 'density_type','ks', 'line_width', 2);

    a = gca; a.YLim(1) = -4; a.YAxis.TickValues(a.YAxis.TickValues < 0) = [];
    AdjAxes_AC;

    if row == 1
        title('Coh Peak')
    end

    if gg == 2

        HY = squeeze(nanmean(Peak(Groups{1},:,:),2));
        HO = squeeze(nanmean(Peak(Groups{2},:,:),2));

        fname = 'Group_PeakVal';

        method = 1;
        runSTATS_AC
        method = 2; vars = 1;
        runSTATS_AC
    end

    % 3. Coh Peak latency at tone onset

    subplot(rows,items,7); hold on
    data2use = squeeze(nanmean(Lat(Groups{gg},:,:),2));
    
    h2 = raincloud_plot(data2use(:), 'box_on', 1, 'alpha', .7, 'color', cl(gg,:), ...
        'box_dodge', 1, 'box_dodge_amount', box_vals(gg), 'dot_dodge_amount', box_vals(gg), 'box_col_match', 1, 'density_type','ks', 'line_width', 2);

    a = gca; a.YLim(1) = -13; a.YAxis.TickValues(a.YAxis.TickValues < 0) = [];
    AdjAxes_AC;

    if row == 1
        title('Coh Peak Lat')
    end
    
    if gg == 2

        HY = squeeze(nanmean(Lat(Groups{1},:,:),2));
        HO = squeeze(nanmean(Lat(Groups{2},:,:),2));

        fname = 'Group_PeakLat';

        method = 1;
        runSTATS_AC
        method = 2; vars = 1;
        runSTATS_AC
    end
end

% Save figure
saveFigures_AC(fig2save); % close
save(fullfile(outdir, sprintf('GroupData %s.mat', FqLab)), 'Group_ITPC', 'Time', 'PhaseCoh1', 'PhaseCoh2', 'Stats');
