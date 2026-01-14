
% Group plots: time series, phase angles and MVLs

% Set up and load

function EntrainME_ITPC_groupPlots_violin(Groups, FqLab)

datadir = getSessDir(1);
outdir = fullfile(datadir.output, 'Entrainment ITPC', FqLab);
load(fullfile(outdir, sprintf('GroupData %s.mat', FqLab)));

fig2save = fullfile(datadir.Fig2save, 'ITPC', FqLab, 'Group plots');
Stats2save = fullfile(outdir, 'Group Stats.mat');

if ~exist('Groups', 'var')
    Groups = {1:19, 20:37};
end
NamesGroups = {'HY','HO'};

% Looping variables

n = 1;
row = 1; % counters

items = 3; % per fig, horizontally
rows = 1; % per fig

% colour palette
[cb] = cbrewer('seq', 'Blues', 12);
cl(1, :) = cb(12, :);
cl(2, :) = cb(10, :);
cl(3, :) = cb(8, :);
cl(4, :) = cb(5, :);


% Here we go
% Prepare data to plot

Mean = nan([datadir.NSubj, size(PhaseCoh1.Mean{1}(:,3:end))]);
Peak = Mean; Lat = Mean;

for ff = 1:length(PhaseCoh1.Mean)

    idx = size(PhaseCoh1.Mean{ff});

    Mean(ff,1:idx(1),1:idx(2)) = PhaseCoh1.Mean{ff};
    Peak(ff,1:idx(1),1:idx(2)) = PhaseCoh1.PeakVal{ff};
    Lat(ff,1:idx(1),1:idx(2)) = PhaseCoh1.PeakLat{ff};
end

% Plot distribution for extracted coh metrics
% Use violin plots

figure; set(gcf, 'Name', 'Group plot ITPC, violinPlots', 'Color', 'white', 'Position', [50 301.5000 1.3645e+03 420]);

% 1. Mean Coh at tone onset

subplot(rows,items,1);

data2use1 = reshape(Mean(Groups{1},:,:), [numel(Mean(Groups{1},:,:)),1]);
data2use2 = reshape(Mean(Groups{2},:,:), [numel(Mean(Groups{2},:,:)),1]);

MaxL = max(length(data2use1), length(data2use2));
data2use1(end+1:MaxL) = nan; data2use1(data2use1 == 0) = nan;
data2use2(end+1:MaxL) = nan; data2use2(data2use2 == 0) = nan;

fig = distributionPlot([data2use1, data2use2]);
fixColors_violPlot(fig, [cb(12,:); cb(6,:)]);

% Legend
a = gca;
legend([a.Children(end), a.Children(end-1)], NamesGroups{1}, NamesGroups{2});
legend boxoff; legend AutoUpdate off

if row == 1
    title('Mean Coh')
end

% Stats w permutation tests
permutations = 1000;
[p, obsdiff, effectsize] = permutationTest(data2use1, data2use2, permutations);

if p ~= 0 && p < .001
    p2show = 'p < .001';
else
    p2show = sprintf('p = %s', num2str(round(p,3)));
end
a = gca;
text(a.XLim(2)*.4, a.YLim(2)*.7, p2show, 'fontsize', 12, 'fontweight', 'bold', 'color', 'c');

Stats.Group_MeanCoh{ff}{1,1} = 'pvals'; Stats.Group_MeanCoh{ff}{1,2} = 'Obs Diff'; Stats.Group_MeanCoh{ff}{1,3} = 'Eff Size';
Stats.Group_MeanCoh{ff}{n+1,1} = p; Stats.Group_MeanCoh{ff}{n+1,2} = obsdiff; Stats.Group_MeanCoh{ff}{n+1,3} = effectsize;


% 2. Coh Peak val at tone onset

subplot(rows,items,2); hold on
data2use1 = reshape(Peak(Groups{1},:,:), [numel(Peak(Groups{1},:,:)),1]);
data2use2 = reshape(Peak(Groups{2},:,:), [numel(Peak(Groups{2},:,:)),1]);

MaxL = max(length(data2use1), length(data2use2));
data2use1(end+1:MaxL) = nan; data2use1(data2use1 == 0) = nan;
data2use2(end+1:MaxL) = nan; data2use2(data2use2 == 0) = nan;

fig = distributionPlot([data2use1, data2use2]);
fixColors_violPlot(fig, [cb(12,:); cb(6,:)]);

if row == 1
    title('Coh Peak')
end

% Stats w permutation tests
data2use1 = reshape(Peak(Groups{1},:,:), [1 numel(Peak(Groups{1},:,:))]);

permutations = 1000;
[p, obsdiff, effectsize] = permutationTest(data2use1, data2use2, permutations);

a = gca;
if p ~= 0 && p < .001
    p2show = 'p < .001';
else
    p2show = sprintf('p = %s', num2str(round(p,3)));
end
text(a.XLim(2)*.4, a.YLim(2)*.7, p2show, 'fontsize', 12, 'fontweight', 'bold', 'color', 'c');

Stats.Group_PeakVal{ff}{1,1} = 'pvals'; Stats.Group_PeakVal{ff}{1,2} = 'Obs Diff'; Stats.Group_PeakVal{ff}{1,3} = 'Eff Size';
Stats.Group_PeakVal{ff}{n+1,1} = p; Stats.Group_PeakVal{ff}{n+1,2} = obsdiff; Stats.Group_PeakVal{ff}{n+1,3} = effectsize;


% 3. Coh Peak latency at tone onset

subplot(rows,items,3); hold on
data2use1 = reshape(Lat(Groups{1},:,:), [numel(Lat(Groups{1},:,:)),1]);
data2use2 = reshape(Lat(Groups{2},:,:), [numel(Lat(Groups{2},:,:)),1]);

MaxL = max(length(data2use1), length(data2use2));
data2use1(end+1:MaxL) = nan;
data2use2(end+1:MaxL) = nan;

fig = distributionPlot([data2use1, data2use2]);
fixColors_violPlot(fig, [cb(12,:); cb(6,:)]);

if row == 1
    title('Coh Peak Lat')
end


% Stats w permutation tests
data2use1 = reshape(Lat(Groups{1},:,:), [1 numel(Lat(Groups{1},:,:))]);

permutations = 1000;
[p, obsdiff, effectsize] = permutationTest(data2use1, data2use2, permutations);

a = gca;
if p ~= 0 && p < .001
    p2show = 'p < .001';
else
    p2show = sprintf('p = %s', num2str(round(p,3)));
end
text(a.XLim(2)*.4, a.YLim(2)*.7, p2show, 'fontsize', 12, 'fontweight', 'bold', 'color', 'c');

Stats.Group_PeakLat{ff}{1,1} = 'pvals'; Stats.Group_PeakLat{ff}{1,2} = 'Obs Diff'; Stats.Group_PeakLat{ff}{1,3} = 'Eff Size';
Stats.Group_PeakLat{ff}{n+1,1} = p; Stats.Group_PeakLat{ff}{n+1,2} = obsdiff; Stats.Group_PeakLat{ff}{n+1,3} = effectsize;

% Save figure
saveFigures_AC(fig2save); % close
% Save stats
save(Stats2save, 'Stats');



