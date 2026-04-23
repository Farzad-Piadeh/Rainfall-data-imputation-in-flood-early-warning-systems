function cfg = default_config()

cfg.minHistoryForQuantile = 100;
cfg.quantileAlpha = 0.99;
cfg.maxLag = 8;                 % in timesteps
cfg.crossCovHighThreshold = 0.45;
cfg.moveMedianMinWindow = 3;
cfg.moveMedianMaxWindow = 9;
cfg.copulaMinSamples = 20;
cfg.useFIS = true;

cfg.trainFraction = 0.7;
cfg.validationFraction = 0.15;

cfg.rainWetThreshold = 0.05;    % mm per timestep
cfg.antecedentWindow = 8;
cfg.seasonMap = [12 1 2; 3 4 5; 6 7 8 9 10 11]; %#ok<NBRAK>

cfg.kForPath = 3;
cfg.extremeWindow = 365 * 24;   % just a demo historic window in timesteps
cfg.cwtUseModwtIfAvailable = true;

cfg.fisInputRange = [0 3];
cfg.fisOutputRange = [0 1];

cfg.typeLegend = {
    '0 = correct/normal'
    '1 = NaN missing'
    '2.1 = zero while all benchmarks wet'
    '2.2 = zero with viable rain path'
    '2.3 = correct zero/dry'
    '2.4 = event ended / correct zero'
    '2.5 = false zero during wet event'
    '3.1 = nonzero while network dry'
    '3.2 = correct nonzero in common range'
    '3.3 = anomalous nonzero / missing'
    '3.4 = novel but plausible nonzero'
    };
end
