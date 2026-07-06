function package_src = setup_src_filter_suite_paths()
% SETUP_SRC_FILTER_SUITE_PATHS Make the retained 15D package filters visible.

src_dir = fileparts(mfilename('fullpath'));
repo_root = fileparts(src_dir);
package_src = fullfile(repo_root, 'zhu_INS_15d_filter_package', 'src');

if exist(package_src, 'dir') ~= 7
    error('setup_src_filter_suite_paths:MissingPackage', ...
        'Cannot find zhu_INS_15d_filter_package/src at %s', package_src);
end

% Keep the current src folder ahead of the package path so the new matching
% area selector in this folder is the one used by the package runner.
if ~contains(path, src_dir)
    addpath(src_dir, '-begin');
end
if ~contains(path, package_src)
    addpath(package_src, '-end');
end
end
