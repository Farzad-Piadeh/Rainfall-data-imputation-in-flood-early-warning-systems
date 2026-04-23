function R_T = impute_missing_value(t, R_main, R_bench, windSpeed, windDir, time, ...
    mainCoord, benchmarkCoord, lagTimes, model, cfg)

M = size(R_bench, 2);
S_candidates = nan(1, M);

% global state from classifier
feat = extract_realtime_features(R_main, R_bench, time, t, cfg);
if all(isfinite(feat))
    globalState = predict_event_state(model, feat);
else
    globalState = "Dry";
end

% dry state
if globalState == "Dry"
    R_T = linear_regression_impute(R_main, t);
    return;
end

% wet state
for i = 1:M
    R_i_t = R_bench(t,i);

    if isnan(R_i_t) || R_i_t <= cfg.rainWetThreshold
        % benchmark dry/weak => use simple main-history regression fallback
        S_candidates(i) = linear_regression_impute(R_main, t);
        continue;
    end

    L = lagTimes(i);
    idx0 = max(1, t-L-20);
    idx1 = max(1, t-1);

    R_i_window = R_bench(idx0:idx1, i);
    R_m_window = R_main(idx0:idx1);

    valid = isfinite(R_i_window) & isfinite(R_m_window);
    R_i_window = R_i_window(valid);
    R_m_window = R_m_window(valid);

    if numel(R_i_window) < 8
        S_candidates(i) = move_median_impute(R_bench(:,i), t, max(cfg.moveMedianMinWindow, L+1));
        continue;
    end

    cvVal = compute_cross_cov_value(R_m_window, R_i_window);
    depFlag = abs(cvVal) >= cfg.crossCovHighThreshold;

    if depFlag
        S_candidates(i) = t_copula_impute(R_i_window, R_m_window, R_i_t, cfg);
    else
        winlen = min(cfg.moveMedianMaxWindow, max(cfg.moveMedianMinWindow, 2*L+1));
        S_candidates(i) = move_median_impute(R_bench(:,i), t, winlen);
    end
end

R_T = fuzzy_weighted_spatial_interpolation( ...
    S_candidates, benchmarkCoord, mainCoord, windSpeed(t,:), windDir(t,:), R_main(1:max(1,t-1)), cfg);

if ~isfinite(R_T)
    R_T = nanmedian(S_candidates);
end
if ~isfinite(R_T)
    R_T = linear_regression_impute(R_main, t);
end
R_T = max(0, R_T);
end
