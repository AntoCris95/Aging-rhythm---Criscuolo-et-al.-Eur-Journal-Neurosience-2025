

function [peak_rate] = FOOF_plot_AC(data)

fqOI = [.2,4];
fqInd = findWithin_AC(fqOI,data.freq);

% Define colour palette

[cb] = cbrewer('seq', 'Blues', 5);
cl(1, :) = cb(5, :);

% Prep data


mean_data = nanmean(data.powspctrm(:,fqInd));
SE_data = (std(data.powspctrm(:,fqInd),'',1,'omitnan'))/sqrt(size(data.powspctrm(:,fqInd),1));

% Find peak rate

[val, ind] = max(mean_data);
peak_rate = data.freq(ind+find(fqInd,1)-1);

% Plot

fig = shadedErrorBar(data.freq(fqInd), mean_data, SE_data); hold on;
fixColors(fig, cl(1,:));

%     xline(peak_rate, 'color', cl(chs,:), 'linewidth', 2);
xlabel('Freq'); ylabel('Amplitude');
AdjAxes_AC;

