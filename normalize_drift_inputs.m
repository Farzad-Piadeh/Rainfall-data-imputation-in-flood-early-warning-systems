function y = normalize_drift_inputs(x)
x = x(:)';
y = x ./ max(max(abs(x)), 1e-6);
y = 3 * y;          % scale into roughly [0,3]
y = min(max(y,0),3);
end
