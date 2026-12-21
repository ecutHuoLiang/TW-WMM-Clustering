function start_TW_WMM_App()
% START_TW_WMM_APP  Launch the interactive TW-WMM-Clustering MATLAB GUI (v1.0.0).
%
%   Terzaghi-Weighted Watson Mixture Model (TW-WMM) for bias-corrected
%   orientation clustering of outcrop joints and borehole fractures.
%
%   Features:
%     - Outcrop sampling (plane dip direction / dip) & Borehole sampling
%       (borehole trend / plunge) 3D Terzaghi bias weighting
%     - Riemannian manifold Gr(1,3) weighted Watson clustering + silhouette K-opt
%     - Dual-page 1x2 publication-grade English SCI visualization:
%         Page 1 (1x2): K-Optimization Curve + Clustered Schmidt Pole Scatter
%         Page 2 (1x2): Symmetric Rose Diagram + Pole Density Contours (KDE)
%     - 600 DPI PNG + vector SVG export locked to Springer/Nature/Elsevier sizes
%
%   Requirements:
%     MATLAB R2020a (9.8) or later. Zero commercial toolbox dependencies.
%
%   See also: setup_paths, TW_WMM_Clustering_GUI, run_demo_cli, run_unit_tests

    rootDir = setup_paths();
    if verLessThan('matlab', '9.8')
        warning('TW_WMM:OldMATLAB', ...
            'MATLAB R2020a (9.8) or later is recommended for full GUI support.');
    end
    TW_WMM_Clustering_GUI(rootDir);
end
