function export_sci_figure(fig, basePath, width_cm, height_cm, dpi)
% EXPORT_SCI_FIGURE  Lock exact physical SCI dimensions and export PNG (600 DPI) + SVG (vector).
%
%   export_sci_figure(fig, basePath, width_cm, height_cm, dpi)
%
%   Inputs:
%     fig       - Target MATLAB figure handle.
%     basePath  - Full output path without file extension.
%     width_cm  - Exact physical figure width in centimeters (e.g., 8.4 or 17.4).
%     height_cm - Exact physical figure height in centimeters (e.g., 6.0 or 6.8).
%     dpi       - Raster resolution for PNG export (default: 600 DPI).

    if nargin < 5 || isempty(dpi), dpi = 600; end

    outDir = fileparts(basePath);
    if ~isempty(outDir) && ~exist(outDir, 'dir')
        mkdir(outDir);
    end

    set(fig, 'Color', 'w', 'InvertHardcopy', 'off');
    set(fig, 'Units', 'centimeters');
    pos = get(fig, 'Position');
    set(fig, 'Position', [pos(1), pos(2), width_cm, height_cm]);
    set(fig, 'PaperUnits', 'centimeters', ...
             'PaperPositionMode', 'manual', ...
             'PaperSize', [width_cm, height_cm], ...
             'PaperPosition', [0, 0, width_cm, height_cm]);

    pngPath = [basePath, '.png'];
    svgPath = [basePath, '.svg'];

    % 1. Export 600 DPI PNG
    if exist('exportgraphics', 'file') ~= 0
        exportgraphics(fig, pngPath, 'Resolution', dpi, 'BackgroundColor', 'w');
    else
        print(fig, pngPath, '-dpng', sprintf('-r%d', dpi));
    end

    % 2. Export editable vector SVG (compatible with both R2022b+ and R2020a-R2022a)
    svgExported = false;
    if exist('exportgraphics', 'file') ~= 0
        try
            exportgraphics(fig, svgPath, 'ContentType', 'vector', 'BackgroundColor', 'w');
            svgExported = true;
        catch
            svgExported = false;
        end
    end
    if ~svgExported
        print(fig, svgPath, '-dsvg', '-painters');
    end

    fprintf('=> Exported SCI figure (%.1f x %.1f cm, %d DPI): %s [.png, .svg]\n', ...
        width_cm, height_cm, dpi, basePath);
end
