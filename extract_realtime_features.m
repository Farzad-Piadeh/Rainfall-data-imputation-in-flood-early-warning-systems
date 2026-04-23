function feat = extract_realtime_features(mainRain, benchmarkRain, time, t, cfg)

w = cfg.antecedentWindow;
i0 = max(1, t-w+1);
x = mainRain(i0:t);
x = x(isfinite(x));

if isempty(x)
    feat = nan(1,7);
    return;
end

RI = sum(x, 'omitnan') / max(numel(x),1);       % intensity
RD = sum(x > cfg.rainWetThreshold);             % duration proxy
RA = sum(x.^2, 'omitnan') / max(mean(x,'omitnan'), eps); % normalized abs energy
RC = compute_cwt_index(x);                      % normalized CWT proxy
RH = signal_entropy(x);                         % total entropy
RP = double(sum(mainRain(max(1,t-cfg.antecedentWindow):t-1), 'omitnan') > 0.5); % antecedent
RS = season_code(time(t));                      % season occurrence

feat = [RI RD RA RC RH RP RS];
end
