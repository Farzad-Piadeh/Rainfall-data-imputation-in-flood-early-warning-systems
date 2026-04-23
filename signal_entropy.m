function H = signal_entropy(x)

x = x(:);
x = x(isfinite(x));
if isempty(x)
    H = 0;
    return;
end

edges = linspace(min(x), max(x)+eps, 10);
p = histcounts(x, edges, 'Normalization', 'probability');
p = p(p > 0);
H = -sum(p .* log2(p));
end
