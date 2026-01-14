

% slopeAnalysis_ITPC_AC


% FqLab = input(sprintf('\nWhat fq-band to work on? e.g., ''Delta''\n'));
FqLab = 'Delta';

datadir = getSessDir(1);
outdir = fullfile(datadir.output, 'Entrainment ITPC', FqLab);
load(fullfile(outdir, sprintf('GroupData %s.mat', FqLab)));

fig2save = fullfile(datadir.Fig2save, 'ITPC', FqLab, 'Group plots');

% colour palette
[cb] = cbrewer('seq', 'Blues', 12);
cl(1, :) = cb(12, :);
cl(2, :) = cb(10, :);


Groups = {'HY', 'HO'};
GroupID = [1:18; 20:37];

tOI = [1 9];
tind = findWithin_AC(tOI, Time);

ISO = .65;
onsets = (1:15)*ISO-ISO;


HY = squeeze(nanmean(Group_ITPC(GroupID(1,:),:,tind),2));
HO = squeeze(nanmean(Group_ITPC(GroupID(2,:),:,tind),2));


figure; set(gcf, 'Position', [141 224 1688 513], 'color', 'white', 'name', 'ITPC slope'); hold on
subplot(1,5,1:4)


polyValues = [];
for gg = 1:2
    
    signal = Interpolate2D_AC(nanmean(eval(Groups{gg})));
    
    p = polyfit(Time(tind),signal,1);
    polyValues{gg} = p(1)*Time(tind)+p(2);
    
    % plot(Time(tind), signal); hold on
    
    fig{gg} = make_ShadedPlots_AC(eval(Groups{gg}), Time(tind), cl(gg,:));
    p = plot(Time(tind), polyValues{gg},'--r', 'LineWidth',2);
    p.Color = cl(gg,:);
    
    % legend('input signal', 'first order approximation');
    
end

AdjAxes_AC
a = gca; a.YLim = [.05 .4]; a.XLim = tOI;
leg = legend([fig{1}.patch, fig{2}.patch], Groups);
leg.AutoUpdate = 'off'; legend boxoff

xlabel('Time (s)');
ylabel('ITPC')
vline(onsets, 'r:')


% Run stats on the polyvalues

polyValues = [];

tOI = [1 5];
tind = findWithin_AC(tOI, Time);

HY = squeeze(nanmean(Group_ITPC(GroupID(1,:),:,tind),2));
HO = squeeze(nanmean(Group_ITPC(GroupID(2,:),:,tind),2));

ITC = [HY;HO];
for ss = 1:size(ITC,1)
    
    signal = Interpolate2D_AC(ITC(ss,:)); % if needed

    p = polyfit(Time(tind),signal',1);
    polyValues(ss) = mean(get_Deriv_AC(p(1)*Time(tind)+p(2), Time(tind)));
    % polyValues(ss) = mean(p(1)*Time(tind)+p(2));
end

box_vals = [.15 .30];
tpvalue = [1 .8 .6];

data2use = [];
data2use(:,1) = polyValues(GroupID(1,:));
data2use(:,2) = polyValues(GroupID(1,end)+1:end);


subplot(1,5,5)
for gg = 1:2
    
    raincloud_plot(data2use(:,gg), 'box_on', 1, 'alpha', tpvalue(gg), 'color', cl(gg,:), ...
    'box_dodge', 1, 'box_dodge_amount', box_vals(gg), 'dot_dodge_amount', box_vals(gg), 'box_col_match', 1, 'density_type','ks', 'line_width', 2);
end

a = gca; a.YLim(1) = -10; a.YAxis.TickValues(a.YAxis.TickValues < 0) = [];
AdjAxes_AC; xlabel('Polynomial coeff'); ylabel('Density')

% Fix YLim
a = gca;
YHeight = [a.YLim(2)*.9, a.YLim(2)*.9];
YHeight(2,:) = [a.YLim(2)*.95, a.YLim(2)*.95];
a.YLim(1) = -25;

% Prepare for stats

HY = data2use(:,1);
HO = data2use(:,2);

fname = 'Slope_ITPC';
method = 2; vars = 1;
runSTATS_AC

save(fullfile(outdir, sprintf('GroupData %s.mat', FqLab)), 'Group_ITPC', 'Time', 'PhaseCoh1', 'PhaseCoh2', 'Stats', '-v7.3')
saveFigures_AC(fig2save)
