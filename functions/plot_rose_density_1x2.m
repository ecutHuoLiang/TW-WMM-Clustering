function fig = plot_rose_density_1x2(DipDir, Dip, roseMode, projMode, bandwidth, output_folder, filePrefix, figSizeCm)
% PLOT_ROSE_DENSITY_1X2  Top-SCI double-column 1x2 figure: (a) Rose Diagram + (b) Pole Density Contours.
%
%   Default physical size: 17.4 cm x 6.8 cm (Springer Nature / RMRE / Acta Geotechnica
%   standard double-column width). All annotations are in publication-grade English
%   (Arial 8 pt labels, 7 pt ticks). Exports 600 DPI PNG + vector SVG.

    if nargin < 3 || isempty(roseMode),   roseMode   = 'strike'; end
    if nargin < 4 || isempty(projMode),   projMode   = 'lower';  end
    if nargin < 5 || isempty(bandwidth),  bandwidth  = 0.07;     end
    if nargin < 6,                        output_folder = '';    end
    if nargin < 7 || isempty(filePrefix), filePrefix = 'TW_WMM_Rose_Density_1x2_SCI'; end
    if nargin < 8 || isempty(figSizeCm),  figSizeCm  = [17.4, 6.8]; end

    fontName = 'Arial';
    fontSize = 8;
    figW = figSizeCm(1);
    figH = figSizeCm(2);

    fig = figure('Color', 'w', 'Units', 'centimeters', 'Position', [3, 3, figW, figH]);

    % ==================== Panel (a): Symmetric Rose Diagram ====================
    pax = polaraxes(fig, 'Position', [0.040, 0.075, 0.335, 0.715]);
    hold(pax, 'on');

    dd_clean = DipDir(~isnan(DipDir));
    if strcmpi(roseMode, 'strike')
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
    colormap(pax, cmap_rose);

    for i = 1:length(counts)
        if counts(i) > 0
            th_s     = deg2rad(edges(i));
            th_e     = deg2rad(edges(i + 1));
            th_arc   = linspace(th_s, th_e, 20);
            rho_arc  = repmat(counts(i), 1, 20);
            th_poly  = [th_s, th_arc, th_e, th_s];
            rho_poly = [0, rho_arc, 0, 0];

            clr_idx = max(1, min(256, round((counts(i) / max_count) * 255) + 1));
            patch(pax, 'XData', th_poly, 'YData', rho_poly, ...
                'FaceColor', cmap_rose(clr_idx, :), 'EdgeColor', 'k', ...
                'LineWidth', 0.45, 'FaceAlpha', 0.95);
        end
    end

    pax.ThetaZeroLocation = 'top';
    pax.ThetaDir          = 'clockwise';
    pax.ThetaTick         = 0:45:315;
    pax.ThetaTickLabels   = {'N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'};
    pax.FontName          = fontName;
    pax.FontSize          = 7.5;
    pax.FontWeight        = 'bold';
    pax.GridLineStyle     = '--';
    pax.GridColor         = [0.45 0.45 0.45];
    pax.GridAlpha         = 0.5;
    pax.LineWidth         = 0.7;

    tick_step = max(1, ceil(max_count / 4));
    y_ticks   = tick_step : tick_step : max_count;
    if isempty(y_ticks), y_ticks = max_count; end
    pax.RTick         = y_ticks;
    pax.RTickLabels   = string(y_ticks);
    pax.RAxisLocation = 15;
    pax.CLim          = [0, max_count];

    cbar1 = colorbar(pax);
    cbar1.Position         = [0.405, 0.14, 0.016, 0.68];
    cbar1.Label.String     = 'Frequency (count)';
    cbar1.Label.FontName   = fontName;
    cbar1.Label.FontSize   = fontSize;
    cbar1.Label.FontWeight = 'normal';
    set(cbar1, 'FontName', fontName, 'FontSize', 7);

    title(pax, roseTitle, 'FontName', fontName, 'FontSize', fontSize + 0.5, 'FontWeight', 'bold');

    % ==================== Panel (b): Pole Density Contours ====================
    ax2 = axes(fig, 'Position', [0.515, 0.075, 0.340, 0.785]);
    hold(ax2, 'on'); axis(ax2, 'equal');
    axis(ax2, [-1.18, 1.18, -1.18, 1.18]);
    axis(ax2, 'off');

    if strcmpi(projMode, 'upper')
        Pole_Trend = mod(DipDir, 360);
        hemiStr    = 'Upper Hemisphere';
    else
        Pole_Trend = mod(DipDir + 180, 360);
        hemiStr    = 'Lower Hemisphere';
    end
    R = sin(deg2rad(Dip) / 2) * sqrt(2);
    X = R .* sin(deg2rad(Pole_Trend));
    Y = R .* cos(deg2rad(Pole_Trend));

    grid_res  = 350;
    grid_pts  = linspace(-1, 1, grid_res);
    [Xq, Yq]  = meshgrid(grid_pts, grid_pts);
    in_circle = sqrt(Xq.^2 + Yq.^2) <= 1.001;

    density_vals = compute_kde_2d(X, Y, Xq(in_circle), Yq(in_circle), bandwidth);
    Zq = nan(size(Xq));
    Zq(in_circle) = density_vals;

    contourf(ax2, Xq, Yq, Zq, 25, 'LineColor', 'none');
    custom_map = [ ...
        1.00, 1.00, 1.00; ...
        0.15, 0.25, 0.55; ...
        0.20, 0.60, 0.80; ...
        0.40, 0.80, 0.50; ...
        0.95, 0.90, 0.20];
    cmap_dens = interp1(1:5, custom_map, linspace(1, 5, 256));
    colormap(ax2, cmap_dens);
    ax2.CLim = [0, 100];

    scatter(ax2, X, Y, 5, [0.1 0.1 0.1], 'filled', 'MarkerFaceAlpha', 0.22, 'HandleVisibility', 'off');
    [~, hLine] = contour(ax2, Xq, Yq, Zq, [20 40 60 80], 'Color', [0.3 0.3 0.3], 'LineWidth', 0.4);
    if ~isempty(hLine) && isprop(hLine, 'EdgeAlpha')
        hLine.EdgeAlpha = 0.45;
    end

    theta_circle = linspace(0, 2*pi, 300);
    gridColor = [0.5 0.5 0.5];
    for dip_val = 10:10:80
        r_val = sin(deg2rad(dip_val) / 2) * sqrt(2);
        plot(ax2, r_val * cos(theta_circle), r_val * sin(theta_circle), ':', 'Color', gridColor, 'LineWidth', 0.35);
        if mod(dip_val, 30) == 0
            text(ax2, r_val, -0.04, sprintf('%d°', dip_val), 'HorizontalAlignment', 'center', ...
                'VerticalAlignment', 'top', 'FontName', fontName, 'FontSize', 6.5, 'Color', gridColor);
        end
    end
    for az_val = 0:30:350
        plot(ax2, [0, sin(deg2rad(az_val))], [0, cos(deg2rad(az_val))], ':', 'Color', gridColor, 'LineWidth', 0.35);
    end
    plot(ax2, cos(theta_circle), sin(theta_circle), 'k-', 'LineWidth', 0.75);

    r_text = 1.13;
    for az_val = 0:30:330
        text(ax2, r_text * sin(deg2rad(az_val)), r_text * cos(deg2rad(az_val)), sprintf('%d°', az_val), ...
            'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
            'FontName', fontName, 'FontSize', 7, 'FontWeight', 'bold');
    end

    cbar2 = colorbar(ax2, 'Location', 'eastoutside');
    cbar2.Position         = [0.895, 0.14, 0.016, 0.68];
    cbar2.Label.String     = 'Relative Pole Density (%)';
    cbar2.Label.FontName   = fontName;
    cbar2.Label.FontSize   = fontSize;
    cbar2.Label.FontWeight = 'normal';
    set(cbar2, 'FontName', fontName, 'FontSize', 7);

    title(ax2, sprintf('(b) Pole Density Contours (%s, h = %.2f)', hemiStr, bandwidth), ...
        'FontName', fontName, 'FontSize', fontSize + 0.5, 'FontWeight', 'bold');

    if ~isempty(output_folder)
        export_sci_figure(fig, fullfile(output_folder, filePrefix), figW, figH, 600);
    end
end
