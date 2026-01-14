

% Preprocessing pipeline


Preprocess_AC

% Prepare event-related analyses

% 1. ERPs

get_ERP_data % also calls plotting 
ERP_PeakAnalyses_AC % ERP peaks and plots
% also analyses on variability of the ERP peak amp and latency

% Standard ERP, averaging across tone positions (not sequence-based as above)
Group_ERPs
% also runs repeated measure ANOVA to test the repetition suppression effect


% 2. In the Time-frequency domain

get_TFR_data
plot_TFR % plot beta-band over the sequence, single subj plots
% currently, the plots do not use any normalization (e.g., no log10% transform)


% 3. FFT analyses, FOOF, ITPC

FFT_Analyses_AC % also plots and performs stats
% this includes FOOF analyses
FOOF_Slope
FOOF_Age % no effects here



EntrainME_ITPC_AC % ITPC over the time-course; also calls plotting function & stats
slopeAnalysis_ITPC_AC % slope
EntrainME_ITPC_AllFreq_AC








% not in use anymore
% correlation & multiple regression model 

% 1. ITPC value and ERP metrics: P50, N100 peak amp and latency
% ITPC_ERP_Rel
% 2. Foof - ERP metrics
% FOOF_ERP_Rel
% all together
% FOOF_ITPC_ERP_Rel
