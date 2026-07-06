function setup_package_paths()
% SETUP_PACKAGE_PATHS Add the package modules to the MATLAB path.

package_root = fileparts(mfilename('fullpath'));
addpath(package_root, '-begin');
addpath(fullfile(package_root, 'config'), '-begin');
addpath(fullfile(package_root, 'src'), '-begin');
end
