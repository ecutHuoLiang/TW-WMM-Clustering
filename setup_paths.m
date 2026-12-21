function rootDir = setup_paths()
% SETUP_PATHS  Add all TW-WMM-Clustering module folders to the MATLAB search path.
%
%   rootDir = setup_paths() adds functions/, gui/, examples/, and tests/
%   relative to this file's location and returns the repository root path.
%
%   See also: start_TW_WMM_App, Fractures_clusters_WMM

    rootDir = fileparts(mfilename('fullpath'));
    if ~isdeployed
        subDirs = {'functions', 'gui', 'examples', 'tests'};
        for i = 1:numel(subDirs)
            p = fullfile(rootDir, subDirs{i});
            if isfolder(p)
                addpath(p);
            end
        end
    end
end
