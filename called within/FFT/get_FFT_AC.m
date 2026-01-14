
% Perform FFT analyses
% Adapted to work on FieldTrip - like data structures

% Uses the 'spectra' function from 
% B. Herrmann, M. Henry, Email: bherrmann@cbs.mpg.de, 2012-02-02

% Created in July '22. Edited in October '22
% Written by Antonio Criscuolo

function data = get_FFT_AC(data, FQS)

% Pre-allocate data

Nchs = length(data.label);
Ntrials = length(data.trial);
Ntpoints = size(data.trial{1},2);

% pre-allocate
tmp = nan([Ntpoints, Nchs, Ntrials]);

% Bring-in data from Ftrip data structure

for trs = 1:Ntrials
    ttmp = data.trial{trs}'; sz = size(ttmp);
    tmp(1:sz(1),1:sz(2),trs) = ttmp;
end

% Perform FFT
% NB = FFT over the first dim, this should be time!
% Use parallel computing over channels: parfor

for chs = 1:Nchs
    for trs = 1:Ntrials
    [AS(chs,:,trs), F(chs,:,trs), xfreq(chs,:)] = spectra(tmp(:,chs, trs), data.fsample);
    end
end

% AS = nanmean(AS,3); F = nanmean(F,3); 

% Reduce Fqs according to FqOI

xfreq = xfreq(1,:);
fqInd = xfreq >= FQS(1) & xfreq <= FQS(2);

% Organize a new data structure to send back

chLabels = data.label;
try, cond = data.cond; end

data = [];
data.dim = {'chs x freqs x trl'};
data.chLabels = chLabels;
data.amp_spectrum = AS(:,fqInd,:);
data.complex_spectrum = F(:,fqInd,:);
data.freq = xfreq(fqInd);


try, 
    data.cond = cond;
    data.stimRate_Hz = stimRate_Hz; 
end

