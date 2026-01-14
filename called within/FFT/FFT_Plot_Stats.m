
function Stats = FFT_Plot_Stats(data, freq, fqOI)


[cb] = cbrewer('seq', 'Blues', 12);
cl(1, :) = cb(12, :);
cl(2, :) = cb(10, :);

fqInd = round(freq,1) == fqOI;

tmp{1} = data(1:19,fqInd); tmp{1} = tmp{1}(:);
tmp{2} = data(20:end,fqInd); tmp{2} = tmp{2}(:);

HY2plot = tmp{1};
HO2plot = tmp{2};

Groups = {'HY', 'HO'};


figure; set(gcf, 'color', 'white', 'name', 'Group Stats ITPC'); hold on
title('ITPC')

% Violin plots
% fig = distributionPlot([HY2plot, HO2plot]);
% fixColors_violPlot(fig, cl);

% Box dot plots
boxplotdots_AC

% Stats

permutations = 1000;
[p, obsdiff, effectsize] = permutationTest(HY2plot, HO2plot, permutations);

Stats{1,1} = 'pvals'; Stats{1,2} = 'Obs Diff'; Stats{1,3} = 'Eff Size';
Stats{2,1} = p; Stats{2,2} = obsdiff; Stats{2,3} = effectsize;

if p < .001
    p2show = 'p < .001';
else
    p2show = sprintf('p = %s', num2str(round(p,3)));
end

% show p if significant

a = gca; a.YLim = a.YLim*1.2;

if p >= 0 && p < .05
    YHeight = [a.YLim(2)*.9, a.YLim(2)*.9];
    L = line(1:2, YHeight, 'color', 'k', 'linewidth', 2);
    % legend([fig{3}.Children(5), fig{3}.Children(4), L], {'HY', 'HO', p2show})
    legend(L, p2show)
    legend boxoff
end
