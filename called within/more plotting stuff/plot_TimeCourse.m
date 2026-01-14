
function plot_TimeCourse

% Plot Time-courses from Healthy subjects and healthy ageing participants

files2load{1} = 'E:\DATA\Humans - Beatit\DATAproc\Entrainment_Hilb\GroupData StimFreq.mat';
files2load{2} = 'E:\DATA\EEG_beatit_pat\DATAproc\Entrainment\GroupData StimFreq.mat';

GroupLabel = {'HY', 'HO'};
ISO = round(1/1.54,2);

% Colour palette

[cb] = cbrewer('seq', 'Blues', 12);
cl(1, :) = cb(10, :);
cl(2, :) = cb(8, :);

% Here we go

for gg = 1:2

    load(files2load{gg});

    Time = linspace(0,8,size(DATA,4));

    MEANdata = squeeze(nanmean(nanmean(nanmean(DATA))));
    SEdata = (std(squeeze(nanmean(nanmean(DATA,2),3)), 'omitnan'))/sqrt(size(DATA,1));

    fig = shadedErrorBar(Time, MEANdata, SEdata);
    fixColors(fig, cl(gg,:)); hold on; box off; AdjAxes_AC

    % Add lines

    ylimit = fig.mainLine.Parent.YLim;

    TonesOI = 2:7; % STD
    TonesOI2 = 8:13; % post-DEV

    Onset = TonesOI*ISO - ISO; % pre-DEV
    Onset2 = TonesOI2*ISO - ISO; % post-DEV

    xline(Onset, 'blue','LineStyle','--'); % STD
    xline(Onset2(1), 'green','LineStyle','--'); % DEV
    xline(Onset2(2:end), 'red','LineStyle','--'); % post-DEV

end


