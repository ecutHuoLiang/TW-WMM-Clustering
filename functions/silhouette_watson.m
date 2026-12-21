function S = silhouette_watson(Poles, idx)
    n = size(Poles, 1);
    S = zeros(n, 1);
    % 计算测地线距离矩阵 D_ij = acos(|ni' * nj|)
    cos_dist = abs(Poles * Poles');
    cos_dist = max(-1, min(1, cos_dist));    % 考虑到数值稳定性，进行 clamp 处理
    D = acos(cos_dist);
    
    clusters = unique(idx);
    num_clusters = length(clusters);
    
    for i = 1:n
        % a_i: 与同簇其他点的平均距离
        same_cluster = (idx == idx(i));
        if sum(same_cluster) > 1
            a_i = sum(D(i, same_cluster)) / (sum(same_cluster) - 1);
        else
            a_i = 0;
        end
        
        % b_i: 与最近的其他簇的平均距离
        b_i = inf;
        for c = 1:num_clusters
            if clusters(c) == idx(i), continue; end
            other_cluster = (idx == clusters(c));
            avg_dist_other = mean(D(i, other_cluster));
            if avg_dist_other < b_i
                b_i = avg_dist_other;
            end
        end

        if max(a_i, b_i) > 0
            S(i) = (b_i - a_i) / max(a_i, b_i);
        else
            S(i) = 0;
        end
    end
end

