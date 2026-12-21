%% Terzaghi-Weighted Watson Mixture Clustering (TW-WMM v1.0.0) — CLI Script
% Reproducible command-line workflow using relative paths and synthetic benchmark
% data. Exports publication-grade English SCI figures (600 DPI PNG + vector SVG)
% and Excel cluster statistics reports to results/.
clear; clc; close all;

%% === 0. Relative Path Configuration =====================
rootDir     = fileparts(mfilename('fullpath'));
addpath(rootDir);
setup_paths();
pathData    = fullfile(rootDir, 'data');
pathResults = fullfile(rootDir, 'results');
if ~exist(pathResults, 'dir'), mkdir(pathResults); end

%% === 1. Sampling Mode & SCI Figure Settings =====================
sampling_mode = 'borehole';                    % 'borehole' or 'outcrop'
fileName      = 'demo_borehole_synthetic.xlsx';
filePath      = fullfile(pathData, fileName);

% Outcrop plane orientation (used when sampling_mode = 'outcrop')
outcrop_dip_dir = 0.0;                         % Outcrop plane dip direction (deg)
outcrop_dip     = 0.0;                         % Outcrop plane dip angle (deg)

% Borehole orientation (used when sampling_mode = 'borehole')
bh_trend        = 0.0;                         % Borehole trend (deg)
bh_plunge       = 90.0;                        % Borehole plunge (deg; 90 = vertical)

% Terzaghi blind-zone cutoff & SCI export specs
min_cutoff_angle = 10.0;                       % 10 deg for borehole, 15 deg for outcrop
rose_mode        = 'strike';                   % 'strike' (DipDir - 90) or 'dipdir'
proj_mode        = 'lower';                    % 'lower' or 'upper' hemisphere
kde_bandwidth    = 0.07;                       % 2D Gaussian KDE bandwidth
double_col_cm    = [17.4, 6.8];                % Springer Nature / RMRE double-column (cm)

% Clustering parameters
K_range    = 2:10;
Replicates = 30;
MaxIter    = 100;
rng(2026);

colors = [0.1216, 0.4706, 0.7059; 0.8902, 0.1020, 0.1098; 0.9922, 0.7490, 0.0000; ...
          0.3294, 0.6863, 0.2784; 0.5019, 0.4000, 0.8000; 0.8500, 0.3725, 0.0078; ...
          0.4588, 0.4588, 0.4588; 0.0000, 0.6000, 0.7000; 0.8000, 0.4745, 0.6549; ...
          0.6510, 0.3373, 0.1569];

%% === 2. Load Orientation Data & Compute Terzaghi Weights =====================
[dip_dir, dip, dataMeta] = load_orientation_data(filePath);
fprintf('Loaded: %s | N = %d (DipDir=Col %d, Dip=Col %d)\n', ...
    fileName, dataMeta.nValid, dataMeta.colDipDir, dataMeta.colDip);

% Convert (DipDir, Dip) to ENU upper-hemisphere unit pole vectors
l = sin(deg2rad(dip)) .* sin(deg2rad(dip_dir));
m = sin(deg2rad(dip)) .* cos(deg2rad(dip_dir));
n = cos(deg2rad(dip));
Poles = [l, m, n];

if strcmpi(sampling_mode, 'outcrop')
    Source = ones(size(Poles, 1), 1);
    [Weights, ~, wInfo] = compute_terzaghi_weights(Poles, 'outcrop', ...
        outcrop_dip_dir, outcrop_dip, min_cutoff_angle, false);
else
    Source = 2 * ones(size(Poles, 1), 1);
    [Weights, ~, wInfo] = compute_terzaghi_weights(Poles, 'borehole', ...
        bh_trend, bh_plunge, min_cutoff_angle, false);
end
fprintf('Terzaghi correction [%s] | cutoff=%.1f deg | capped=%d | W=[%.2f, %.2f]\n', ...
    wInfo.mode_desc, wInfo.min_angle_deg, wInfo.n_capped, wInfo.w_min, wInfo.w_max);

%% === 3. Weighted Watson Clustering & Statistics Export =====================
[best_k, best_idx, best_centroids_vec, K_eval] = clustering_watson_weighted( ...
    Poles, Weights, K_range, Replicates, MaxIter, pathResults);

[T_clusters, T_fractures, best_labels, best_centroids] = cluster_statistics_weighted( ...
    Poles, Weights, Source, dip_dir, dip, best_idx, best_centroids_vec, pathResults);
disp(T_clusters);

%% === 4. Export Publication-Grade English SCI Figures (600 DPI PNG + SVG) =====================
plot_combined_1x2(K_range, K_eval, best_k, dip_dir, dip, best_labels, Source, ...
    best_centroids, colors, proj_mode, pathResults, 'TW_WMM_Cluster_1x2_SCI', double_col_cm);

plot_rose_density_1x2(dip_dir, dip, rose_mode, proj_mode, kde_bandwidth, ...
    pathResults, 'TW_WMM_Rose_Density_1x2_SCI', double_col_cm);

plot_k_optimization(K_range, K_eval, best_k, colors, pathResults, 'K_Optimization_SingleCol_SCI');
if strcmpi(proj_mode, 'upper')
    plot_schmidt_scatter_up(dip_dir, dip, best_labels, Source, best_centroids, colors, ...
        pathResults, 'Schmidt_Scatter_UpperHemi_SCI');
else
    plot_schmidt_scatter1(dip_dir, dip, best_labels, Source, best_centroids, colors, ...
        pathResults, 'Schmidt_Scatter_LowerHemi_SCI');
end
if strcmpi(rose_mode, 'strike')
    plot_rose_Strike(mod(dip_dir - 90, 180), pathResults, 'Rose_Strike_SingleCol_SCI');
else
    plot_rose_Strike(dip_dir, pathResults, 'Rose_DipDir_SingleCol_SCI');
end
plot_schmidt_density_contour(dip_dir, dip, pathResults, 'Schmidt_Density_SingleCol_SCI', proj_mode, kde_bandwidth);

disp(['All SCI figures (.png + .svg) and Excel reports saved to: ', pathResults]);
