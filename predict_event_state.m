function state = predict_event_state(model, feat)

feat = feat(:)';

[~, scoreDT] = predict(model.mdlDT, feat);
[~, scoreKNN] = predict(model.mdlKNN, feat);
[~, scoreNB] = predict(model.mdlNB, feat);
[~, scoreDA] = predict(model.mdlDA, feat);
[~, scoreSVM] = predict(model.mdlSVM, feat);

gprVal = predict(model.mdlGPR, feat);
gprWet = min(max(gprVal, 0), 1);
gprDry = 1 - gprWet;

nnOut = model.net(feat');
nnDry = nnOut(1);
nnWet = nnOut(2);

% soft voting over "Wet" probability
pWet = mean([
    safe_extract_wet(scoreDT, model.mdlDT.ClassNames)
    safe_extract_wet(scoreKNN, model.mdlKNN.ClassNames)
    safe_extract_wet(scoreNB, model.mdlNB.ClassNames)
    safe_extract_wet(scoreDA, model.mdlDA.ClassNames)
    safe_extract_wet(scoreSVM, model.mdlSVM.ClassNames)
    gprWet
    nnWet
    ], 'omitnan');

if pWet >= 0.5
    state = "Wet";
else
    state = "Dry";
end
end

function pWet = safe_extract_wet(score, classNames)
idx = find(string(classNames) == "Wet", 1);
if isempty(idx)
    pWet = score(end);
else
    pWet = score(idx);
end
end
