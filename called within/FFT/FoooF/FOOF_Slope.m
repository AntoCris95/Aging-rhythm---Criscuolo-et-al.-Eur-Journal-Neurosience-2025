



datadir = getSessDir(1);
pathMain = datadir.output;

Excel2save = fullfile(datadir.output, 'FFT', 'FOOF fractal stats.xlsx');
Fig2save = fullfile(datadir.Fig2save, 'FFT'); 

% FOOF data
load(fullfile(pathMain, 'FFT\Group FOOF.mat'));

% Freqs
fqs = linspace(.2,30, size(GroupData_Osc,3));
FqOI = [1.4 1.6]; 
FqInd = findWithin_AC(FqOI, fqs);

for ss = 1:size(GroupData_Fract,1)
    Slope(ss,:) = get_Deriv_AC(squeeze(nanmean(GroupData_Fract(ss,:,:),2)),mean(diff(fqs)));
end

% Prepare for plotting

NamesGroups = {'HY', 'HO'};

data2use = nan(23,2);
data2use(1:19,1) = mean(Slope(1:19,:),2);
data2use(1:size(Slope(20:end,:),1),2) = mean(Slope(20:end,:),2);

figure; set(gcf, 'color', 'white', 'name', 'FOOF slope fractal');

fig = distributionPlot(data2use);
fixColors_violPlot(fig)

% Legend
a = gca;
legend([a.Children(end), a.Children(end-1)], NamesGroups{1}, NamesGroups{2});
legend boxoff; legend AutoUpdate off

% title('Slope fractal')


% Stats w permutation tests
permutations = 1000;
[p, obsdiff, effectsize] = permutationTest(data2use(:,1), data2use(:,2), permutations);

if p ~= 0 && p < .001
    p2show = 'p < .001';
else
    p2show = sprintf('p = %s', num2str(round(p,3)));
end
a = gca;
text(a.XLim(2)*.4, a.YLim(2)*.7, p2show, 'fontsize', 12, 'fontweight', 'bold', 'color', 'c');

n = 1;
Stats{1,1} = 'pvals'; Stats{1,2} = 'Obs Diff'; Stats{1,3} = 'Eff Size';
Stats{n+1,1} = p; Stats{n+1,2} = obsdiff; Stats{n+1,3} = effectsize;

% Save stats
xlswrite(Excel2save, Stats)

% Save figure
saveFigures_AC(Fig2save); close


