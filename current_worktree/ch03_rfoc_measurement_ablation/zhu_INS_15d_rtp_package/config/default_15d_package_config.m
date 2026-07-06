function PackageCfg = default_15d_package_config()
% DEFAULT_15D_PACKAGE_CONFIG Package-level settings for 15D screening.

package_root = fileparts(fileparts(mfilename('fullpath')));
src_root = fullfile(package_root, 'src');
if exist(src_root, 'dir') == 7
    addpath(src_root, '-begin');
end

BaseConfig = default_zhu_ins_config();
BaseConfig.paths.zhu_root = package_root;
BaseConfig.paths.src_root = src_root;
BaseConfig.paths.results_latest_dir = fullfile(package_root, 'results', 'latest');
BaseConfig.sim.num_runs = 20;
BaseConfig.sim.base_seed = 20260420;
BaseConfig.measurement.measurement_type = 'sar';
BaseConfig.measurement.measurement_scenario = 'clean';
BaseConfig.measurement.outlier_model = 'variance_burst';
BaseConfig.measurement.outlier_sigma_scale = 3.0;
BaseConfig.measurement.outlier_window_duration = 5;
BaseConfig.measurement.outlier_warmup_frames = 8;

PackageCfg = struct();
PackageCfg.package_root = package_root;
PackageCfg.src_root = src_root;
PackageCfg.results_latest_dir = fullfile(package_root, 'results', 'latest');
PackageCfg.docs_dir = fullfile(package_root, 'docs');
PackageCfg.experiment_history_dir = fullfile(package_root, 'experiment_history');
PackageCfg.artifacts_dir = fullfile(PackageCfg.experiment_history_dir, 'artifacts');
PackageCfg.mc_runs = 20;
PackageCfg.measurement_scenarios = {'clean', 'outlier_only'};
PackageCfg.selection_max_keep = 6;
PackageCfg.selection_include_baselines = {'ckf_15d', 'rocrckf_scalarr_15d'};
PackageCfg.base_config = BaseConfig;
PackageCfg.divergence = struct();
PackageCfg.divergence.max_position_error_m = 1.0e5;
PackageCfg.divergence.max_velocity_error_mps = 1.0e4;
PackageCfg.divergence.max_cov_trace = 1.0e14;
PackageCfg.divergence.min_valid_run_fraction = 1.0;
PackageCfg.plot = struct();
PackageCfg.plot.max_legend_items = 9;
end
