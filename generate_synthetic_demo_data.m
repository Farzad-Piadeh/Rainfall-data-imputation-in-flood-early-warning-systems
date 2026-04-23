function data = generate_synthetic_demo_data()

N = 1200;
M = 4;
time = datetime(2024,1,1,0,0,0) + minutes(15*(0:N-1))';

mainCoord = [51.55 -0.42];
benchmarkCoord = [
    51.57 -0.44
    51.60 -0.39
    51.53 -0.35
    51.49 -0.47
    ];

base = zeros(N,1);
stormStarts = [100 280 470 710 940];
stormLens   = [45 36 60 52 40];

for k = 1:numel(stormStarts)
    s = stormStarts(k);
    L = stormLens(k);
    idx = s:min(N,s+L-1);
    pulse = 1.4 * exp(-((1:numel(idx)) - numel(idx)/2).^2/(2*(numel(idx)/5)^2))';
    base(idx) = base(idx) + pulse + 0.08*randn(numel(idx),1);
end
base = max(0, base);

benchmarkRainTrue = zeros(N,M);
for i = 1:M
    shift = randi([0 3],1,1);
    benchmarkRainTrue(:,i) = circshift(base, shift) .* (0.8 + 0.4*rand()) + 0.03*randn(N,1);
end
benchmarkRainTrue = max(0, benchmarkRainTrue);

mainRainTrue = base + 0.04*randn(N,1);
mainRainTrue = max(0, mainRainTrue);

mainRainObs = mainRainTrue;
benchmarkRainObs = benchmarkRainTrue;

% inject faults in main station
faultIdxNaN = 150:152;
faultIdxZero = [301 302 303 740 741];
faultIdxSpike = [520 900];

mainRainObs(faultIdxNaN) = NaN;
mainRainObs(faultIdxZero) = 0;
mainRainObs(faultIdxSpike) = mainRainObs(faultIdxSpike) + 8;

windSpeed = 3 + 2*rand(N,M);
windDir = 180 + 45*randn(N,M);

% training split
nTrain = floor(0.7*N);

data.time = time;
data.mainRain = mainRainObs;
data.mainRainTrue = mainRainTrue;
data.benchmarkRain = benchmarkRainObs;
data.windSpeed = windSpeed;
data.windDir = windDir;
data.mainCoord = mainCoord;
data.benchmarkCoord = benchmarkCoord;

data.mainRainTrain = mainRainObs(1:nTrain);
data.mainRainTrainTrue = mainRainTrue(1:nTrain);
data.benchmarkRainTrain = benchmarkRainObs(1:nTrain,:);
data.timeTrain = time(1:nTrain);
end
