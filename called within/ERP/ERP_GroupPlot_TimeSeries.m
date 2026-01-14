

% ERP figure, time-series

function ERP_GroupPlot_TimeSeries

datadir = getSessDir(1);

file2load = fullfile(datadir.output, 'ERP', 'GroupData.mat');
load(file2load);
Fig2save = fullfile(datadir.Fig2save, 'ERP');

figure; set(gcf, 'Position', [5 311 1914 420], 'color', 'white'); hold on

fq = 1.54;

Nonsets = round(8*fq);
lines2use = zeros([1, Nonsets]);
lines2use = lines2use + [0 (1:Nonsets-1)*1/fq];

HY = GroupData(1:19,:,:,:);
HO = GroupData(20:end,:,:,:);

g1 = plot(Time, squeeze(nanmean(nanmean(nanmean(HY)))));
g2 = plot(Time, squeeze(nanmean(nanmean(nanmean(HO)))));
vline(lines2use);

legend([g1,g2], {'HY', 'HO'}); legend boxoff

xlabel('Time (s)')
ylabel('Amplitude uV')
AdjAxes_AC


% shaded plots

[cb] = cbrewer('seq', 'Blues', 12);
cl(1, :) = cb(12, :);
cl(2, :) = cb(10, :);

figure; set(gcf, 'Position', [5 311 1914 420], 'color', 'white'); hold on

fig1 = make_ShadedPlots_AC(squeeze(nanmean(nanmean(HY,2),3)), Time, cl(1,:));
fig2 = make_ShadedPlots_AC(squeeze(nanmean(nanmean(HO,2),3)), Time, cl(2,:));

v = vline(lines2use);

legend([fig1.patch,fig2.patch, v(1)], {'HY', 'HO', 'onset'});
legend boxoff

xlabel('Time (s)')
ylabel('Amplitude uV')


% save
saveFigures_AC(Fig2save)


% Peak to peak analyses
% Write below




