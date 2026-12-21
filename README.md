# TW-WMM-Clustering

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![MATLAB](https://img.shields.io/badge/MATLAB-R2020a%2B-orange.svg)](https://www.mathworks.com/)
<!-- Uncomment and replace with your actual Zenodo DOI badge after creating Release v1.0.0 -->
<!-- [![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25483253.svg)](https://doi.org/10.5281/zenodo.25483253) -->

**TW-WMM-Clustering (v1.0.0)** is an open-source MATLAB software package (interactive GUI + headless CLI) for **Terzaghi bias-corrected orientation clustering** of rock mass discontinuities from both **outcrops** and **boreholes** using a **weighted bipolar Watson mixture framework** on the $\mathrm{Gr}(1,3)$ Riemannian manifold.

[中文使用说明 (README_CN.md)](README_CN.md)

---

## Key Features

1. **Dual-Mode 3D Terzaghi Bias Correction (`functions/compute_terzaghi_weights.m`)**
   - **Outcrop Sampling:** Accounts for arbitrary outcrop plane orientation (dip direction $\alpha_w$, dip $\delta_w$) via $W_i = 1 / \max(\sin\gamma_i, \sin\gamma_{\min})$, where $\cos\gamma_i = |\mathbf{n}_i \cdot \mathbf{n}_w|$.
   - **Borehole Sampling:** Accounts for vertical or inclined boreholes (trend $\theta_{bh}$, plunge $\psi_{bh}$) via $W_i = 1 / \max(|\mathbf{n}_i \cdot \mathbf{u}_{bh}|, \sin\alpha_{\min})$, seamlessly eliminating steep-fracture blind-zone under-sampling.

2. **Riemannian Manifold Weighted Watson Clustering (`functions/clustering_watson_weighted.m`)**
   - Treats fracture poles as antipodally symmetric axial directions ($\pm\mathbf{n} \in \mathbb{R}P^2$), preventing artificial splitting of steep fractures across the stereonet perimeter.
   - Integrates **Watson-K-means++ weighted initialization**, **weighted structure-tensor principal-eigenvector updates**, **geodesic silhouette $K$-optimization** (`silhouette_watson.m`), and exact numerical **Watson $\kappa_W$ & Fisher $\kappa_F$** parameter estimation (`cluster_statistics_weighted.m`).

3. **Dual-Page 1×2 Interactive GUI & Top-SCI English Export (`gui/`, `functions/`)**
   - **Page 1 (1×2):** Optimal cluster selection curve (dual-axis WWCSS & Mean Silhouette) + Clustered Schmidt equal-area pole scatter (Lower/Upper hemisphere switchable).
   - **Page 2 (1×2):** Symmetric strike/dip-direction rose diagram (10° bins, silver-blue to deep-navy gradient) + 2D Gaussian KDE pole density contours (with zero-toolbox pure-MATLAB KDE fallback).
   - **Publication-Ready Export:** Locks exact physical journal dimensions — **17.4 × 6.8 cm** (*Springer Nature / RMRE / Acta Geotechnica*), **18.3 × 7.0 cm** (*Nature*), **19.0 × 7.2 cm** (*Elsevier*), and **8.4 × 6.0 cm** single-column — exporting both **600 DPI `.png`** and **vector `.svg`** plus Excel reports.

---

## Repository Structure

```text
TW-WMM-Clustering/
├── start_TW_WMM_App.m                   # Launch the interactive MATLAB GUI
├── setup_paths.m                        # Add all module directories to path
├── Fractures_clusters_WMM.m             # Standalone CLI script (relative paths)
├── data/
│   ├── demo_borehole_synthetic.xlsx     # Synthetic vertical borehole benchmark (N=180, K*=4)
│   └── demo_outcrop_synthetic.csv       # Synthetic outcrop benchmark (N=220, K*=4)
├── functions/                           # Core clustering, Terzaghi, KDE & SCI plotting kernels
├── gui/
│   └── TW_WMM_Clustering_GUI.m          # Dual-page 1x2 interactive MATLAB App
├── examples/
│   └── run_demo_cli.m                   # Headless benchmark reproducing both borehole & outcrop demos
└── tests/
    └── run_unit_tests.m                 # Automated unit & integration test suite
```

---

## Requirements

- **MATLAB R2020a (9.8) or later**.
- **No paid toolboxes are required.** If *Statistics and Machine Learning Toolbox* is installed, `compute_kde_2d.m` uses `ksdensity`; otherwise it automatically executes an identical pure-MATLAB vectorized Gaussian KDE routine.

---

## Quick Start

### Option A: Interactive GUI
Open MATLAB, navigate to `TW-WMM-Clustering/`, and run:
```matlab
start_TW_WMM_App
```
Select **Outcrop Sampling** or **Borehole Sampling**, set the outcrop plane or borehole orientation, load an `.xlsx`/`.csv` dataset (preloaded with `data/demo_borehole_synthetic.xlsx`), and click **Run** to inspect both 1×2 tabs and export 600 DPI PNG + vector SVG figures.

### Option B: Headless Reproducible Benchmark (CLI)
```matlab
run('examples/run_demo_cli.m')
```
Outputs (English SCI 1×2 `.png` + `.svg` figures and Excel tables for both borehole and outcrop benchmarks) are saved to `examples/output/`.

### Option C: Verify Installation (Unit Tests)
```matlab
setup_paths();
run_unit_tests
```

---

## Data & Privacy Notice

All datasets included in `data/` (`demo_borehole_synthetic.xlsx` and `demo_outcrop_synthetic.csv`) are **synthetically generated 3D bipolar Watson benchmarks** created solely for software verification and reproducible demonstration. No proprietary or site-sensitive geological survey data are included.

---

## Funding Acknowledgment

Financial support was provided by the **National Natural Science Foundation of China (NSFC)**, Grant No. **42272321**.

---

## Citation

If you use **TW-WMM-Clustering** in your research, please cite it via `CITATION.cff` or the BibTeX entry below (update the DOI after Zenodo archiving):

```bibtex
@software{huo_2026_twwmm,
  author       = {Huo, Liang and {TW-WMM Contributors}},
  title        = {{TW-WMM-Clustering: Terzaghi-Weighted Watson Mixture Model Software for Rock Mass Discontinuity Orientation Clustering (MATLAB)}},
  version      = {1.0.0},
  year         = {2026},
  publisher    = {Zenodo},
  doi          = {10.5281/zenodo.25483253},
  url          = {https://github.com/ecutHuoLiang/TW-WMM-Clustering}
}
```

## License

Released under the [MIT License](LICENSE).
