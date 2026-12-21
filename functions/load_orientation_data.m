function [dip_dir, dip, meta] = load_orientation_data(filePath, colDipDir, colDip)
% LOAD_ORIENTATION_DATA  智能读取 Excel / CSV 产状数据（兼容含表头与无表头格式）
%
% 输入参数:
%   filePath  - 数据文件路径 (.xlsx, .xls, .csv)
%   colDipDir - (可选) 倾向所在列号；若为空或 0 则自动识别
%   colDip    - (可选) 倾角所在列号；若为空或 0 则自动识别
%
% 自动识别规则:
%   1. 先用 readcell 检查第 1 行是否全为数值：
%      - 若第 1 行全为数值（如无表头钻孔文件 [深度, 倾向, 倾角]: [深度, 倾向, 倾角]），
%        直接以数值矩阵读取，绝不丢失第 1 行数据！
%        * 2 列默认: [第1列=倾向, 第2列=倾角]
%        * >=3 列默认: 若第1列单调递增(深度)或超出360，则取 [第2列=倾向, 第3列=倾角]，否则 [1, 2]
%      - 若第 1 行包含文本表头，按表头关键词匹配 (DipDir/倾向, Dip/倾角)，
%        未匹配时自动定位数值列。

    if nargin < 2, colDipDir = []; end
    if nargin < 3, colDip    = []; end

    if ~isfile(filePath)
        error('TW_WMM:FileNotFound', '未找到数据文件：%s', filePath);
    end

    rawCell = readcell(filePath);
    if isempty(rawCell)
        error('TW_WMM:EmptyFile', '数据文件为空：%s', filePath);
    end

    % 去除末尾全空行/全空列
    isMissingCell = cellfun(@(x) isempty(x) || (isnumeric(x) && all(isnan(x))) || ...
        (isa(x, 'missing')) || (ischar(x) && isempty(strtrim(x))) || ...
        (isstring(x) && all(strlength(strtrim(x)) == 0)), rawCell);
    validRows = any(~isMissingCell, 2);
    validCols = any(~isMissingCell, 1);
    rawCell = rawCell(validRows, validCols);

    [nRows, nCols] = size(rawCell);
    if nCols < 2
        error('TW_WMM:TooFewCols', '数据文件至少需要 2 列（倾向、倾角），当前仅检测到 %d 列。', nCols);
    end

    % 判断第 1 行是否为表头（是否存在非数值字符串）
    row1IsNum = true(1, nCols);
    for c = 1:nCols
        v = rawCell{1, c};
        if isnumeric(v) && isscalar(v) && ~isnan(v)
            row1IsNum(c) = true;
        elseif (ischar(v) || isstring(v)) && ~isnan(str2double(strtrim(char(v))))
            row1IsNum(c) = true;
        else
            row1IsNum(c) = false;
        end
    end

    hasHeader = ~all(row1IsNum);
    if hasHeader
        headers = cell(1, nCols);
        for c = 1:nCols
            v = rawCell{1, c};
            if ischar(v) || isstring(v)
                headers{c} = strtrim(char(v));
            else
                headers{c} = sprintf('Col%d', c);
            end
        end
        dataCell = rawCell(2:end, :);
    else
        headers = arrayfun(@(c) sprintf('Col%d', c), 1:nCols, 'UniformOutput', false);
        dataCell = rawCell;
    end

    % 将 dataCell 转为数值矩阵
    nData = size(dataCell, 1);
    numMat = nan(nData, nCols);
    for r = 1:nData
        for c = 1:nCols
            v = dataCell{r, c};
            if isnumeric(v) && isscalar(v)
                numMat(r, c) = double(v);
            elseif ischar(v) || isstring(v)
                numMat(r, c) = str2double(strtrim(char(v)));
            end
        end
    end

    % 自动识别倾向列与倾角列
    if isempty(colDipDir) || colDipDir <= 0 || isempty(colDip) || colDip <= 0
        autoDD = 0; autoDip = 0;
        if hasHeader
            for c = 1:nCols
                h = lower(headers{c});
                if autoDD == 0 && (contains(h, '倾向') || contains(h, 'dipdir') || ...
                        contains(h, 'dip_dir') || contains(h, 'dd') || contains(h, 'azimuth'))
                    autoDD = c;
                elseif autoDip == 0 && (contains(h, '倾角') || strcmp(h, 'dip') || ...
                        contains(h, 'dipangle') || contains(h, 'dip_angle') || contains(h, 'dip_deg'))
                    autoDip = c;
                end
            end
        end
        if autoDD == 0 || autoDip == 0
            % 寻找有效数值列
            numCols = find(mean(~isnan(numMat), 1) > 0.8);
            if numel(numCols) < 2
                error('TW_WMM:NoNumericCols', '未在文件中找到至少 2 列有效数值产状数据。');
            end
            if numel(numCols) == 2
                autoDD = numCols(1); autoDip = numCols(2);
            else
                % 3列及以上：检查第1数值列是否为深度/编号（单调递增或大于360）
                c1 = numMat(:, numCols(1)); c1 = c1(~isnan(c1));
                c2 = numMat(:, numCols(2)); c2 = c2(~isnan(c2));
                c3 = numMat(:, numCols(3)); c3 = c3(~isnan(c3));
                c1_looks_depth = (max(c1) > 360) || (numel(c1) > 5 && mean(diff(c1) >= 0) > 0.90);
                c2_c3_valid_ang = (min(c2) >= 0 && max(c2) <= 360) && (min(c3) >= 0 && max(c3) <= 90);
                if c1_looks_depth && c2_c3_valid_ang
                    autoDD = numCols(2); autoDip = numCols(3);
                else
                    autoDD = numCols(1); autoDip = numCols(2);
                end
            end
        end
        if isempty(colDipDir) || colDipDir <= 0, colDipDir = autoDD; end
        if isempty(colDip)    || colDip    <= 0, colDip    = autoDip; end
    end

    if colDipDir > nCols || colDip > nCols || colDipDir == colDip
        error('TW_WMM:InvalidColIdx', '指定的列号无效（倾向列=%d, 倾角列=%d, 总列数=%d）。', ...
            colDipDir, colDip, nCols);
    end

    dd_raw  = numMat(:, colDipDir);
    dip_raw = numMat(:, colDip);

    validMask = ~isnan(dd_raw) & ~isnan(dip_raw) & (dip_raw >= 0) & (dip_raw <= 90);
    dip_dir = mod(dd_raw(validMask), 360);
    dip     = dip_raw(validMask);

    if numel(dip_dir) < 5
        error('TW_WMM:TooFewSamples', '有效产状样本不足（仅 %d 条），请检查倾向/倾角列号是否正确！', numel(dip_dir));
    end

    meta = struct( ...
        'filePath',   filePath, ...
        'hasHeader',  hasHeader, ...
        'headers',    {headers}, ...
        'nCols',      nCols, ...
        'colDipDir',  colDipDir, ...
        'colDip',     colDip, ...
        'nTotalRows', nData, ...
        'nValid',     numel(dip_dir), ...
        'nDropped',   nData - numel(dip_dir));
end
