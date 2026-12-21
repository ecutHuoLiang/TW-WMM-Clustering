function [Weights, sin_angle, info] = compute_terzaghi_weights(Poles, mode, param1_deg, param2_deg, min_angle_deg, normalize_flag)
% COMPUTE_TERZAGHI_WEIGHTS  计算露头面或钻孔取样的三维太沙基（Terzaghi）校正权重
%
% 输入参数:
%   Poles          - N x 3 裂隙单位法向量矩阵 (ENU 上半球: [l, m, n])
%                    l = sin(dip)*sin(dip_dir), m = sin(dip)*cos(dip_dir), n = cos(dip)
%   mode           - 取样模式: 'outcrop' (露头取样) 或 'borehole' (钻孔取样)
%   param1_deg     - 露头模式: 露头面倾向 (DipDir, 0~360°); 钻孔模式: 钻孔方位角 (Trend, 0~360°)
%   param2_deg     - 露头模式: 露头面倾角 (Dip, 0~90°);     钻孔模式: 钻孔倾伏角 (Plunge, 0~90°, 竖直向下=90°)
%   min_angle_deg  - 采样盲区最小截断角 (度)，推荐露头 15°、钻孔 10° (默认 15°)
%   normalize_flag - 是否保样本量归一化 (sum(W) = N)，默认 false (保留原始太沙基权重 >= 1)
%
% 输出参数:
%   Weights        - N x 1 太沙基校正权重向量
%   sin_angle      - N x 1 夹角正弦值 (露头为 sin(gamma)，钻孔为 sin(alpha))
%   info           - 结构体，记录截断条数、最大权重、平均权重等诊断信息

    if nargin < 5 || isempty(min_angle_deg),  min_angle_deg  = 15.0;  end
    if nargin < 6 || isempty(normalize_flag), normalize_flag = false; end

    N = size(Poles, 1);
    sin_min = sin(deg2rad(max(1.0, min(45.0, min_angle_deg))));

    switch lower(strtrim(char(mode)))
        case {'outcrop', '露头', '露头取样'}
            % 露头面单位法向量 n_w (ENU)
            dd_w  = deg2rad(param1_deg);
            dip_w = deg2rad(param2_deg);
            n_w   = [sin(dip_w) * sin(dd_w); sin(dip_w) * cos(dd_w); cos(dip_w)];

            % 裂隙面与露头面锐二面角 gamma: cos(gamma) = |n · n_w|, sin(gamma) = sqrt(1 - cos^2)
            cos_gamma = min(1.0, abs(Poles * n_w));
            sin_angle = sqrt(max(0.0, 1.0 - cos_gamma.^2));

            mode_desc = sprintf('露头取样 (露头面 %g°/%g°)', param1_deg, param2_deg);

        case {'borehole', '钻孔', '钻孔取样'}
            % 钻孔轴线单位方向向量 u_bh (ENU, 向下倾伏为正 Plunge, Z 为负)
            tr_rad = deg2rad(param1_deg);
            pl_rad = deg2rad(param2_deg);
            u_bh   = [cos(pl_rad) * sin(tr_rad); cos(pl_rad) * cos(tr_rad); -sin(pl_rad)];

            % 钻孔轴线与裂隙面交角 alpha: sin(alpha) = |n · u_bh|
            % 特例检验: 竖直钻孔 (Plunge=90°) -> u_bh=[0;0;-1] -> sin(alpha)=cos(dip)
            sin_angle = min(1.0, abs(Poles * u_bh));

            mode_desc = sprintf('钻孔取样 (方位 %g°/倾伏 %g°)', param1_deg, param2_deg);

        otherwise
            error('TW_WMM:InvalidMode', '不支持的取样模式 "%s"，请使用 ''outcrop'' 或 ''borehole''。', char(mode));
    end

    capped_mask = (sin_angle < sin_min);
    Weights = 1.0 ./ max(sin_angle, sin_min);

    if normalize_flag && sum(Weights) > 0
        Weights = Weights * (N / sum(Weights));
    end

    info = struct( ...
        'mode',          char(mode), ...
        'mode_desc',     mode_desc, ...
        'min_angle_deg', min_angle_deg, ...
        'n_capped',      sum(capped_mask), ...
        'w_min',         min(Weights), ...
        'w_mean',        mean(Weights), ...
        'w_max',         max(Weights), ...
        'w_sum',         sum(Weights));
end
