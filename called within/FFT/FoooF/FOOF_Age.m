

% Load Foof data

datadir = getSessDir(1);
datatype = 1; % 1 = Osc, 2 = Fractal

data2load = fullfile(datadir.output, 'FFT', 'Group FOOF.mat');
load(data2load)

% Select ageing individuals
SubjIx = 19;
if datatype == 2
    data = squeeze(nanmean(GroupData_Fract(SubjIx:end,:,:),2));
else
    data = squeeze(nanmean(GroupData_Osc(SubjIx:end,:,:),2));
end

% Load order of subj list
filenames = dir(fullfile(datadir.output, 'ds*.mat'));
for ff = 1:length(filenames)
    tmp = strsplit(filenames(ff).name, 'reref ');
    SubIDs{ff} = strrep(tmp{2}, '.mat', '');
end

% Load participants' info: age
info2load = 'E:\Ageing\HO info.xlsx';
Age = xlsread(info2load,1, 'C2:C21');
[~,FileName] = xlsread(info2load, 1,'B2:B21');

for ff = 1:length(FileName)
    tmp = strsplit(FileName{ff}, '-');
    SubID{ff} = tmp{1};
end

% Select data 
SubIDs = SubIDs(ismember(SubIDs, SubID));

% Re-organize data according to age
[Age, ord] = sort(Age);
SubID = SubID(ord);

for ff = 1:length(SubID)
    try
    sub_ind(ff) = find(ismember(SubIDs, SubID{ff}));
    end
end
tmp = sub_ind > 0;
sub_ind = sub_ind(tmp);
Age = Age(tmp);

% Plot data

fqOI = [.2,30];
Fqs = linspace(fqOI(1), fqOI(2), length(data));

figure; set(gcf, 'color', 'white', 'Position', [494 311 973 258]);

subplot(1,3,1)
plot(Fqs, data(sub_ind,:));
xlabel('Frequency');
ylabel('Amplitude')
AdjAxes_AC

a = gca; a.YLim(1) = -5; %a.XLim(2) = 10;

leg = legend; 
for ss = 1:length(leg.String)
    leg.String{ss} = sprintf('%dy', Age(ss));
end
    
legend boxoff

% Plot with age

subplot(1,3,2)

if datatype == 2
    
    Slope = [];
    for ss = 1:length(sub_ind)
        Slope(ss) = mean(get_Deriv_AC(data(sub_ind(ss),:),mean(diff(Fqs))));
    end
    
    % fig = scatter(age, Slope(ord), 'filled', 'k');
    mdl = fitlm(Age, Slope');
    plot(mdl)
    
    xlabel('Age')
    ylabel('Mean Slope')
    AdjAxes_AC
    
    legend boxoff
    
    % Save figure and stats
    % fig2save = fullfile('H:\Ageing\Figures', 'FOOF_Slope_age');
    % saveFigures_AC(fig2save)
    % 
    % data2save = strrep(data2load, 'Group FOOF', 'FOOF_Slope_age');
    % save(data2save, 'mdl')
    
else
    
    fqOI = [8 13]; % [1.4 1.6] or alpha
    fqind = findWithin_AC(fqOI, Fqs);
    
    Peak = [];
    [Peak indi] = max(data(sub_ind,fqind),[],2);
    
    mdl = fitlm(Age, Peak);
    plot(mdl)
    
    xlabel('Age')
    ylabel('Peak Amp')
    AdjAxes_AC
    
    legend off
    a = gca; a.XLim(2) = 20; a.YLim(1) = 1; 


    % move to fq peak
    mdl = fitlm(Age, Fqs(fqind(indi)));
    
    figure; 
    plot(mdl); 
    a = gca; a = a.Children(2); 

    line2plot(:,1) = a.XData; 
    line2plot(:,2) = a.YData;
    close
    
    subplot(1,3,3)
    scatter(Age, Fqs(fqind(indi)), 'filled');
    hold on
    plot(line2plot(:,1), line2plot(:,2), 'r', 'linewidth', 2)
    
    xlabel('Age')
    ylabel('Peak fq')
    AdjAxes_AC

    a = gca; a.XLim(1) = 45; a.YLim(1) = 7;
    
    legend off

    
    % Save figure and stats
    % fig2save = fullfile('H:\Ageing\Figures', 'FOOF_OSc_age');
    % saveFigures_AC(fig2save)
    % 
    % data2save = strrep(data2load, 'Group FOOF', 'FOOF_OSc_age');
    % save(data2save, 'mdl')
    
end

% close all


