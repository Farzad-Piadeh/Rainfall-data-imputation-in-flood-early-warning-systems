clear; clc; close all;

rng(42);

% -------------------------------------------------------------------------
% DEMO DATA
% -------------------------------------------------------------------------
data = generate_synthetic_demo_data();

% data.mainRain:        Nx1 main station rainfall
% data.benchmarkRain:   NxM benchmark rainfall
% data.windSpeed:       NxM wind speed for each benchmark
% data.windDir:         NxM wind direction for each benchmark (deg)
% data.time:            Nx1 datetime
% data.mainCoord:       1x2 [lat lon]
% data.benchmarkCoord:  Mx2 [lat lon]

cfg = default_config();

% -------------------------------------------------------------------------
% TRAIN EVENT CLASSIFIER (STEP 2)
% -------------------------------------------------------------------------
fprintf('Training wet/dry stacked ensemble...\n');
model = train_event_classifier(data, cfg);

% -------------------------------------------------------------------------
% RUN REAL-TIME FRAMEWORK
% -------------------------------------------------------------------------
fprintf('Running real-time detection + imputation...\n');
out = run_framework(data, model, cfg);

% -------------------------------------------------------------------------
% SUMMARY
% -------------------------------------------------------------------------
fprintf('\nDone.\n');
fprintf('Total timesteps: %d\n', numel(data.mainRain));
fprintf('Detected problematic points: %d\n', sum(out.isProblem));
fprintf('Imputed points: %d\n', sum(out.isImputed));

rmse = sqrt(mean((out.mainRainFilled - data.mainRainTrue).^2, 'omitnan'));
fprintf('RMSE against latent truth (demo only): %.4f mm\n', rmse);

figure;
tiledlayout(2,1);

nexttile;
plot(data.time, data.mainRainTrue, 'k-', 'DisplayName', 'True main rain'); hold on;
plot(data.time, data.mainRain, 'r.', 'DisplayName', 'Observed main rain');
plot(data.time, out.mainRainFilled, 'b-', 'LineWidth', 1.2, 'DisplayName', 'Filled main rain');
legend('Location','best');
xlabel('Time'); ylabel('Rainfall');
title('Observed vs filled rainfall');

nexttile;
stairs(data.time, out.typeCode, 'LineWidth', 1.2);
xlabel('Time'); ylabel('Type code');
title('Detected type code');

disp('Type code legend:');
disp(cfg.typeLegend(:));
