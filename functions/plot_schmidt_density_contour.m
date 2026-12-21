function fig = plot_schmidt_density_contour(DipDir, Dip, output_folder, file_name, projMode, bandwidth)
% PLOT_SCHMIDT_DENSITY_CONTOUR  Top-SCI single-column pole density contour (8.4 x 6.0 cm, English, PNG + SVG).

    if nargin < 6 || isempty(bandwidth),     bandwidth     = 0.07; end
    if nargin < 5 || isempty(projMode),      projMode      = 'lower'; end
    if nargin < 4 || isempty(file_name),     file_name     = 'Schmidt_Density_Contour_SCI'; end
    if nargin < 3 || isempty(output_folder), output_folder = pwd; end

    fontName = 'Arial';
    fontSize = 8;
    figW = 8.4;   % Standard SCI single-column width (84 mm)
    figH = 6.0;

    fig = figure('Color', 'w', 'Units', 'centimeters', 'Position', [5, 5, figW, figH]);
    ax  = axes(fig, 'Position', [0.02, 0.08, 0.68, 0.84]);
    hold(ax, 'on'); axis(ax, 'equal');
    axis(ax, [-1.18, 1.18, -1.18, 1.18]);
    axis(ax, 'off');

    if strcmpi(projMode, 'upper')
        Pole_Trend = mod(DipDir, 360);
    else
        Pole_Trend = mod(DipDir + 180, 360);
    end
    R = sin(deg2rad(Dip) / 2) * sqrt(2);
    X = R .* sin(deg2rad(Pole_Trend));
    Y = R .* cos(deg2rad(Pole_Trend));

    grid_res  = 400;
    grid_pts  = linspace(-1, 1, grid_res);
    [Xq, Yq]  = meshgrid(grid_pts, grid_pts);
    in_circle = sqrt(Xq.^2 + Yq.^2) <= 1.001;

    density_vals = compute_kde_2d(X, Y, Xq(in_circle), Yq(in_circle), bandwidth);
    Zq = nan(size(Xq));
    Zq(in_circle) = density_vals;

    contourf(ax, Xq, Yq, Zq, 25, 'LineColor', 'none');

    custom_map = [ ...
        1.00, 1.00, 1.00; ...
        0.15, 0.25, 0.55; ...
        0.20, 0.60, 0.80; ...
        0.40, 0.80, 0.50; ...
        0.95, 0.90, 0.20];
    cmap = interp1(1:5, custom_map, linspace(1, 5, 256));
    colormap(ax, cmap);
    ax.CLim = [0, 100];

    scatter(ax, X, Y, 5, [0.1 0.1 0.1], 'filled', 'MarkerFaceAlpha', 0.22, 'HandleVisibility', 'off');

    [~, hLine] = contour(ax, Xq, Yq, Zq, [20 40 60 80], 'Color', [0.3 0.3 0.3], 'LineWidth', 0.4);
    if ~isempty(hLine) && isprop(hLine, 'EdgeAlpha')
        hLine.EdgeAlpha = 0.45;
    end

    theta_circle = linspace(0, 2*pi, 300);
    gridColor = [0.5 0.5 0.5];
    for dip_val = 10:10:80
        r_val = sin(deg2rad(dip_val) / 2) * sqrt(2);
        plot(ax, r_val * cos(theta_circle), r_val * sin(theta_circle), ':', 'Color', gridColor, 'LineWidth', 0.35);
        if mod(dip_val, 30) == 0
            text(ax, r_val, -0.04, sprintf('%d°', dip_val), 'HorizontalAlignment', 'center', ...
                'VerticalAlignment', 'top', 'FontName', fontName, 'FontSize', 6.5, 'Color', gridColor);
        end
    end
    for az_val = 0:30:350
        plot(ax, [0, sin(deg2rad(az_val))], [0, cos(deg2rad(az_val))], ':', 'Color', gridColor, 'LineWidth', 0.35);
    end
    plot(ax, cos(theta_circle), sin(theta_circle), 'k-', 'LineWidth', 0.75);

    r_text = 1.14;
    for az_val = 0:30:330
        text(ax, r_text * sin(deg2rad(az_val)), r_text * cos(deg2rad(az_val)), sprintf('%d°', az_val), ...
            'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
            'FontName', fontName, 'FontSize', 7, 'FontWeight', 'bold');
    end

    cbar = colorbar(ax, 'Location', 'eastoutside');
    cbar.Position       = [0.79, 0.15, 0.032, 0.70];
    cbar.Label.String   = 'Relative Pole Density (%)';
    cbar.Label.FontName = fontName;
    cbar.Label.FontSize = fontSize;
    set(cbar, 'FontName', fontName, 'FontSize', fontSize - 1);

    export_sci_figure(fig, fullfile(output_folder, file_name), figW, figH, 600);
end
