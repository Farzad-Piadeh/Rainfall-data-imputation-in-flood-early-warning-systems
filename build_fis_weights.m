function fis = build_fis_weights(cfg)

fis = mamfis('Name','RainImputeWeightFIS', 'DefuzzificationMethod','centroid');

fis = addInput(fis, cfg.fisInputRange, 'Name','DV');
fis = addInput(fis, cfg.fisInputRange, 'Name','DW');
fis = addInput(fis, cfg.fisInputRange, 'Name','CW');

fis = addMF(fis, 'DV', 'gaussmf', [0.35 0.25], 'Name','low');
fis = addMF(fis, 'DV', 'gaussmf', [0.35 1.50], 'Name','medium');
fis = addMF(fis, 'DV', 'gaussmf', [0.35 2.75], 'Name','high');

fis = addMF(fis, 'DW', 'gaussmf', [0.35 0.25], 'Name','low');
fis = addMF(fis, 'DW', 'gaussmf', [0.35 1.50], 'Name','medium');
fis = addMF(fis, 'DW', 'gaussmf', [0.35 2.75], 'Name','high');

fis = addMF(fis, 'CW', 'gaussmf', [0.35 0.25], 'Name','low');
fis = addMF(fis, 'CW', 'gaussmf', [0.35 1.50], 'Name','medium');
fis = addMF(fis, 'CW', 'gaussmf', [0.35 2.75], 'Name','high');

fis = addOutput(fis, cfg.fisOutputRange, 'Name','lambda');
fis = addMF(fis, 'lambda', 'trimf', [0.00 0.10 0.25], 'Name','verylow');
fis = addMF(fis, 'lambda', 'trimf', [0.15 0.30 0.45], 'Name','low');
fis = addMF(fis, 'lambda', 'trimf', [0.35 0.50 0.65], 'Name','medium');
fis = addMF(fis, 'lambda', 'trimf', [0.55 0.72 0.88], 'Name','high');
fis = addMF(fis, 'lambda', 'trimf', [0.80 0.95 1.00], 'Name','veryhigh');

% 27-rule complete base
ruleList = [];
for a = 1:3
    for b = 1:3
        for c = 1:3
            s = a + b + c; % lower is better alignment
            if s <= 4
                out = 5;     % very high
            elseif s <= 5
                out = 4;     % high
            elseif s <= 6
                out = 3;     % medium
            elseif s <= 7
                out = 2;     % low
            else
                out = 1;     % very low
            end
            ruleList = [ruleList; a b c out 1 1]; %#ok<AGROW>
        end
    end
end

fis = addRule(fis, ruleList);
end
