function yhat = linear_regression_impute(mainSeries, t)

idx = 1:max(1,t-1);
y = mainSeries(idx);
valid = isfinite(y);

if sum(valid) < 5
    yhat = 0;
    return;
end

x = idx(valid)';
y = y(valid);

p = polyfit(x, y, 1);
yhat = polyval(p, t);

if ~isfinite(yhat)
    yhat = median(y, 'omitnan');
end
yhat = max(0, yhat);
end
