function model = train_event_classifier(data, cfg)

X = [];
Y = [];

N = numel(data.mainRainTrain);
for t = max(cfg.antecedentWindow, 3):N
    f = extract_realtime_features(data.mainRainTrain, data.benchmarkRainTrain, data.timeTrain, t, cfg);
    if all(isfinite(f))
        X = [X; f]; %#ok<AGROW>
        Y = [Y; double(data.mainRainTrainTrue(t) > cfg.rainWetThreshold)]; %#ok<AGROW>
    end
end

Ycat = categorical(Y, [0 1], {'Dry','Wet'});

cv = cvpartition(Ycat, 'KFold', 5);

tTree = templateTree('MinLeafSize', 5);
tKNN = templateKNN('NumNeighbors', 5, 'Distance', 'euclidean');
tSVM = templateSVM('KernelFunction', 'gaussian', 'KernelScale', 'auto', 'Standardize', true);

mdlDT  = fitcensemble(X, Ycat, 'Method', 'Bag', 'Learners', tTree, 'CrossVal', 'off');
mdlKNN = fitcknn(X, Ycat, 'NumNeighbors', 5, 'Distance', 'euclidean', 'Standardize', 1);
mdlNB  = fitcnb(X, Ycat);
mdlDA  = fitcdiscr(X, Ycat);
mdlSVM = fitcecoc(X, Ycat, 'Learners', tSVM, 'Coding', 'onevsone');
mdlGPR = fitrgp(X, double(Y), 'KernelFunction', 'squaredexponential', 'Standardize', true);

hiddenSize = 10;
targets = full(ind2vec(Y'+1));
net = patternnet(hiddenSize);
net.trainParam.showWindow = false;
net = train(net, X', targets);

model.X = X;
model.Ycat = Ycat;
model.cv = cv;
model.mdlDT = mdlDT;
model.mdlKNN = mdlKNN;
model.mdlNB = mdlNB;
model.mdlDA = mdlDA;
model.mdlSVM = mdlSVM;
model.mdlGPR = mdlGPR;
model.net = net;
model.featureNames = {'RI','RD','RA','RC','RH','RP','RS'};
end
