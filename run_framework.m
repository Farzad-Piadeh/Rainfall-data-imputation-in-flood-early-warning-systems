function out = run_framework(data, model, cfg)

N = numel(data.mainRain);
M = size(data.benchmarkRain, 2);

mainObs = data.mainRain;
mainFilled = mainObs;

typeCode = zeros(N,1);
isProblem = false(N,1);
isImputed = false(N,1);
detState = strings(N,1);

lagTimes = compute_lag_times(data.mainRainTrain, data.benchmarkRainTrain, cfg.maxLag);

for t = 1:N
    main_t = mainFilled(t);
    main_tm1 = nan;
    if t > 1
        main_tm1 = mainFilled(t-1);
    end
    bench_t = data.benchmarkRain(t,:);

    dss = detect_missing_data(main_t, main_tm1, bench_t, mainFilled(1:max(1,t-1)), ...
        data.mainCoord, data.benchmarkCoord, cfg);

    typeCode(t) = dss.typeCode;
    isProblem(t) = dss.isProblem;

    % determine wet/dry state at current t
    feat = extract_realtime_features(mainFilled, data.benchmarkRain, data.time, t, cfg);
    if all(isfinite(feat))
        detState(t) = predict_event_state(model, feat);
    else
        detState(t) = "Dry";
    end

    if dss.isProblem
        filledVal = impute_missing_value( ...
            t, mainFilled, data.benchmarkRain, data.windSpeed, data.windDir, ...
            data.time, data.mainCoord, data.benchmarkCoord, lagTimes, model, cfg);
        mainFilled(t) = filledVal;
        isImputed(t) = true;
    end
end

out.mainRainFilled = mainFilled;
out.isProblem = isProblem;
out.isImputed = isImputed;
out.typeCode = typeCode;
out.state = detState;
end
