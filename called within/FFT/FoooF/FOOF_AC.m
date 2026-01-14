

function [oscillatory, fractal] = FOOF_AC(data, fqOI)


% compute the original spectra
cfg               = [];
cfg.foi           = fqOI(1):.2:fqOI(2);
cfg.pad           = 'nextpow2';
cfg.tapsmofrq     = 2;
cfg.method        = 'mtmfft'; 
cfg.output        = 'pow';

original = ft_freqanalysis(cfg, data);

% compute the fractal spectra
cfg.output        = 'fooof_aperiodic';
fractal = ft_freqanalysis(cfg, data);

% Take out aperiodic components:
% original implementation by Donoghue et al. 2020 operates through the semilog-power
% (linear frequency, log10-power) space and transformed back into linear-linear space.
% thus defining an alternative expression for the oscillatory component as the quotient of
% the power spectrum and the fractal component

cfg               = [];
cfg.parameter     = 'powspctrm';
cfg.operation     = 'x2./x1';  % equivalent to 10^(log10(x2)-log10(x1))

oscillatory = ft_math(cfg, fractal, original);


% plot(log(oscillatory.freq), log(oscillatory.powspctrm))   