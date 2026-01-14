

function deriv = get_Deriv_AC(signal, Denom)

if length(Denom) > 1
    Denom = mean(diff(Denom));
end
if any(isnan(signal))
    signal = interpolate_AC(signal);
end

if length(size(signal)) == 2
    
    deriv = (diff(signal') ./ Denom);

elseif length(size(signal)) == 3

    deriv = zeros(size(signal));
    deriv(:,:,end) = [];
    
    for tt = 1:size(deriv,1)
        tmp = (diff(squeeze(signal(tt,:,:))') ./ Denom);
        deriv(tt,:,:) = tmp';
    end
end

if any(isnan(deriv))
    deriv = interpolate_AC(deriv);
end