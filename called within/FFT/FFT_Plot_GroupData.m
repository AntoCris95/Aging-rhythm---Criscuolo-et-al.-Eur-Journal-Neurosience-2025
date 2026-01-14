
function FFT_Plot_GroupData(data, freq, fqOI)

stimRate_Hz = 1.54;

if nargin <3
fqOI = [.2,30];
end
fqInd = freq >= fqOI(1) & freq <= fqOI(2);

fqOI2 = [floor(stimRate_Hz), ceil(stimRate_Hz)];
fqInd2 = freq >= fqOI2(1) & freq <= fqOI2(2);

figure; set(gcf, 'color', 'white', 'name', 'Group data')

Groups{1} = 1:19; Groups{2} = 20:size(data,1); % check the subjN here
GroupLabels = {'HY', 'HO'};

% Define colour palette

[cb] = cbrewer('seq', 'Blues', 12);
cl(1, :) = cb(12, :);
cl(2, :) = cb(10, :);
cl(3, :) = cb(8, :);

for gg = 1:2

    % Prep data

    data_OI = data(Groups{gg},:);

    SE_data = (std(data_OI,'',1,'omitnan'))/sqrt(size(data_OI,1));
    %     data_OI = normalizeData_AC(data_OI,1);
    mean_data = nanmean(data_OI);

    % Find peak rate

    [val, ind] = max(mean_data(fqInd2));
    peak_rate = freq(ind+find(fqInd2,1)-1);

    % Plot

    fig{gg} = shadedErrorBar(freq(fqInd), mean_data, SE_data, 'transparent', 1); hold on;
    fixColors(fig{gg}, cl(gg,:)); xline(peak_rate, 'color', cl(gg,:), 'linewidth', 2);

    if gg == 2
        xlabel('Frequency (Hz)'); ylabel('Amplitude'); AdjAxes_AC;
        legend([fig{1}.patch, fig{2}.patch], GroupLabels); legend boxoff
    end
end