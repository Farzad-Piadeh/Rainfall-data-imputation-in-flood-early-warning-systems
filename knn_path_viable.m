function tf = knn_path_viable(R_i_t, benchmarkCoord, mainCoord, k)

wetIdx = find(R_i_t > 0);
if numel(wetIdx) < 2
    tf = false;
    return;
end

coords = benchmarkCoord(wetIdx,:);
D = sqrt(sum((coords - mainCoord).^2, 2));
[~, ord] = sort(D, 'ascend');
sel = ord(1:min(k, numel(ord)));

% viable if at least two nearest wet stations exist around the main station
tf = numel(sel) >= 2;
end
