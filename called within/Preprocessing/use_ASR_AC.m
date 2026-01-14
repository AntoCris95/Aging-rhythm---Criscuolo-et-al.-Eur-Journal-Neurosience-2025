function data = use_ASR_AC(data)

% Use artifact subspace reconstruction (ASR)
% as implemented in EEGlab. 

% In short, ASR uses PCA for dimensionality reduction, 
% and removes components whose standard deviation exceeds
% a given threshold value (default= 20). 

% For doing so, make sure you have eeglab in your path
% but avoid all the overlaps with fieldtrip, otherwise you may have error messages. 

% First, data is converted from fieldtrip-like data structure 
% from eeglab-like structure, and then 
% applies ASR with standard parameters. 
% Last, data is converted back to fieldtrip. 

% If any of the trials have a different length, 
% the procedure won't work. 
% Let's check it out.

% Add EEGlab
path2EEGlab = 'C:\Users\p70068941\Documents\MATLAB\eeglab';
addpath(genpath(path2EEGlab));

try

Ntrials = length(data.trial);
tmp = nan([1 Ntrials]);

for tr = 1:Ntrials
    tmp(tr) = length(data.trial{tr});
end
if any(diff(tmp))
    
    % We need to split trials 
    % and loop over them for cleaning
    
    tmp = [];
    tmp = data;
    tmp.trial = []; tmp.time = [];
    
    for tr = 1:Ntrials
        
        tmp.trial{tr} = data.trial{tr};
        tmp.time{tr} = data.time{tr};
        
        % Transform 
        tmp2 = fieldtrip2eeglab(tmp);
        
        % Clean
        tmp2 = pop_clean_rawdata(tmp2, 'FlatlineCriterion', 'off', ...
            'ChannelCriterion', 'off', 'LineNoiseCriterion', 'off', ...
            'Highpass', 'off', 'BurstCriterion', 20, 'WindowCriterion', 'off', ...
            'BurstRejection', 'off', 'Distance', 'Euclidian');

        % Transform back
        tmp2 = eeglab2fieldtrip(tmp2, 'preprocessing', 'none');
        
        % Bring back the cleaned trial
        % Ignore all other info
        data.trial{tr} = tmp2.trial{1};
        
    end
else
    % No need to loop over trials
    % We can proceed in one go
    
    % Transform
    tmp = [];
    tmp = fieldtrip2eeglab(data);
    
    % Clean
    tmp = pop_clean_rawdata(tmp, 'FlatlineCriterion', 'off', ...
        'ChannelCriterion', 'off', 'LineNoiseCriterion', 'off', ...
        'Highpass', 'off', 'BurstCriterion', 20, 'WindowCriterion', 'off', ...
        'BurstRejection', 'off', 'Distance', 'Euclidian');
    
    % Transform back
    tmp = eeglab2fieldtrip(tmp, 'preprocessing', 'none');
    
    % Bring back the cleaned trials
    % Ignore all other info
    data.trial = tmp.trial;
end

end

% remove EEGlab
rmpath(genpath(path2EEGlab));