

% boxplotdots_AC

% colour palette
[cb] = cbrewer('seq', 'Blues', 10);
col2use(1, :) = cb(10, :);
col2use(2, :) = cb(8, :);

cb = col2use;

dt2plot = [{HY2plot(:)}, {HO2plot(:)}];
% Groups = {'HY', 'HO'};


h = daboxplot(dt2plot,'colors',cb,'fill',0,'whiskers',0,'scatter',2,'outsymbol','k*',...
            'outliers',0,'scattersize',30,'flipcolors',1,'boxspacing',.5,...
            'boxwidth', 2,'legend', {'HY', 'HO'});

legend boxoff;
AdjAxes_AC
a = gca; a.XAxis.Color = [1 1 1]; a.XLim = [0 a.XLim(2)-.5];