function fig = plot_rose_Strike(AzimuthDeg, output_folder, file_name)
% PLOT_ROSE_STRIKE  Top-SCI single-column symmetric rose diagram (8.4 x 6.0 cm, English, PNG + SVG).
%
%   Preserves the 10-deg symmetric binning and 256-level silver-blue to deep-navy
%   gradient colormap from the original script.

    if nargin < 3 || isempty(file_name),     file_name     = 'Rose_Strike_SCI'; end
    if nargin < 2 || isempty(output_folder), output_folder = pwd; end

    fontName = 'Arial';
    fontSize = 8;
    figW = 8.4;   % Standard SCI single-column width (84 mm)
    figH = 6.0;

    fig = figure('Color', 'w', 'Units', 'centimeters', 'Position', [5, 5, figW, figH]);
    pax = polaraxes(fig, 'Position', [0.04, 0.06, 0.70, 0.88]);
    hold(pax, 'on');

    AzimuthDeg(isnan(AzimuthDeg)) = [];
    Data_sym    = mod(AzimuthDeg, 180);
    edges_half  = linspace(0, 180, 19);
    counts_half = histcounts(Data_sym, edges_half);
    counts      = [counts_half, counts_half];
    edges       = linspace(0, 360, 37);

    max_count = max(counts);
    if max_count == 0, max_count = 1; end

    c1 = [0.92, 0.94, 0.96];
    c2 = [0.45, 0.58, 0.72];
    c3 = [0.08, 0.20, 0.38];
    cmap = [linspace(c1(1), c2(1), 128)', linspace(c1(2), c2(2), 128)', linspace(c1(3), c2(3), 128)'; ...
            linspace(c2(1), c3(1), 128)', linspace(c2(2), c3(2), 128)', linspace(c2(3), c3(3), 128)'];
    colormap(pax, cmap);

    for i = 1:length(counts)
        if counts(i) > 0
            theta_start = deg2rad(edges(i));
            theta_end   = deg2rad(edges(i + 1));
            th_arc      = linspace(theta_start, theta_end, 20);
            rho_arc     = repmat(counts(i), 1, 20);
            th_poly     = [theta_start, th_arc, theta_end, theta_start];
            rho_poly    = [0, rho_arc, 0, 0];

            clr_idx = max(1, min(256, round((counts(i) / max_count) * 255) + 1));
            patch(pax, 'XData', th_poly, 'YData', rho_poly, ...
                'FaceColor', cmap(clr_idx, :), 'EdgeColor', 'k', ...
                'LineWidth', 0.45, 'FaceAlpha', 0.95);
        end
    end

    pax.ThetaZeroLocation = 'top';
    pax.ThetaDir          = 'clockwise';
    pax.ThetaTick         = 0:45:315;
    pax.ThetaTickLabels   = {'N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'};
    pax.FontName          = fontName;
    pax.FontSize          = fontSize - 0.5;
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

    cbar = colorbar(pax);
    cbar.Position         = [0.80, 0.14, 0.032, 0.72];
    cbar.Label.String     = 'Frequency (count)';
    cbar.Label.FontName   = fontName;
    cbar.Label.FontSize   = fontSize;
    cbar.Label.FontWeight = 'normal';
    set(cbar, 'FontName', fontName, 'FontSize', fontSize - 1);

    export_sci_figure(fig, fullfile(output_folder, file_name), figW, figH, 600);
end
