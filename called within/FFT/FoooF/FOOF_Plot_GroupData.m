

function [Stats,Stats2] = FOOF_Plot_GroupData

datadir = getSessDir(1);
outdir = fullfile(datadir.output, 'FFT');
files = dir(fullfile(outdir, 'FOOF *.mat'));
file2save = fullfile(outdir, 'Group FOOF.mat');

fqOI = [.2,30];

if ~exist(file2save)
    
    GroupData_Osc = [];
    GroupData_Fract = [];
    
    for ff = 1:length(files)
        
        load(fullfile(outdir, files(ff).name))
        
        for reps = 1:2
            
            if reps == 1
                data = oscillatory; clear oscillatory
            else
                data = fractal; clear fractal
            end
            
            % Define chs of interest
            if ff == 1
                load(fullfile(datadir.data, 'chs_OI group1.mat'));
            elseif ff == 20
                load(fullfile(datadir.data, 'chs_OI group2.mat'));
            end
            
            chan_labs = data.label;
            indch = [];
            for cc = 1:length(chs_OI)
                inds = find(strcmp(chan_labs, chs_OI{cc}));
                indch = [indch inds];
            end
            
            % Define fqs of interest
            fqInd = data.freq >= fqOI(1) & data.freq <= fqOI(2);
            
            % Group data
            tmp = data.powspctrm(indch,fqInd);
            tmp2 = size(tmp);
            
            if ff == 1 % pre-allocate
                GroupData_Osc = nan([length(files),length(indch),sum(fqInd)]);
                GroupData_Fract = nan([length(files),length(indch),sum(fqInd)]);
            end
            
            if reps == 1
                GroupData_Osc(ff,1:tmp2(1),1:tmp2(2)) = tmp; clear tmp;
            else
                GroupData_Fract(ff,1:tmp2(1),1:tmp2(2)) = tmp; clear tmp;
            end
        end
    end
    
    save(file2save, 'GroupData_Osc', 'GroupData_Fract');
    
else
    load(file2save)
    load(fullfile(outdir, files(1).name)); 
    data = oscillatory;
    fqInd = data.freq >= fqOI(1) & data.freq <= fqOI(2);
end


% Get ready for plotting

stimRate_Hz = 1.54;
fqOI2 = [floor(stimRate_Hz), ceil(stimRate_Hz)];
fqInd2 = data.freq >= fqOI2(1) & data.freq <= fqOI2(2);


figure; set(gcf, 'color', 'white', 'name', 'Group data FOOF', 'Position', [8 181 1903 572])

Groups{1} = 1:19; Groups{2} = 20:length(files);
GroupLabels = {'HY', 'HO'};

% Define colour palette

[cb] = cbrewer('seq', 'Blues', 12);
cl(1, :) = cb(12, :);
cl(2, :) = cb(10, :);

for gg = 1:2
    
    for reps = 1:2
        
        % Prep data
        
        if reps == 1
            data2use = GroupData_Osc;
        else
            data2use = GroupData_Fract;
        end
        
        data_OI = squeeze(nanmean(data2use(Groups{gg},:,:),2));
        SE_data = (std(data_OI,'',1,'omitnan'))/sqrt(size(data_OI,1));
        
%         data_OI = normalizeData_AC(data_OI,1,[],2);
        mean_data = nanmean(data_OI);
        
        % Find peak rate
        
        [val, ind] = max(mean_data(fqInd2));
        peak_rate = data.freq(ind+find(fqInd2,1)-1);
        
        % Plot
        
        subplot(1,2,reps)
        
        fig{gg,reps} = shadedErrorBar(data.freq(fqInd), mean_data, SE_data, 'transparent', 1); hold on;
        fixColors(fig{gg,reps}, cl(gg,:)); AdjAxes_AC;
        
        if reps == 1
            xline(peak_rate, 'color', cl(gg,:), 'linewidth', 2);
            title('Oscillatory component')
        else
            title('Fractal component')
        end
        
        if gg == 2 && reps == 1
            xlabel('Frequency (Hz)'); ylabel('Amplitude'); 
            legend([fig{1,1}.patch, fig{2,1}.patch], GroupLabels); legend boxoff
        end
    end
end


% Violin plot % stats

figure; set(gcf, 'color', 'white', 'name', 'Group Stats FOOF', 'Position', [225 307 1446 420]);

for reps = 1:2
    
    if reps == 1
        
        data2plot = nan(23,2);
        data2use = GroupData_Osc;
        
        % Focus on Stimulation frequency
        tmp = []; tmp = squeeze(nanmean(data2use(Groups{1},:,ind+find(fqInd2,1)),2)); tmp = tmp(:);
        data2plot(1:19,1) = tmp;
        
        tmp = []; tmp = squeeze(nanmean(data2use(Groups{2},:,ind+find(fqInd2,1)),2)); tmp = tmp(:);
        data2plot(1:length(tmp),2) = tmp;
        
    else
        
        data2plot = nan(23*length(data.freq),2);
        data2use = GroupData_Fract;
        
        % Across the entire frequency-spectrum
        tmp = []; tmp = squeeze(nanmean(data2use(Groups{1},:,:),2)); tmp = nanmean(tmp,2);
        data2plot(1:length(tmp),1) = tmp;
        
        tmp = []; tmp = squeeze(nanmean(data2use(Groups{2},:,:),2)); tmp = nanmean(tmp,2);
        data2plot(1:length(tmp),2) = tmp;
        
    end
   
    
    subplot(1,2,reps); hold on
    
    % Violin plot
%     fig = distributionPlot(data2plot);
%     fixColors_violPlot(fig, cl);

    % Box dot plot

    HY2plot = data2plot(:,1);
    HO2plot = data2plot(:,2);

    boxplotdots_AC

    
    if reps == 1
        title('Oscillatory component at StimFreq')
    else
        title('Fractal component across Fqs')
    end
    
    % Stats
    
    permutations = 1000;
    [p, obsdiff, effectsize] = permutationTest(data2plot(:,1), data2plot(:,2), permutations);
    
    if reps == 1
        Stats{1,1} = 'pvals'; Stats{1,2} = 'Obs Diff'; Stats{1,3} = 'Eff Size';
        Stats{2,1} = p; Stats{2,2} = obsdiff; Stats{2,3} = effectsize;
    else
        Stats2{1,1} = 'pvals'; Stats2{1,2} = 'Obs Diff'; Stats2{1,3} = 'Eff Size';
        Stats2{2,1} = p; Stats2{2,2} = obsdiff; Stats2{2,3} = effectsize;
    end
    
    if p < .001
        p2show = 'p < .001';
    else
        p2show = sprintf('p = %s', num2str(round(p,3)));
    end
    
    % show p if significant
    
    if reps == 1
        a = gca; 
%         a.YLim = a.YLim*1.2;
        a.YLim(2) = 12; 
    else
        a = gca; 
%         a.YLim = [-1, 6];
        a.YLim(2) = 3; 
    end
    
    if p >= 0 && p < .05
        YHeight = [a.YLim(2)*.9, a.YLim(2)*.9];
        L = line(1:2, YHeight, 'color', 'k', 'linewidth', 2);
        % legend([fig{3}.Children(5), fig{3}.Children(4), L], {'HY', 'HO', p2show})
        legend(L, p2show)
        legend boxoff
    end
end


