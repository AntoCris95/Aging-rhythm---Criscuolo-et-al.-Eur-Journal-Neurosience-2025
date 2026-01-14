


% folder = 'H:\Ageing\DATAproc\ERP';

folder = uigetdir; 
load(fullfile(folder, 'chs_OI group1.mat'))
load('mycolormap.mat')

folder = fullfile(folder, 'DATAproc\ERP');

avg = cell(1,19);
for ff = 1:19
    
    load(fullfile(folder, sprintf('ERP meancorr Subj%d.mat',ff)));
    cfg = [];
    data = ft_timelockanalysis(cfg, data);
    avg{ff} = data;
    
end

% Grand-average ERP

cfg = [];
ERP = ft_timelockgrandaverage(cfg, avg{1},avg{2},avg{3},avg{4},...
    avg{5},avg{6},avg{7},avg{8},avg{9},avg{10},avg{11},avg{12},...
    avg{13},avg{14},avg{15},avg{16},avg{17},avg{18},avg{19});

% fake erp2
chs_ind = ismember(ERP.label, chs_OI);

ERP2 = ERP;
ERP2.avg = nan(size(ERP.avg));
ERP2.avg(chs_ind,:) = 1;

% Plot

cfg = [];
cfg.parameter = 'avg'; 
cfg.layout = 'eeg1020.lay'; % 'eeg1020.lay', 'eeg1010.lay', 'rnet64.mat'
cfg.interactive = 'yes';
cfg.xlim = [.07 .12];
cfg.showcomment = 'no';
cfg.masknans = 'no';
cfg.renderer = 'painters'; % 'opengl', 'zbuffer', 'painters'
cfg.marker = 'off';
% cfg.highlight = 'yes';
% cfg.highlightchannel = chs_OI;
% cfg.highlightsymbol = '*';
% cfg.colomarp = mycolormap;
cfg.colorbar = 'yes';

ft_topoplotER(cfg,ERP)
% ft_multiplotER(cfg, ERP)

% ft_singleplotTFR(cfg, data)



set(gcf, 'color', 'white')
a = gca;
a.XColor = ones([1,3]);
a.YColor = a.XColor;