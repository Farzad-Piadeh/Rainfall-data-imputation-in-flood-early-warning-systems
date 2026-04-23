function val = compute_cwt_index(x)

x = x(:);
x = x(isfinite(x));

if numel(x) < 3
    val = 0;
    return;
end

m = mean(x);
if m <= eps
    val = 0;
    return;
end

% paper writes a normalized CWT-type index; here we use a robust proxy
dx = diff(x);
val = sum(dx.^2) / max(m, eps);
end
