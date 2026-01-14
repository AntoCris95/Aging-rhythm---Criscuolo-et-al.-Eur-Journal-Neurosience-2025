
function data = removeIC_AC(data, outdir, Name2save)

tmpfile = strsplit(Name2save, ' '); tmpfile = tmpfile{end};

Comp2save = dir(fullfile(outdir, ['viSel*' tmpfile]));
Comp2save = fullfile(Comp2save.folder, Comp2save.name);

saveName = ['ICA2 viSel ', Name2save];

load(Comp2save)

if exist('newcomp2rem', 'var')
   comp2rem = newcomp2rem;
end

% Reject components

if ~isempty(comp2rem)
    cfg           = [];
    cfg.component = comp2rem;
    data          = ft_rejectcomponent(cfg, comp,data);
end

% Remove EOG channels

selchan = ft_channelselection({'all', '-EOG'}, data.label);
cfg = [];
cfg.channel = selchan;
data = ft_selectdata(cfg, data);

% Save ICA data

if ~isreal(data.trial{1})
    disp('ICA could not be performed. Interrupting')
    return
else
    save(fullfile(outdir, saveName), 'data');
end


