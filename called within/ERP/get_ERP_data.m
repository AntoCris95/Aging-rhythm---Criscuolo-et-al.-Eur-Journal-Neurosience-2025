

% function get_ERP_data

datadir = getSessDir(1);
outdir = fullfile(datadir.data, 'DATAproc');
outdir1 = fullfile(outdir, 'ERP');

if ~exist(outdir1)
    mkdir(outdir1)
end

dir2save = fullfile(datadir.Fig2save,'ERP');

files = dir(fullfile(outdir, 'ds *.mat'));
if isempty(files)
    error('Could not find the right data')
end


% Prepare file name for group data

saveName3 = fullfile(outdir1, 'GroupData.mat');

TimeOI = [-1 8];

if ~exist(saveName3)
    for ff = 1:length(files)
        
        fprintf('\nWorking on Subj %d\n', ff)
        
        % Savename
        saveName = sprintf('ERP meancorr Subj%d.mat', ff);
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
            
            % Low-pass frequency filter
            
            cfg = [];
            cfg.lpfilter = 'yes';
            cfg.lpfreq = 20;
            cfg.detrend = 'yes'; 
            cfg.demean = 'yes';
            data = ft_preprocessing(cfg, data);
            
            % Compute ERP
            
            cfg = [];
            cfg.keeptrials = 'yes';
            cfg.latency = TimeOI;
            data = ft_timelockanalysis(cfg, data);
            
            cfg.keeptrials = 'no';
            ERP = ft_timelockanalysis(cfg, data);
             
            save(saveName, 'data', 'ERP')
        else
            load(saveName)
        end
               
        chs_ind = ismember(data.label, chs_OI);
        
        if ff == 1
            GroupData = [];
            GroupData = nan([length(files), size(data.trial(:,chs_ind,:))]);
        end
        
        sz_file = size(data.trial(:,chs_ind,:));
        GroupData(ff,1:sz_file(1),1:sz_file(2),1:sz_file(3)) = data.trial(:,chs_ind,:);
         
    end
    Time = linspace(TimeOI(1), TimeOI(2), size(GroupData,4));
    save(saveName3, 'GroupData', 'Time', '-v7.3');

end
ERP_GroupPlot_TimeSeries
