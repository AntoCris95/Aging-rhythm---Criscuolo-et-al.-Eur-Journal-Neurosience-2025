function nfft = get_nfft_for_res(res,sf)

% res = desired frequency resolution
% sf  = sampling frequency of data

nfft = sf/res;