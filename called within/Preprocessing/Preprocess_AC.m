

% This function runs preprocessing using a combination of
% custom-made functions and scripts and the Fieldtrip toolbox.

% In this preprocessing pipeline, we perform, in order:
% 1. Import raw data in *.(v)hdr formats;
% 2. Preprocessing: band-pass frequency filtering, rereferencing (see below);
% 3. Rejection of noisy channels: choose automatic / manual options;
% 4. ICA: use fastica algorithm and pca to reduce to 30 components;
% 5. There are a semi-automatic and fully automatic procedures to identify
% 	and reject bad components;
% 6. Artifact subspace reconstruction: PCA-based noise removal;
% 7. Rejection of noisy channels: choose automatic / manual options;
% 8. Artifact suppression:
% artifacts are identified based on a thresh criterion and then
% interpolated with cubic interpolation (in time)
% 9. Frequency-filtering: lpass 40Hz;
% 10. Segmentation: create epochs encompassing the
% entire auditory sequences;
% 11. Down-sampling: to 1/5 of the original sampling fq (100Hz).

% Data folders and other information are retrieved by calling getSessDir
% function. Specify which pipeline you want to use.

% Edited in November 2022
% Written by Antonio Criscuolo


function Preprocess_AC

AutoChRej = 1; % 1 = automatic; 0 = manual
Normalize = 1; % 1 = yes; 0 = no, raw amplitude values
AutoICA = 1; % 1 = automatic; 0 = manual

% Add fieldtrip, will use for most of the preprocessing steps
% addpath('C:\Users\p70068941\Documents\MATLAB\fieldtrip');
% ft_defaults

for group = 1:2
    
    datadir = getSessDir(group);
    outdir = datadir.output;
    
    if ~exist(outdir)
        mkdir(outdir)
    end
    
    if group == 1 % young
        files1 = dir(fullfile(datadir.group, '*.hdr'));
        for ff = 1:length(files1)
            files{ff} = files1(ff).name;
        end
    else % ageing group
        files1 = dir(fullfile(datadir.group)); % get folder names
        n = 1;
        for ff = 1:length(files1)
            tmp = dir(fullfile(datadir.group, files1(ff).name, '*.vhdr'));
            if ~isempty(tmp)
                files{n} = fullfile(files1(ff).name, tmp(1).name);
                n = n+1;
            end
        end
    end
    
    
    % Loop over files,
    % set up new file names
    
    for ff = 1:length(files)
        
        % Set up names first
        
        SubjName = datadir.SubjNames{ff};
        fileName = files{ff};
        
        rawfilename = fullfile(datadir.group, fileName);
        SubjName = [datadir.SubjNames{ff} '.mat'];
        
        % Step 1: import and preprocess
        
        saveName= fullfile(outdir, SubjName);
        
        Name2save1 = ['but1 reref ' SubjName];
        saveName1 = fullfile(outdir, Name2save1);
        
        % Step 2: first round of ch rejection
        
        Name2save2 = ['chrej1 ' Name2save1];
        saveName2 = fullfile(outdir, Name2save2);
        
        % Ready for the first 2 steps
        
        if ~exist(saveName2) % ch rejection
            if ~exist(saveName1) % initial preproc
                if ~exist(saveName) % import into mat
                    
                    % Import raw data
                    
                    fprintf('\nImporting dataset N%d\n', ff)
                    
                    if group == 1
                        
                        data = read_refa8_data(rawfilename);
                        
                        cfg = [];
                        cfg.continuous = 'yes';
                        data = ft_preprocessing(cfg, data);
                        
                    else
                        
                        cfg = [];
                        cfg.dataset = rawfilename;
                        cfg.continuous = 'yes';
                        data = ft_preprocessing(cfg);
                        
                    end
                    
                    save(saveName, 'data');
                    
                else
                    load(saveName)
                end
                
                % Preprocess data
                
                fprintf('\nPreprocessing dataset N%d\n', ff)
                
                cfg = [];
                cfg.demean = 'no';
                cfg.continuous = 'yes';
                cfg.dftfilter = 'no';
                cfg.bpfilter = 'yes'; % band-pass; other options: lp/hp/bs filters
                cfg.bpfreq = [.1 50]; % according to what's up: bp/lp/hp freq
                cfg.bpfiltord = 4;
                cfg.detren = 'no';
                cfg.reref = 'yes';
                cfg.refchannel = {'A1', 'A2'};
                
                % Distributed computing %
                cfg.inputfile= saveName;
                cfg.outputfile= saveName1; % saves automatically
                
                data = ft_preprocessing(cfg);
                
                % Remove reference channels
                selchan = ft_channelselection({'all', '-A1','-A2'}, data.label);
                cfg = [];
                cfg.channel = selchan;
                data = ft_selectdata(cfg, data);
                
                % Rename EOG channels
                
                if group == 2
                    for chs = length(data.label)-3:length(data.label)
                        data.label{chs} = ['EOG', data.label{chs}];
                    end
                end
                
                save(saveName1, 'data');
                
                % Get Labels
                if ff == 1
                    for ll = 1:length(data.label)
                        Labels{ll} = data.label{ll};
                    end
                    save(fullfile(datadir.data, sprintf('chLabels group%d.mat', group)), 'Labels');
                else
                    load(fullfile(datadir.data, sprintf('chLabels group%d.mat', group)));
                end
                
            else
                load(saveName1);
            end
            
            if ~AutoChRej
                
                % Check how it looks like
                % Use visual inspection
                
                cfg = [];
                cfg.method = 'summary';
                cfg.keepchannel = 'nan';
                data = ft_rejectvisual(cfg,data);
                
            else
                
                % Automatic channel rejection
                % calculates the variance and substitutes with nans
                
%                 [data, ~] = ChRejection_AC(data);
                
            end
            save(saveName2, 'data');
        else
            load(saveName2)
        end
    end
end

% Moving to next step:
% fastICA and removal of EOG-like components


files = dir(fullfile(outdir, 'chrej1 *.mat'));

for ff = 1:length(files)
    
    % Step 3: independent-component analysis
    % Here we identify components strongly correlated with EOGs.
    % We'll later visually inspect all components
    
    Name2save3 = ['ICA1 ' files(ff).name];
    saveName3 = fullfile(outdir, Name2save3);
    
    tmp = fullfile(outdir, ['Components_' Name2save3]);
    
    if ~exist(tmp) % ICA components
        
        load(fullfile(outdir, files(ff).name))
        
        fprintf('\nApplying ICA on dataset N%d\n', ff)
        
        % Call it twice: 
        % with the first, we remove EOG components
        % with the second, we only store components to be used later
        % (saves automatically)

        data = goICA1_AC(data, outdir, Name2save3, AutoICA);
        save(saveName3, 'data'); 
    else
        load(saveName3)
    end

    tmp = fullfile(outdir, ['2nd Components_' Name2save3]);
    
    if ~exist(tmp) % ICA components
        
        fprintf('\nApplying 2nd round of ICA on dataset N%d\n', ff)
        data = goICA2_AC(data, outdir, Name2save3, AutoICA);

    end
    clear data
end

% Moving to next steps:
% inspection of ICA components
% and second round of ch rejection

files = dir(fullfile(outdir, 'ICA1 *.mat'));
files2 = dir(fullfile(outdir, '2nd Components*.mat'));

% Step 4.1: IC inspection, select components to remove

for ff = 1:length(files2)
    
    Name2save3 = ['viSel ' files2(ff).name];
    
    if ~exist(fullfile(outdir, Name2save3)) % ICA components
        
        % Load ICs from fastica, inspect
        % and select components to remove
        
        fprintf('\nInspecting ICs from dataset N%d\n', ff)
        PlotICA_AC(outdir, files2(ff).name);
        
    end
end

% Step 4.2: IC removal & new channel rejection

% AutoChRej = 0;

for ff = 1:length(files)
    
    Name2save3 = ['ICA2 ' files(ff).name];
    saveName3 = fullfile(outdir, Name2save3);
    
    Name2save4 = ['ASR ' Name2save3];
    saveName4 = fullfile(outdir, Name2save4);
    
    Name2save5 = ['chrej2 ' Name2save4];
    saveName5 = fullfile(outdir, Name2save5);
    
    if ~exist(saveName5) % new channel rejection
        if ~exist(saveName4) % ASR
            if ~exist(saveName3) % ICA2

                % Remove ICs

                fprintf('\nRemoving selected IC components\n')
                load(fullfile(outdir, files(ff).name))
                data = removeIC_AC(data, outdir, Name2save3);

            else
                load(saveName3)
            end

            % Apply Artifact subjspace reconstruction

            fprintf('\nArtifact subjspace reconstruction\n')
            try
                data = use_ASR_AC(data);
                save(saveName4, 'data');
            end
        else
            load(saveName4)
        end

        % Channel rejection

        fprintf('\n2nd round of channel rejection\n')
        if ~AutoChRej

            % Check how it looks like
            % Use visual inspection

            cfg = [];
            cfg.method = 'summary';
            cfg.keepchannel = 'no';
            data = ft_rejectvisual(cfg,data);

        else

            % Automatic channel rejection
            % based on variance estimates

            [data, ~] = ChRejection_AC(data);

        end
        save(saveName5, 'data')
    end
end

% Moving to next steps:
% Segmentation, AS, fq filtering, downsampling

% datadir = getSessDir(1);
% outdir = datadir.output;
files = dir(fullfile(outdir, 'chrej2 *.mat'));

for ff = 1:length(files)
    
    % Step 5: artifact correction / suppression
    
    Name2save5 = ['AS ' files(ff).name];
    saveName5 = fullfile(outdir, Name2save5);
    
    % Step 6: new band-pass filtering and detrending (?)
    
    Name2save6 = ['but2 ' Name2save5];
    saveName6 = fullfile(outdir, Name2save6);
    
    % Step 7: segmentation
    
    Name2save7 = ['ep ' Name2save6];
    saveName7 = fullfile(outdir, Name2save7);
    
    % Step 8: downsample
    
    Name2save8 = ['ds ' Name2save7];
    saveName8 = fullfile(outdir, Name2save8);
    
    try % some log files are empty
        
        if ~exist(saveName8)
            if ~exist(saveName7)
                if ~exist(saveName6)
                    if ~exist(saveName5)
                        
                        load(fullfile(outdir, files(ff).name))
                        
                        % Artifact suppression
                        
                        fprintf('\nApplying artifact suppresion on dataset N%d\n', ff)
                        
                        % Computations are run ch-by-ch and trial-by-trial for accuracy.
                        
                        [data, Artifacts] = ArtSuppression_AC(data,Normalize);
                        
                        save(saveName5, 'data');
                        
                        % Save artifact info
                        
                        if ff <= 21
                            datadir = getSessDir(1);
                            n = ff;
                        else
                            datadir = getSessDir(2);
                            n = ff-20;
                        end
                        
                        SaveName = ['Nart ' datadir.SubjNames{n} '.mat'];
                        savingName= fullfile(outdir, SaveName);
                        
                        save(savingName, 'Artifacts');
                        
                    else
                        load(saveName5);
                    end
                    
                    % New fq filtering
                    
                    fprintf('\nNew round of Fq filtering on dataset N%d\n', ff)
                    
                    cfg = [];
                    % cfg.channel = chan_labs;
                    cfg.demean = 'no';
                    cfg.continuous = 'no';
                    cfg.dftfilter = 'no';
                    cfg.lpfilter = 'no'; % band-pass; other options: lp/hp/bs filters
                    cfg.lpfreq = 40; % according to what's up: bp/lp/hp freq
                    cfg.lpfiltord = 4;
                    cfg.detren = 'no';
                    cfg.reref = 'no';
                    
                    data = ft_preprocessing(cfg, data);
                    
                    save(saveName6, 'data');
                    
                else
                    load(saveName6);
                end
                
                % Segmentation
                
                fprintf('\nSegmentation on dataset N%d\n', ff)
                
                if ff <= 20
                    datadir = getSessDir(1);
                    data = Segmentation1_AC(datadir, ff, data);
                else
                    datadir = getSessDir(2); n = ff-20;
                    data = Segmentation2_AC(datadir, n, data);
                end
                
                save(saveName7, 'data');
                
            else
                load(saveName7)
            end
            
            % Store a few fields that would get lost
            
            NTones = data.NTones;
            DEVpos = data.DEVpos;
            stimRate_Hz = data.stimRate_Hz;
            
            % Downsampling
            
            fprintf('\nResampling dataset N%d\n', ff)
            
            cfg = [];
            cfg.resamplefs = data.fsample/1;
            data = ft_resampledata(cfg, data);
            
            % Bring back lost fields
            
            data.NTones = NTones;
            data.DEVpos = DEVpos;
            data.stimRate_Hz = stimRate_Hz;
            
            save(saveName8, 'data');
            
        end
    end
end

