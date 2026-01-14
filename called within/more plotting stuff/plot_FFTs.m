

function Stats = plot_FFTs

% Plot FFTs from Healthy subjects and healthy ageing participants

files2load{1} = 'E:\DATA\Humans - Beatit\DATAproc\FFT\Group FFT.mat';
files2load{2} = 'E:\DATA\EEG_beatit_pat\DATAproc\FFT\Group FFT.mat';

GroupLabel = {'HY', 'HO'};

% Set up freqs of interest

FQS = [.2 30]; % for fft spectrum
freq = linspace(FQS(1), FQS(2), 239);
fqOI = [.2 4];
fqInd = freq >= fqOI(1) & freq <= fqOI(2);

% Colour palette

[cb] = cbrewer('seq', 'Blues', 12);
cl(1, :) = cb(10, :);
cl(2, :) = cb(8, :);

% Here we go

for gg = 1:2

    load(files2load{gg})

    if gg == 1
        NSubj = size(DATA,2);
    else
        NSubj = 11;
    end

    % Calculate inter-trial coherence

    for ss = 1:NSubj
        [ITC{gg}(ss,:), ITLC{gg}(ss,:)] = get_ITC_AC(squeeze(Complex_DATA(ss,:,:))');
    end

    fig{gg} = FFT_Plot_GroupData(ITC{gg}, freq, cl(gg,:)); hold on;
    ylabel('ITC')

end

legend([fig{1}.patch, fig{2}.patch], GroupLabel); legend boxoff

% Stats on ITC

n = 1;
permutations = 1000;
[p, obsdiff, effectsize] = permutationTest(nanmean(ITC{1}), nanmean(ITC{2}), permutations);

if p < .001
    p2show = 'p < .001';
else
    p2show = sprintf('p = %s', num2str(round(p,3)));
end

a = gca;
text(a.XLim(2)*.5, a.YLim(2)*.7, p2show, 'fontsize', 12, 'fontweight', 'bold', 'color', 'c');

Stats{1,1} = 'pvals'; Stats{1,2} = 'Obs Diff'; Stats{1,3} = 'Eff Size';
Stats{n+1,1} = p; Stats{n+1,2} = obsdiff; Stats{n+1,3} = effectsize;

