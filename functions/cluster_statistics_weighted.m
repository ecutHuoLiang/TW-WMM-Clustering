function [T_clusters, T_fractures, best_labels, best_centroids] = cluster_statistics_weighted(...
    Poles, Weights, Source, DipDir, Dip, best_labels, best_centroids, pathResults)
% CLUSTER_STATISTICS_WEIGHTED 提取裂隙聚类统计特征并导出结果（保留原核心算法）
%
% 输入参数:
%   Poles, Weights, Source - 原始向量、权重、来源标签 (N x M)
%   DipDir, Dip            - 原始产状数据 (用于结果导出)
%   best_labels            - 聚类后的原始标签
%   best_centroids         - 聚类后的质心向量
%   pathResults            - 结果保存路径（传空字符串 '' 时仅返回表格不写盘）

    if nargin < 8, pathResults = ''; end

    N_samples = size(Poles, 1);
    best_k = size(best_centroids, 1);

    if isempty(Weights) || all(Weights == 0) || isnan(Weights(1))
        Weights = ones(N_samples, 1);
        fprintf('未检测到有效的 Terzaghi 权重输入，已默认所有裂隙权重为 1。\n');
    end

    Total_Weight = sum(Weights);

    % --- 1. 根据各组加权发育程度重新排序 (由大到小) ---
    fprintf('正在根据优势组发育程度进行重排序...\n');
    cluster_counts = zeros(best_k, 1);
    for j = 1:best_k
        cluster_counts(j) = sum(Weights(best_labels == j));
    end
    [~, sort_idx] = sort(cluster_counts, 'descend');

    new_labels = zeros(size(best_labels));
    new_centroids = zeros(size(best_centroids));
    for j = 1:best_k
        old_id = sort_idx(j);
        new_labels(best_labels == old_id) = j;
        new_centroids(j, :) = best_centroids(old_id, :);
    end

    best_labels = new_labels(:);
    best_centroids = new_centroids;

    % --- 2. 初始化统计变量 ---
    % [ID, DipDir, Dip, Kappa_W, Kappa_F, Pct_Raw, Pct_Weighted, Raw_Total, Raw_BH, Raw_Out, E_sin_gamma]
    cluster_stats = zeros(best_k, 11);

    fprintf('开始计算各组结构面统计特征 (Fisher & Watson Distribution)...\n');

    for j = 1:best_k
        idx = (best_labels == j);
        pts = Poles(idx, :);
        w = Weights(idx);
        src = Source(idx);
        n_total = sum(idx);
        w_total = sum(w);

        if n_total == 0, continue; end

        bh_count  = sum(src == 2);
        out_count = sum(src == 1);

        pct_total_raw      = n_total / N_samples;
        pct_total_weighted = w_total / Total_Weight;

        % 中心产状（上半球等效安全转换，避免 v(3)==0 时 sign(0)=0 退化）
        c_vec = best_centroids(j, :);
        if c_vec(3) < 0, c_vec = -c_vec; end
        c_ang = [mod(atan2d(c_vec(1), c_vec(2)), 360), acosd(min(1, max(0, c_vec(3))))];

        % --- A. Watson 分布 Kappa (轴向数据拟合) [数值寻优精确版] ---
        weighted_cov = (pts .* w)' * pts;
        [~, D_eig] = eig(weighted_cov);
        lambda_max = max(diag(D_eig));
        tau_1 = lambda_max / w_total;

        if tau_1 > 0.3333
            if tau_1 > 0.8
                kappa_0 = 1 / max(2 * (1 - tau_1), 1e-6);
            else
                kappa_0 = 7.5 * (tau_1 - 1/3);
            end

            % 等价移位指数 exp(k*(t^2-1)) 避免大 k 时 exp(k) 溢出
            A_func = @(k) integral(@(t) (t.^2) .* exp(k .* (t.^2 - 1)), 0, 1) / ...
                          integral(@(t) exp(k .* (t.^2 - 1)), 0, 1);
            obj_func = @(k) A_func(k) - tau_1;

            options = optimset('Display', 'off');
            try
                kappa_W = fzero(obj_func, kappa_0, options);
            catch
                kappa_W = kappa_0;
            end
        else
            kappa_W = 0;
        end

        % --- B. Fisher 分布 Kappa (矢量方向拟合) ---
        dots = pts * c_vec';
        s_dots = sign(dots);
        s_dots(s_dots == 0) = 1;
        pts_aligned = pts .* s_dots;
        R_vec = sum(pts_aligned .* w, 1);
        R_bar = norm(R_vec) / w_total;
        kappa_F = 1 / max(1 - R_bar, 1e-9);

        % --- C. 计算期望 E[sin(gamma)] (移位防溢出) ---
        pdf_func = @(g) sin(g) .* exp(kappa_F .* (cos(g) - 1));
        norm_const = integral(pdf_func, 0, pi);
        expected_val_func = @(g) sin(g) .* pdf_func(g);
        E_sin_gamma = integral(expected_val_func, 0, pi) / norm_const;

        cluster_stats(j, :) = [j, c_ang(1), c_ang(2), kappa_W, kappa_F, ...
                               pct_total_raw, pct_total_weighted, ...
                               n_total, bh_count, out_count, E_sin_gamma];
    end

    % --- 3. 生成表格与可选导出 ---
    T_fractures = table((1:N_samples)', DipDir(:), Dip(:), Weights(:), Source(:), best_labels(:), ...
        'VariableNames', {'Fracture_ID', 'DipDirection', 'DipAngle', 'Terzaghi_Weight', 'Source_Type', 'Cluster_ID'});

    T_clusters = array2table(cluster_stats, ...
        'VariableNames', {'Cluster_ID', 'Centroid_DipDir', 'Centroid_Dip', 'Watson_Kappa', 'Fisher_Kappa', ...
                          'Raw_Pct', 'Weighted_Pct', 'Raw_Total', 'Raw_BH', 'Raw_Out', 'E_sin_gamma'});

    if ~isempty(pathResults)
        if ~exist(pathResults, 'dir'), mkdir(pathResults); end
        outputFile = fullfile(pathResults, 'Fracture_Analysis_Report.xlsx');
        writetable(T_fractures, outputFile, 'Sheet', 'Fracture_Details');
        writetable(T_clusters, outputFile, 'Sheet', 'Cluster_Statistics');
        fprintf('=> 成功！所有结果已整合导出至 Excel: %s\n', outputFile);
    end
end
