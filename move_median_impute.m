function yhat = move_median_impute(series, t, window_len)

i0 = max(1, t-window_len);
i1 = min(numel(series), t+window_len);
x = series(i0:i1);
x = x(isfinite(x));

if isempty(x)
    yhat = 0;
else
    yhat = median(x, 'omitnan');
end
yhat = max(0, yhat);
end
