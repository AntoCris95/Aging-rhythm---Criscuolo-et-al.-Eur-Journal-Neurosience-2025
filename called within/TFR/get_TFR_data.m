


function get_TFR_data

% Prepare data

datadir = getSessDir(1);
outdir = fullfile(datadir.data, 'DATAproc');
outdir1 = fullfile(outdir, 'TFR');

if ~exist(outdir1)
    mkdir(outdir1)
end

dir2save = fullfile(datadir.Fig2save,'TFR');

files = dir(fullfile(outdir, 'ds *.mat'));
if isempty(files)
    error('Could not find the right data')
end

% Set up parameters

FqOI = [1 30];
datatype = 1; % 1 = complex exponentials; 0 = real numbers

% Prepare file name for group data

saveName3 = fullfile(outdir1, 'GroupData.mat');

if exist(saveName3)
    load(saveName3)
end
for ff = 1:length(files)
    
    fprintf('\nWorking on Subj %d\n', ff)
    
    % Savename
    saveName = sprintf('cwt %s', files(ff).name);
    saveName = fullfile(outdir1, saveName);
    
    if ff <= 19 
        % Channels of interest
        chLabels = fullfile(datadir.data, 'chs_OI group1.mat');
    else
        % Channels of interest
        chLabels = fullfile(datadir.data, 'chs_OI group2.mat');
    end
    load(chLabels); %chs_OI
    
    if ~exist(saveName)
        
        % Load data
        fullfilename = fullfile(outdir, files(ff).name);
        load(fullfilename);
                
        % TFR - saves automatically
        FQOI = FqOI(1) : FqOI(2);
        data = get_TFR_AC(data, datatype, FQOI, chs_OI);
        save(saveName, 'data', '-v7.3');
        
    else
        load(saveName)
    end
    
    TimeOI = [-1 7];
    time_ind = findWithin_AC(TimeOI, data.time);
    Time = linspace(TimeOI(1), TimeOI(2), length(time_ind));
    
    chs_ind = ismember(data.label, chs_OI);
%     sz_file = size(squeeze(data.powspctrm(:,1,:,time_ind))); 
    sz_file = size(squeeze(data.fourierspctrm(:,1,:,time_ind)));
    
    if ff == 1
        GroupData = [];
        GroupData = nan([length(files), sz_file]);
    end
    
%     GroupData(ff,1:sz_file(1),1:sz_file(2),1:sz_file(3)) = single(squeeze(nanmean(real(data.powspctrm(:,chs_ind,:,time_ind)),2)));
    GroupData(ff,1:sz_file(1),1:sz_file(2),1:sz_file(3)) = single(squeeze(nanmean(real(data.fourierspctrm(:,chs_ind,:,time_ind)),2)));
    
end
save(saveName3, 'GroupData', 'Time');


% remember that you can check FT_interactiveplots to make plots of various
% types


