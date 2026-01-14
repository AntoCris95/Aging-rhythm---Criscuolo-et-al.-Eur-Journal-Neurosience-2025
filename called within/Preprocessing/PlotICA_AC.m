

% This function plots IC obtained from the fastica 
% algorithm implemented in the FieldTrip toolbox %

% The function is called during Preprocess_AC.

% Written in July 2020
% Edited in May 2022
% Created by Antonio Criscuolo


function PlotICA_AC(outdir, Name2save)

Comp2save = fullfile(outdir, Name2save);
load(Comp2save)

newcomp2rem = [];
newcomp = [];

% Look at components 
% Summary of time-series and visual rejection

cfg             = [];
cfg.method      = 'summary';
cfg.keeptrial   = 'yes';
cfg.metric      = 'maxzvalue';
newcomp         = ft_rejectvisual(cfg, comp);
newcomp2rem     = sort(unique([comp2rem'; find(~ismember(comp.label, newcomp.label))]));
close 

% Visualize time-series
% Select more bad components

cfg             = [];
cfg.layout      = 'eeg1005.lay';
cfg.viewmode    = 'component';
cfg.blocksize   = comp.time{1}(end);
ft_databrowser(cfg, comp)
set(gcf, 'color', 'white', 'position', [5 32 1375 964]);

tmp = input('Write down bad components in []: ');
tmp = sort(unique([tmp'; newcomp2rem]));
close

% Inspect topographies of selected components
% Make the final selection 4 removal

if tmp > 0
    
    cfg           = [];
    cfg.component = tmp;
    cfg.layout    = 'eeg1005.lay';
    cfg.comment   = 'no';
    ft_topoplotIC(cfg, comp)
    set(gcf, 'color', 'white', 'position', [5 32 1375 964]);
    
    fprintf('\nComponent(s) correlated with EOG(s):\n')
    disp(comp2rem)
    newcomp2rem = input('Bad components: ');
    close
end

% Save components

Comp2save = fullfile(outdir, ['viSel ' Name2save]);
save(Comp2save, 'dEOG', 'comp', 'comp2rem', 'newcomp2rem');

