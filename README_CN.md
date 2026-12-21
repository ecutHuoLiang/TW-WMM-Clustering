# TW-WMM-Clustering（中文使用说明）

**TW-WMM-Clustering (v1.0.0)** 是一款基于 MATLAB 开发的开源**三维太沙基（Terzaghi）校正混合 Watson 产状聚类分析与顶刊 SCI 出图软件**，适用于岩体露头节理与钻孔裂隙的偏差取样校正、黎曼流形优势组聚类、统计特征反演及出版级可视化。

---

## 一、核心功能特点

1. **露头 / 钻孔双模式三维太沙基偏差校正（`functions/compute_terzaghi_weights.m`）**
   - **露头取样：** 输入露头面倾向/倾角，自动计算裂隙与采样面锐二面角正弦 $\sin\gamma_i$ 及盲区截断权重。
   - **钻孔取样：** 输入钻孔方位角（Trend）与倾伏角（Plunge，竖直孔为 90°），精准修正竖直孔及任意斜孔的陡倾裂隙低估偏差。
2. **Gr(1,3) 黎曼流形带权重混合 Watson 聚类（`functions/clustering_watson_weighted.m`）**
   - 天然适配轴向无向极点数据（$\pm\mathbf{n}$ 等价），避免陡倾节理跨赤道分裂。
   - 内置 Watson-K-means++ 加权初始化、加权结构张量特征值质心更新、测地线轮廓系数最优 $K$ 寻优及高精度 Watson $\kappa_W$ / Fisher $\kappa_F$ 集中度计算。
3. **双页面 1×2 交互界面与全英文顶刊 SCI 出图（`gui/`、`functions/`）**
   - **页面 1（1×2）：** 左图 = 聚类数寻优曲线（WWCSS + 平均轮廓系数），右图 = Schmidt 聚类散点投影图（支持下半球/上半球切换）。
   - **页面 2（1×2）：** 左图 = 对称玫瑰花瓣图（支持走向/倾向切换），右图 = 极点等密度图（自动兼容无 Statistics 工具箱的纯 MATLAB 二维高斯 KDE）。
   - **顶刊出图规范：** 全英文 Arial 注释，支持 **17.4×6.8 cm**（Springer/RMRE）、**18.3×7.0 cm**（Nature）、**19.0×7.2 cm**（Elsevier）双栏与 **8.4×6.0 cm** 单栏精确物理尺寸，统一导出 **600 DPI `.png`** 与 **矢量 `.svg`**。

---

## 二、快速上手

### 环境要求
- MATLAB **R2020a (9.8) 及以上版本**；**无需任何付费商业工具箱**。

### 1. 启动图形界面小软件
```matlab
start_TW_WMM_App
```

### 2. 运行无界面合成算例演示（同时运行钻孔 + 露头算例）
```matlab
run('examples/run_demo_cli.m')
```

### 3. 运行 5 项自动化单元测试
```matlab
setup_paths();
run_unit_tests
```

---

## 三、数据脱敏说明与基金致谢

* 本仓库 `data/` 目录附带的 `demo_borehole_synthetic.xlsx` 与 `demo_outcrop_synthetic.csv` 均为**合成演示算例数据**，不包含任何实际工程场址涉密坐标或未公开钻孔编录资料。
* 本软件研究工作受**国家自然科学基金面上项目**资助（项目批准号：**42272321**）。
