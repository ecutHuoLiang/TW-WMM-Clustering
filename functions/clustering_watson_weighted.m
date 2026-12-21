function [best_k, best_labels, best_centroids, K_eval, best_history] = clustering_watson_weighted(Poles, Weights, K_range, replicates, max_iter, varargin)
% CLUSTERING_WATSON_WEIGHTED 优化的带权重黎曼流形聚类（保留原核心算法）
% 如果需要自动保存收敛过程 Excel，请传入第 6 个参数 save_path（传空字符串则跳过写盘）

    save_path = '';
    if nargin >= 6 && ~isempty(varargin{1})
        save_path = varargin{1};
    end

    [N_samples, ~] = size(Poles);
    num_K = length(K_range);
    K_eval = zeros(num_K, 2);

    best_k = 0; best_labels = []; best_centroids = [];
    best_history = [];
    max_sil = -inf;

    fprintf('开始优化版 Watson 聚类寻优 (K = %d to %d)...\n', min(K_range), max(K_range));
    for k_idx = 1:num_K
        curr_K = K_range(k_idx);
        current_best_inertia = inf;
        temp_labels = []; temp_centroids = [];
        best_rep_history = [];

        for rep = 1:replicates
            % --- 改进 1：采用 Watson-K-means++ 概率初始化 ---
            centroids = zeros(curr_K, 3);
            centroids(1, :) = Poles(randi(N_samples), :);

            for k = 2:curr_K
                dist_to_centers = zeros(N_samples, k - 1);
                for c = 1:k - 1
                    dist_to_centers(:, c) = 1 - abs(Poles * centroids(c, :)');
                end
                min_dists = min(dist_to_centers, [], 2);

                probs = (min_dists.^2) .* Weights;
                if sum(probs) <= 0
                    probs = ones(N_samples, 1) / N_samples;
                else
                    probs = probs / sum(probs);
                end

                cum_probs = cumsum(probs);
                cum_probs(end) = 1.0;
                centroids(k, :) = Poles(find(cum_probs >= rand, 1), :);
            end
            labels = zeros(N_samples, 1);

            temp_history = zeros(1, max_iter);

            for iter = 1:max_iter
                % E步: 分配标签 (最大化绝对点积)
                [max_abs_dot, new_labels] = max(abs(Poles * centroids'), [], 2);

                % 计算并记录当次迭代的加权组内误差
                dists_iter = acos(min(1, max(-1, max_abs_dot)));
                current_inertia = sum(Weights .* (dists_iter.^2));
                temp_history(iter) = current_inertia;

                % 收敛判断与截断
                if isequal(new_labels, labels)
                    temp_history = temp_history(1:iter);
                    break;
                end
                labels = new_labels;

                % M步: 更新加权结构张量质心
                for j = 1:curr_K
                    idx = (labels == j);
                    if ~any(idx)
                        centroids(j, :) = Poles(randi(N_samples), :);
                        continue;
                    end

                    W_sub = Weights(idx);
                    P_sub = Poles(idx, :);
                    T = (P_sub .* W_sub)' * P_sub;

                    [V, D_eig] = eig(T);
                    [~, max_idx] = max(diag(D_eig));
                    centroids(j, :) = V(:, max_idx)';
                end
            end

            inertia = temp_history(end);

            if inertia < current_best_inertia
                current_best_inertia = inertia;
                temp_labels = labels;
                temp_centroids = centroids;
                best_rep_history = temp_history;
            end
        end

        % 4. 计算轮廓系数 (评价指标)
        S = silhouette_watson(Poles, temp_labels);
        mean_s = mean(S);

        K_eval(k_idx, :) = [current_best_inertia, mean_s];
        fprintf('  K = %d | 加权误差: %10.4f | 轮廓系数: %.4f\n', curr_K, current_best_inertia, mean_s);

        % 寻优决策逻辑
        if mean_s > max_sil
            max_sil = mean_s; best_k = curr_K;
            best_labels = temp_labels; best_centroids = temp_centroids;
            best_history = best_rep_history;
        end
    end

    % --- 5. 最终整理（按加权发育程度降序重排） ---
    final_cluster_weights = arrayfun(@(x) sum(Weights(best_labels == x)), 1:best_k);
    [~, sort_idx] = sort(final_cluster_weights, 'descend');

    relabel_map = zeros(1, best_k);
    relabel_map(sort_idx) = 1:best_k;
    best_labels = reshape(relabel_map(best_labels), [], 1);
    best_centroids = best_centroids(sort_idx, :);

    fprintf('--- 寻优完成，推荐最优 K = %d ---\n', best_k);

    % 可选导出收敛过程至 Excel
    if ~isempty(save_path)
        iters = (1:length(best_history))';
        best_history = best_history(:);
        T = table(iters, best_history, 'VariableNames', {'Iteration', 'Objective_Function'});
        if ~exist(save_path, 'dir'), mkdir(save_path); end
        excel_file = fullfile(save_path, sprintf('Convergence_weighted_watson_K%d.xlsx', best_k));
        writetable(T, excel_file);
        fprintf('>> 收敛过程数据已导出至 Excel: %s\n', excel_file);
    end
end
