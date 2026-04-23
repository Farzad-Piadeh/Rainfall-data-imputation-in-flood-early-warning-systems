function th = bearing_deg(coordA, coordB)
dy = coordB(1) - coordA(1);
dx = coordB(2) - coordA(2);
th = atan2d(dx, dy);
if th < 0
    th = th + 360;
end
end
