function lagTimes = compute_lag_times(mainRainTrain, benchmarkRainTrain, maxLag)

M = size(benchmarkRainTrain,2);
lagTimes = zeros(1,M);

for i = 1:M
    a = fillmissing(mainRainTrain, 'constant', 0);
    b = fillmissing(benchmarkRainTrain(:,i), 'constant', 0);
    [c, lags] = xcorr(a, b, maxLag, 'coeff');
    [~, idx] = max(c);
    lagTimes(i) = abs(lags(idx));
end
end
