function tf = is_in_common_rainfall_range(R_main_t, R_i_t)

x = R_i_t(isfinite(R_i_t));
if isempty(x)
    tf = false;
    return;
end

lo = prctile(x, 10);
hi = prctile(x, 90);

if lo == hi
    tf = abs(R_main_t - lo) <= 0.1;
else
    tf = (R_main_t >= lo) && (R_main_t <= hi);
end
end
