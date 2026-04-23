function s = season_code(dt)
m = month(dt);
if ismember(m, [6 7 8])
    s = 1; % dry/summer
elseif ismember(m, [3 4 5])
    s = 2; % mild/spring
else
    s = 3; % rainy/autumn+winter
end
end
