

% Inter-trial phase coherence analyses along the entire auditory sequence
% Loads wavelet transformed data and then calculated ITPC in a specific
% frequency band of interest, and on a subset of channels of interest. 
% Later calls plotting functions at the participant and group levels.
% Finally, performs group-level stats.


% function EntrainME_ITPC_AllFreq_AC

% Prepare data

datadir = getSessDir(1);
outdir = fullfile(datadir.data, 'DATAproc','TFR');
outdir2 = fullfile(datadir.output, 'new Entrainment ITPC', 'AllFq');

FqLab = 'AllFq';
saveName3 = ['GroupData ', FqLab, '.mat'];
saveName3 = fullfile(outdir2, saveName3);

files = dir(fullfile(outdir, 'cwt *.mat'));

if isempty(files)
    error('Did not find the data')
end
if ~exist(outdir2)
    mkdir(outdir2)
end

if ~exist(saveName3)
    for ff = 1:length(files)

        row = 1; % counters of row-elements in plots
        n = 1; % counts trls, per subj

        % Prepare file names

        saveName = sprintf('ITPC %s Subj%d.mat', FqLab, ff);
        saveName = fullfile(outdir2, saveName);

        if ~exist(saveName)

            fprintf('\nWorking on Subj %d\n', ff)

            % Load data
            load(fullfile(outdir, files(ff).name));

            try
                DEVpos = data.DEVpos; % this will get lost in ft_preproc
                NTones = data.NTones;
            catch
                DEVpos = 8;
                NTones = 13;
            end

            % Define time of interest

            tOI = [-1 10];
            tind = findWithin_AC(tOI, data.time);

            Time = data.time(tind);


            % Calculate ITPC across trials,ch,fq, and over time

            tmp = size(data.fourierspctrm);
            ITPC = nan(tmp(2:end));

            for ch = 1:tmp(2)
                for fqs = 1:tmp(3)
                    ITPC(ch,fqs,:) = get_ITC_AC(squeeze(data.fourierspctrm(:,ch,fqs,:)));
                end
            end

            ITPC = squeeze(nanmean(ITPC));
            save(saveName, 'ITPC', 'Time', 'DEVpos', 'NTones');

        else
            load(saveName)
        end

        % Store group data

        if ff == 1
            Group_ITPC = nan([length(files), size(ITPC,1), size(ITPC,2)]);
        end

        Group_ITPC(ff,1:size(ITPC,1),1:size(ITPC,2)) = ITPC;
    end

    % Save Group data

    save(saveName3, 'Group_ITPC', 'Time', '-v7.3');
else
    load(saveName3)
end

% Plot Groups and differnce

load(fullfile(outdir, files(1).name))
freq = data.freq; clear data

ISO = 0.65; %ms
Stimfreq = 1.5; %Hz
onsets = (1:15).*ISO-ISO;

tOI = [-.5 9];
tind = findWithin_AC(tOI, Time);	

P2use = 18;

% Plot groups separately 

figure; set(gcf, 'color', 'white', 'Position', [349 167 1132 593], 'Name', 't-ITPC AllFq Groups')

subplot(2,1,1)
imagesc(Time(tind), freq, squeeze(nanmean(Group_ITPC(1:P2use,:,tind)))); 
set(gca, 'YDir','normal', 'CLim', [0 .3]); colormap('cool'); colorbar
vline(onsets, 'k:')
title('HY')
AdjAxes_AC

subplot(2,1,2)
imagesc(Time(tind), freq, squeeze(nanmean(Group_ITPC(P2use+1:end,:,tind)))); 
set(gca, 'YDir','normal', 'CLim', [0 .3]); colormap('cool'); colorbar
vline(onsets, 'k:')
title('HO')
AdjAxes_AC



figure; set(gcf, 'color', 'white', 'Position', [377 296 1219 293], 'Name', 't-ITPC AllFq Group Diff')


GDiff = squeeze(nanmean(Group_ITPC(1:P2use,:,tind))) - squeeze(nanmean(Group_ITPC(P2use+1:end,:,tind)));
load('mycolormap.mat')

imagesc(Time(tind), freq, GDiff); 
set(gca, 'YDir','normal', 'CLim', [-.08 .08]); colormap(mycolormap); colorbar
vline(onsets, 'k:')
title('Group Diff')
AdjAxes_AC



% Now a group average

figure; set(gcf, 'color', 'white', 'Position', [377 296 1219 293], 'Name', 't-ITPC AllFq Group avg')
imagesc(Time(tind), freq, squeeze(nanmean(Group_ITPC(:,:,tind)))); 

set(gca, 'YDir','normal', 'CLim', [.05 .20], 'YTick', [0:5:30]); 
xlabel('Time (s)'); ylabel('Frequency (Hz)');
AdjAxes_AC

colormap('cool'); c = colorbar; ylabel(c, 'ITPC', 'Rotation',270,'FontSize',14)
vline(onsets, 'k:')


% Save figures

fig2save = fullfile(datadir.Fig2save, 'new ITPC', FqLab, 'Group plots');
saveFigures_AC(fig2save)



