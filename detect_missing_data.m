function dss = detect_missing_data(R_main_t, R_main_tm1, R_i_t, histMain, mainCoord, benchmarkCoord, cfg)

dss.isProblem = false;
dss.typeCode = 0;

% Type 1
if isnan(R_main_t)
    dss.isProblem = true;
    dss.typeCode = 1;
    return;
end

RNV = sum(R_i_t > 0, 'omitnan');
nBench = numel(R_i_t);

% zero reading branch
if R_main_t == 0
    if ~isnan(R_main_tm1) && R_main_tm1 == 0
        if RNV == nBench && nBench > 0
            dss.isProblem = true;
            dss.typeCode = 2.1;
            return;
        elseif RNV > 0 && RNV < nBench
            pathViable = knn_path_viable(R_i_t, benchmarkCoord, mainCoord, cfg.kForPath);
            if pathViable
                dss.isProblem = true;
                dss.typeCode = 2.2;
            else
                dss.isProblem = false;
                dss.typeCode = 2.3;
            end
            return;
        else
            dss.typeCode = 2.3;
            return;
        end

    elseif ~isnan(R_main_tm1) && R_main_tm1 > 0
        cwt_t = compute_cwt_index(histMain);
        cwt_tm1 = compute_cwt_index(histMain(1:max(1,end-1)));
        if (cwt_t - cwt_tm1) < 0
            dss.typeCode = 2.4;
        else
            dss.isProblem = true;
            dss.typeCode = 2.5;
        end
        return;
    else
        if RNV == nBench && nBench > 0
            dss.isProblem = true;
            dss.typeCode = 2.1;
        elseif RNV > 0 && RNV < nBench
            pathViable = knn_path_viable(R_i_t, benchmarkCoord, mainCoord, cfg.kForPath);
            if pathViable
                dss.isProblem = true;
                dss.typeCode = 2.2;
            else
                dss.typeCode = 2.3;
            end
        else
            dss.typeCode = 2.3;
        end
        return;
    end
end

% nonzero branch
if R_main_t > 0
    if RNV == 0
        if is_climatologically_plausible(R_main_t, histMain, cfg)
            dss.typeCode = 3.4;
        else
            dss.isProblem = true;
            dss.typeCode = 3.1;
        end
        return;
    end

    commonRange = is_in_common_rainfall_range(R_main_t, R_i_t);
    if commonRange
        dss.typeCode = 3.2;
        return;
    end

    isNovelButPlausible = angle_based_outlier_inlier(R_main_t, histMain) || ...
                          is_climatologically_plausible(R_main_t, histMain, cfg);

    if isNovelButPlausible
        dss.typeCode = 3.4;
    else
        dss.isProblem = true;
        dss.typeCode = 3.3;
    end
end
end
