
% Pipeline for Fourier analyses

% This function uses preprocessed data from Preprocess_AC
% Performs discrete fourier transform, spectral parametrizazion 
% (FOOF algorithm) and ITPC. 
% Calls plotting functions at the single-subj and group-level
% Plots the data with shaded error bars.

% Edited November '22

% Written by
% Antonio Criscuolo

function FFT_Analyses_AC

% Prepare data

datadir = getSessDir(1);
outdir = datadir.output;
outdir2 = fullfile(outdir, 'FFT');

if ~exist(outdir2)
    mkdir(outdir2)
end

fig2save = fullfile(datadir.Fig2save, 'FFT');

% Set up

FQS = [0.2 30]; % for fft spectrum
Tones_OI = [1 13]; % original 3 13
stimRate_Hz = 1.54; % Hz

% Here we go, 
% 1. shorten trials to the same length, 8s;
% 2. FFT;
% 3. plots.

files = dir(fullfile(outdir, 'ds *.mat'));
saveName3 = fullfile(outdir2, 'ext Group FFT.mat');

if ~exist(saveName3)

    for ff = 1:length(files)

        fprintf('\n Looping over file %d / %d', ff, length(files))

        if ff <= 19
            group = 1;
            n = ff;
            
            % Load channel labels
            load(fullfile(datadir.data, 'chLabels group1.mat'));
            load(fullfile(datadir.data, 'chs_OI group1.mat'));
        else
            group = 2;
            n = ff-19;
            
            % Load channel labels
            load(fullfile(datadir.data, 'chLabels group2.mat'));
            load(fullfile(datadir.data, 'chs_OI group2.mat'));
        end
        
        datadir = getSessDir(group);
        
        saveName1 = ['ep4FFT ' datadir.SubjNames{n}, '.mat']; 
        saveName2 = ['FFT ' saveName1];
        saveName2b = ['FOOF ' saveName1];

        saveName1 = fullfile(outdir2, saveName1);
        saveName2 = fullfile(outdir2, saveName2);
        saveName2b = fullfile(outdir2, saveName2b);
        
        % Define chs of interest
        chan_labs = Labels; clear Labels
        indch = [];
        for cc = 1:length(chs_OI)
            inds = find(strcmp(chan_labs, chs_OI{cc}));
            indch = [indch inds];
        end
        
        if ~exist(saveName2b)
            if ~exist(saveName1)

                load(fullfile(outdir, files(ff).name));
                
                % Store for later
                stimRate_Hz = data.stimRate_Hz;
                NTones = data.NTones;
                DEVpos = data.DEVpos;
                
                % Shorten trials
                               
                cfg = [];
                cfg.toilim = [0 8];
                data = ft_redefinetrial(cfg, data);
                
                % And bring back
                data.stimRate_Hz = stimRate_Hz;
                data.NTones = NTones;
                data.DEVpos = DEVpos;

                save(saveName1, 'data');
                
            else
                load(saveName1);
            end
                
            % FOOF analyses to get rid of aperiodic components
                
            fprintf('\n Performing FOOF \n')

            [oscillatory, fractal] = FOOF_AC(data, FQS); 
            % you can also change the output and save the fractal component

            save(saveName2b, 'oscillatory', 'fractal'); 
        else
            load(saveName2b)
        end

        
        % Plot Single-sub FOOF data

        fprintf('\n Single-subj FOOF Plotting \n')

        figure; set(gcf, 'color', 'white', 'name', sprintf('SubjN%d, Oscillatory', ff));
        FOOF_plot_AC(oscillatory);

        figure; set(gcf, 'color', 'white', 'name', sprintf('SubjN%d, Fractal', ff));
        FOOF_plot_AC(fractal);

        % Save figure w SubjName

        saveFigures_AC(fig2save); close all


        % Now normal FFT and plots

        if ~exist(saveName2)

            load(saveName1)
            
            fprintf('\n Performing FFT')
            data = get_FFT_AC(data, FQS);

            % This is an alternative
            %         data = get_evokedFFT_AC(data, FQS);

            save(saveName2, 'data');

        else
            load(saveName2)
        end

        % Plot Single-sub data

        fprintf('\n Single-subj FFT Plotting \n')
        
        figure; set(gcf, 'color', 'white', 'name', sprintf('SubjN%d', ff));

        peak(ff) = FFT_plot_AC(data, 'b', [floor(stimRate_Hz), ceil(stimRate_Hz)]);

        % Save figure w SubjName

        saveFigures_AC(fig2save); close

        % Store group data for plotting

        fqOI = [.2,30];
        fqInd = data.freq >= fqOI(1) & data.freq <= fqOI(2);

        if ff == 1
            DATA = nan(length(files), sum(fqInd)); % pre-allocate
            Complex_DATA = nan(length(files), sum(fqInd), size(data.amp_spectrum,3));
        end


        sz2use = 1:size(data.amp_spectrum,2);
        sz2use2 = 1:size(data.amp_spectrum,3);

        DATA(ff,sz2use) = squeeze(nanmean(nanmean(data.amp_spectrum(indch,fqInd,:)),3));
        Complex_DATA(ff,sz2use,sz2use2) = squeeze(nanmean(data.complex_spectrum(indch,fqInd,:)));


    end

    % Save Group data
    save(saveName3, 'DATA', 'Complex_DATA');

else
    load(saveName3)
end

% Plot group data now

clear fig;
FQS = [.2 30]; %4

data.freq = linspace(FQS(1), FQS(2), size(DATA,2));
fqOI = [.2 30];
fqInd = data.freq >= fqOI(1) & data.freq <= fqOI(2);

% Amplitude
FFT_Plot_GroupData(DATA, data.freq, fqOI)



% Calculate inter-trial phase coherence 

for ss = 1:size(Complex_DATA,1)
    [ITC(ss,:), ITLC(ss,:)] = get_ITC_AC(squeeze(Complex_DATA(ss,:,:))');
end

% Plot

FFT_Plot_GroupData(ITC, data.freq)
ylabel('ITPC')

FFT_Plot_GroupData(ITLC, data.freq)
ylabel('ITPLC')

% Plot distributions with violin plots & stats

fqOI = 1.5;
Stats = FFT_Plot_Stats(ITC, data.freq, fqOI);

% Save figures & stats
saveFigures_AC(fig2save); close all
save(saveName3, 'DATA', 'Complex_DATA', 'Stats');

saveName4 = fullfile(outdir2, 'Group ITPC.mat');
save(saveName4, 'ITC', 'ITLC')

Excel2save = fullfile(outdir2, 'ITPC Stats.xlsx');
writetable(cell2table(Stats), Excel2save);


% Group plots for FOOF data

[Stats,Stats2] = FOOF_Plot_GroupData;

% Save data, figures & stats

fig2save = fullfile(datadir.Fig2save, 'FFT');

saveFigures_AC(fig2save); % close all
Excel2save = fullfile(outdir2, 'FOOF Stats.xlsx');
writetable(cell2table(Stats), Excel2save, 'Sheet', 'Periodic');
writetable(cell2table(Stats2), Excel2save, 'Sheet', 'APeriodic');






