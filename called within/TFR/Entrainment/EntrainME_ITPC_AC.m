

% Inter-trial phase coherence analyses along the entire auditory sequence
% Loads wavelet transformed data and then calculated ITPC in a specific
% frequency band of interest, and on a subset of channels of interest. 
% Later calls plotting functions at the participant and group levels.
% Finally, performs group-level stats.


function EntrainME_ITPC_AC

% Prepare data

datadir = getSessDir(1);
outdir = fullfile(datadir.data, 'DATAproc','TFR');

files = dir(fullfile(outdir, 'cwt *.mat'));
tmp = [];
for ff = 1:length(files)
    tmp{ff} = files(ff).name;
end

ind = 19;
Groups = {1:ind, ind+1:length(files)};

if isempty(files)
    error('Did not find the data')
end
load(fullfile(outdir, files(1).name))

% Set up parameters

Plot = 1; % 1 = yes, plot

ISO = 0.65; %ms
Stimfreq = 1.5; %Hz

% FqOI = [Stimfreq-1 Stimfreq+2]; % for extraction of specific fq-bands
% FqLab = 'Delta'; %StimFreq

FqOI = [4 8]; % for extraction of specific fq-bands
FqLab = 'Theta';

% FqOI = [8 12]; % for extraction of specific fq-bands
% FqLab = 'Alpha';

% FqOI = [12 20]; % for extraction of specific fq-bands
% FqLab = 'Beta';

dir2save = fullfile(datadir.Fig2save, 'ITPC', FqLab);
outdir2 = fullfile(datadir.output, 'Entrainment ITPC', FqLab);

if ~exist(outdir2)
    mkdir(outdir2)
end

Time = data.time;
Pad = round(1/Stimfreq/10,2); % padding around tone onset - for phase extraction

% Prepare file name

saveName3 = sprintf('GroupData %s.mat', FqLab);
saveName3 = fullfile(outdir2, saveName3);

% Figures
%Looping variables

items = 7; % per fig, horizontally
rows = 4; % per fig

subp = 1:items*rows; % organize figures, see below
subp = reshape(subp, [items,rows])'; % 4 sessions per figure (vertically)
% Colors
[cb] = cbrewer('seq', 'Blues', 12);


if ~exist(saveName3)
    for ff = 1:length(files)

        fprintf('\nWorking on Subj %d\n', ff)
        row = 1; % counters of row-elements in plots
        n = 1; % counts trls, per subj

        % Savename
        saveName = sprintf('Sel %s Subj%d.mat', FqLab, ff);
        saveName = fullfile(outdir2, saveName);

        % Prepare file names

        saveName2 = sprintf('ITPC %s Subj%d.mat', FqLab, ff);
        saveName2 = fullfile(outdir2, saveName2);

        if ~exist(saveName2)
            if ~exist(saveName)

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
                
                % Define fq of interest
                
                fqind = findWithin_AC(FqOI, data.freq);
                
                % Define FC cluster

                if ff <= Groups{1}(ind)
                    % Channels of interest
                    chLabels = fullfile(datadir.data, 'chs_OI group1.mat');
                else
                    % Channels of interest
                    chLabels = fullfile(datadir.data, 'chs_OI group2.mat');
                end
                load(chLabels); %chs_OI

                Labels = data.label;
                indch = [];

                for cc = 1:length(chs_OI)
                    inds = find(strcmp(Labels, chs_OI{cc}));
                    indch = [indch inds];
                end

                % Move to 3D Data matrix
                
                Data = squeeze(nanmean(data.fourierspctrm(:,indch,fqind,tind),3));

                Time = data.time(tind);

                clear data; data = Data;
                save(saveName, 'data', 'DEVpos', 'NTones', 'Time')

            else
                load(saveName)
            end

            % Calculate ITPC across trials and over time

            ITPC = nan([size(data,2), size(data,3)]);

            for ch = 1:size(data,2)
                ITPC(ch,:) = get_ITC_AC(squeeze(data(:,ch,:)));
            end

            save(saveName2, 'ITPC', 'Time');

        else
            load(saveName2)
        end

        % Store group data

        if ff == 1
            Group_ITPC = nan([length(files), size(ITPC,1), size(ITPC,2)]);
        end

        Group_ITPC(ff,1:size(ITPC,1),1:size(ITPC,2)) = ITPC;

        if ff == length(files)% num of subjs
            save(saveName3, 'Group_ITPC', 'Time')
        end

        % if not stored before
        DEV_pos = 8;
        Ntones = 13;
        
        for tr = 1:size(ITPC,1)
            
            % Extract phase-coh values in time-windows of interest
            % preceding DEV
            
%             DEV_pos = DEVpos(tr); % when preserving dev pos instead of
%             using a fixed num
%             Ntones = NTones(tr); 
            
            TonesOI = 3:DEV_pos-1; % STD
            TonesOI2 = DEV_pos:Ntones; % post-DEV
            
            Onset = TonesOI*ISO - ISO; % pre-DEV
            Onset2 = TonesOI2*ISO - ISO; % post-DEV

            % TimeInd pre-DEV

            for on = 1:length(Onset) % starting from the third, actually
                tind = find(Time >= Onset(on)-Pad/2 & Time <= Onset(on)+Pad/2);

                % Extract phase coh around each tone onset
                PhaseCoh1.Mean{ff}(tr,on) = nanmean(ITPC(tr,tind), 2);

                % Extract phase coh peak and latency
                % within the same time-window, centered at each tone onset
                twin = linspace(-Pad/2, Pad/2, length(tind));

                [m,ind] = max(ITPC(tr,tind), [], 2);
                PhaseCoh1.PeakVal{ff}(tr,on) = m;
                PhaseCoh1.PeakLat{ff}(tr,on) = twin(ind);
            end

            % TimeInd post-DEV
            for on = 1:length(Onset2)
                tind = find(Time >= Onset2(on)-Pad/2 & Time <= Onset2(on)+Pad/2);

                % Extract phase coh around each tone onset
                PhaseCoh2.Mean{ff}(tr,on) = nanmean(ITPC(tr,tind), 2); % post-DEV

                % Extract phase coh peak and latency
                % within the same time-window, centered at each tone onset
                twin = linspace(-Pad/2, Pad/2, length(tind));

                [m,ind] = max(ITPC(tr,tind), [], 2);
                PhaseCoh2.PeakVal{ff}(tr,on) = m;
                PhaseCoh2.PeakLat{ff}(tr,on) = twin(ind);
            end

            % Entrainment plots

            if row == 1
                figure('color', 'white');
                fullScreenFig
            end

            SEdata = (std(ITPC, 'omitnan'))/sqrt(size(ITPC,1));
%             indi = 1:sum(~isnan(ITPC(tr,:)));
            indi = 1:length(Time);

            subplot(rows,items,subp(row,1:4));
            fig = shadedErrorBar(Time, ITPC(tr,indi), SEdata(indi), 'lineprops','-b');  %'lineprops',
            hold on; title(sprintf('Subj %d ch %d',ff, tr)); box off; AdjAxes_AC

            % Add lines

            ylimit = fig.mainLine.Parent.YLim;

            Onsets = [Onset' Onset'];
            Onsets2 = [Onset2' Onset2'];
            line(Onsets, ylimit, 'color','blue','LineStyle','--'); % STD
            line(Onsets2(1,:), ylimit, 'color','green','LineStyle','--'); % DEV
            line(Onsets2(2:end,:), ylimit, 'color','c','LineStyle','--'); % post-DEV

            % Plot distribution for extracted coh metrics

            % 1. Mean Coh at tone onset

            subplot(rows,items,subp(row,5));
            try
                h1 = raincloud_plot(squeeze(PhaseCoh1.Mean{ff}(tr,:)), 'box_on', 1, 'alpha', 1, 'color', cb(12,:), ...
                    'box_dodge', 1, 'box_dodge_amount', .15, 'dot_dodge_amount', .15, 'box_col_match', 1, 'density_type','ks', 'line_width', 2);
                h2 = raincloud_plot(squeeze(PhaseCoh2.Mean{ff}(tr,:)), 'box_on', 1, 'alpha', 0.5, 'color', cb(6,:), ...
                    'box_dodge', 1, 'box_dodge_amount', .35, 'dot_dodge_amount', .35, 'box_col_match', 1, 'density_type','ks', 'line_width', 2);

                a = gca; a.YAxis.TickValues(a.YAxis.TickValues < 0) = [];
                AdjAxes_AC;

                if row == 1
                    title('Mean Coh')
                end

                % Stats w permutation tests
                permutations = 1000;
                [p, obsdiff, effectsize] = permutationTest(squeeze(PhaseCoh1.Mean{ff}(tr,3:end)),squeeze(PhaseCoh2.Mean{ff}(tr,:)), permutations);

                a = gca;
                if p < .001
                    p2show = 'p < .001';
                else
                    p2show = sprintf('p = %s', num2str(round(p,3)));
                end
                text(a.XLim(2)*.5, a.YLim(2)*.7, p2show, 'fontsize', 12, 'fontweight', 'bold', 'color', 'c');

                Stats.MeanCoh{ff}{1,1} = 'pvals'; Stats.MeanCoh{ff}{1,2} = 'Obs Diff'; Stats.MeanCoh{ff}{1,3} = 'Eff Size';
                Stats.MeanCoh{ff}{n+1,1} = p; Stats.MeanCoh{ff}{n+1,2} = obsdiff; Stats.MeanCoh{ff}{n+1,3} = effectsize;


                % 2. Coh Peak val at tone onset

                subplot(rows,items,subp(row,6));

                h1 = raincloud_plot(squeeze(PhaseCoh1.PeakVal{ff}(tr,:)), 'box_on', 1, 'alpha', 1, 'color', cb(12,:), ...
                    'box_dodge', 1, 'box_dodge_amount', .15, 'dot_dodge_amount', .15, 'box_col_match', 1, 'density_type','ks', 'line_width', 2);
                h2 = raincloud_plot(squeeze(PhaseCoh2.PeakVal{ff}(tr,:)), 'box_on', 1, 'alpha', 0.5, 'color', cb(6,:), ...
                    'box_dodge', 1, 'box_dodge_amount', .35, 'dot_dodge_amount', .35, 'box_col_match', 1, 'density_type','ks', 'line_width', 2);

                a = gca; a.YAxis.TickValues(a.YAxis.TickValues < 0) = [];
                AdjAxes_AC;

                if row == 1
                    title('Coh Peak')
                end

                % Stats w permutation tests
                permutations = 1000;
                [p, obsdiff, effectsize] = permutationTest(squeeze(PhaseCoh1.PeakVal{ff}(tr,3:end)),squeeze(PhaseCoh2.PeakVal{ff}(tr,:)), permutations);

                a = gca;
                if p < .001
                    p2show = 'p < .001';
                else
                    p2show = sprintf('p = %s', num2str(round(p,3)));
                end
                text(a.XLim(2)*.5, a.YLim(2)*.7, p2show, 'fontsize', 12, 'fontweight', 'bold', 'color', 'c');

                Stats.PeakVal{ff}{1,1} = 'pvals'; Stats.PeakVal{ff}{1,2} = 'Obs Diff'; Stats.PeakVal{ff}{1,3} = 'Eff Size';
                Stats.PeakVal{ff}{n+1,1} = p; Stats.PeakVal{ff}{n+1,2} = obsdiff; Stats.PeakVal{ff}{n+1,3} = effectsize;


                % 3. Coh Peak latency at tone onset

                subplot(rows,items,subp(row,end));

                h1 = raincloud_plot(squeeze(PhaseCoh1.PeakLat{ff}(tr,:)), 'box_on', 1, 'alpha', 1, 'color', cb(12,:), ...
                    'box_dodge', 1, 'box_dodge_amount', .15, 'dot_dodge_amount', .15, 'box_col_match', 1, 'density_type','ks', 'line_width', 2);
                h2 = raincloud_plot(squeeze(PhaseCoh2.PeakLat{ff}(tr,:)), 'box_on', 1, 'alpha', 0.5, 'color', cb(6,:), ...
                    'box_dodge', 1, 'box_dodge_amount', .35, 'dot_dodge_amount', .35, 'box_col_match', 1, 'density_type','ks', 'line_width', 2);

                a = gca; a.YAxis.TickValues(a.YAxis.TickValues < 0) = [];
                AdjAxes_AC;

                if row == 1
                    title('Coh Peak Lat')
                    legend([h1{1}, h2{1}], 'pre-DEV', 'post-', 'Location', 'northeast', 'fontsize', 9); legend boxoff
                end

                % Stats w permutation tests
                permutations = 1000;
                [p, obsdiff, effectsize] = permutationTest(squeeze(PhaseCoh1.PeakLat{ff}(tr,3:end)),squeeze(PhaseCoh2.PeakLat{ff}(tr,:)), permutations);

                a = gca;
                if p < .001
                    p2show = 'p < .001';
                else
                    p2show = sprintf('p = %s', num2str(round(p,3)));
                end
                text(a.XLim(2)*.5, a.YLim(2)*.7, p2show, 'fontsize', 12, 'fontweight', 'bold', 'color', 'c');

                Stats.PeakLat{ff}{1,1} = 'pvals'; Stats.PeakLat{ff}{1,2} = 'Obs Diff'; Stats.PeakLat{ff}{1,3} = 'Eff Size';
                Stats.PeakLat{ff}{n+1,1} = p; Stats.PeakLat{ff}{n+1,2} = obsdiff; Stats.PeakLat{ff}{n+1,3} = effectsize;

            end

            row = row+1;

            if row > 4, row = 1; end
            % Next trl
            n = n+1;
        end

        % Save figures
        dirtmp = fullfile(dir2save, sprintf('Subj%d', ff));
        saveFigures_AC(dirtmp); close all

    end

    % Save Group data and Stats

    save(saveName3, 'Group_ITPC', 'Time', 'PhaseCoh1', 'PhaseCoh2', 'Stats', '-v7.3');
else
    load(saveName3)
end

% Group plots

Groups = {1:18, 20:37};
EntrainME_ITPC_groupPlots(Groups, FqLab)
% EntrainME_ITPC_groupPlots_violin(Groups, FqLab)

