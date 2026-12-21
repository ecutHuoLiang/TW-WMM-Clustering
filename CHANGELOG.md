# Changelog

All notable changes to **TW-WMM-Clustering** will be documented in this file.

## [1.0.0] - 2026-12-21

### Added
- **3D Terzaghi sampling-bias correction** (`functions/compute_terzaghi_weights.m`) supporting both **Outcrop Sampling** (outcrop plane dip direction / dip) and **Borehole Sampling** (borehole trend / plunge, including vertical and inclined boreholes) with configurable blind-zone cutoff angles.
- **Interactive MATLAB GUI** (`gui/TW_WMM_Clustering_GUI.m`) with dual-page 1x2 visualization:
  - Page 1 (1x2): K-Optimization curve (WWCSS & Mean Silhouette) + Clustered Schmidt equal-area pole scatter.
  - Page 2 (1x2): Symmetric strike/dip-direction rose diagram + 2D Gaussian KDE pole density contours.
- **Zero-toolbox pure-MATLAB 2D KDE fallback** (`functions/compute_kde_2d.m`) when Statistics and Machine Learning Toolbox is unavailable.
- **Top-SCI English publication exporter** (`functions/export_sci_figure.m`) with exact physical column presets (Springer Nature 17.4 cm, Nature 18.3 cm, Elsevier 19.0 cm; single-column 8.4 cm) outputting 600 DPI `.png` and vector `.svg`.
- **Synthetic benchmark datasets** (`data/demo_borehole_synthetic.xlsx`, `data/demo_outcrop_synthetic.csv`), headless CLI benchmark (`examples/run_demo_cli.m`), and automated test suite (`tests/run_unit_tests.m`).
- Complete open-source repository metadata (`LICENSE`, `CITATION.cff`, `.zenodo.json`, `README.md`, `README_CN.md`, `.gitignore`, `CONTRIBUTING.md`).
