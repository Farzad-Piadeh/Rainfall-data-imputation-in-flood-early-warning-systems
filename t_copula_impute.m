function yhat = t_copula_impute(R_i_window, R_m_window, R_i_t, cfg)
% Practical approximation:
% - estimate marginal CDFs empirically
% - transform to Gaussian scores
% - estimate dependence
% - condition main-station score on current benchmark score
% - invert empirically
%
% The paper mentions a t-copula / MLE route, but does not provide
% enough detail for an exact reproduction.

R_i_window = R_i_window(:);
R_m_window = R_m_window(:);

valid = isfinite(R_i_window) & isfinite(R_m_window);
R_i_window = R_i_window(valid);
R_m_window = R_m_window(valid);

if numel(R_i_window) < cfg.copulaMinSamples
    yhat = median(R_m_window, 'omitnan');
    return;
end

Ui = tiedrank(R_i_window) ./ (numel(R_i_window)+1);
Um = tiedrank(R_m_window) ./ (numel(R_m_window)+1);

Zi = norminv(Ui);
Zm = norminv(Um);

rho = corr(Zi, Zm, 'rows', 'pairwise');
rho = max(min(rho, 0.99), -0.99);

u_now = empirical_cdf_eval(R_i_window, R_i_t);
z_now = norminv(min(max(u_now, 1e-4), 1-1e-4));

z_cond = rho * z_now; % conditional mean with unit variance simplification
u_cond = normcdf(z_cond);

yhat = empirical_inverse_cdf(R_m_window, u_cond);
yhat = max(0, yhat);
end

function u = empirical_cdf_eval(x, x0)
x = sort(x(:));
u = mean(x <= x0);
u = min(max(u, 1e-4), 1-1e-4);
end

function xq = empirical_inverse_cdf(x, u)
x = sort(x(:));
p = linspace(0,1,numel(x));
xq = interp1(p, x, u, 'linear', 'extrap');
end
