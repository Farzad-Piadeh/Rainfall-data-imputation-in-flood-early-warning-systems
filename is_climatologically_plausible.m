function tf = is_climatologically_plausible(x0, histMain, cfg)

x = histMain(:);
x = x(isfinite(x));

if numel(x) < cfg.minHistoryForQuantile
    tf = x0 <= prctile(x, 99.5);
    return;
end

Q = quantile(x, cfg.quantileAlpha);
tf = x0 <= Q;
end
