%% RUN_DEMO_CLI  Reproducible headless benchmark for TW-WMM-Clustering v1.0.0.
%
%  Executes two complete synthetic benchmarks without requiring the GUI or
%  any commercial MATLAB toolboxes:
%    Case A: Vertical borehole sampling (data/demo_borehole_synthetic.xlsx)
%    Case B: Horizontal outcrop sampling (data/demo_outcrop_synthetic.csv)
%
%  Exports 600 DPI PNG + vector SVG double-column 1x2 figures (17.4 x 6.8 cm)
%  and Excel statistical reports into examples/output/.
%
%  Usage:
%    >> run('examples/run_demo_cli.m')

clear; clc; close all;
scriptDir = fileparts(mfilename('fullpath'));
rootDir   = fileparts(scriptDir);
addpath(rootDir);
setup_paths();

outBase = fullfile(scriptDir, 'output');
if ~isfolder(outBase), mkdir(outBase); end

colors = [0.1216, 0.4706, 0.7059; 0.8902, 0.1020, 0.1098; 0.9922, 0.7490, 0.0000; ...
          0.3294, 0.6863, 0.2784; 0.5019, 0.4000, 0.8000; 0.8500, 0.3725, 0.0078; ...
          0.4588, 0.4588, 0.4588; 0.0000, 0.6000, 0.7000];

fprintf('=================================================================\n');
fprintf('  TW-WMM-Clustering v1.0.0 — Reproducible Synthetic Benchmarks\n');
fprintf('=================================================================\n');

cases = { ...
    struct('tag', 'borehole_demo', 'file', 'demo_borehole_synthetic.xlsx', ...
           'mode', 'borehole', 'p1', 0.0, 'p2', 90.0, 'cutoff', 10.0, 'src', 2), ...
    struct('tag', 'outcrop_demo',  'file', 'demo_outcrop_synthetic.csv', ...
           'mode', 'outcrop',  'p1', 0.0, 'p2',  0.0, 'cutoff', 15.0, 'src', 1)};

for c = 1:numel(cases)
    cs = cases{c};
    caseOut = fullfile(outBase, cs.tag);
    if ~isfolder(caseOut), mkdir(caseOut); end

    fprintf('\n--- Running Case %d: %s (%s) ---\n', c, cs.tag, cs.mode);
    rng(2026);
    [dd, dp, meta] = load_orientation_data(fullfile(rootDir, 'data', cs.file));
    Poles = [sin(deg2rad(dp)) .* sin(deg2rad(dd)), ...
             sin(deg2rad(dp)) .* cos(deg2rad(dd)), ...
             cos(deg2rad(dp))];
    Source = cs.src * ones(size(Poles, 1), 1);

    [Weights, ~, wInfo] = compute_terzaghi_weights(Poles, cs.mode, cs.p1, cs.p2, cs.cutoff, false);
    fprintf('  Loaded N=%d | %s | W=[%.2f, %.2f], capped=%d\n', ...
        meta.nValid, wInfo.mode_desc, wInfo.w_min, wInfo.w_max, wInfo.n_capped);

    K_range = 2:8;
    [best_k, best_idx, best_cen_vec, K_eval] = clustering_watson_weighted( ...
        Poles, Weights, K_range, 30, 100, caseOut);

    [T_clusters, ~, best_labels, best_centroids] = cluster_statistics_weighted( ...
        Poles, Weights, Source, dd, dp, best_idx, best_cen_vec, caseOut);
    disp(T_clusters(:, {'Cluster_ID', 'Centroid_DipDir', 'Centroid_Dip', 'Watson_Kappa', 'Raw_Pct', 'Weighted_Pct'}));

    f1 = plot_combined_1x2(K_range, K_eval, best_k, dd, dp, best_labels, Source, ...
        best_centroids, colors, 'lower', caseOut, [cs.tag, '_Cluster_1x2_SCI'], [17.4, 6.8]);
    close(f1);

    f2 = plot_rose_density_1x2(dd, dp, 'strike', 'lower', 0.07, ...
        caseOut, [cs.tag, '_Rose_Density_1x2_SCI'], [17.4, 6.8]);
    close(f2);
end

fprintf('\n[Done] All benchmark outputs saved to: %s\n', outBase);
