function fig = plot_k_optimization(K_range, K_eval, best_k, colors, output_folder, file_name)
% PLOT_K_OPTIMIZATION  Top-SCI single-column K-optimization curve (8.4 x 6.0 cm, English, PNG + SVG).
%
%   fig = plot_k_optimization(K_range, K_eval, best_k, colors, output_folder, file_name)

    if nargin < 6 || isempty(file_name),     file_name     = 'K_Optimization_SCI'; end
    if nargin < 5 || isempty(output_folder), output_folder = pwd; end
    if nargin < 4 || isempty(colors)
        colors = [0.1216, 0.4706, 0.7059; ...
                  0.8902, 0.1020, 0.1098];
    end

    fontName = 'Arial';
    fontSize = 8;
    figW = 8.4;   % Standard SCI single-column width (84 mm)
    figH = 6.0;   % Height (60 mm)

    fig = figure('Color', 'w', 'Units', 'centimeters', 'Position', [5, 5, figW, figH]);
    ax  = axes(fig, 'Position', [0.16, 0.17, 0.68, 0.72]);
    hold(ax, 'on');

    % Left Y-axis: WWCSS
    yyaxis(ax, 'left');
    plot(ax, K_range, K_eval(:, 1), '-o', 'LineWidth', 1.1, 'MarkerSize', 4.8, ...
        'MarkerEdgeColor', colors(1, :), 'MarkerFaceColor', 'w', 'Color', colors(1, :));
    ylabel(ax, 'Within-Cluster Sum of Squares (WWCSS)', 'FontName', fontName, 'FontSize', fontSize);
    ax.YColor = colors(1, :);

    % Right Y-axis: Mean Silhouette Coefficient
    yyaxis(ax, 'right');
    plot(ax, K_range, K_eval(:, 2), '-s', 'LineWidth', 1.1, 'MarkerSize', 4.8, ...
        'MarkerEdgeColor', colors(2, :), 'MarkerFaceColor', 'w', 'Color', colors(2, :));
    ylabel(ax, 'Mean Silhouette Coefficient', 'FontName', fontName, 'FontSize', fontSize);
    ax.YColor = colors(2, :);

    opt_idx = find(K_range == best_k, 1);
    if ~isempty(opt_idx)
        plot(ax, best_k, K_eval(opt_idx, 2), 'p', 'MarkerSize', 10.5, ...
            'MarkerEdgeColor', [0.75, 0.05, 0.05], 'MarkerFaceColor', [1.0, 0.85, 0.0], 'LineWidth', 0.7);
    end

    ax.Box           = 'on';
    ax.XMinorTick    = 'on';
    ax.YMinorTick    = 'on';
    ax.TickDir       = 'in';
    ax.LineWidth     = 0.75;
    ax.GridLineStyle = ':';
    ax.GridAlpha     = 0.35;
    grid(ax, 'on');
    xlabel(ax, 'Number of Clusters (K)', 'FontName', fontName, 'FontSize', fontSize);
    set(ax, 'FontName', fontName, 'FontSize', fontSize - 1);
    xticks(ax, K_range);
    xlim(ax, [min(K_range) - 0.5, max(K_range) + 0.5]);
    title(ax, sprintf('Optimal Cluster Selection (K* = %d)', best_k), ...
        'FontName', fontName, 'FontSize', fontSize, 'FontWeight', 'bold');

    export_sci_figure(fig, fullfile(output_folder, file_name), figW, figH, 600);
end
