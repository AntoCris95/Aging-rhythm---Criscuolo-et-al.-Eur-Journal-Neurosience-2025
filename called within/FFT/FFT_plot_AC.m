

function [peak_rate] = FFT_plot_AC(data, color, fqOI2)

fqOI = [.2,30];
fqInd = data.freq >= fqOI(1) & data.freq <= fqOI(2);
fqInd2 = data.freq >= fqOI2(1) & data.freq <= fqOI2(2);

linecol = [erase(color, '-'), ':'];

% Prep data

if length(size(data.amp_spectrum)) == 3

    data_OI = squeeze(nanmean(data.amp_spectrum(:,fqInd,:),1));
%     data_OI = normalizeData_AC(data_OI,1,[],2);
    mean_data = squeeze(nanmean(data_OI,2));
    SE_data = (std(data_OI,'',2,'omitnan'))/sqrt(size(data_OI,2));

else

    data_OI = data.amp_spectrum(:,fqInd);
    mean_data = squeeze(nanmean(data_OI,1));
    SE_data = (std(data_OI,'',1,'omitnan'))/sqrt(size(data_OI,1));

end

% Find peak rate

[val, ind] = max(mean_data(fqInd2));
peak_rate = data.freq(ind+find(fqInd2,1)-1);

% Plot

shadedErrorBar(data.freq(fqInd), mean_data, SE_data, 'lineProps', color); %'lineProps', '-b', 'transparent', .5
hold on; xlabel('Freq'); ylabel('Amplitude');
AdjAxes_AC; xline(peak_rate, linecol, 'linewidth', 2); 
