function results = run_unit_tests()
% RUN_UNIT_TESTS  Automated verification suite for TW-WMM-Clustering v1.0.0.
%
%   results = run_unit_tests() validates Terzaghi weighting, orientation file
%   loading, weighted Watson clustering, statistical inversion, 2D KDE, and
%   PNG+SVG figure export without requiring any commercial MATLAB toolboxes.

    testDir = fileparts(mfilename('fullpath'));
    rootDir = fileparts(testDir);
    addpath(rootDir);
    setup_paths();

    passed = 0; failed = 0;
    fprintf('Running TW-WMM-Clustering v1.0.0 automated unit tests...\n');

    % Test 1: 3D Terzaghi weighting (vertical borehole + horizontal outcrop + blind-zone cap)
    try
        dip_test = [30; 60; 85];
        dd_test  = [90; 180; 270];
        P = [sin(deg2rad(dip_test)).*sin(deg2rad(dd_test)), ...
             sin(deg2rad(dip_test)).*cos(deg2rad(dd_test)), ...
             cos(deg2rad(dip_test))];
        [W_bh, ~, info_bh] = compute_terzaghi_weights(P, 'borehole', 0, 90, 10, false);
        assert(abs(W_bh(1) - 1/cosd(30)) < 1e-10, 'Vertical borehole weight at 30 deg failed.');
        assert(abs(W_bh(3) - 1/sind(10)) < 1e-10 && info_bh.n_capped == 1, 'Borehole blind-zone cap failed.');

        [W_out, ~, ~] = compute_terzaghi_weights(P, 'outcrop', 0, 0, 15, false);
        assert(abs(W_out(1) - 1/sind(30)) < 1e-10, 'Horizontal outcrop weight at 30 deg failed.');
        assert(abs(W_out(2) - 1/sind(60)) < 1e-10, 'Horizontal outcrop weight at 60 deg failed.');
        fprintf('  [PASS] Test 1: 3D Terzaghi weighting (borehole & outcrop + blind-zone cap)\n');
        passed = passed + 1;
    catch ME
        fprintf('  [FAIL] Test 1: %s\n', ME.message);
        failed = failed + 1;
    end

    % Test 2: Smart data loader on both synthetic Excel & CSV demos
    try
        [dd1, dp1, m1] = load_orientation_data(fullfile(rootDir, 'data', 'demo_borehole_synthetic.xlsx'));
        assert(m1.nValid == 180 && numel(dd1) == 180 && all(dp1 >= 0 & dp1 <= 90), 'Borehole xlsx load failed.');
        [dd2, dp2, m2] = load_orientation_data(fullfile(rootDir, 'data', 'demo_outcrop_synthetic.csv'));
        assert(m2.nValid == 220 && numel(dd2) == 220 && all(dp2 >= 0 & dp2 <= 90), 'Outcrop csv load failed.');
        fprintf('  [PASS] Test 2: Smart Excel/CSV orientation loader (N_bh=%d, N_out=%d)\n', m1.nValid, m2.nValid);
        passed = passed + 1;
    catch ME
        fprintf('  [FAIL] Test 2: %s\n', ME.message);
        failed = failed + 1;
    end

    % Test 3: Weighted Watson clustering recovers ground-truth K* = 4 on synthetic borehole
    try
        rng(2026);
        [dd, dp] = load_orientation_data(fullfile(rootDir, 'data', 'demo_borehole_synthetic.xlsx'));
        P = [sin(deg2rad(dp)).*sin(deg2rad(dd)), sin(deg2rad(dp)).*cos(deg2rad(dd)), cos(deg2rad(dp))];
        W = compute_terzaghi_weights(P, 'borehole', 0, 90, 10, false);
        [best_k, best_lab, best_cen, K_eval] = clustering_watson_weighted(P, W, 2:6, 20, 80, '');
        assert(best_k == 4 && max(K_eval(:, 2)) > 0.55, ...
            sprintf('Expected K*=4 with sil>0.55, got K*=%d (sil=%.3f)', best_k, max(K_eval(:,2))));
        [Tc, Tf] = cluster_statistics_weighted(P, W, 2*ones(numel(dd),1), dd, dp, best_lab, best_cen, '');
        assert(height(Tc) == 4 && height(Tf) == numel(dd) && abs(sum(Tc.Weighted_Pct) - 1.0) < 1e-6, ...
            'Cluster statistics table consistency failed.');
        fprintf('  [PASS] Test 3: Weighted Watson clustering & stats (K*=%d, sil=%.4f)\n', best_k, max(K_eval(:,2)));
        passed = passed + 1;
    catch ME
        fprintf('  [FAIL] Test 3: %s\n', ME.message);
        failed = failed + 1;
    end

    % Test 4: 2D Gaussian KDE normalized output check
    try
        X = [0.2; 0.22; -0.3; -0.28];
        Y = [0.1; 0.12; -0.4; -0.38];
        d_pct = compute_kde_2d(X, Y, [0.21; 0.0; -0.29], [0.11; 0.0; -0.39], 0.08);
        assert(abs(max(d_pct) - 100.0) < 1e-6 && d_pct(2) < d_pct(1), 'KDE density peak check failed.');
        fprintf('  [PASS] Test 4: 2D Gaussian KDE normalization & peak detection\n');
        passed = passed + 1;
    catch ME
        fprintf('  [FAIL] Test 4: %s\n', ME.message);
        failed = failed + 1;
    end

    % Test 5: Publication-grade PNG + SVG export check
    try
        tmpDir = fullfile(tempdir, 'tw_wmm_test_export');
        if ~isfolder(tmpDir), mkdir(tmpDir); end
        [dd, dp] = load_orientation_data(fullfile(rootDir, 'data', 'demo_outcrop_synthetic.csv'));
        f = plot_rose_density_1x2(dd, dp, 'strike', 'lower', 0.07, tmpDir, 'test_sci_1x2', [17.4, 6.8]);
        close(f);
        p_png = fullfile(tmpDir, 'test_sci_1x2.png');
        p_svg = fullfile(tmpDir, 'test_sci_1x2.svg');
        assert(isfile(p_png) && isfile(p_svg), 'PNG or SVG file not generated.');
        delete(p_png); delete(p_svg); rmdir(tmpDir);
        fprintf('  [PASS] Test 5: Dual-format SCI export (600 DPI PNG + vector SVG)\n');
        passed = passed + 1;
    catch ME
        fprintf('  [FAIL] Test 5: %s\n', ME.message);
        failed = failed + 1;
    end

    fprintf('=================================================================\n');
    fprintf('  Summary: %d passed, %d failed\n', passed, failed);
    fprintf('=================================================================\n');
    results = struct('passed', passed, 'failed', failed);
end
