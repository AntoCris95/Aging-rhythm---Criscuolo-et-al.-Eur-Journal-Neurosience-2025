

function plot_TFR

datadir = getSessDir(1);
outdir = fullfile(datadir.output, 'TFR');
files = dir(fullfile(outdir, 'cwt *.mat'));

for fqsOI = 1%:2
    
    if fqsOI == 1
        fqOI = [12 20];
        FQLabel = 'Beta_Env';
    else
        fqOI = [1 3];
        FQLabel = 'Delta';
    end
    
    fig2save = fullfile(datadir.Fig2save, 'TFR', FQLabel);
    data2save = fullfile(outdir, sprintf('GroupData %s.mat', FQLabel));
    
    if ~exist(data2save)
        for ff = 1:length(files)
            
            % Start plotting
            
            fprintf('\nLoading and Plotting Subj%d\n', ff)
            
            load(fullfile(outdir, files(ff).name))
           
            % Define fqs of interest
            
            fq_ind = findWithin_AC(fqOI, data.freq);
            
            fq_labels = [];
            for fqs = 1:length(fq_ind)
                fq_labels{fqs} = sprintf('%dHz', round(data.freq(fq_ind(fqs))));
            end
            
            % Define time of interest
            
            tOI = [-1 10];
            time_ind = findWithin_AC(tOI, data.time);
            
            % Prepare data
            
            data2use = nan([length(fq_ind), length(time_ind)]);
            for fqs = 1:length(fq_ind)
                                
                tmp = squeeze(nanmean(real(data.fourierspctrm(:,:,fq_ind(fqs),time_ind)),2));
                sz = size(tmp);
                
                tmp = tmp'; tmp = tmp(:); % vectorize
                tmp = envelope(tmp); % get envelope
                tmp = reshape(tmp, [sz(2) sz(1)]); tmp = tmp'; % reshape
                
                data2use(fqs,:) = nanmean(tmp); % mean over trials
            end
            
            if ff == 1
                Group_Data = nan([length(files), size(data2use)]);
            end
            Group_Data(ff,1:size(data2use,1),1:size(data2use,2)) = data2use;
            Time = data.time(time_ind);
            
            % Plot time-course of TFR data
            
            linesOI = [0 1:13]*.65;
            
            figure; set(gcf, 'color', 'white', 'Position', [14 256 1865 420]);
            set(gcf, 'name', sprintf('Subj%d', ff))
            
            plot(data.time(time_ind), data2use); hold on
            AdjAxes_AC
            vline(linesOI)
            
            tmp_mean = nanmean(data2use);
            plot(data.time(time_ind), tmp_mean, 'linewidth', 2, 'color', 'k');
            
            legend([fq_labels, 'avg']); legend boxoff
            xlabel('Time (s)');
            ylabel('Amplitude')
            %         ylabel('Amplitude (log10)')
            
        end
        
        saveFigures_AC(fig2save);
        close all
        save(data2save, 'Group_Data', 'Time')
        
    else
        load(data2save)
    end
    
    % Plot Group-level data
    
    tOI = [-1 10];
    Time = linspace(tOI(1), tOI(2), size(Group_Data,3));
    
    Groups{1} = 1:19;
    Groups{2} = 20:length(files);
    
    linesOI = [0 1:13]*.65;
    
    % colour palette
    [cb] = cbrewer('seq', 'Blues', 12);
    cl(1, :) = cb(12, :);
    cl(2, :) = cb(10, :);
    
    % let's go
    
    figure; fullScreenFig; set(gcf, 'name', 'Group plot');
    
    for gg = 1:2
        
        tmp = squeeze(nanmean(Group_Data(Groups{gg},:,:),2));
        
        % Plot single-subj data
        
        subplot(2,1,1)
        
        plot(Time, tmp, 'color', cl(gg,:)); hold on
        AdjAxes_AC
        vline(linesOI)
        
        % Shaded plots per group
        
        subplot(2,1,2)
        
        MEANdata = nanmean(tmp);
        SEdata = squeeze(std(tmp,1, 'omitnan')/sqrt(size(data,1)));
        
        fig{gg} = shadedErrorBar(Time, MEANdata, SEdata);
        fixColors(fig{gg}, cl(gg,:)); hold on;
        
        AdjAxes_AC
        vline(linesOI)
        
        xlabel('Time (s)');
        ylabel('Amplitude')
        %     ylabel('Amplitude (log10)')
        
    end
    
    legend([fig{1}.patch, fig{2}.patch], {'HY', 'HO'}); legend boxoff
    saveFigures_AC(fig2save);
    close all
end
