function fig = plot_schmidt_scatter1(DipDir, Dip, labels, Source, centroids, colors, output_folder, file_name)
% PLOT_SCHMIDT_SCATTER1  Top-SCI single-column lower-hemisphere Schmidt scatter (8.4 x 6.0 cm, English, PNG + SVG).

    if nargin < 8 || isempty(file_name),     file_name     = 'Schmidt_Scatter_LowerHemi_SCI'; end
    if nargin < 7 || isempty(output_folder), output_folder = pwd; end

    fontName = 'Arial';
    fontSize = 8;
    lgdSize  = 7;
    figW = 8.4;   % Standard SCI single-column width (84 mm)
    figH = 6.0;

    fig = figure('Color', 'w', 'Units', 'centimeters', 'Position', [5, 5, figW, figH]);
    ax  = axes(fig, 'Position', [-0.03, 0.05, 0.72, 0.88]);
    hold(ax, 'on'); axis(ax, 'equal');
    axis(ax, [-1.20, 1.20, -1.20, 1.20]);
    axis(ax, 'off');

    % Lower-hemisphere equal-area pole projection
    Pole_Trend = mod(DipDir + 180, 360);
    R = sin(deg2rad(Dip) / 2) * sqrt(2);
    X = R .* sin(deg2rad(Pole_Trend));
    Y = R .* cos(deg2rad(Pole_Trend));

    % Stereonet grid
    theta_circle = linspace(0, 2*pi, 300);
    for dip_val = 10:10:80
        r_val = sin(deg2rad(dip_val) / 2) * sqrt(2);
        if mod(dip_val, 30) == 0
            plot(ax, r_val * cos(theta_circle), r_val * sin(theta_circle), ':', 'Color', [0.58 0.58 0.58], 'LineWidth', 0.45);
            text(ax, r_val, -0.04, sprintf('%d°', dip_val), 'HorizontalAlignment', 'center', ...
                'VerticalAlignment', 'top', 'FontName', fontName, 'FontSize', 6.5, 'Color', [0.35 0.35 0.35]);
        else
            plot(ax, r_val * cos(theta_circle), r_val * sin(theta_circle), ':', 'Color', [0.78 0.78 0.78], 'LineWidth', 0.30);
        end
    end
    for az_val = 0:10:350
        if mod(az_val, 30) == 0
            plot(ax, [0, sin(deg2rad(az_val))], [0, cos(deg2rad(az_val))], ':', 'Color', [0.58 0.58 0.58], 'LineWidth', 0.45);
        else
            plot(ax, [0, sin(deg2rad(az_val))], [0, cos(deg2rad(az_val))], ':', 'Color', [0.78 0.78 0.78], 'LineWidth', 0.30);
        end
    end
    plot(ax, cos(theta_circle), sin(theta_circle), 'k-', 'LineWidth', 0.75);

    % Scatter by source & cluster
    K = size(centroids, 1);
    for k = 1:K
        ck = colors(mod(k - 1, size(colors, 1)) + 1, :);
        idx1 = (labels == k & Source == 1);
        if any(idx1)
            scatter(ax, X(idx1), Y(idx1), 13, 'MarkerFaceColor', ck, ...
                'MarkerEdgeColor', 'none', 'Marker', 's', 'MarkerFaceAlpha', 0.65);
        end
        idx2 = (labels == k & Source == 2);
        if any(idx2)
            scatter(ax, X(idx2), Y(idx2), 11, 'MarkerFaceColor', ck, ...
                'MarkerEdgeColor', [0.15 0.15 0.15], 'Marker', 'o', 'LineWidth', 0.35, 'MarkerFaceAlpha', 0.85);
        end
    end

    % Cluster centroids
    for k = 1:K
        ck = colors(mod(k - 1, size(colors, 1)) + 1, :);
        c_vec = centroids(k, :);
        if c_vec(3) < 0, c_vec = -c_vec; end
        c_dip   = rad2deg(acos(min(1, max(0, c_vec(3)))));
        c_trend = mod(mod(rad2deg(atan2(c_vec(1), c_vec(2))), 360) + 180, 360);
        c_R     = sin(deg2rad(c_dip) / 2) * sqrt(2);
        plot(ax, c_R * sin(deg2rad(c_trend)), c_R * cos(deg2rad(c_trend)), 'p', ...
            'MarkerSize', 8.5, 'MarkerFaceColor', ck, 'MarkerEdgeColor', 'k', 'LineWidth', 0.65);
    end

    % Azimuth labels
    r_text = 1.14;
    for az_val = 0:30:330
        text(ax, r_text * sin(deg2rad(az_val)), r_text * cos(deg2rad(az_val)), sprintf('%d°', az_val), ...
            'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
            'FontName', fontName, 'FontSize', 7, 'FontWeight', 'bold');
    end

    % Legend
    h_lgd = gobjects(0); lgd_txt = {};
    for k = 1:K
        ck = colors(mod(k - 1, size(colors, 1)) + 1, :);
        h_lgd(end+1) = scatter(ax, nan, nan, 24, 's', 'MarkerFaceColor', ck, 'MarkerEdgeColor', 'none'); %#ok<AGROW>
        lgd_txt{end+1} = sprintf('Set %d', k); %#ok<AGROW>
    end
    if any(Source == 1)
        h_lgd(end+1) = plot(ax, nan, nan, 's', 'MarkerFaceColor', [0.5 0.5 0.5], 'MarkerEdgeColor', 'none', 'MarkerSize', 4.8);
        lgd_txt{end+1} = 'Outcrop';
    end
    if any(Source == 2)
        h_lgd(end+1) = plot(ax, nan, nan, 'o', 'MarkerFaceColor', [0.5 0.5 0.5], 'MarkerEdgeColor', [0.15 0.15 0.15], 'MarkerSize', 4.0, 'LineWidth', 0.45);
        lgd_txt{end+1} = 'Borehole';
    end
    h_lgd(end+1) = plot(ax, nan, nan, 'p', 'MarkerFaceColor', [0.5 0.5 0.5], 'MarkerEdgeColor', 'k', 'MarkerSize', 7.0, 'LineWidth', 0.65);
    lgd_txt{end+1} = 'Centroid';

    legend(ax, h_lgd, lgd_txt, 'Position', [0.68, 0.34, 0.28, 0.52], ...
        'FontName', fontName, 'FontSize', lgdSize, 'Box', 'off');

    remark_text = {sprintf('N = %d poles', numel(DipDir)), 'Lower Hemisphere', 'Equal-Area'};
    annotation(fig, 'textbox', [0.64, 0.03, 0.34, 0.24], 'String', remark_text, ...
        'EdgeColor', 'none', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
        'FontName', fontName, 'FontSize', 6.5, 'Color', [0.25 0.25 0.25]);

    export_sci_figure(fig, fullfile(output_folder, file_name), figW, figH, 600);
end
