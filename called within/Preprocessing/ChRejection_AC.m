
function [data, outliers] = ChRejection_AC(data)

if isstruct(data)
    
    % Ignore EOG channels for now
    selchan = ft_channelselection({'all', '-EOG', '-H+', '-H_','-V+', '-V_'}, data.label);
    cfg = [];
    cfg.channel = selchan;
    datatmp = ft_selectdata(cfg, data);
    
    % Identify noisy channels among the EEG channels only
    
    for tt = 1:length(datatmp.trial)
        
        tmp = var(datatmp.trial{tt}, [],2, 'omitnan');
        outliers = tmp > 3*mean(tmp, 'omitnan');
        
%         data.trial{tt}(outliers,:) = nan;
        datatmp.ch2remove{tt} = find(outliers);
        
    end
    
    % Remove noisy channels from the original data mat
    
    ch2remove = datatmp.label(unique(cell2mat(datatmp.ch2remove)));
    for chs = 1:length(ch2remove)
        ch2remove{chs} = ['-',ch2remove{chs}];
    end
    ch2remove = cat(1, {'all'}, ch2remove);
    
    selchan = ft_channelselection(ch2remove, data.label);
    cfg = [];
    cfg.channel = selchan;
    data = ft_selectdata(cfg, data);
    
else
    if length(size(data)) == 3 % 3D data with Trl x Ch X Time
        
        tmp = nanmean(var(data,[],3, 'omitnan'));
        outliers = tmp > 2.5*median(tmp, 'omitnan');
        
        data(:,outliers,:) = nan;
    else
        error(sprintf('The function currently works \nwith a FieldTrip-like data structure\n or 3D array'))
    end
end



