function TW_WMM_Clustering_GUI(rootDir)
% TW_WMM_CLUSTERING_GUI  基于太沙基校正的混合 Watson 产状聚类分析软件 (TW-WMM v1.0.0)
%
% v3.0 顶刊 SCI 出版级升级：
%   1. 所有图形注释（坐标轴标签、标题、图例、色标、投影标注）全面采用规范英文 + Arial 字体
%   2. 内置顶尖 SCI 期刊标准物理尺寸预设：
%      - Springer Nature / RMRE / Acta Geotechnica: 双栏 17.4 × 6.8 cm（单栏 8.4 × 6.0 cm）
%      - Nature / Science:                          双栏 18.3 × 7.0 cm
%      - Elsevier (IJRMMS / Eng. Geol.):            双栏 19.0 × 7.2 cm
%   3. 全部图件统一导出为高分辨率 PNG (600 DPI) 与矢量 SVG 两种格式

    if nargin < 1 || isempty(rootDir)
        rootDir = fileparts(fileparts(mfilename('fullpath')));
    end
    defaultDataDir   = fullfile(rootDir, 'data');
    defaultResultDir = fullfile(rootDir, 'results');

    sciColors = [ ...
        0.1216, 0.4706, 0.7059; ...
        0.8902, 0.1020, 0.1098; ...
        0.9922, 0.7490, 0.0000; ...
        0.3294, 0.6863, 0.2784; ...
        0.5019, 0.4000, 0.8000; ...
        0.8500, 0.3725, 0.0078; ...
        0.4588, 0.4588, 0.4588; ...
        0.0000, 0.6000, 0.7000; ...
        0.8000, 0.4745, 0.6549; ...
        0.6510, 0.3373, 0.1569; ...
        0.2000, 0.6275, 0.1725; ...
        0.4157, 0.2392, 0.6039];

    state = struct( ...
        'mode',           'borehole', ...
        'filePath',       '', ...
        'dip_dir',        [], ...
        'dip',            [], ...
        'dataMeta',       [], ...
        'Poles',          [], ...
        'Weights',        [], ...
        'Source',         [], ...
        'wInfo',          [], ...
        'K_range',        2:10, ...
        'K_eval',         [], ...
        'best_k',         0, ...
        'best_labels',    [], ...
        'best_centroids', [], ...
        'T_clusters',     [], ...
        'T_fractures',    []);

    %% ==================== 1. 构建主窗口与左右分栏布局 ====================
    fig = uifigure('Name', '太沙基校正混合 Watson 产状聚类分析软件 (TW-WMM v1.0.0 · SCI 英文出图版)', ...
        'Position', [70, 50, 1390, 790], 'Color', [0.96, 0.97, 0.98]);

    rootGrid = uigridlayout(fig, [1, 2]);
    rootGrid.ColumnWidth   = {360, '1x'};
    rootGrid.Padding       = [10, 10, 10, 10];
    rootGrid.ColumnSpacing = 10;

    %% ==================== 2. 左侧参数控制面板 ====================
    leftPanel = uipanel(rootGrid, 'Title', '参数配置与 SCI 出图控制', ...
        'FontWeight', 'bold', 'FontSize', 12, 'BackgroundColor', 'w');
    gL = uigridlayout(leftPanel, [17, 2]);
    gL.RowHeight = {20, 32, 20, 24, 24, 20, 24, 24, 20, 30, 24, 24, 24, 24, 24, 34, '1x'};
    gL.ColumnWidth = {138, '1x'};
    gL.Padding     = [10, 8, 10, 8];
    gL.RowSpacing  = 5;

    % --- [1] 取样模式切换按钮：露头取样 / 钻孔取样 ---
    lblMode = uilabel(gL, 'Text', '1. 选择取样方式（太沙基偏差校正）', ...
        'FontWeight', 'bold', 'FontColor', [0.11, 0.21, 0.36]);
    lblMode.Layout.Row = 1; lblMode.Layout.Column = [1, 2];

    btnOutcrop = uibutton(gL, 'push', 'Text', '露头取样', ...
        'FontWeight', 'bold', 'FontSize', 12, ...
        'ButtonPushedFcn', @(~,~) setSamplingMode('outcrop'));
    btnOutcrop.Layout.Row = 2; btnOutcrop.Layout.Column = 1;

    btnBorehole = uibutton(gL, 'push', 'Text', '钻孔取样', ...
        'FontWeight', 'bold', 'FontSize', 12, ...
        'ButtonPushedFcn', @(~,~) setSamplingMode('borehole'));
    btnBorehole.Layout.Row = 2; btnBorehole.Layout.Column = 2;

    % --- [2] 露头面产状输入 ---
    lblOut = uilabel(gL, 'Text', '2. 露头面产状（露头取样生效）', ...
        'FontWeight', 'bold', 'FontColor', [0.11, 0.21, 0.36]);
    lblOut.Layout.Row = 3; lblOut.Layout.Column = [1, 2];

    lblOutDD = uilabel(gL, 'Text', '露头面倾向 (°):');
    lblOutDD.Layout.Row = 4; lblOutDD.Layout.Column = 1;
    edOutDD = uieditfield(gL, 'numeric', 'Value', 0, 'Limits', [0, 360], ...
        'Tooltip', '露头测量面的倾向（0°~360°），水平露头填 0');
    edOutDD.Layout.Row = 4; edOutDD.Layout.Column = 2;

    lblOutDip = uilabel(gL, 'Text', '露头面倾角 (°):');
    lblOutDip.Layout.Row = 5; lblOutDip.Layout.Column = 1;
    edOutDip = uieditfield(gL, 'numeric', 'Value', 0, 'Limits', [0, 90], ...
        'Tooltip', '露头测量面的倾角（0°~90°），水平露头填 0，直立边坡填 90');
    edOutDip.Layout.Row = 5; edOutDip.Layout.Column = 2;

    % --- [3] 钻孔方位输入 ---
    lblBH = uilabel(gL, 'Text', '3. 钻孔方位（钻孔取样生效）', ...
        'FontWeight', 'bold', 'FontColor', [0.11, 0.21, 0.36]);
    lblBH.Layout.Row = 6; lblBH.Layout.Column = [1, 2];

    lblBHTrend = uilabel(gL, 'Text', '钻孔方位角 Trend (°):');
    lblBHTrend.Layout.Row = 7; lblBHTrend.Layout.Column = 1;
    edBHTrend = uieditfield(gL, 'numeric', 'Value', 0, 'Limits', [0, 360], ...
        'Tooltip', '钻孔倾伏方向的方位角（0°~360°），竖直钻孔填 0');
    edBHTrend.Layout.Row = 7; edBHTrend.Layout.Column = 2;

    lblBHPlunge = uilabel(gL, 'Text', '钻孔倾伏角 Plunge (°):');
    lblBHPlunge.Layout.Row = 8; lblBHPlunge.Layout.Column = 1;
    edBHPlunge = uieditfield(gL, 'numeric', 'Value', 90, 'Limits', [0, 90], ...
        'Tooltip', '钻孔轴线向下倾伏角（0°~90°），竖直钻孔填 90，水平孔填 0');
    edBHPlunge.Layout.Row = 8; edBHPlunge.Layout.Column = 2;

    % --- [4] 选择产状数据 ---
    lblData = uilabel(gL, 'Text', '4. 产状数据与 SCI 出图配置', ...
        'FontWeight', 'bold', 'FontColor', [0.11, 0.21, 0.36]);
    lblData.Layout.Row = 9; lblData.Layout.Column = [1, 2];

    btnSelectData = uibutton(gL, 'push', 'Text', '选择产状数据 (.xlsx / .csv)', ...
        'FontWeight', 'bold', 'FontSize', 11.5, ...
        'BackgroundColor', [0.16, 0.38, 0.62], 'FontColor', 'w', ...
        'ButtonPushedFcn', @onSelectData);
    btnSelectData.Layout.Row = 10; btnSelectData.Layout.Column = [1, 2];

    lblCols = uilabel(gL, 'Text', '倾向列 / 倾角列:');
    lblCols.Layout.Row = 11; lblCols.Layout.Column = 1;
    pCols = uigridlayout(gL, [1, 2], 'Padding', [0 0 0 0], 'ColumnSpacing', 6);
    pCols.Layout.Row = 11; pCols.Layout.Column = 2;
    edColDD  = uieditfield(pCols, 'numeric', 'Value', 2, 'Limits', [1, 50], ...
        'RoundFractionalValues', 'on', 'Tooltip', '倾向数据所在列号', ...
        'ValueChangedFcn', @onColChanged);
    edColDip = uieditfield(pCols, 'numeric', 'Value', 3, 'Limits', [1, 50], ...
        'RoundFractionalValues', 'on', 'Tooltip', '倾角数据所在列号', ...
        'ValueChangedFcn', @onColChanged);

    % --- [5] 聚类参数 ---
    lblK = uilabel(gL, 'Text', '聚类 K 范围 / 重复数:');
    lblK.Layout.Row = 12; lblK.Layout.Column = 1;
    pK = uigridlayout(gL, [1, 3], 'Padding', [0 0 0 0], 'ColumnSpacing', 4);
    pK.Layout.Row = 12; pK.Layout.Column = 2;
    edKmin = uieditfield(pK, 'numeric', 'Value', 2,  'Limits', [2, 11], 'RoundFractionalValues', 'on', 'Tooltip', '最小 K');
    edKmax = uieditfield(pK, 'numeric', 'Value', 10, 'Limits', [2, 12], 'RoundFractionalValues', 'on', 'Tooltip', '最大 K');
    edReps = uieditfield(pK, 'numeric', 'Value', 30, 'Limits', [5, 200], 'RoundFractionalValues', 'on', 'Tooltip', '重复初始化次数');

    lblCut = uilabel(gL, 'Text', '盲区截断角(°) / 半球:');
    lblCut.Layout.Row = 13; lblCut.Layout.Column = 1;
    pCut = uigridlayout(gL, [1, 2], 'Padding', [0 0 0 0], 'ColumnSpacing', 4);
    pCut.Layout.Row = 13; pCut.Layout.Column = 2;
    edMinAng = uieditfield(pCut, 'numeric', 'Value', 10, 'Limits', [1, 45], 'Tooltip', '太沙基最小截断角 (°)');
    ddHemi   = uidropdown(pCut, 'Items', {'下半球 (Lower)', '上半球 (Upper)'}, ...
        'ItemsData', {'lower', 'upper'}, 'Value', 'lower', ...
        'ValueChangedFcn', @onDisplayParamChanged);

    % --- [6] 玫瑰图基准与极点密度带宽 ---
    lblPage2 = uilabel(gL, 'Text', '玫瑰基准 / 密度带宽:');
    lblPage2.Layout.Row = 14; lblPage2.Layout.Column = 1;
    pRoseCfg = uigridlayout(gL, [1, 2], 'Padding', [0 0 0 0], 'ColumnSpacing', 4);
    pRoseCfg.Layout.Row = 14; pRoseCfg.Layout.Column = 2;
    ddRoseMode = uidropdown(pRoseCfg, 'Items', {'Strike (DD-90°)', 'Dip Direction'}, ...
        'ItemsData', {'strike', 'dipdir'}, 'Value', 'strike', ...
        'Tooltip', '玫瑰花瓣图方位统计基准', ...
        'ValueChangedFcn', @(~,~) refreshRoseDensityPlots());
    edBW = uieditfield(pRoseCfg, 'numeric', 'Value', 0.07, 'Limits', [0.02, 0.30], ...
        'Tooltip', '极点等密度图高斯 KDE 核带宽 (默认 0.07)', ...
        'ValueChangedFcn', @(~,~) refreshRoseDensityPlots());

    % --- [7] 顶刊 SCI 双栏尺寸规范预设 ---
    lblSciSize = uilabel(gL, 'Text', 'SCI 1×2 出图尺寸:');
    lblSciSize.Layout.Row = 15; lblSciSize.Layout.Column = 1;
    ddSciSize = uidropdown(gL, ...
        'Items', {'17.4×6.8 cm (Springer/RMRE)', '18.3×7.0 cm (Nature)', '19.0×7.2 cm (Elsevier)'}, ...
        'ItemsData', {'springer', 'nature', 'elsevier'}, 'Value', 'springer', ...
        'Tooltip', '按顶尖 SCI 期刊双栏版心严格锁定导出图物理尺寸（600 DPI PNG + 矢量 SVG）');
    ddSciSize.Layout.Row = 15; ddSciSize.Layout.Column = 2;

    % --- [8] 核心执行按钮 ---
    btnRun = uibutton(gL, 'push', 'Text', '▶ 开始太沙基校正与 Watson 聚类', ...
        'FontWeight', 'bold', 'FontSize', 12.5, ...
        'BackgroundColor', [0.11, 0.48, 0.34], 'FontColor', 'w', ...
        'ButtonPushedFcn', @onRunClustering);
    btnRun.Layout.Row = 16; btnRun.Layout.Column = [1, 2];

    % 底部导出区 + 状态日志
    pBot = uigridlayout(gL, [3, 2], 'Padding', [0 2 0 0], 'RowSpacing', 5, 'ColumnSpacing', 6);
    pBot.Layout.Row = 17; pBot.Layout.Column = [1, 2];
    pBot.RowHeight = {30, 22, '1x'};

    btnExport1x2 = uibutton(pBot, 'push', 'Text', '导出当前页 (PNG+SVG)', ...
        'BackgroundColor', [0.24, 0.36, 0.50], 'FontColor', 'w', 'FontWeight', 'bold', ...
        'ButtonPushedFcn', @onExportCurrent1x2);
    btnExport1x2.Layout.Row = 1; btnExport1x2.Layout.Column = 1;

    btnExportAll = uibutton(pBot, 'push', 'Text', '导出全部图件与 Excel', ...
        'ButtonPushedFcn', @onExportAll);
    btnExportAll.Layout.Row = 1; btnExportAll.Layout.Column = 2;

    cbFixedSeed = uicheckbox(pBot, 'Text', '固定随机种子 (2026) 确保结果可复现', 'Value', true);
    cbFixedSeed.Layout.Row = 2; cbFixedSeed.Layout.Column = [1, 2];

    txtStatus = uitextarea(pBot, 'Editable', 'off', 'FontSize', 10, ...
        'Value', {'[就绪] 全英文顶刊 SCI 出图模式：600 DPI PNG + 矢量 SVG，默认双栏 17.4×6.8 cm。'});
    txtStatus.Layout.Row = 3; txtStatus.Layout.Column = [1, 2];

    %% ==================== 3. 右侧双页 1×2 视口 + 底部统计结果表 ====================
    rightGrid = uigridlayout(rootGrid, [2, 1]);
    rightGrid.RowHeight  = {'1x', 190};
    rightGrid.Padding    = [0, 0, 0, 0];
    rightGrid.RowSpacing = 8;

    viewTabs = uitabgroup(rightGrid);

    % ---- 页面 1 (1×2)：Clustering Curves & Pole Scatter ----
    tabCluster = uitab(viewTabs, 'Title', '1. 聚类曲线与散点投影 (1×2)', 'BackgroundColor', 'w');
    gPlot1 = uigridlayout(tabCluster, [1, 2]);
    gPlot1.ColumnWidth   = {'1x', '1.12x'};
    gPlot1.Padding       = [8, 8, 8, 8];
    gPlot1.ColumnSpacing = 10;

    axCurve   = uiaxes(gPlot1);
    axSchmidt = uiaxes(gPlot1);

    % ---- 页面 2 (1×2)：Rose Diagram & Pole Density Contours ----
    tabRoseDens = uitab(viewTabs, 'Title', '2. 玫瑰花瓣图与极点等密度图 (1×2)', 'BackgroundColor', 'w');
    gPlot2 = uigridlayout(tabRoseDens, [1, 2]);
    gPlot2.ColumnWidth   = {'1x', '1x'};
    gPlot2.Padding       = [8, 8, 8, 8];
    gPlot2.ColumnSpacing = 10;

    pRoseHost = uipanel(gPlot2, 'BorderType', 'none', 'BackgroundColor', 'w');
    pDensHost = uipanel(gPlot2, 'BorderType', 'none', 'BackgroundColor', 'w');
    paxRose   = polaraxes(pRoseHost, 'Position', [0.06, 0.08, 0.72, 0.80]);
    axDensity = axes(pDensHost,      'Position', [0.04, 0.08, 0.72, 0.80]);

    initEmptyAxes();

    % 底部统计表
    tblPanel = uipanel(rightGrid, 'Title', '优势组统计特征汇总（太沙基加权排序）', ...
        'FontWeight', 'bold', 'FontSize', 11.5, 'BackgroundColor', 'w');
    gTbl = uigridlayout(tblPanel, [1, 1], 'Padding', [6, 6, 6, 6]);
    tblStats = uitable(gTbl, ...
        'ColumnName', {'Set ID', 'DipDir (°)', 'Dip (°)', 'Watson κ_W', 'Fisher κ_F', ...
                       'Raw Count', 'Raw Pct (%)', 'Weighted Pct (%)', 'E[sin γ]'}, ...
        'ColumnFormat', {'numeric','numeric','numeric','numeric','numeric','numeric','numeric','numeric','numeric'});

    % 初始化模式与默认钻孔数据
    setSamplingMode('borehole');
    sampleFile = fullfile(defaultDataDir, 'demo_borehole_synthetic.xlsx');
    if isfile(sampleFile)
        loadDataInternal(sampleFile, [], []);
    end

    %% ==================== 4. 内部辅助与回调函数 ====================
    function sz = getSelectedDoubleColSize()
        switch ddSciSize.Value
            case 'nature',   sz = [18.3, 7.0];
            case 'elsevier', sz = [19.0, 7.2];
            otherwise,       sz = [17.4, 6.8];
        end
    end

    function appendStatus(msg)
        ts = char(datetime('now', 'Format', 'HH:mm:ss'));
        cur = txtStatus.Value;
        if ischar(cur), cur = {cur}; end
        txtStatus.Value = [cur; {sprintf('[%s] %s', ts, msg)}];
        scroll(txtStatus, 'bottom');
        drawnow;
    end

    function initEmptyAxes()
        cla(axCurve, 'reset');
        axCurve.Box = 'on'; grid(axCurve, 'on');
        axCurve.FontName = 'Arial';
        xlabel(axCurve, 'Number of Clusters (K)', 'FontName', 'Arial');
        ylabel(axCurve, 'WWCSS / Silhouette', 'FontName', 'Arial');
        title(axCurve, '(a) Optimal Cluster Selection', 'FontName', 'Arial', 'FontWeight', 'bold');

        cla(axSchmidt, 'reset');
        hold(axSchmidt, 'on'); axis(axSchmidt, 'equal');
        axis(axSchmidt, [-1.18, 1.18, -1.18, 1.18]); axis(axSchmidt, 'off');
        th = linspace(0, 2*pi, 200);
        plot(axSchmidt, cos(th), sin(th), 'Color', [0.65 0.65 0.65], 'LineWidth', 0.9);
        text(axSchmidt, 0, 0, 'Ready for clustering...', 'HorizontalAlignment', 'center', ...
            'FontName', 'Arial', 'Color', [0.5 0.5 0.5]);
        title(axSchmidt, '(b) Clustered Pole Projection', 'FontName', 'Arial', 'FontWeight', 'bold');

        cla(paxRose, 'reset');
        paxRose.ThetaZeroLocation = 'top';
        paxRose.ThetaDir = 'clockwise';
        paxRose.FontName = 'Arial';
        title(paxRose, '(a) Strike Rose Diagram', 'FontName', 'Arial', 'FontWeight', 'bold');

        cla(axDensity, 'reset');
        hold(axDensity, 'on'); axis(axDensity, 'equal');
        axis(axDensity, [-1.18, 1.18, -1.18, 1.18]); axis(axDensity, 'off');
        plot(axDensity, cos(th), sin(th), 'Color', [0.65 0.65 0.65], 'LineWidth', 0.9);
        text(axDensity, 0, 0, 'Waiting for data...', 'HorizontalAlignment', 'center', ...
            'FontName', 'Arial', 'Color', [0.5 0.5 0.5]);
        title(axDensity, '(b) Pole Density Contours', 'FontName', 'Arial', 'FontWeight', 'bold');
    end

    function setSamplingMode(modeStr)
        state.mode = modeStr;
        activeBg   = [0.11, 0.30, 0.56];
        inactiveBg = [0.92, 0.94, 0.96];

        if strcmp(modeStr, 'outcrop')
            btnOutcrop.BackgroundColor  = activeBg;   btnOutcrop.FontColor  = 'w';
            btnBorehole.BackgroundColor = inactiveBg; btnBorehole.FontColor = [0.2 0.2 0.2];
            edOutDD.Enable     = 'on';  edOutDip.Enable   = 'on';
            edBHTrend.Enable   = 'off'; edBHPlunge.Enable = 'off';
            edMinAng.Value     = 15;
            appendStatus('已切换为【露头取样】模式（请设置露头面倾向/倾角，默认盲区角 15°）。');
        else
            btnBorehole.BackgroundColor = activeBg;   btnBorehole.FontColor = 'w';
            btnOutcrop.BackgroundColor  = inactiveBg; btnOutcrop.FontColor  = [0.2 0.2 0.2];
            edOutDD.Enable     = 'off'; edOutDip.Enable   = 'off';
            edBHTrend.Enable   = 'on';  edBHPlunge.Enable = 'on';
            edMinAng.Value     = 10;
            appendStatus('已切换为【钻孔取样】模式（请设置钻孔方位角/倾伏角，默认盲区角 10°）。');
        end
    end

    function onSelectData(~, ~)
        startDir = defaultDataDir;
        if ~isfolder(startDir), startDir = pwd; end
        [f, p] = uigetfile({'*.xlsx;*.xls;*.csv', '产状数据文件 (*.xlsx, *.xls, *.csv)'}, ...
            '选择节理或裂隙产状数据文件', startDir);
        figure(fig);
        if isequal(f, 0), return; end
        loadDataInternal(fullfile(p, f), [], []);
    end

    function onColChanged(~, ~)
        if isempty(state.filePath) || ~isfile(state.filePath), return; end
        loadDataInternal(state.filePath, edColDD.Value, edColDip.Value);
    end

    function onDisplayParamChanged(~, ~)
        refreshClusterPlots();
        refreshRoseDensityPlots();
    end

    function loadDataInternal(fPath, cDD, cDip)
        try
            [dd, dp, meta] = load_orientation_data(fPath, cDD, cDip);
            state.filePath = fPath;
            state.dip_dir  = dd;
            state.dip      = dp;
            state.dataMeta = meta;

            edColDD.Value  = meta.colDipDir;
            edColDip.Value = meta.colDip;

            [~, fn, ext] = fileparts(fPath);
            appendStatus(sprintf('已载入 %s%s | N=%d 条 (倾向=第%d列, 倾角=第%d列, 倾角 %.1f°~%.1f°)', ...
                fn, ext, meta.nValid, meta.colDipDir, meta.colDip, min(dp), max(dp)));

            refreshRoseDensityPlots();
        catch ME
            uialert(fig, ME.message, '数据读取错误');
            appendStatus(['[读取失败] ' ME.message]);
        end
    end

    function onRunClustering(~, ~)
        if isempty(state.dip_dir)
            uialert(fig, '请先点击“选择产状数据”导入倾向和倾角数据！', '未加载数据');
            return;
        end
        if edKmax.Value < edKmin.Value
            uialert(fig, '最大聚类数 K_max 不能小于最小聚类数 K_min！', '参数错误');
            return;
        end
        if edKmax.Value >= numel(state.dip_dir)
            uialert(fig, '最大聚类数必须小于样本总数！', '参数错误');
            return;
        end

        dlg = uiprogressdlg(fig, 'Title', '正在执行太沙基校正混合 Watson 聚类', ...
            'Message', '正在计算三维太沙基权重、黎曼流形聚类并更新双页英文 SCI 视图...', 'Indeterminate', 'on');
        cObj = onCleanup(@() close(dlg));

        try
            if cbFixedSeed.Value
                rng(2026);
            end

            l = sin(deg2rad(state.dip)) .* sin(deg2rad(state.dip_dir));
            m = sin(deg2rad(state.dip)) .* cos(deg2rad(state.dip_dir));
            n = cos(deg2rad(state.dip));
            Poles = [l, m, n];

            if strcmp(state.mode, 'outcrop')
                Source = ones(size(Poles, 1), 1);
                [Weights, ~, wInfo] = compute_terzaghi_weights(Poles, 'outcrop', ...
                    edOutDD.Value, edOutDip.Value, edMinAng.Value, false);
            else
                Source = 2 * ones(size(Poles, 1), 1);
                [Weights, ~, wInfo] = compute_terzaghi_weights(Poles, 'borehole', ...
                    edBHTrend.Value, edBHPlunge.Value, edMinAng.Value, false);
            end

            K_range = edKmin.Value : edKmax.Value;
            t0 = tic;
            [best_k, best_idx, best_centroids_vec, K_eval] = clustering_watson_weighted( ...
                Poles, Weights, K_range, edReps.Value, 100, '');

            [T_clusters, T_fractures, best_labels, best_centroids] = cluster_statistics_weighted( ...
                Poles, Weights, Source, state.dip_dir, state.dip, best_idx, best_centroids_vec, '');
            elapsed = toc(t0);

            state.Poles          = Poles;
            state.Weights        = Weights;
            state.Source         = Source;
            state.wInfo          = wInfo;
            state.K_range        = K_range;
            state.K_eval         = K_eval;
            state.best_k         = best_k;
            state.best_labels    = best_labels;
            state.best_centroids = best_centroids;
            state.T_clusters     = T_clusters;
            state.T_fractures    = T_fractures;

            updateStatsTable();
            refreshClusterPlots();
            refreshRoseDensityPlots();

            appendStatus(sprintf('聚类完成 (%.2f s) | %s | 最优 K=%d | 最大轮廓系数=%.4f | 盲区截断=%d条', ...
                elapsed, wInfo.mode_desc, best_k, max(K_eval(:, 2)), wInfo.n_capped));
        catch ME
            uialert(fig, ME.message, '聚类运行出错');
            appendStatus(['[计算异常] ' ME.message]);
        end
        clear cObj;
    end

    function updateStatsTable()
        Tc = state.T_clusters;
        if isempty(Tc), return; end
        M = [ ...
            Tc.Cluster_ID, ...
            round(Tc.Centroid_DipDir, 2), ...
            round(Tc.Centroid_Dip, 2), ...
            round(Tc.Watson_Kappa, 2), ...
            round(Tc.Fisher_Kappa, 2), ...
            Tc.Raw_Total, ...
            round(Tc.Raw_Pct * 100, 2), ...
            round(Tc.Weighted_Pct * 100, 2), ...
            round(Tc.E_sin_gamma, 4)];
        tblStats.Data = M;
    end

    %% ==================== 页面 1 渲染：1×2 (全英文 SCI 风格) ====================
    function refreshClusterPlots()
        if isempty(state.K_eval) || isempty(state.best_labels)
            return;
        end
        fontName  = 'Arial';
        K_range   = state.K_range;
        K_eval    = state.K_eval;
        best_k    = state.best_k;
        DipDir    = state.dip_dir;
        Dip       = state.dip;
        labels    = state.best_labels;
        Source    = state.Source;
        centroids = state.best_centroids;
        isUpper   = strcmp(ddHemi.Value, 'upper');

        % ---- Panel (a): K-Optimization Curve ----
        cla(axCurve, 'reset');
        hold(axCurve, 'on');
        c1 = sciColors(1, :);
        c2 = sciColors(2, :);

        yyaxis(axCurve, 'left');
        plot(axCurve, K_range, K_eval(:, 1), '-o', 'LineWidth', 1.35, 'MarkerSize', 5.5, ...
            'MarkerEdgeColor', c1, 'MarkerFaceColor', 'w', 'Color', c1);
        ylabel(axCurve, 'Within-Cluster Sum of Squares (WWCSS)', 'FontName', fontName, 'FontSize', 10);
        axCurve.YColor = c1;

        yyaxis(axCurve, 'right');
        plot(axCurve, K_range, K_eval(:, 2), '-s', 'LineWidth', 1.35, 'MarkerSize', 5.5, ...
            'MarkerEdgeColor', c2, 'MarkerFaceColor', 'w', 'Color', c2);
        ylabel(axCurve, 'Mean Silhouette Coefficient', 'FontName', fontName, 'FontSize', 10);
        axCurve.YColor = c2;

        opt_idx = find(K_range == best_k, 1);
        if ~isempty(opt_idx)
            plot(axCurve, best_k, K_eval(opt_idx, 2), 'p', 'MarkerSize', 13, ...
                'MarkerEdgeColor', [0.75, 0.05, 0.05], 'MarkerFaceColor', [1.0, 0.85, 0.0], 'LineWidth', 0.9);
        end

        axCurve.Box           = 'on';
        axCurve.TickDir       = 'in';
        axCurve.XMinorTick    = 'on';
        axCurve.YMinorTick    = 'on';
        axCurve.LineWidth     = 0.85;
        axCurve.GridLineStyle = ':';
        axCurve.GridAlpha     = 0.35;
        axCurve.FontName      = fontName;
        axCurve.FontSize      = 9;
        grid(axCurve, 'on');
        xlabel(axCurve, 'Number of Clusters (K)', 'FontName', fontName, 'FontSize', 10);
        xticks(axCurve, K_range);
        xlim(axCurve, [min(K_range) - 0.5, max(K_range) + 0.5]);
        title(axCurve, sprintf('(a) Optimal Cluster Selection (K* = %d)', best_k), ...
            'FontName', fontName, 'FontSize', 11, 'FontWeight', 'bold');

        % ---- Panel (b): Clustered Schmidt Pole Projection ----
        cla(axSchmidt, 'reset');
        hold(axSchmidt, 'on');
        axis(axSchmidt, 'equal');
        axis(axSchmidt, [-1.22, 1.22, -1.22, 1.22]);
        axis(axSchmidt, 'off');

        if isUpper
            Pole_Trend = mod(DipDir, 360);
            hemiLabel  = 'Upper Hemisphere';
        else
            Pole_Trend = mod(DipDir + 180, 360);
            hemiLabel  = 'Lower Hemisphere';
        end
        R = sin(deg2rad(Dip) / 2) * sqrt(2);
        X = R .* sin(deg2rad(Pole_Trend));
        Y = R .* cos(deg2rad(Pole_Trend));

        theta_c = linspace(0, 2*pi, 300);
        for dip_val = 10:10:80
            r_val = sin(deg2rad(dip_val) / 2) * sqrt(2);
            if mod(dip_val, 30) == 0
                plot(axSchmidt, r_val * cos(theta_c), r_val * sin(theta_c), ':', 'Color', [0.58 0.58 0.58], 'LineWidth', 0.65);
                text(axSchmidt, r_val, -0.05, sprintf('%d°', dip_val), ...
                    'HorizontalAlignment', 'center', 'VerticalAlignment', 'top', ...
                    'FontName', fontName, 'FontSize', 8, 'Color', [0.35 0.35 0.35]);
            else
                plot(axSchmidt, r_val * cos(theta_c), r_val * sin(theta_c), ':', 'Color', [0.78 0.78 0.78], 'LineWidth', 0.40);
            end
        end
        for az_val = 0:10:350
            if mod(az_val, 30) == 0
                plot(axSchmidt, [0, sin(deg2rad(az_val))], [0, cos(deg2rad(az_val))], ':', 'Color', [0.58 0.58 0.58], 'LineWidth', 0.65);
            else
                plot(axSchmidt, [0, sin(deg2rad(az_val))], [0, cos(deg2rad(az_val))], ':', 'Color', [0.78 0.78 0.78], 'LineWidth', 0.40);
            end
        end
        plot(axSchmidt, cos(theta_c), sin(theta_c), 'k-', 'LineWidth', 0.95);

        K = size(centroids, 1);
        for k = 1:K
            ck = sciColors(mod(k - 1, size(sciColors, 1)) + 1, :);
            idx1 = (labels == k & Source == 1);
            if any(idx1)
                scatter(axSchmidt, X(idx1), Y(idx1), 24, 'MarkerFaceColor', ck, ...
                    'MarkerEdgeColor', 'none', 'Marker', 's', 'MarkerFaceAlpha', 0.68);
            end
            idx2 = (labels == k & Source == 2);
            if any(idx2)
                scatter(axSchmidt, X(idx2), Y(idx2), 22, 'MarkerFaceColor', ck, ...
                    'MarkerEdgeColor', [0.15 0.15 0.15], 'Marker', 'o', 'LineWidth', 0.45, 'MarkerFaceAlpha', 0.85);
            end
        end

        for k = 1:K
            ck = sciColors(mod(k - 1, size(sciColors, 1)) + 1, :);
            c_vec = centroids(k, :);
            if c_vec(3) < 0, c_vec = -c_vec; end
            c_dip = rad2deg(acos(min(1, max(0, c_vec(3)))));
            c_dd  = mod(rad2deg(atan2(c_vec(1), c_vec(2))), 360);
            if isUpper
                c_trend = c_dd;
            else
                c_trend = mod(c_dd + 180, 360);
            end
            c_R = sin(deg2rad(c_dip) / 2) * sqrt(2);
            plot(axSchmidt, c_R * sin(deg2rad(c_trend)), c_R * cos(deg2rad(c_trend)), 'p', ...
                'MarkerSize', 11, 'MarkerFaceColor', ck, 'MarkerEdgeColor', 'k', 'LineWidth', 0.85);
        end

        r_text = 1.13;
        for az_val = 0:30:330
            text(axSchmidt, r_text * sin(deg2rad(az_val)), r_text * cos(deg2rad(az_val)), sprintf('%d°', az_val), ...
                'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
                'FontName', fontName, 'FontSize', 8.5, 'FontWeight', 'bold');
        end

        h_lgd = gobjects(0); lgd_txt = {};
        for k = 1:K
            ck = sciColors(mod(k - 1, size(sciColors, 1)) + 1, :);
            h_lgd(end+1) = scatter(axSchmidt, nan, nan, 34, 's', 'MarkerFaceColor', ck, 'MarkerEdgeColor', 'none'); %#ok<AGROW>
            lgd_txt{end+1} = sprintf('Set %d', k); %#ok<AGROW>
        end
        if any(Source == 1)
            h_lgd(end+1) = plot(axSchmidt, nan, nan, 's', 'MarkerFaceColor', [0.5 0.5 0.5], 'MarkerEdgeColor', 'none', 'MarkerSize', 5.5);
            lgd_txt{end+1} = 'Outcrop Joint';
        end
        if any(Source == 2)
            h_lgd(end+1) = plot(axSchmidt, nan, nan, 'o', 'MarkerFaceColor', [0.5 0.5 0.5], 'MarkerEdgeColor', [0.15 0.15 0.15], 'MarkerSize', 4.8, 'LineWidth', 0.5);
            lgd_txt{end+1} = 'Borehole Frac.';
        end
        h_lgd(end+1) = plot(axSchmidt, nan, nan, 'p', 'MarkerFaceColor', [0.5 0.5 0.5], 'MarkerEdgeColor', 'k', 'MarkerSize', 8.5, 'LineWidth', 0.8);
        lgd_txt{end+1} = 'Set Centroid';

        legend(axSchmidt, h_lgd, lgd_txt, 'Location', 'eastoutside', ...
            'FontName', fontName, 'FontSize', 8.5, 'Box', 'off');
        title(axSchmidt, sprintf('(b) Clustered Pole Projection (%s, N = %d)', hemiLabel, numel(DipDir)), ...
            'FontName', fontName, 'FontSize', 11, 'FontWeight', 'bold');
    end

    %% ==================== 页面 2 渲染：1×2 (全英文 SCI 风格) ====================
    function refreshRoseDensityPlots()
        if isempty(state.dip_dir) || isempty(state.dip)
            return;
        end
        fontName = 'Arial';
        DipDir   = state.dip_dir;
        Dip      = state.dip;
        isUpper  = strcmp(ddHemi.Value, 'upper');
        roseMode = ddRoseMode.Value;
        bw       = edBW.Value;

        % ---- Panel (a): Symmetric Rose Diagram ----
        delete(allchild(pRoseHost));
        paxRose = polaraxes(pRoseHost, 'Position', [0.06, 0.08, 0.72, 0.78]);
        hold(paxRose, 'on');

        dd_clean = DipDir(~isnan(DipDir));
        if strcmp(roseMode, 'strike')
            Data_sym  = mod(dd_clean - 90, 180);
            roseTitle = sprintf('(a) Strike Rose Diagram (N = %d)', numel(dd_clean));
        else
            Data_sym  = mod(dd_clean, 180);
            roseTitle = sprintf('(a) Dip-Direction Rose Diagram (N = %d)', numel(dd_clean));
        end

        edges_half  = linspace(0, 180, 19);
        counts_half = histcounts(Data_sym, edges_half);
        counts      = [counts_half, counts_half];
        edges       = linspace(0, 360, 37);
        max_count   = max(counts);
        if max_count == 0, max_count = 1; end

        c1 = [0.92, 0.94, 0.96];
        c2 = [0.45, 0.58, 0.72];
        c3 = [0.08, 0.20, 0.38];
        cmap_rose = [linspace(c1(1), c2(1), 128)', linspace(c1(2), c2(2), 128)', linspace(c1(3), c2(3), 128)'; ...
                     linspace(c2(1), c3(1), 128)', linspace(c2(2), c3(2), 128)', linspace(c2(3), c3(3), 128)'];
        colormap(paxRose, cmap_rose);

        for i = 1:length(counts)
            if counts(i) > 0
                th_s     = deg2rad(edges(i));
                th_e     = deg2rad(edges(i + 1));
                th_arc   = linspace(th_s, th_e, 20);
                rho_arc  = repmat(counts(i), 1, 20);
                th_poly  = [th_s, th_arc, th_e, th_s];
                rho_poly = [0, rho_arc, 0, 0];

                clr_idx = max(1, min(256, round((counts(i) / max_count) * 255) + 1));
                patch(paxRose, 'XData', th_poly, 'YData', rho_poly, ...
                    'FaceColor', cmap_rose(clr_idx, :), 'EdgeColor', 'k', ...
                    'LineWidth', 0.55, 'FaceAlpha', 0.95);
            end
        end

        paxRose.ThetaZeroLocation = 'top';
        paxRose.ThetaDir          = 'clockwise';
        paxRose.ThetaTick         = 0:45:315;
        paxRose.ThetaTickLabels   = {'N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'};
        paxRose.FontName          = fontName;
        paxRose.FontSize          = 9;
        paxRose.FontWeight        = 'bold';
        paxRose.GridLineStyle     = '--';
        paxRose.GridColor         = [0.45 0.45 0.45];
        paxRose.GridAlpha         = 0.5;
        paxRose.LineWidth         = 0.75;

        tick_step = max(1, ceil(max_count / 4));
        y_ticks   = tick_step : tick_step : max_count;
        if isempty(y_ticks), y_ticks = max_count; end
        paxRose.RTick         = y_ticks;
        paxRose.RTickLabels   = string(y_ticks);
        paxRose.RAxisLocation = 15;
        paxRose.CLim          = [0, max_count];

        cb1 = colorbar(paxRose);
        cb1.Position       = [0.83, 0.14, 0.032, 0.68];
        cb1.Label.String   = 'Frequency (count)';
        cb1.Label.FontName = fontName;
        cb1.Label.FontSize = 9.5;
        set(cb1, 'FontName', fontName, 'FontSize', 8.5);
        title(paxRose, roseTitle, 'FontName', fontName, 'FontSize', 11, 'FontWeight', 'bold');

        % ---- Panel (b): Pole Density Contours ----
        delete(allchild(pDensHost));
        axDensity = axes(pDensHost, 'Position', [0.03, 0.07, 0.74, 0.80]);
        hold(axDensity, 'on'); axis(axDensity, 'equal');
        axis(axDensity, [-1.18, 1.18, -1.18, 1.18]);
        axis(axDensity, 'off');

        if isUpper
            Pole_Trend = mod(DipDir, 360);
            hemiLabel  = 'Upper Hemisphere';
        else
            Pole_Trend = mod(DipDir + 180, 360);
            hemiLabel  = 'Lower Hemisphere';
        end
        R = sin(deg2rad(Dip) / 2) * sqrt(2);
        X = R .* sin(deg2rad(Pole_Trend));
        Y = R .* cos(deg2rad(Pole_Trend));

        grid_res  = 220;
        grid_pts  = linspace(-1, 1, grid_res);
        [Xq, Yq]  = meshgrid(grid_pts, grid_pts);
        in_circle = sqrt(Xq.^2 + Yq.^2) <= 1.001;

        density_vals = compute_kde_2d(X, Y, Xq(in_circle), Yq(in_circle), bw);
        Zq = nan(size(Xq));
        Zq(in_circle) = density_vals;

        contourf(axDensity, Xq, Yq, Zq, 25, 'LineColor', 'none');
        custom_map = [ ...
            1.00, 1.00, 1.00; ...
            0.15, 0.25, 0.55; ...
            0.20, 0.60, 0.80; ...
            0.40, 0.80, 0.50; ...
            0.95, 0.90, 0.20];
        cmap_dens = interp1(1:5, custom_map, linspace(1, 5, 256));
        colormap(axDensity, cmap_dens);
        axDensity.CLim = [0, 100];

        scatter(axDensity, X, Y, 10, [0.1 0.1 0.1], 'filled', 'MarkerFaceAlpha', 0.24, 'HandleVisibility', 'off');
        [~, hLine] = contour(axDensity, Xq, Yq, Zq, [20 40 60 80], 'Color', [0.3 0.3 0.3], 'LineWidth', 0.5);
        if ~isempty(hLine) && isprop(hLine, 'EdgeAlpha')
            hLine.EdgeAlpha = 0.45;
        end

        theta_c   = linspace(0, 2*pi, 300);
        gridColor = [0.5 0.5 0.5];
        for dip_val = 10:10:80
            r_val = sin(deg2rad(dip_val) / 2) * sqrt(2);
            plot(axDensity, r_val * cos(theta_c), r_val * sin(theta_c), ':', 'Color', gridColor, 'LineWidth', 0.4);
            if mod(dip_val, 30) == 0
                text(axDensity, r_val, -0.05, sprintf('%d°', dip_val), ...
                    'HorizontalAlignment', 'center', 'VerticalAlignment', 'top', ...
                    'FontName', fontName, 'FontSize', 8, 'Color', gridColor);
            end
        end
        for az_val = 0:30:350
            plot(axDensity, [0, sin(deg2rad(az_val))], [0, cos(deg2rad(az_val))], ':', 'Color', gridColor, 'LineWidth', 0.4);
        end
        plot(axDensity, cos(theta_c), sin(theta_c), 'k-', 'LineWidth', 0.95);

        r_text = 1.13;
        for az_val = 0:30:330
            text(axDensity, r_text * sin(deg2rad(az_val)), r_text * cos(deg2rad(az_val)), sprintf('%d°', az_val), ...
                'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
                'FontName', fontName, 'FontSize', 8.5, 'FontWeight', 'bold');
        end

        cb2 = colorbar(axDensity);
        cb2.Position       = [0.83, 0.14, 0.032, 0.68];
        cb2.Label.String   = 'Relative Pole Density (%)';
        cb2.Label.FontName = fontName;
        cb2.Label.FontSize = 9.5;
        set(cb2, 'FontName', fontName, 'FontSize', 8.5);
        title(axDensity, sprintf('(b) Pole Density Contours (%s, h = %.2f)', hemiLabel, bw), ...
            'FontName', fontName, 'FontSize', 11, 'FontWeight', 'bold');
    end

    %% ==================== 5. 出版级 PNG (600 DPI) + SVG 导出回调 ====================
    function onExportCurrent1x2(~, ~)
        selTab  = viewTabs.SelectedTab;
        figSzCm = getSelectedDoubleColSize();
        if selTab == tabCluster
            if isempty(state.best_labels)
                uialert(fig, '请先执行聚类分析后再导出页面 1 组合图！', '暂无聚类结果');
                return;
            end
            outDir = uigetdir(defaultResultDir, '选择页面 1（1×2 聚类组合图）导出目录');
            figure(fig);
            if isequal(outDir, 0), return; end
            try
                f_exp = plot_combined_1x2(state.K_range, state.K_eval, state.best_k, ...
                    state.dip_dir, state.dip, state.best_labels, state.Source, ...
                    state.best_centroids, sciColors, ddHemi.Value, outDir, ...
                    'TW_WMM_Cluster_1x2_SCI', figSzCm);
                close(f_exp);
                appendStatus(sprintf('已导出页面 1 (%.1f×%.1f cm, 600 DPI PNG + 矢量 SVG) 至：%s', ...
                    figSzCm(1), figSzCm(2), outDir));
                uialert(fig, sprintf('页面 1 组合图导出成功（%.1f×%.1f cm，.png + .svg）！', ...
                    figSzCm(1), figSzCm(2)), '导出完成', 'Icon', 'success');
            catch ME
                uialert(fig, ME.message, '导出失败');
            end
        else
            if isempty(state.dip_dir)
                uialert(fig, '请先导入产状数据后再导出页面 2 组合图！', '暂无产状数据');
                return;
            end
            outDir = uigetdir(defaultResultDir, '选择页面 2（1×2 玫瑰与极点密度图）导出目录');
            figure(fig);
            if isequal(outDir, 0), return; end
            try
                f_exp = plot_rose_density_1x2(state.dip_dir, state.dip, ddRoseMode.Value, ...
                    ddHemi.Value, edBW.Value, outDir, 'TW_WMM_Rose_Density_1x2_SCI', figSzCm);
                close(f_exp);
                appendStatus(sprintf('已导出页面 2 (%.1f×%.1f cm, 600 DPI PNG + 矢量 SVG) 至：%s', ...
                    figSzCm(1), figSzCm(2), outDir));
                uialert(fig, sprintf('页面 2 组合图导出成功（%.1f×%.1f cm，.png + .svg）！', ...
                    figSzCm(1), figSzCm(2)), '导出完成', 'Icon', 'success');
            catch ME
                uialert(fig, ME.message, '导出失败');
            end
        end
    end

    function onExportAll(~, ~)
        if isempty(state.dip_dir)
            uialert(fig, '请先导入产状数据！', '暂无数据');
            return;
        end
        outDir = uigetdir(defaultResultDir, '选择保存全部 SCI 图件 (PNG+SVG) 与 Excel 的目录');
        figure(fig);
        if isequal(outDir, 0), return; end
        figSzCm = getSelectedDoubleColSize();
        try
            % 1. 页面 2 (双栏 1×2) + 玫瑰/等密度单栏单图
            f_rd = plot_rose_density_1x2(state.dip_dir, state.dip, ddRoseMode.Value, ...
                ddHemi.Value, edBW.Value, outDir, 'TW_WMM_Rose_Density_1x2_SCI', figSzCm);
            close(f_rd);

            if strcmp(ddRoseMode.Value, 'strike')
                roseAngles = mod(state.dip_dir - 90, 180);
                roseName   = 'Rose_Strike_SingleCol_SCI';
            else
                roseAngles = state.dip_dir;
                roseName   = 'Rose_DipDir_SingleCol_SCI';
            end
            f_r1 = plot_rose_Strike(roseAngles, outDir, roseName);
            close(f_r1);

            f_d1 = plot_schmidt_density_contour(state.dip_dir, state.dip, outDir, ...
                'Schmidt_Density_SingleCol_SCI', ddHemi.Value, edBW.Value);
            close(f_d1);

            % 2. 若已完成聚类：页面 1 (双栏 1×2) + 寻优/散点单栏单图 + Excel 报告
            if ~isempty(state.best_labels)
                cluster_statistics_weighted(state.Poles, state.Weights, state.Source, ...
                    state.dip_dir, state.dip, state.best_labels, state.best_centroids, outDir);

                f_k1 = plot_k_optimization(state.K_range, state.K_eval, state.best_k, ...
                    sciColors, outDir, 'K_Optimization_SingleCol_SCI');
                close(f_k1);

                if strcmp(ddHemi.Value, 'upper')
                    f_s1 = plot_schmidt_scatter_up(state.dip_dir, state.dip, state.best_labels, ...
                        state.Source, state.best_centroids, sciColors, outDir, 'Schmidt_Scatter_UpperHemi_SCI');
                else
                    f_s1 = plot_schmidt_scatter1(state.dip_dir, state.dip, state.best_labels, ...
                        state.Source, state.best_centroids, sciColors, outDir, 'Schmidt_Scatter_LowerHemi_SCI');
                end
                close(f_s1);

                f_cl = plot_combined_1x2(state.K_range, state.K_eval, state.best_k, ...
                    state.dip_dir, state.dip, state.best_labels, state.Source, ...
                    state.best_centroids, sciColors, ddHemi.Value, outDir, ...
                    'TW_WMM_Cluster_1x2_SCI', figSzCm);
                close(f_cl);
            end

            appendStatus(['全部双栏 1×2 与单栏英文 SCI 图件 (.png + .svg) 及 Excel 已导出至：' outDir]);
            uialert(fig, '全部顶刊 SCI 英文图件 (600 DPI PNG + 矢量 SVG) 及 Excel 导出成功！', ...
                '导出完成', 'Icon', 'success');
        catch ME
            uialert(fig, ME.message, '导出失败');
        end
    end
end
