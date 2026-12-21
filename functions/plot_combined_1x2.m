function fig = plot_combined_1x2(K_range, K_eval, best_k, DipDir, Dip, labels, Source, centroids, colors, projMode, output_folder, filePrefix, figSizeCm)
% PLOT_COMBINED_1X2  Top-SCI double-column 1x2 figure: (a) K-Optimization + (b) Clustered Schmidt Scatter.
%
%   Default physical size: 17.4 cm x 6.8 cm (Springer Nature / RMRE / Acta Geotechnica
%   standard double-column width). All annotations are in publication-grade English
%   (Arial 8 pt labels, 7 pt ticks/legend). Exports 600 DPI PNG + vector SVG.

    if nargin < 10 || isempty(projMode),   projMode   = 'lower'; end
    if nargin < 11,                        output_folder = ''; end
    if nargin < 12 || isempty(filePrefix), filePrefix = 'TW_WMM_Cluster_1x2_SCI'; end
    if nargin < 13 || isempty(figSizeCm),  figSizeCm  = [17.4, 6.8]; end

    fontName = 'Arial';
    fontSize = 8;
    figW = figSizeCm(1);
    figH = figSizeCm(2);

    fig = figure('Color', 'w', 'Units', 'centimeters', 'Position', [3, 3, figW, figH]);

    % ==================== Panel (a): K-Optimization Curve ====================
    ax1 = axes(fig, 'Position', [0.072, 0.165, 0.342, 0.715]);
    hold(ax1, 'on');

    c_left  = colors(1, :);
    c_right = colors(2, :);

    yyaxis(ax1, 'left');
    plot(ax1, K_range, K_eval(:, 1), '-o', 'LineWidth', 1.15, 'MarkerSize', 4.8, ...
        'MarkerEdgeColor', c_left, 'MarkerFaceColor', 'w', 'Color', c_left);
    ylabel(ax1, 'Within-Cluster Sum of Squares (WWCSS)', 'FontName', fontName, 'FontSize', fontSize);
    ax1.YColor = c_left;

    yyaxis(ax1, 'right');
    plot(ax1, K_range, K_eval(:, 2), '-s', 'LineWidth', 1.15, 'MarkerSize', 4.8, ...
        'MarkerEdgeColor', c_right, 'MarkerFaceColor', 'w', 'Color', c_right);
    ylabel(ax1, 'Mean Silhouette Coefficient', 'FontName', fontName, 'FontSize', fontSize);
    ax1.YColor = c_right;

    opt_idx = find(K_range == best_k, 1);
    if ~isempty(opt_idx)
        plot(ax1, best_k, K_eval(opt_idx, 2), 'p', 'MarkerSize', 11, ...
            'MarkerEdgeColor', [0.75, 0.05, 0.05], 'MarkerFaceColor', [1.0, 0.85, 0.0], 'LineWidth', 0.75);
    end

    ax1.Box           = 'on';
    ax1.XMinorTick    = 'on';
    ax1.YMinorTick    = 'on';
    ax1.TickDir       = 'in';
    ax1.LineWidth     = 0.75;
    ax1.GridLineStyle = ':';
    ax1.GridAlpha     = 0.35;
    grid(ax1, 'on');
    xlabel(ax1, 'Number of Clusters (K)', 'FontName', fontName, 'FontSize', fontSize);
    set(ax1, 'FontName', fontName, 'FontSize', fontSize - 1);
    xticks(ax1, K_range);
    xlim(ax1, [min(K_range) - 0.5, max(K_range) + 0.5]);
    title(ax1, sprintf('(a) Optimal Cluster Selection (K* = %d)', best_k), ...
        'FontName', fontName, 'FontSize', fontSize + 0.5, 'FontWeight', 'bold');

    % ==================== Panel (b): Clustered Schmidt Scatter ====================
    ax2 = axes(fig, 'Position', [0.512, 0.075, 0.335, 0.785]);
    hold(ax2, 'on');
    axis(ax2, 'equal');
    axis(ax2, [-1.18, 1.18, -1.18, 1.18]);
    axis(ax2, 'off');

    isUpper = strcmpi(projMode, 'upper');
    if isUpper
        Pole_Trend = mod(DipDir, 360);
        hemiStr    = 'Upper Hemisphere';
    else
        Pole_Trend = mod(DipDir + 180, 360);
        hemiStr    = 'Lower Hemisphere';
    end
    R = sin(deg2rad(Dip) / 2) * sqrt(2);
    X = R .* sin(deg2rad(Pole_Trend));
    Y = R .* cos(deg2rad(Pole_Trend));

    % Stereonet grid
    theta_circle = linspace(0, 2*pi, 300);
    for dip_val = 10:10:80
        r_val = sin(deg2rad(dip_val) / 2) * sqrt(2);
        if mod(dip_val, 30) == 0
            plot(ax2, r_val * cos(theta_circle), r_val * sin(theta_circle), ':', 'Color', [0.58 0.58 0.58], 'LineWidth', 0.45);
            text(ax2, r_val, -0.04, sprintf('%d°', dip_val), 'HorizontalAlignment', 'center', ...
                'VerticalAlignment', 'top', 'FontName', fontName, 'FontSize', 6.5, 'Color', [0.35 0.35 0.35]);
        else
            plot(ax2, r_val * cos(theta_circle), r_val * sin(theta_circle), ':', 'Color', [0.78 0.78 0.78], 'LineWidth', 0.30);
        end
    end
    for az_val = 0:10:350
        if mod(az_val, 30) == 0
            plot(ax2, [0, sin(deg2rad(az_val))], [0, cos(deg2rad(az_val))], ':', 'Color', [0.58 0.58 0.58], 'LineWidth', 0.45);
        else
            plot(ax2, [0, sin(deg2rad(az_val))], [0, cos(deg2rad(az_val))], ':', 'Color', [0.78 0.78 0.78], 'LineWidth', 0.30);
        end
    end
    plot(ax2, cos(theta_circle), sin(theta_circle), 'k-', 'LineWidth', 0.75);

    % Scatter by source & cluster
    K = size(centroids, 1);
    for k = 1:K
        ck = colors(mod(k - 1, size(colors, 1)) + 1, :);
        idx1 = (labels == k & Source == 1);
        if any(idx1)
            scatter(ax2, X(idx1), Y(idx1), 15, 'MarkerFaceColor', ck, ...
                'MarkerEdgeColor', 'none', 'Marker', 's', 'MarkerFaceAlpha', 0.65);
        end
        idx2 = (labels == k & Source == 2);
        if any(idx2)
            scatter(ax2, X(idx2), Y(idx2), 14, 'MarkerFaceColor', ck, ...
                'MarkerEdgeColor', [0.15 0.15 0.15], 'Marker', 'o', 'LineWidth', 0.35, 'MarkerFaceAlpha', 0.85);
        end
    end

    % Cluster centroids
    for k = 1:K
        ck = colors(mod(k - 1, size(colors, 1)) + 1, :);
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
        plot(ax2, c_R * sin(deg2rad(c_trend)), c_R * cos(deg2rad(c_trend)), 'p', ...
            'MarkerSize', 9, 'MarkerFaceColor', ck, 'MarkerEdgeColor', 'k', 'LineWidth', 0.7);
    end

    % Azimuth labels
    r_text = 1.13;
    for az_val = 0:30:330
        text(ax2, r_text * sin(deg2rad(az_val)), r_text * cos(deg2rad(az_val)), sprintf('%d°', az_val), ...
            'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
            'FontName', fontName, 'FontSize', 7, 'FontWeight', 'bold');
    end

    title(ax2, sprintf('(b) Clustered Pole Projection (%s, N = %d)', hemiStr, numel(DipDir)), ...
        'FontName', fontName, 'FontSize', fontSize + 0.5, 'FontWeight', 'bold');

    % English legend
    h_lgd = gobjects(0); lgd_txt = {};
    for k = 1:K
        ck = colors(mod(k - 1, size(colors, 1)) + 1, :);
        h_lgd(end+1) = scatter(ax2, nan, nan, 28, 's', 'MarkerFaceColor', ck, 'MarkerEdgeColor', 'none'); %#ok<AGROW>
        lgd_txt{end+1} = sprintf('Set %d', k); %#ok<AGROW>
    end
    if any(Source == 1)
        h_lgd(end+1) = plot(ax2, nan, nan, 's', 'MarkerFaceColor', [0.5 0.5 0.5], 'MarkerEdgeColor', 'none', 'MarkerSize', 5.0);
        lgd_txt{end+1} = 'Outcrop Joint';
    end
    if any(Source == 2)
        h_lgd(end+1) = plot(ax2, nan, nan, 'o', 'MarkerFaceColor', [0.5 0.5 0.5], 'MarkerEdgeColor', [0.15 0.15 0.15], 'MarkerSize', 4.2, 'LineWidth', 0.45);
        lgd_txt{end+1} = 'Borehole Frac.';
    end
    h_lgd(end+1) = plot(ax2, nan, nan, 'p', 'MarkerFaceColor', [0.5 0.5 0.5], 'MarkerEdgeColor', 'k', 'MarkerSize', 7.5, 'LineWidth', 0.7);
    lgd_txt{end+1} = 'Set Centroid';

    legend(ax2, h_lgd, lgd_txt, 'Position', [0.855, 0.24, 0.135, 0.58], ...
        'FontName', fontName, 'FontSize', 7, 'Box', 'off');

    annotation(fig, 'textbox', [0.845, 0.04, 0.145, 0.14], ...
        'String', {'Equal-Area', 'Schmidt Net'}, ...
        'EdgeColor', 'none', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
        'FontName', fontName, 'FontSize', 6.5, 'Color', [0.35 0.35 0.35]);

    if ~isempty(output_folder)
        export_sci_figure(fig, fullfile(output_folder, filePrefix), figW, figH, 600);
    end
end
