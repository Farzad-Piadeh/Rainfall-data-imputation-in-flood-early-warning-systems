function v = compute_cross_cov_value(a, b)
a = a(:); b = b(:);
if numel(a) < 3 || numel(b) < 3
    v = 0;
    return;
end
c = corr(a, b, 'rows', 'pairwise');
if isnan(c)
    v = 0;
else
    v = c;
end
end
