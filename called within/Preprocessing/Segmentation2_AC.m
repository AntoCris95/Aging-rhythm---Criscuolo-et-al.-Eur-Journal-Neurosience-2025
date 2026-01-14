

function data = Segmentation2_AC(datadir, SubjN, data)

% In order, we need 
% 1. log file;
% 2. trigger file.

% 1. Load log file:

logfile = fullfile(datadir.group, 'logfiles');
fname = datadir.SubjNames{SubjN};
fname = strsplit(fname, '-'); fname = fname{1};

fname = [erase(fname, 'k'), '-ticktock1.log'];
logfile = fullfile(logfile, 'kontrollen', fname);

trigger = table2cell(readtable(logfile,'FileType','text'));

% Retrieve info about N tones in the sequence:

lineOI = find(startsWith(trigger, 'Sound'));

trigger = trigger(lineOI);

for tt = 1:length(trigger)
    tmp = strsplit(trigger{tt}, '_');
    NTones(tt) = str2num(erase(tmp{3}, 'tones'));
    DEVpos(tt) = str2num(erase(tmp{2}, 'pos'));
end

% 2. Trigger file

fname = datadir.SubjNames{SubjN};
fname = strsplit(fname, '-'); fname = fname{1};

files = dir(datadir.group);

for ff = 1:length(files)
    folders{ff} = files(ff).name;
end
folder = folders{startsWith(folders, fname) == 1};
tmp = dir(fullfile(datadir.group, folder, append(datadir.SubjNames{SubjN}, '*.vhdr')));
file = fullfile(tmp(1).folder, tmp(1).name);

[event] = ft_read_event(file);

% Retrieve triggers of interest

n = 1;
for ff = 1:length(event)
    if ~isempty(event(ff).value)
        TrgOI(n) = ff;
        events(n) = str2num(erase(event(ff).value, 'S'));
        n = n+1;
    end
end

TrgOI(events == 33 | events < 3) = [];
events(events == 33 | events < 3) = [];

% And finally, segmentation
% will add 2s before and after each sequence

data_seg = data;

ISO = 1/1.54; % inter-stimulus interval, given a stim freq of 1.5Hz
Dur = .05; % 50ms duration per tone
Dur = ISO + Dur;
Fsamp = 500; % sampling fq
Add_S = 4; % seconds to add
Add = Add_S*Fsamp; % in samples

for tr = 1:length(events)
    try % may exceed recording
    EndSeq = event(TrgOI(tr)).sample + (NTones(tr) * Dur * Fsamp) + Add; % samples
    EndSeq_S = NTones(tr) * Dur + Add_S; % in seconds
    
    data_seg.sampleinfo(tr,:) = [event(TrgOI(tr)).sample - Add, EndSeq];
    data_seg.trial{tr} = data.trial{1}(:,data_seg.sampleinfo(tr,1):data_seg.sampleinfo(tr,2));
    data_seg.time{tr} = linspace(-Add_S, EndSeq_S, size(data_seg.trial{tr},2));
    
    data_seg.NTones(tr) = NTones(tr);
    data_seg.DEVpos(tr) = DEVpos(tr);
    end
end

data_seg.stimRate_Hz = 1.54;
data = data_seg; % to bring back







