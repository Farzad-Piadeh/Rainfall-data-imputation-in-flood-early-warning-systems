function dw = wind_drift(Wi, theta_i, theta_Ri)
dw = Wi * abs(wrapTo180(theta_i - theta_Ri)) / 180;
end
