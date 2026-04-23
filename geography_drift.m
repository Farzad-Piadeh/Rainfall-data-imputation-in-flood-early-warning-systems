function dv = geography_drift(coordI, coordR)
dv = sqrt((coordI(1)^2 - coordR(1)^2)^2 + (coordI(2)^2 - coordR(2)^2)^2);
end
