function tf = angle_based_outlier_inlier(x0, histMain)

x = histMain(:);
x = x(isfinite(x));
if numel(x) < 10
    tf = true;
    return;
end

mu = median(x);
madv = mad(x,1);
if madv < eps
    tf = true;
else
    z = abs(x0 - mu) / madv;
    tf = z < 6;
end
end
