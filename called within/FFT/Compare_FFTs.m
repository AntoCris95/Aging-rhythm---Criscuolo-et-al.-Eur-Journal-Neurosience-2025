

% Define colour palette

[cb] = cbrewer('seq', 'Blues', 12);
cl(1, :) = cb(10, :);
cl(2, :) = cb(8, :);

fig2save = fullfile(datadir.Fig2save, 'FFT plots');

FQS = [.2 30]; % for fft spectrum
freq = linspace(FQS(1), FQS(2), 239);
fqOI = [.2 4];
fqInd = freq >= fqOI(1) & freq <= fqOI(2);

figure; set(gcf, 'Position', [8 316 1912 420], 'Color', 'white');

for gg = 1:2

    load(files2load{gg})

    if gg == 1
        NSubj = size(DATA,2);
    else
        NSubj = 11;
    end

    % Amplitude
    subplot(1,3,1); hold on
    fig{gg} = FFT_Plot_GroupData(DATA(1:NSubj,:), freq, cl(gg,:));

    % Calculate inter-trial coherence

    for ss = 1:NSubj
        [ITC{gg}(ss,:), ITLC{gg}(ss,:)] = get_ITC_AC(squeeze(Complex_DATA(ss,:,:))');
    end

    subplot(1,3,2); hold on
    fig2{gg} = FFT_Plot_GroupData(ITC{gg}, freq, cl(gg,:));
    ylabel('ITC')

    subplot(1,3,3); hold on
    fig3{gg} = FFT_Plot_GroupData(ITLC{gg}, freq, cl(gg,:));
    ylabel('ITLC')

end

subplot(1,3,1);
legend([fig{1}.patch, fig{2}.patch], GroupLabel); legend boxoff
subplot(1,3,2);
legend([fig2{1}.patch, fig2{2}.patch], GroupLabel); legend boxoff
subplot(1,3,3);
legend([fig3{1}.patch, fig3{2}.patch], GroupLabel); legend boxoff

% Stats

% Stats on ITC

n = 1;
permutations = 1000;
[p, obsdiff, effectsize] = permutationTest(nanmean(ITC{1}), nanmean(ITC{2}), permutations);

if p < .001
    p2show = 'p < .001';
else
    p2show = sprintf('p = %s', num2str(round(p,3)));
end
subplot(1,3,2); a = gca;
text(a.XLim(2)*.5, a.YLim(2)*.7, p2show, 'fontsize', 12, 'fontweight', 'bold', 'color', 'c');

Stats{1,1} = 'pvals'; Stats{1,2} = 'Obs Diff'; Stats{1,3} = 'Eff Size';
Stats{n+1,1} = p; Stats{n+1,2} = obsdiff; Stats{n+1,3} = effectsize;

% Stats on ITLC

n = 2;
[p, obsdiff, effectsize] = permutationTest(nanmean(ITLC{1}), nanmean(ITLC{2}), permutations);

if p < .001
    p2show = 'p < .001';
else
    p2show = sprintf('p = %s', num2str(round(p,3)));
end
subplot(1,3,3); a = gca;
text(a.XLim(2)*.5, a.YLim(2)*.7, p2show, 'fontsize', 12, 'fontweight', 'bold', 'color', 'c');

Stats{n+1,1} = p; Stats{n+1,2} = obsdiff; Stats{n+1,3} = effectsize;

% Save figures
saveFigures_AC(fig2save)
