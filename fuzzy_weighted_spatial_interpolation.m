function R_T = fuzzy_weighted_spatial_interpolation(candidateVals, benchmarkCoord, mainCoord, windSpeed, windDir, histMain, cfg)

valid = isfinite(candidateVals);
candidateVals = candidateVals(valid);
benchmarkCoord = benchmarkCoord(valid,:);
windSpeed = windSpeed(valid);
windDir = windDir(valid);

if isempty(candidateVals)
    R_T = NaN;
    return;
end

M = numel(candidateVals);
DV = zeros(M,1);
DW = zeros(M,1);
CW = zeros(M,1);

for i = 1:M
    DV(i) = geography_drift(benchmarkCoord(i,:), mainCoord);
    thetaRi = bearing_deg(mainCoord, benchmarkCoord(i,:));
    DW(i) = wind_drift(windSpeed(i), windDir(i), thetaRi);
    CW(i) = compute_cwt_index(histMain(max(1,end-20):end));
end

if cfg.useFIS
    fis = build_fis_weights(cfg);
    lambda = zeros(M,1);
    for i = 1:M
        inp = normalize_drift_inputs([DV(i), DW(i), CW(i)]);
        lambda(i) = evalfis(fis, inp);
    end
else
    raw = exp(-DV.^2).*exp(-DW.^2).*exp(-CW.^2);
    lambda = raw ./ max(sum(raw), eps);
end

raw = exp(-DV.^2).*exp(-DW.^2).*exp(-CW.^2);
lambda = lambda(:) .* raw(:);
lambda = lambda ./ max(sum(lambda), eps);

R_T = sum(candidateVals(:).*lambda) / max(sum(lambda), eps);
end
