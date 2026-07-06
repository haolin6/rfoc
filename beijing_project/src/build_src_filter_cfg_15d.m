function FilterCfg = build_src_filter_cfg_15d(FilterDef, FixedLandmarkHistory)
% BUILD_SRC_FILTER_CFG_15D Build retained filter config for the src scenario.

setup_src_filter_suite_paths();
BaseConfig = default_zhu_ins_config();
BaseConfig.traj.sigma = 30 * pi / 180;
BaseConfig.landmarks.shift = [0; 0; 0];
BaseConfig.sim.num_runs = 20;

if nargin < 2
    FixedLandmarkHistory = [];
end
FilterCfg = build_filter_cfg_15d(BaseConfig, FilterDef, FixedLandmarkHistory);
end
