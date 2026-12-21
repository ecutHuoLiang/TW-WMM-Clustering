function density_pct = compute_kde_2d(X, Y, Xq, Yq, bandwidth)
% COMPUTE_KDE_2D  计算二维极点投影坐标的高斯核密度估计 (归一化至 0~100%)
%
%   优先调用 MATLAB Statistics and Machine Learning Toolbox 的 ksdensity
%   （与原 plot_schmidt_density_contour.m 数值完全一致）；若未安装该工具箱，
%   自动无缝降级为等价的纯 MATLAB 向量化二维各向同性高斯核密度计算。
%
% 输入参数:
%   X, Y      - N x 1 散点投影坐标
%   Xq, Yq    - M x 1 待求值网格点坐标（圆内有效点）
%   bandwidth - 高斯核带宽 (默认 0.07)
%
% 输出参数:
%   density_pct - M x 1 相对极点密度 (0~100%)

    if nargin < 5 || isempty(bandwidth), bandwidth = 0.07; end
    X  = X(:);  Y  = Y(:);
    Xq = Xq(:); Yq = Yq(:);

    if exist('ksdensity', 'file') ~= 0
        [d_vals, ~] = ksdensity([X, Y], [Xq, Yq], 'Bandwidth', bandwidth);
    else
        % 纯 MATLAB 等价二维高斯核密度估计（分块计算避免大网格内存峰值）
        M = numel(Xq);
        d_vals = zeros(M, 1);
        inv_2h2 = 1.0 / (2.0 * bandwidth^2);
        chunkSize = 4000;
        for s = 1:chunkSize:M
            e = min(M, s + chunkSize - 1);
            dx = Xq(s:e) - X';
            dy = Yq(s:e) - Y';
            d_vals(s:e) = sum(exp(-(dx.^2 + dy.^2) * inv_2h2), 2);
        end
    end

    max_d = max(d_vals);
    if max_d > 0
        density_pct = (d_vals / max_d) * 100.0;
    else
        density_pct = zeros(size(d_vals));
    end
end
