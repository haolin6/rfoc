function Results = run_ch03_rfoc_tracking_smoke(mc_runs, scenario_id, phase)
% RUN_CH03_RFOC_TRACKING_SMOKE
% Minimal migration of the existing RF-SUF / RF-OC idea to a tracking radar
% scene with a 15D INS-error-state skeleton and radar updates.
%
% This is a migration smoke test, not the final thesis experiment.

if nargin < 1 || isempty(mc_runs)
    mc_runs = 5;
end
legacy_latest = nargin < 2 || isempty(scenario_id);
if legacy_latest
    scenario_id = 'rf00_baseline';
end
if nargin < 3 || isempty(phase)
    if legacy_latest
        phase = 'latest';
    else
        phase = 'screen';
    end
end

cfg = default_tracking_rfoc_cfg();
cfg = apply_tracking_scenario(cfg, scenario_id, phase);
cfg = finalize_tracking_cfg(cfg);
cfg.mc_runs = mc_runs;
algorithms = build_algorithm_set(cfg);
num_alg = numel(algorithms);

base_dir = fileparts(fileparts(mfilename('fullpath')));
if legacy_latest
    out_dir = fullfile(base_dir, 'results', 'latest');
else
    out_dir = fullfile(base_dir, 'results', cfg.scenario_id, cfg.phase);
end
if exist(out_dir, 'dir') ~= 7
    mkdir(out_dir);
end

first_scene = generate_tracking_scene(cfg, 1);
N = numel(first_scene.time);
Acc = init_accumulator(num_alg, N);

for run_idx = 1:mc_runs
    scene = generate_tracking_scene(cfg, run_idx);
    for a = 1:num_alg
        [est, diag_out] = run_one_tracking_filter(scene, cfg, algorithms(a));
        Acc(a) = add_run_to_accumulator(Acc(a), scene, est, diag_out, cfg);
    end
    fprintf('CH03 RF-OC %s/%s: run %d/%d finished.\n', ...
        cfg.scenario_id, cfg.phase, run_idx, mc_runs);
end

Metrics = finalize_metrics(Acc, algorithms, mc_runs, first_scene.time, cfg);

Results = struct();
Results.created_at = char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss'));
Results.experiment_name = 'ch03_rfoc_tracking_activation';
Results.scenario_id = cfg.scenario_id;
Results.phase = cfg.phase;
Results.config = cfg;
Results.algorithms = algorithms;
Results.metrics = Metrics;
Results.time = first_scene.time;
Results.radar_position = cfg.radar_position;
Results.doppler_radar_positions = cfg.doppler_radar_positions;
Results.update_radar_positions = first_scene.update_radar_positions;
Results.switching_radar_positions = cfg.switching_radar_positions;
if isfield(first_scene, 'landmark_schedule')
    Results.landmark_schedule = first_scene.landmark_schedule;
else
    Results.landmark_schedule = [];
end

mat_file = fullfile(out_dir, 'ch03_rfoc_tracking_smoke.mat');
csv_file = fullfile(out_dir, 'ch03_rfoc_tracking_smoke_summary.csv');
png_file = fullfile(out_dir, 'ch03_rfoc_tracking_smoke_rmse.png');
diag_png_file = fullfile(out_dir, 'ch03_rfoc_tracking_smoke_diagnostics.png');
geometry_png_file = fullfile(out_dir, 'ch03_rfoc_tracking_geometry.png');
md_file = fullfile(out_dir, 'ch03_rfoc_tracking_smoke_summary.md');
report_file = fullfile(out_dir, sprintf('%s_%s_report.md', cfg.scenario_id, cfg.phase));
profile_csv_file = fullfile(out_dir, 'ch03_rfoc_tracking_update_profile.csv');
profile_md_file = fullfile(out_dir, 'ch03_rfoc_tracking_update_profile.md');

save(mat_file, 'Results');
write_summary_csv(csv_file, Metrics);
write_rmse_plot(png_file, Results);
write_diagnostic_plot(diag_png_file, Results);
write_geometry_plot(geometry_png_file, Results, first_scene);
write_summary_md(md_file, Results);
write_activation_report(report_file, Results);
write_update_profile_csv(profile_csv_file, Results, first_scene);
write_update_profile_md(profile_md_file, Results, first_scene);

Results.output_files = struct('mat', mat_file, 'csv', csv_file, ...
    'rmse_plot', png_file, 'diagnostic_plot', diag_png_file, ...
    'geometry_plot', geometry_png_file, 'summary', md_file, ...
    'report', report_file, 'update_profile_csv', profile_csv_file, ...
    'update_profile', profile_md_file);
save(mat_file, 'Results');

fprintf('CH03 RF-OC %s/%s finished. Report: %s\n', ...
    cfg.scenario_id, cfg.phase, report_file);
end

function cfg = default_tracking_rfoc_cfg()
cfg = struct();
cfg.base_seed = 20260702;
cfg.mc_runs = 5;
cfg.dt = 0.05;
cfg.dt_radar = 0.60;
cfg.t_total = 36.0;
cfg.state_dim = 15;
cfg.meas_dim = 3;
cfg.measurement_model = 'rtp';
cfg.measurement_label = 'rho/theta/phi';
cfg.propagation_mode = 'ins_mechanization';
cfg.gravity = [0; 0; -9.81];
cfg.radar_position = [0; 0; 0];
cfg.measurement_station_mode = 'fixed';
cfg.switching_radar_positions = cfg.radar_position(:);
cfg.station_switch_period_updates = 1;
cfg.landmark_grid_nx = 16;
cfg.landmark_grid_ny = 12;
cfg.landmark_grid_margin = 1800;
cfg.landmark_ground_z = 0;
cfg.landmark_preload_count = 50;
cfg.landmark_max_range = 8000;
cfg.landmark_min_range = 400;
cfg.landmark_near_tie_switch_ratio = 0.985;
cfg.sar_lambda = 0.03;
cfg.sar_landmark_std = 8.0;
cfg.radar_outage_windows = zeros(0, 2);
cfg.true_p0 = [8000; -4200; 1200];
cfg.true_v0 = [95; 62; 1.2];
cfg.init_pos_sigma = 180;
cfg.init_vel_sigma = 5.0;
cfg.init_att_sigma = 1.0 * pi / 180;
cfg.init_bg_sigma = 0.1 * pi / 180 / 3600;
cfg.init_ba_sigma = 1e-3;
cfg.radar_sigma = [18; 0.25 * pi / 180; 0.25 * pi / 180];
cfg.radar_doppler_sigma = 0.8;
cfg.doppler_radar_positions = cfg.radar_position(:);
cfg.measurement_platform_label = 'single radar';
cfg.q_acc = 0.85;
cfg.q_att = 0.02 * pi / 180;
cfg.q_bg = 0.002 * pi / 180 / 3600;
cfg.q_ba = 5e-5;
cfg.imu_acc_noise_density = 0.03;
cfg.imu_gyro_noise_density = 0.005 * pi / 180;
cfg.true_ba0 = [0.010; -0.006; 0.005];
cfg.true_bg0 = [2.0e-5; -1.5e-5; 1.0e-5];
cfg.oc_max_weight = 1.0;
cfg.oc_paper_weight = 1.01;
cfg.oc_weak_vel_weight = 0.20;
cfg.oc_indirect_max_weight = 0.25;
cfg.enable_multiframe_oc = false;
cfg.oc_multiframe_decay = 0.88;
cfg.oc_multiframe_direct_blend = 0.55;
cfg.oc_multiframe_pos_weight = 0.0;
cfg.oc_multiframe_vel_weight = 0.45;
cfg.oc_multiframe_indirect_weight = 0.20;
cfg.post_reconstruct_denominator_mode = 'pred_minus_q';
cfg.reference_pairs = 256;
cfg.reference_seed = 90210;
cfg.reference_normalize_sample_cov = true;
cfg.postprop_reference_enabled = false;
cfg.postprop_reference_pairs = cfg.reference_pairs;
cfg.postprop_reference_seed = 240705;
cfg.postprop_reference_match_covariance = true;
cfg.chi2_3_95 = 7.814727903251179;
cfg.scenario_id = 'rf00_baseline';
cfg.phase = 'latest';
cfg.scenario_title = 'RF00 baseline';
cfg.scenario_design = 'Current CV truth, nominal INS mechanization, and single radar rho/theta/phi.';
cfg.scenario_hypothesis = 'Baseline should verify whether RF-SUF remains close to CKF under the clean current scene.';
cfg.truth_motion = 'cv';
cfg.truth_time_offset = 0.0;
cfg.motion_label = 'CV truth with nominal INS mechanization';
cfg.stress_time_window = [0, cfg.t_total];
cfg.maneuver_acc_amp = 0;
cfg.maneuver_period = 12;
cfg.rf_predict_mode = 'linear_error';
end

function cfg = finalize_tracking_cfg(cfg)
switch lower(string(cfg.measurement_model))
    case "rtp"
        cfg.meas_dim = 3;
        cfg.measurement_label = 'rho/theta/phi';
        cfg.angle_indices = [2, 3];
        if numel(cfg.radar_sigma) ~= 3
            cfg.radar_sigma = cfg.radar_sigma(1:3);
        end
        cfg.nis_95_threshold = 7.814727903251179;
    case {"rd", "range_doppler", "range_rhodot"}
        cfg.measurement_model = 'rd';
        cfg.meas_dim = 2;
        cfg.measurement_label = 'range+Doppler';
        cfg.measurement_platform_label = 'single range+Doppler radar';
        cfg.angle_indices = [];
        if numel(cfg.radar_sigma) == 3
            cfg.radar_sigma = [cfg.radar_sigma(1); cfg.radar_doppler_sigma];
        elseif numel(cfg.radar_sigma) ~= 2
            error('Range+Doppler radar_sigma must have 2 elements.');
        end
        cfg.nis_95_threshold = chi2_threshold_95(cfg.meas_dim);
    case {"sar_rd", "sar_range_doppler", "sar_range_fd"}
        cfg.measurement_model = 'sar_rd';
        cfg.meas_dim = 2;
        cfg.measurement_label = 'SAR range+Hz-Doppler';
        cfg.measurement_platform_label = 'SAR matching-area full statistics proxy';
        cfg.angle_indices = [];
        if numel(cfg.radar_sigma) ~= 2
            error('SAR range+Doppler radar_sigma must have 2 elements.');
        end
        cfg.nis_95_threshold = chi2_threshold_95(cfg.meas_dim);
    case {"rtpd", "rtp_doppler", "rtp_range_rate"}
        cfg.measurement_model = 'rtpd';
        cfg.meas_dim = 4;
        cfg.measurement_label = 'rho/theta/phi/rhodot';
        cfg.measurement_platform_label = 'single radar';
        cfg.angle_indices = [2, 3];
        if numel(cfg.radar_sigma) == 3
            cfg.radar_sigma = [cfg.radar_sigma(:); cfg.radar_doppler_sigma];
        elseif numel(cfg.radar_sigma) ~= 4
            error('Doppler radar_sigma must have 3 or 4 elements.');
        end
        cfg.nis_95_threshold = 9.487729036781154;
    case {"rtpmd", "rtp_multi_doppler", "rtp_multi_rhodot"}
        cfg.measurement_model = 'rtpmd';
        if ~isfield(cfg, 'doppler_radar_positions') || isempty(cfg.doppler_radar_positions)
            cfg.doppler_radar_positions = cfg.radar_position(:);
        end
        if size(cfg.doppler_radar_positions, 1) ~= 3
            error('doppler_radar_positions must be a 3 x M matrix.');
        end
        num_doppler = size(cfg.doppler_radar_positions, 2);
        cfg.meas_dim = 3 + num_doppler;
        cfg.measurement_label = sprintf('rho/theta/phi+%drhodot', num_doppler);
        cfg.measurement_platform_label = 'primary radar plus multi-view rhodot stations';
        cfg.angle_indices = [2, 3];
        if numel(cfg.radar_sigma) == 3
            cfg.radar_sigma = [cfg.radar_sigma(:); cfg.radar_doppler_sigma * ones(num_doppler, 1)];
        elseif numel(cfg.radar_sigma) ~= cfg.meas_dim
            error('Multi-rhodot radar_sigma must have 3 or %d elements.', cfg.meas_dim);
        end
        cfg.nis_95_threshold = chi2_threshold_95(cfg.meas_dim);
    otherwise
        error('Unknown measurement_model: %s', cfg.measurement_model);
end
cfg.radar_sigma = cfg.radar_sigma(:);
if ~isfield(cfg, 'measurement_station_mode') || isempty(cfg.measurement_station_mode)
    cfg.measurement_station_mode = 'fixed';
end
if ~isfield(cfg, 'switching_radar_positions') || isempty(cfg.switching_radar_positions)
    cfg.switching_radar_positions = cfg.radar_position(:);
end
if size(cfg.switching_radar_positions, 1) ~= 3
    error('switching_radar_positions must be a 3 x M matrix.');
end
if ~isfield(cfg, 'station_switch_period_updates') || isempty(cfg.station_switch_period_updates)
    cfg.station_switch_period_updates = 1;
end
cfg.station_switch_period_updates = max(1, round(cfg.station_switch_period_updates));
if strcmpi(cfg.measurement_model, 'rd') && strcmpi(cfg.measurement_station_mode, 'switching')
    cfg.measurement_platform_label = 'switching range+Doppler reference centers';
elseif strcmpi(cfg.measurement_model, 'rd') && strcmpi(cfg.measurement_station_mode, 'landmark_schedule')
    cfg.measurement_platform_label = 'SAR matching-area landmark schedule proxy';
elseif strcmpi(cfg.measurement_model, 'sar_rd') && strcmpi(cfg.measurement_station_mode, 'landmark_schedule')
    cfg.measurement_platform_label = 'SAR matching-area full statistics proxy';
end
end

function threshold = chi2_threshold_95(dof)
switch dof
    case 3
        threshold = 7.814727903251179;
    case 2
        threshold = 5.991464547107979;
    case 4
        threshold = 9.487729036781154;
    case 6
        threshold = 12.591587243743977;
    otherwise
        z95 = 1.6448536269514722;
        threshold = dof * (1 - 2 / (9 * dof) + z95 * sqrt(2 / (9 * dof)))^3;
end
end

function cfg = apply_tracking_scenario(cfg, scenario_id, phase)
scenario_id = lower(string(scenario_id));
cfg.scenario_id = char(scenario_id);
cfg.phase = char(lower(string(phase)));

switch scenario_id
    case {"smoke", "latest", "rf00", "rf00_baseline"}
        cfg.scenario_id = 'rf00_baseline';
        cfg.scenario_title = 'RF00 current baseline';
        cfg.scenario_design = 'Current CV truth, nominal INS mechanization, and one fixed radar at the origin.';
        cfg.scenario_hypothesis = 'Formalize the current negative result: RF-SUF should remain close to CKF and K gain should remain near zero if the clean scene is not activating RF.';
    case {"rf01", "rf01_axis_weak_geometry"}
        cfg.scenario_id = 'rf01_axis_weak_geometry';
        cfg.scenario_title = 'RF01 axis weak geometry';
        cfg.scenario_design = 'Move the trajectory close to the radar vertical axis so the horizontal range is small while avoiding numerical singularity.';
        cfg.scenario_hypothesis = 'Weak angular geometry and stronger angle nonlinearity may make inherited RF points produce different Pzz/Pxz/K than standard CKF resampling.';
        cfg.true_p0 = [360; -180; 5200];
        cfg.true_v0 = [2.5; 1.2; -18.0];
        cfg.t_total = 38.0;
        cfg.stress_time_window = [0, cfg.t_total];
    case {"rf02", "rf02_close_fast_pass"}
        cfg.scenario_id = 'rf02_close_fast_pass';
        cfg.scenario_title = 'RF02 close fast pass';
        cfg.scenario_design = 'Let the target pass close to the radar with fast angular motion, without crossing the radar origin.';
        cfg.scenario_hypothesis = 'Large atan2 curvature and fast angle change may expose a difference between propagated posterior point clouds and freshly sampled CKF points.';
        cfg.true_p0 = [-4200; 900; 900];
        cfg.true_v0 = [230; -45; 3.0];
        cfg.t_total = 36.0;
        cfg.stress_time_window = [14, 24];
    case {"rf03", "rf03_low_rate_ins_drift"}
        cfg.scenario_id = 'rf03_low_rate_ins_drift';
        cfg.scenario_title = 'RF03 low radar rate plus INS drift';
        cfg.scenario_design = 'Increase radar update interval and IMU drift to lengthen prediction and amplify propagated posterior-cloud differences.';
        cfg.scenario_hypothesis = 'Longer prediction intervals and stronger INS drift may make RF point inheritance affect Pxz/K or consistency.';
        cfg.dt_radar = 1.80;
        cfg.t_total = 60.0;
        cfg.imu_acc_noise_density = cfg.imu_acc_noise_density * 3.0;
        cfg.imu_gyro_noise_density = cfg.imu_gyro_noise_density * 3.0;
        cfg.q_ba = cfg.q_ba * 4.0;
        cfg.q_bg = cfg.q_bg * 4.0;
        cfg.true_ba0 = cfg.true_ba0 * 3.0;
        cfg.true_bg0 = cfg.true_bg0 * 3.0;
        cfg.stress_time_window = [0, cfg.t_total];
    case {"rf04", "rf04_maneuver"}
        cfg.scenario_id = 'rf04_maneuver';
        cfg.scenario_title = 'RF04 maneuver trajectory';
        cfg.scenario_design = 'Replace CV truth with a smooth S-turn acceleration profile while keeping radar rho/theta/phi.';
        cfg.scenario_hypothesis = 'Maneuver-induced position, velocity, attitude-error, and bias coupling may give RF point inheritance a real outlet.';
        cfg.truth_motion = 's_turn';
        cfg.motion_label = 'S-turn truth with nominal INS mechanization';
        cfg.true_p0 = [4500; -2500; 1100];
        cfg.true_v0 = [95; 70; 0.8];
        cfg.t_total = 50.0;
        cfg.dt_radar = 0.80;
        cfg.maneuver_acc_amp = 8.0;
        cfg.maneuver_period = 12.0;
        cfg.stress_time_window = [8, 42];
    case {"rf05", "rf05_combined_candidate"}
        cfg.scenario_id = 'rf05_combined_candidate';
        cfg.scenario_title = 'RF05 combined pressure candidate';
        cfg.scenario_design = 'Combine close angular motion, lower radar rate, moderate maneuvering, and stronger INS drift as a candidate only if earlier screens show a mechanism hint.';
        cfg.scenario_hypothesis = 'Combining the successful pressure sources may make RF/OC gains robust enough for formal validation.';
        cfg.truth_motion = 's_turn';
        cfg.motion_label = 'Combined-pressure S-turn truth with nominal INS mechanization';
        cfg.true_p0 = [-3500; 550; 900];
        cfg.true_v0 = [175; -12; 2.0];
        cfg.t_total = 46.0;
        cfg.dt_radar = 1.40;
        cfg.maneuver_acc_amp = 9.0;
        cfg.maneuver_period = 10.0;
        cfg.imu_acc_noise_density = cfg.imu_acc_noise_density * 2.0;
        cfg.imu_gyro_noise_density = cfg.imu_gyro_noise_density * 2.0;
        cfg.q_ba = cfg.q_ba * 2.0;
        cfg.q_bg = cfg.q_bg * 2.0;
        cfg.stress_time_window = [12, 36];
    case {"rf07", "rf07_theory_driven_validation"}
        cfg.scenario_id = 'rf07_theory_driven_validation';
        cfg.scenario_title = 'RF07 theory-driven validation';
        cfg.scenario_design = 'After RF06 principle rethink, force an angle-dominant multi-frame scene across the azimuth branch boundary while keeping rho/theta/phi only.';
        cfg.scenario_hypothesis = 'RF should matter only if the nonlinear angular posterior shape carries information that CKF covariance resampling discards; crossing the atan2 branch with angle-dominant measurements is designed to create that posterior shape.';
        cfg.truth_motion = 's_turn';
        cfg.motion_label = 'Theory-driven angle-wrap S-turn truth with nominal INS mechanization';
        cfg.true_p0 = [-5500; -1200; 900];
        cfg.true_v0 = [50; 55; 0.6];
        cfg.t_total = 60.0;
        cfg.dt_radar = 1.20;
        cfg.init_pos_sigma = 320;
        cfg.init_vel_sigma = 8.0;
        cfg.radar_sigma = [80; 0.08 * pi / 180; 0.08 * pi / 180];
        cfg.maneuver_acc_amp = 7.0;
        cfg.maneuver_period = 16.0;
        cfg.imu_acc_noise_density = cfg.imu_acc_noise_density * 2.5;
        cfg.imu_gyro_noise_density = cfg.imu_gyro_noise_density * 2.5;
        cfg.q_ba = cfg.q_ba * 3.0;
        cfg.q_bg = cfg.q_bg * 3.0;
        cfg.stress_time_window = [12, 34];
    case {"rf07b", "rf07b_nonlinear_rf_validation"}
        cfg.scenario_id = 'rf07b_nonlinear_rf_validation';
        cfg.scenario_title = 'RF07-b nonlinear RF propagation validation';
        cfg.scenario_design = 'After RF07 failed, keep the angle-dominant branch-boundary scene but let the RF branch propagate posterior error sigma points through a nonlinear INS-error mapping instead of only Phi.';
        cfg.scenario_hypothesis = 'If the previous failures came from linear Phi suppressing RF point inheritance, nonlinear error-sigma propagation should create a measurable K diagnostic difference under maneuver and angle-dominant rho/theta/phi updates.';
        cfg.truth_motion = 's_turn';
        cfg.motion_label = 'Angle-wrap S-turn truth with nonlinear RF error-sigma propagation';
        cfg.true_p0 = [-5500; -1200; 900];
        cfg.true_v0 = [50; 55; 0.6];
        cfg.t_total = 60.0;
        cfg.dt_radar = 1.20;
        cfg.init_pos_sigma = 320;
        cfg.init_vel_sigma = 8.0;
        cfg.init_att_sigma = 5.0 * pi / 180;
        cfg.radar_sigma = [80; 0.08 * pi / 180; 0.08 * pi / 180];
        cfg.maneuver_acc_amp = 12.0;
        cfg.maneuver_period = 16.0;
        cfg.imu_acc_noise_density = cfg.imu_acc_noise_density * 2.5;
        cfg.imu_gyro_noise_density = cfg.imu_gyro_noise_density * 2.5;
        cfg.q_ba = cfg.q_ba * 3.0;
        cfg.q_bg = cfg.q_bg * 3.0;
        cfg.rf_predict_mode = 'nonlinear_error';
        cfg.stress_time_window = [12, 34];
    case {"rf08", "rf08_doppler_maneuver"}
        cfg.scenario_id = 'rf08_doppler_maneuver';
        cfg.scenario_title = 'RF08 Doppler maneuver and outage recovery';
        cfg.scenario_design = 'Add a single-radar range-rate channel to rho/theta/phi, use an S-turn maneuver, and include short radar outages to test whether direct radial-velocity information activates RF point inheritance.';
        cfg.scenario_hypothesis = 'Doppler adds a direct velocity projection and couples position with velocity; during maneuver and outage recovery, RF-SUF may preserve useful posterior-cloud structure that CKF resampling discards.';
        cfg.measurement_model = 'rtpd';
        cfg.radar_sigma = [20; 0.18 * pi / 180; 0.18 * pi / 180; 0.8];
        cfg.truth_motion = 's_turn';
        cfg.motion_label = 'S-turn truth with single-radar rho/theta/phi/rhodot and short outages';
        cfg.true_p0 = [-3600; -900; 850];
        cfg.true_v0 = [135; 78; 1.2];
        cfg.t_total = 60.0;
        cfg.dt_radar = 0.80;
        cfg.init_pos_sigma = 260;
        cfg.init_vel_sigma = 10.0;
        cfg.init_att_sigma = 4.0 * pi / 180;
        cfg.maneuver_acc_amp = 10.0;
        cfg.maneuver_period = 14.0;
        cfg.imu_acc_noise_density = cfg.imu_acc_noise_density * 2.0;
        cfg.imu_gyro_noise_density = cfg.imu_gyro_noise_density * 2.0;
        cfg.q_ba = cfg.q_ba * 2.5;
        cfg.q_bg = cfg.q_bg * 2.5;
        cfg.radar_outage_windows = [22, 29; 42, 46];
        cfg.rf_predict_mode = 'nonlinear_error';
        cfg.stress_time_window = [18, 52];
    case {"rf09", "rf09_multi_rhodot_projection"}
        cfg.scenario_id = 'rf09_multi_rhodot_projection';
        cfg.scenario_title = 'RF09 multi-view rhodot projection';
        cfg.scenario_design = 'Keep the RF08 S-turn and outage pressure, but replace the single radial-velocity channel with three rhodot projections from separated virtual stations while keeping one primary rho/theta/phi radar.';
        cfg.scenario_hypothesis = 'If RF activation requires a stronger velocity measurement subspace, multi-view rhodot should lift the velocity Fisher rank beyond the RF08 single-projection case and may create a measurable RF reference advantage.';
        cfg.measurement_model = 'rtpmd';
        cfg.doppler_radar_positions = [0, 6500, -4500; ...
                                       0, -3500, 4200; ...
                                       0, 1200, 1800];
        cfg.radar_sigma = [20; 0.18 * pi / 180; 0.18 * pi / 180; 0.8; 0.8; 0.8];
        cfg.truth_motion = 's_turn';
        cfg.motion_label = 'S-turn truth with primary rho/theta/phi plus three rhodot projections';
        cfg.true_p0 = [-3600; -900; 850];
        cfg.true_v0 = [135; 78; 1.2];
        cfg.t_total = 60.0;
        cfg.dt_radar = 0.80;
        cfg.init_pos_sigma = 260;
        cfg.init_vel_sigma = 10.0;
        cfg.init_att_sigma = 4.0 * pi / 180;
        cfg.maneuver_acc_amp = 10.0;
        cfg.maneuver_period = 14.0;
        cfg.imu_acc_noise_density = cfg.imu_acc_noise_density * 2.0;
        cfg.imu_gyro_noise_density = cfg.imu_gyro_noise_density * 2.0;
        cfg.q_ba = cfg.q_ba * 2.5;
        cfg.q_bg = cfg.q_bg * 2.5;
        cfg.radar_outage_windows = [22, 29; 42, 46];
        cfg.rf_predict_mode = 'nonlinear_error';
        cfg.stress_time_window = [18, 52];
    case {"rf10", "rf10_range_doppler_only", "rf10_sarlike_range_doppler"}
        cfg.scenario_id = 'rf10_range_doppler_only';
        cfg.scenario_title = 'RF10 SAR-like range+Doppler only';
        cfg.scenario_design = 'Keep the RF08/RF09 S-turn, outage pressure, nonlinear RF propagation, and radar location, but remove angle measurements so the update is a SAR-like range+Doppler pair rather than rho/theta/phi/rhodot.';
        cfg.scenario_hypothesis = 'If the SAR positive case is driven by the range+Doppler measurement-statistics structure rather than direct velocity rank alone, stripping angle channels should create stronger Pzz/Pxz/K response than RF08/RF09.';
        cfg.measurement_model = 'rd';
        cfg.radar_sigma = [20; 0.8];
        cfg.truth_motion = 's_turn';
        cfg.motion_label = 'S-turn truth with SAR-like range+Doppler only and short outages';
        cfg.true_p0 = [-3600; -900; 850];
        cfg.true_v0 = [135; 78; 1.2];
        cfg.t_total = 60.0;
        cfg.dt_radar = 0.80;
        cfg.init_pos_sigma = 260;
        cfg.init_vel_sigma = 10.0;
        cfg.init_att_sigma = 4.0 * pi / 180;
        cfg.maneuver_acc_amp = 10.0;
        cfg.maneuver_period = 14.0;
        cfg.imu_acc_noise_density = cfg.imu_acc_noise_density * 2.0;
        cfg.imu_gyro_noise_density = cfg.imu_gyro_noise_density * 2.0;
        cfg.q_ba = cfg.q_ba * 2.5;
        cfg.q_bg = cfg.q_bg * 2.5;
        cfg.radar_outage_windows = [22, 29; 42, 46];
        cfg.rf_predict_mode = 'nonlinear_error';
        cfg.stress_time_window = [18, 52];
    case {"rf11", "rf11_switching_range_doppler", "rf11_sarlike_switching_rd"}
        cfg.scenario_id = 'rf11_switching_range_doppler';
        cfg.scenario_title = 'RF11 SAR-like switching range+Doppler';
        cfg.scenario_design = 'Keep the RF10 range+Doppler measurement and RF08/RF09 motion pressure, but switch the effective range-Doppler reference station across several separated matching-area centers at radar updates.';
        cfg.scenario_hypothesis = 'If RF10 is limited by one fixed line of sight, SAR-like matching-area switching should make the range+Doppler measurement statistics respond more strongly to propagated RF point-cloud shape.';
        cfg.measurement_model = 'rd';
        cfg.measurement_station_mode = 'switching';
        cfg.switching_radar_positions = [0, 5200, -4800, 2100; ...
                                         0, -3800, 4300, 6100; ...
                                         0, 900, 1500, -600];
        cfg.station_switch_period_updates = 2;
        cfg.radar_sigma = [20; 0.8];
        cfg.truth_motion = 's_turn';
        cfg.motion_label = 'S-turn truth with switching SAR-like range+Doppler reference centers';
        cfg.true_p0 = [-3600; -900; 850];
        cfg.true_v0 = [135; 78; 1.2];
        cfg.t_total = 60.0;
        cfg.dt_radar = 0.80;
        cfg.init_pos_sigma = 260;
        cfg.init_vel_sigma = 10.0;
        cfg.init_att_sigma = 4.0 * pi / 180;
        cfg.maneuver_acc_amp = 10.0;
        cfg.maneuver_period = 14.0;
        cfg.imu_acc_noise_density = cfg.imu_acc_noise_density * 2.0;
        cfg.imu_gyro_noise_density = cfg.imu_gyro_noise_density * 2.0;
        cfg.q_ba = cfg.q_ba * 2.5;
        cfg.q_bg = cfg.q_bg * 2.5;
        cfg.radar_outage_windows = [22, 29; 42, 46];
        cfg.rf_predict_mode = 'nonlinear_error';
        cfg.stress_time_window = [18, 52];
    case {"rf12", "rf12_local_positive_window", "rf12_positive_approach_window"}
        cfg.scenario_id = 'rf12_local_positive_window';
        cfg.scenario_title = 'RF12 local positive range+Doppler window';
        cfg.scenario_design = 'Start from the RF10 trajectory state at t=4.8 s and keep the same S-turn acceleration phase, so the shortened run emphasizes the RF10 9.6-14.4 s positive K-gain approach geometry while avoiding the later 20.8-30.4 s negative-response segment.';
        cfg.scenario_hypothesis = 'If RF10 is limited by a mixture of positive and negative update geometries, isolating the positive approach window should push RF-SUF-only K_better_fraction beyond the 0.60 screen line.';
        cfg.measurement_model = 'rd';
        cfg.radar_sigma = [20; 0.8];
        cfg.truth_motion = 's_turn';
        cfg.truth_time_offset = 4.8;
        cfg.motion_label = 'RF10 local positive approach window with SAR-like range+Doppler only';
        cfg.true_p0 = [-2942.38938099; -460.947143348; 867.203329691];
        cfg.true_v0 = [140.806449503; 112.346515505; 5.04021919127];
        cfg.t_total = 13.0;
        cfg.dt_radar = 0.80;
        cfg.init_pos_sigma = 260;
        cfg.init_vel_sigma = 10.0;
        cfg.init_att_sigma = 4.0 * pi / 180;
        cfg.maneuver_acc_amp = 10.0;
        cfg.maneuver_period = 14.0;
        cfg.imu_acc_noise_density = cfg.imu_acc_noise_density * 2.0;
        cfg.imu_gyro_noise_density = cfg.imu_gyro_noise_density * 2.0;
        cfg.q_ba = cfg.q_ba * 2.5;
        cfg.q_bg = cfg.q_bg * 2.5;
        cfg.radar_outage_windows = zeros(0, 2);
        cfg.rf_predict_mode = 'nonlinear_error';
        cfg.stress_time_window = [0, cfg.t_total];
    case {"rf12b", "rf12b_tight_positive_kernel", "rf12_tight_positive_kernel"}
        cfg.scenario_id = 'rf12b_tight_positive_kernel';
        cfg.scenario_title = 'RF12-b tight positive range+Doppler kernel';
        cfg.scenario_design = 'Start from the RF10 trajectory state at t=12.0 s and keep the same S-turn acceleration phase, so the shortened run keeps only the core positive approach geometry around range 2000 m to 1500 m.';
        cfg.scenario_hypothesis = 'If RF12 failed because the local-positive window still included negative-response edges, this tighter kernel should increase RF-SUF-only K_better_fraction.';
        cfg.measurement_model = 'rd';
        cfg.radar_sigma = [20; 0.8];
        cfg.truth_motion = 's_turn';
        cfg.truth_time_offset = 12.0;
        cfg.motion_label = 'RF10 tight positive approach kernel with SAR-like range+Doppler only';
        cfg.true_p0 = [-1868.38144369; 341.971988124; 886.810232872];
        cfg.true_v0 = [156.15106153; 86.5843901137; -0.990857606526];
        cfg.t_total = 6.0;
        cfg.dt_radar = 0.80;
        cfg.init_pos_sigma = 260;
        cfg.init_vel_sigma = 10.0;
        cfg.init_att_sigma = 4.0 * pi / 180;
        cfg.maneuver_acc_amp = 10.0;
        cfg.maneuver_period = 14.0;
        cfg.imu_acc_noise_density = cfg.imu_acc_noise_density * 2.0;
        cfg.imu_gyro_noise_density = cfg.imu_gyro_noise_density * 2.0;
        cfg.q_ba = cfg.q_ba * 2.5;
        cfg.q_bg = cfg.q_bg * 2.5;
        cfg.radar_outage_windows = zeros(0, 2);
        cfg.rf_predict_mode = 'nonlinear_error';
        cfg.stress_time_window = [0, cfg.t_total];
    case {"rf13", "rf13_sar_matching_proxy", "rf13_sar_matching_proxy_a"}
        cfg.scenario_id = 'rf13_sar_matching_proxy';
        cfg.scenario_title = 'RF13 SAR matching-area landmark schedule proxy';
        cfg.scenario_design = ['Replace RF10 fixed range+Doppler with a ground landmark schedule: ' ...
            'generate trajectory-near candidate matching areas, preload the most informative subset, ' ...
            'and select one active landmark per radar update by range+Doppler information gain.'];
        cfg.scenario_hypothesis = ['If Beijing SAR/INS gains depend on matching-area schedule semantics rather than arbitrary switching, ' ...
            'this landmark-driven range+Doppler proxy should produce stronger and more stable RF Pzz/Pxz/K response than RF11.'];
        cfg.measurement_model = 'rd';
        cfg.measurement_station_mode = 'landmark_schedule';
        cfg.radar_sigma = [20; 0.8];
        cfg.truth_motion = 's_turn';
        cfg.motion_label = 'S-turn truth with SAR matching-area landmark schedule range+Doppler proxy';
        cfg.true_p0 = [-3600; -900; 850];
        cfg.true_v0 = [135; 78; 1.2];
        cfg.t_total = 36.0;
        cfg.dt_radar = 0.60;
        cfg.init_pos_sigma = 260;
        cfg.init_vel_sigma = 10.0;
        cfg.init_att_sigma = 4.0 * pi / 180;
        cfg.maneuver_acc_amp = 10.0;
        cfg.maneuver_period = 14.0;
        cfg.imu_acc_noise_density = cfg.imu_acc_noise_density * 2.0;
        cfg.imu_gyro_noise_density = cfg.imu_gyro_noise_density * 2.0;
        cfg.q_ba = cfg.q_ba * 2.5;
        cfg.q_bg = cfg.q_bg * 2.5;
        cfg.radar_outage_windows = zeros(0, 2);
        cfg.rf_predict_mode = 'nonlinear_error';
        cfg.stress_time_window = [0, cfg.t_total];
        cfg.landmark_grid_nx = 18;
        cfg.landmark_grid_ny = 14;
        cfg.landmark_grid_margin = 2400;
        cfg.landmark_preload_count = 50;
        cfg.landmark_max_range = 6500;
        cfg.landmark_min_range = 700;
        cfg.landmark_near_tie_switch_ratio = 0.985;
    case {"rf13b", "rf13b_sar_matching_stats", "rf13_full_sar_statistics"}
        cfg.scenario_id = 'rf13b_sar_matching_stats';
        cfg.scenario_title = 'RF13-B full SAR matching-area statistics proxy';
        cfg.scenario_design = ['After RF13-A failed, keep the same ground landmark schedule but replace ' ...
            'm/s range-rate with SAR Hz Doppler and landmark-std equivalent measurement covariance.'];
        cfg.scenario_hypothesis = ['If Beijing SAR/INS gains require full SAR statistics rather than schedule form alone, ' ...
            'adding Hz Doppler and R_eq may recover RF Pzz/Pxz/K response that RF13-A lost.'];
        cfg.measurement_model = 'sar_rd';
        cfg.measurement_station_mode = 'landmark_schedule';
        cfg.radar_sigma = [3; 20];
        cfg.sar_lambda = 0.03;
        cfg.sar_landmark_std = 8.0;
        cfg.truth_motion = 's_turn';
        cfg.motion_label = 'S-turn truth with full SAR range/Hz-Doppler landmark statistics proxy';
        cfg.true_p0 = [-3600; -900; 850];
        cfg.true_v0 = [135; 78; 1.2];
        cfg.t_total = 36.0;
        cfg.dt_radar = 0.60;
        cfg.init_pos_sigma = 260;
        cfg.init_vel_sigma = 10.0;
        cfg.init_att_sigma = 4.0 * pi / 180;
        cfg.maneuver_acc_amp = 10.0;
        cfg.maneuver_period = 14.0;
        cfg.imu_acc_noise_density = cfg.imu_acc_noise_density * 2.0;
        cfg.imu_gyro_noise_density = cfg.imu_gyro_noise_density * 2.0;
        cfg.q_ba = cfg.q_ba * 2.5;
        cfg.q_bg = cfg.q_bg * 2.5;
        cfg.radar_outage_windows = zeros(0, 2);
        cfg.rf_predict_mode = 'nonlinear_error';
        cfg.stress_time_window = [0, cfg.t_total];
        cfg.landmark_grid_nx = 18;
        cfg.landmark_grid_ny = 14;
        cfg.landmark_grid_margin = 2400;
        cfg.landmark_preload_count = 50;
        cfg.landmark_max_range = 6500;
        cfg.landmark_min_range = 700;
        cfg.landmark_near_tie_switch_ratio = 0.985;
    case {"rf14", "rf14_multiframe_oc_info", "rf14_info_oc"}
        cfg.scenario_id = 'rf14_multiframe_oc_info';
        cfg.scenario_title = 'RF14-A multi-frame information OC on RF10';
        cfg.scenario_design = ['Start from RF10 range+Doppler, but add RF-SUF+MultiFrameOC and ' ...
            'CKF+MultiFrameOC-like controls whose OC weights use a sliding memory of Fisher information ' ...
            'and update energy instead of a single-update H/R/K snapshot.'];
        cfg.scenario_hypothesis = ['If RF10 has a real RF-SUF point-cloud mechanism but the existing OC weights are too local, ' ...
            'a conservative multi-frame information OC may turn the RF10 K-statistics clue into a separable RMSE or consistency signal.'];
        cfg.measurement_model = 'rd';
        cfg.radar_sigma = [20; 0.8];
        cfg.truth_motion = 's_turn';
        cfg.motion_label = 'RF10 S-turn range+Doppler with multi-frame information OC variants';
        cfg.true_p0 = [-3600; -900; 850];
        cfg.true_v0 = [135; 78; 1.2];
        cfg.t_total = 60.0;
        cfg.dt_radar = 0.80;
        cfg.init_pos_sigma = 260;
        cfg.init_vel_sigma = 10.0;
        cfg.init_att_sigma = 4.0 * pi / 180;
        cfg.maneuver_acc_amp = 10.0;
        cfg.maneuver_period = 14.0;
        cfg.imu_acc_noise_density = cfg.imu_acc_noise_density * 2.0;
        cfg.imu_gyro_noise_density = cfg.imu_gyro_noise_density * 2.0;
        cfg.q_ba = cfg.q_ba * 2.5;
        cfg.q_bg = cfg.q_bg * 2.5;
        cfg.radar_outage_windows = [22, 29; 42, 46];
        cfg.rf_predict_mode = 'nonlinear_error';
        cfg.stress_time_window = [18, 52];
        cfg.enable_multiframe_oc = true;
        cfg.oc_multiframe_decay = 0.88;
        cfg.oc_multiframe_direct_blend = 0.55;
        cfg.oc_multiframe_pos_weight = 0.0;
        cfg.oc_multiframe_vel_weight = 0.45;
        cfg.oc_multiframe_indirect_weight = 0.20;
    otherwise
        error('Unknown CH03 RF activation scenario: %s', scenario_id);
end
if contains(lower(cfg.phase), 'postprop')
    cfg.postprop_reference_enabled = true;
end
cfg = apply_phase_modifiers(cfg);
cfg.stress_time_window(2) = min(cfg.stress_time_window(2), cfg.t_total);
end

function cfg = apply_phase_modifiers(cfg)
phase_key = lower(string(cfg.phase));
if strcmpi(cfg.measurement_model, 'rd')
    if contains(phase_key, 'rscale0p5')
        cfg.radar_sigma = cfg.radar_sigma(:) * 0.5;
        cfg.scenario_title = sprintf('%s / R x0.5', cfg.scenario_title);
        cfg.scenario_design = sprintf('%s Phase modifier: scale both range and Doppler noise by 0.5.', cfg.scenario_design);
        cfg.scenario_hypothesis = sprintf('%s This checks whether RF10 was limited by measurement noise being too loose.', cfg.scenario_hypothesis);
    elseif contains(phase_key, 'rscale2')
        cfg.radar_sigma = cfg.radar_sigma(:) * 2.0;
        cfg.scenario_title = sprintf('%s / R x2', cfg.scenario_title);
        cfg.scenario_design = sprintf('%s Phase modifier: scale both range and Doppler noise by 2.', cfg.scenario_design);
        cfg.scenario_hypothesis = sprintf('%s This checks whether RF10 needs a softer measurement update to expose RF point-cloud differences.', cfg.scenario_hypothesis);
    elseif contains(phase_key, 'rscale4')
        cfg.radar_sigma = cfg.radar_sigma(:) * 4.0;
        cfg.scenario_title = sprintf('%s / R x4', cfg.scenario_title);
        cfg.scenario_design = sprintf('%s Phase modifier: scale both range and Doppler noise by 4.', cfg.scenario_design);
        cfg.scenario_hypothesis = sprintf('%s This is a loose-measurement boundary check for RF10.', cfg.scenario_hypothesis);
    end
end
end

function algorithms = build_algorithm_set(cfg)
template = struct('id', '', 'display_name', '', 'use_rf', false, ...
    'use_oc', false, 'use_ckf_oc_like', false, ...
    'obs_weight_mode', 'fixed', 'obs_weights', []);

algorithms = repmat(template, 1, 14);
algorithms(1).id = 'ckf_15d_tracking';
algorithms(1).display_name = 'CKF-15D';

algorithms(2).id = 'rf_suf_only_15d_tracking';
algorithms(2).display_name = 'RF-SUF-only-15D';
algorithms(2).use_rf = true;

algorithms(3).id = 'rf_suf_veloc_like_15d_tracking';
algorithms(3).display_name = 'RF-SUF+VelOC-like-15D';
algorithms(3).use_rf = true;
algorithms(3).use_oc = true;
algorithms(3).obs_weights = [zeros(3, 1); ones(3, 1); zeros(9, 1)];

algorithms(4).id = 'ckf_veloc_like_15d_tracking';
algorithms(4).display_name = 'CKF+VelOC-like-15D';
algorithms(4).use_oc = true;
algorithms(4).use_ckf_oc_like = true;
algorithms(4).obs_weights = [zeros(3, 1); ones(3, 1); zeros(9, 1)];

algorithms(5).id = 'rf_suf_weak_veloc_15d_tracking';
algorithms(5).display_name = 'RF-SUF+WeakVelOC-15D';
algorithms(5).use_rf = true;
algorithms(5).use_oc = true;
algorithms(5).obs_weights = [zeros(3, 1); cfg.oc_weak_vel_weight * ones(3, 1); zeros(9, 1)];

algorithms(6).id = 'ckf_weak_veloc_15d_tracking';
algorithms(6).display_name = 'CKF+WeakVelOC-15D';
algorithms(6).use_oc = true;
algorithms(6).use_ckf_oc_like = true;
algorithms(6).obs_weights = [zeros(3, 1); cfg.oc_weak_vel_weight * ones(3, 1); zeros(9, 1)];

algorithms(7).id = 'rf_suf_indirect_oc_15d_tracking';
algorithms(7).display_name = 'RF-SUF+IndirectOC-15D';
algorithms(7).use_rf = true;
algorithms(7).use_oc = true;
algorithms(7).obs_weight_mode = 'indirect_update_energy';

algorithms(8).id = 'ckf_indirect_oc_15d_tracking';
algorithms(8).display_name = 'CKF+IndirectOC-15D';
algorithms(8).use_oc = true;
algorithms(8).use_ckf_oc_like = true;
algorithms(8).obs_weight_mode = 'indirect_update_energy';

algorithms(9).id = 'rf_suf_posoc_15d_tracking';
algorithms(9).display_name = 'RF-SUF+PosOC-15D';
algorithms(9).use_rf = true;
algorithms(9).use_oc = true;
algorithms(9).obs_weights = [ones(3, 1); zeros(12, 1)];

algorithms(10).id = 'rf_suf_geomoc_15d_tracking';
algorithms(10).display_name = 'RF-SUF+GeomOC-15D';
algorithms(10).use_rf = true;
algorithms(10).use_oc = true;
algorithms(10).obs_weight_mode = 'radar_geometry_jacobian';

algorithms(11).id = 'rf_suf_paper_pvoc_15d_tracking';
algorithms(11).display_name = 'RF-SUF+PaperPVOC-15D';
algorithms(11).use_rf = true;
algorithms(11).use_oc = true;
algorithms(11).obs_weights = [cfg.oc_paper_weight * ones(6, 1); zeros(9, 1)];

algorithms(12).id = 'ckf_paper_pvoc_15d_tracking';
algorithms(12).display_name = 'CKF+PaperPVOC-15D';
algorithms(12).use_oc = true;
algorithms(12).use_ckf_oc_like = true;
algorithms(12).obs_weights = [cfg.oc_paper_weight * ones(6, 1); zeros(9, 1)];

algorithms(13).id = 'rf_suf_nonpv_oc_15d_tracking';
algorithms(13).display_name = 'RF-SUF+NonPVOC-15D';
algorithms(13).use_rf = true;
algorithms(13).use_oc = true;
algorithms(13).obs_weights = [zeros(6, 1); cfg.oc_paper_weight * ones(9, 1)];

algorithms(14).id = 'ckf_nonpv_oc_15d_tracking';
algorithms(14).display_name = 'CKF+NonPVOC-15D';
algorithms(14).use_oc = true;
algorithms(14).use_ckf_oc_like = true;
algorithms(14).obs_weights = [zeros(6, 1); cfg.oc_paper_weight * ones(9, 1)];

if isfield(cfg, 'enable_multiframe_oc') && cfg.enable_multiframe_oc
    next_idx = numel(algorithms) + 1;
    algorithms(next_idx) = template;
    algorithms(next_idx).id = 'rf_suf_multiframe_oc_15d_tracking';
    algorithms(next_idx).display_name = 'RF-SUF+MultiFrameOC-15D';
    algorithms(next_idx).use_rf = true;
    algorithms(next_idx).use_oc = true;
    algorithms(next_idx).obs_weight_mode = 'multiframe_info_oc';

    next_idx = numel(algorithms) + 1;
    algorithms(next_idx) = template;
    algorithms(next_idx).id = 'ckf_multiframe_oc_15d_tracking';
    algorithms(next_idx).display_name = 'CKF+MultiFrameOC-like-15D';
    algorithms(next_idx).use_oc = true;
    algorithms(next_idx).use_ckf_oc_like = true;
    algorithms(next_idx).obs_weight_mode = 'multiframe_info_oc';
end
end

function scene = generate_tracking_scene(cfg, run_idx)
rng(cfg.base_seed + run_idx - 1, 'twister');

time = 0:cfg.dt:cfg.t_total;
N = numel(time);
[true_p, true_v, true_acc_nav] = build_truth_trajectory(cfg, time);
true_R = repmat(eye(3), 1, 1, N);
true_q = repmat([1; 0; 0; 0], 1, N);
[imu_acc_meas, imu_gyr_meas, true_ba_hist, true_bg_hist] = build_truth_imu(cfg, true_acc_nav);

update_ratio = max(1, round(cfg.dt_radar / cfg.dt));
update_mask = false(1, N);
update_mask(1 + update_ratio:update_ratio:N) = true;
for w = 1:size(cfg.radar_outage_windows, 1)
    outage_mask = time >= cfg.radar_outage_windows(w, 1) & ...
        time <= cfg.radar_outage_windows(w, 2);
    update_mask(outage_mask) = false;
end
update_indices = find(update_mask);
num_updates = numel(update_indices);

landmark_schedule = [];
if strcmpi(cfg.measurement_station_mode, 'landmark_schedule')
    landmark_schedule = build_tracking_landmark_schedule(cfg, true_p, true_v, update_indices);
end

z = zeros(cfg.meas_dim, num_updates);
z_true = zeros(cfg.meas_dim, num_updates);
update_radar_positions = zeros(3, num_updates);
for i = 1:num_updates
    k = update_indices(i);
    if strcmpi(cfg.measurement_station_mode, 'landmark_schedule')
        cfg_meas = cfg;
        cfg_meas.radar_position = landmark_schedule.positions(:, i);
    else
        cfg_meas = cfg_for_update_measurement(cfg, [], i);
    end
    update_radar_positions(:, i) = cfg_meas.radar_position(:);
    z_true(:, i) = radar_measurement(true_p(:, k), true_v(:, k), cfg_meas);
    R_true = measurement_noise_covariance(true_p(:, k), true_v(:, k), cfg_meas);
    noise = sqrt_spd_matrix(R_true) * randn(cfg.meas_dim, 1);
    z(:, i) = z_true(:, i) + noise;
    z(:, i) = normalize_measurement(z(:, i), cfg_meas);
end

init_p = true_p(:, 1) + cfg.init_pos_sigma * randn(3, 1);
init_v = true_v(:, 1) + cfg.init_vel_sigma * randn(3, 1);
init_att_err = cfg.init_att_sigma * randn(3, 1);
init_R = expm(skew_matrix_local(init_att_err)) * true_R(:, :, 1);
init_q = rotm2quat_local(init_R);
P0 = diag([cfg.init_pos_sigma * ones(1, 3), ...
    cfg.init_vel_sigma * ones(1, 3), ...
    cfg.init_att_sigma * ones(1, 3), ...
    cfg.init_bg_sigma * ones(1, 3), ...
    cfg.init_ba_sigma * ones(1, 3)].^2);

scene = struct();
scene.time = time;
scene.true_p = true_p;
scene.true_v = true_v;
scene.true_R = true_R;
scene.true_q = true_q;
scene.imu_acc_meas = imu_acc_meas;
scene.imu_gyr_meas = imu_gyr_meas;
scene.true_ba_hist = true_ba_hist;
scene.true_bg_hist = true_bg_hist;
scene.update_mask = update_mask;
scene.update_indices = update_indices;
scene.update_id_map = zeros(1, N);
scene.update_id_map(update_indices) = 1:num_updates;
scene.measurement = z;
scene.true_measurement = z_true;
scene.update_radar_positions = update_radar_positions;
scene.init_p = init_p;
scene.init_v = init_v;
scene.init_R = init_R;
scene.init_q = init_q;
scene.init_ba = zeros(3, 1);
scene.init_bg = zeros(3, 1);
scene.P0 = P0;
scene.run_idx = run_idx;
if ~isempty(landmark_schedule)
    scene.landmark_schedule = landmark_schedule;
end
end

function cfg_meas = cfg_for_update_measurement(cfg, scene, update_id)
cfg_meas = cfg;
if nargin < 3 || isempty(update_id) || update_id < 1
    return;
end
if ~any(strcmpi(cfg.measurement_station_mode, {'switching', 'landmark_schedule'}))
    return;
end
if nargin >= 2 && ~isempty(scene) && isfield(scene, 'update_radar_positions') && ...
        update_id <= size(scene.update_radar_positions, 2)
    cfg_meas.radar_position = scene.update_radar_positions(:, update_id);
    return;
end
if strcmpi(cfg.measurement_station_mode, 'landmark_schedule')
    return;
end
stations = cfg.switching_radar_positions;
station_idx = mod(floor((update_id - 1) / cfg.station_switch_period_updates), ...
    size(stations, 2)) + 1;
cfg_meas.radar_position = stations(:, station_idx);
end

function schedule = build_tracking_landmark_schedule(cfg, true_p, true_v, update_indices)
upd_p = true_p(:, update_indices);
upd_v = true_v(:, update_indices);
num_updates = numel(update_indices);

x_grid = linspace(min(upd_p(1, :)) - cfg.landmark_grid_margin, ...
    max(upd_p(1, :)) + cfg.landmark_grid_margin, cfg.landmark_grid_nx);
y_grid = linspace(min(upd_p(2, :)) - cfg.landmark_grid_margin, ...
    max(upd_p(2, :)) + cfg.landmark_grid_margin, cfg.landmark_grid_ny);
[X, Y] = meshgrid(x_grid, y_grid);
candidates = [X(:)'; Y(:)'; cfg.landmark_ground_z * ones(1, numel(X))];
num_candidates = size(candidates, 2);

scores = zeros(num_candidates, num_updates);
visible = false(num_candidates, num_updates);
P_small = diag([cfg.init_pos_sigma * ones(1, 3), cfg.init_vel_sigma * ones(1, 3)].^2);
for j = 1:num_updates
    for c = 1:num_candidates
        [scores(c, j), visible(c, j)] = landmark_information_score( ...
            candidates(:, c), upd_p(:, j), upd_v(:, j), P_small, cfg);
    end
end

total_score = sum(scores, 2);
[~, order] = sort(total_score, 'descend');
usable = order(total_score(order) > 0);
if isempty(usable)
    error('RF13 landmark schedule has no visible candidate landmarks.');
end
preload_count = min([cfg.landmark_preload_count, numel(usable), num_candidates]);
loaded_indices = usable(1:preload_count);
loaded_positions = candidates(:, loaded_indices);

selected_indices = zeros(1, num_updates);
selected_scores = zeros(1, num_updates);
positions = zeros(3, num_updates);
visible_count = zeros(1, num_updates);
last_idx = 0;
for j = 1:num_updates
    loaded_visible = visible(loaded_indices, j);
    loaded_scores = scores(loaded_indices, j);
    visible_count(j) = nnz(loaded_visible);
    if any(loaded_visible)
        valid_local = find(loaded_visible);
        [ranked_scores, rank_order] = sort(loaded_scores(valid_local), 'descend');
        ranked_local = valid_local(rank_order);
        chosen_local = ranked_local(1);
        if last_idx ~= 0 && loaded_indices(chosen_local) == last_idx && numel(ranked_local) > 1
            best_score = max(ranked_scores(1), realmin);
            if ranked_scores(2) >= cfg.landmark_near_tie_switch_ratio * best_score
                chosen_local = ranked_local(2);
            end
        end
    else
        distances = vecnorm(loaded_positions - upd_p(:, j), 2, 1);
        [~, chosen_local] = min(distances);
    end
    selected_indices(j) = loaded_indices(chosen_local);
    selected_scores(j) = scores(selected_indices(j), j);
    positions(:, j) = candidates(:, selected_indices(j));
    last_idx = selected_indices(j);
end

if num_updates > 1
    switch_fraction = nnz(diff(selected_indices) ~= 0) / (num_updates - 1);
else
    switch_fraction = 0;
end

schedule = struct();
schedule.positions = positions;
schedule.indices = selected_indices;
schedule.scores = selected_scores;
schedule.switch_fraction = switch_fraction;
schedule.visible_count = visible_count;
schedule.candidate_positions = candidates;
schedule.loaded_indices = loaded_indices(:)';
schedule.loaded_positions = loaded_positions;
schedule.total_candidate_count = num_candidates;
schedule.loaded_count = numel(loaded_indices);
schedule.update_indices = update_indices(:)';
end

function [score, is_visible] = landmark_information_score(landmark_pos, p, v, P_small, cfg)
rel = p(:) - landmark_pos(:);
rho = norm(rel);
is_visible = rho >= cfg.landmark_min_range && rho <= cfg.landmark_max_range;
if ~is_visible
    score = 0;
    return;
end
cfg_lm = cfg;
cfg_lm.radar_position = landmark_pos(:);
R_eff = measurement_noise_covariance(p, v, cfg_lm);
H_full = radar_measurement_jacobian(p, v, cfg_lm, 6);
H_small = H_full(:, 1:6);
Info = H_small' * (R_eff \ H_small);
Info = real((Info + Info') / 2);
score_matrix = eye(6) + P_small * Info;
det_score = real(det(score_matrix));
score = log(max(det_score, realmin));
if ~isfinite(score) || score < 0
    score = 0;
end
end

function [true_p, true_v, true_acc_nav] = build_truth_trajectory(cfg, time)
N = numel(time);
true_p = zeros(3, N);
true_v = zeros(3, N);
true_acc_nav = zeros(3, N - 1);
true_p(:, 1) = cfg.true_p0(:);
true_v(:, 1) = cfg.true_v0(:);

for k = 1:N-1
    t = time(k);
    acc = truth_acceleration_nav(cfg, t);
    true_acc_nav(:, k) = acc;
    true_p(:, k + 1) = true_p(:, k) + true_v(:, k) * cfg.dt + 0.5 * acc * cfg.dt^2;
    true_v(:, k + 1) = true_v(:, k) + acc * cfg.dt;
end
end

function acc = truth_acceleration_nav(cfg, t)
t_eff = t + cfg.truth_time_offset;
switch lower(string(cfg.truth_motion))
    case "cv"
        acc = zeros(3, 1);
    case "s_turn"
        w = 2 * pi / max(cfg.maneuver_period, cfg.dt);
        acc = [0.25 * cfg.maneuver_acc_amp * sin(0.5 * w * t_eff); ...
            cfg.maneuver_acc_amp * sin(w * t_eff); ...
            0.12 * cfg.maneuver_acc_amp * cos(0.7 * w * t_eff)];
    otherwise
        error('Unknown truth_motion: %s', cfg.truth_motion);
end
end

function [acc_meas, gyr_meas, ba_hist, bg_hist] = build_truth_imu(cfg, true_acc_nav)
N = size(true_acc_nav, 2) + 1;
acc_meas = zeros(3, N - 1);
gyr_meas = zeros(3, N - 1);
ba_hist = zeros(3, N - 1);
bg_hist = zeros(3, N - 1);

true_ba = cfg.true_ba0(:);
true_bg = cfg.true_bg0(:);
omega_b_true = zeros(3, 1);
for k = 1:N-1
    true_ba = true_ba + cfg.q_ba * sqrt(cfg.dt) * randn(3, 1);
    true_bg = true_bg + cfg.q_bg * sqrt(cfg.dt) * randn(3, 1);
    f_n_true = true_acc_nav(:, k) - cfg.gravity(:);
    acc_noise = cfg.imu_acc_noise_density / sqrt(cfg.dt) * randn(3, 1);
    gyr_noise = cfg.imu_gyro_noise_density / sqrt(cfg.dt) * randn(3, 1);
    acc_meas(:, k) = f_n_true + true_ba + acc_noise;
    gyr_meas(:, k) = omega_b_true + true_bg + gyr_noise;
    ba_hist(:, k) = true_ba;
    bg_hist(:, k) = true_bg;
end
end

function [est, diag_out] = run_one_tracking_filter(scene, cfg, alg)
N = numel(scene.time);
n = cfg.state_dim;

nom_p = scene.init_p;
nom_v = scene.init_v;
nom_R = scene.init_R;
nom_q = scene.init_q;
nom_ba = scene.init_ba;
nom_bg = scene.init_bg;
P = project_spd_local(scene.P0, 1e-12);
SigmaPost = cubature_pts_zero(P);

est_p = zeros(3, N);
est_v = zeros(3, N);
P_hist = zeros(n, n, N);
nis_hist = nan(1, N);
rf_cov_relerr_hist = nan(1, N);
oc_delta_pos_trace_hist = nan(1, N);
oc_delta_vel_trace_hist = nan(1, N);
obs_weight_hist = nan(n, N);
ref_pzz_used_err_hist = nan(1, N);
ref_pzz_std_err_hist = nan(1, N);
ref_pxz_used_err_hist = nan(1, N);
ref_pxz_std_err_hist = nan(1, N);
ref_k_used_err_hist = nan(1, N);
ref_k_std_err_hist = nan(1, N);
ref_k_better_hist = false(1, N);
postref_pzz_used_err_hist = nan(1, N);
postref_pzz_std_err_hist = nan(1, N);
postref_pxz_used_err_hist = nan(1, N);
postref_pxz_std_err_hist = nan(1, N);
postref_k_used_err_hist = nan(1, N);
postref_k_std_err_hist = nan(1, N);
postref_k_better_hist = false(1, N);
postref_eff_sample_size_hist = nan(1, N);
sigma_gram_diff_hist = nan(1, N);
sigma_pair_symmetry_err_hist = nan(1, N);
pzz_used_std_diff_hist = nan(1, N);
pxz_used_std_diff_hist = nan(1, N);
k_used_std_diff_hist = nan(1, N);
fisher_rank_pos_hist = nan(1, N);
fisher_rank_vel_hist = nan(1, N);
fisher_trace_pos_hist = nan(1, N);
fisher_trace_vel_hist = nan(1, N);
pseudo_crlb_pos_hist = nan(1, N);
pseudo_crlb_vel_hist = nan(1, N);
update_count = 0;
rf_predict_fallback_count = 0;
RefPost = init_postprop_reference(P, cfg, scene.run_idx);
OcState = init_tracking_oc_state(cfg);

est_p(:, 1) = nom_p;
est_v(:, 1) = nom_v;
P_hist(:, :, 1) = P;

for k = 2:N
    imu_acc_m = scene.imu_acc_meas(:, k - 1);
    imu_gyr_m = scene.imu_gyr_meas(:, k - 1);
    [nom_p, nom_v, nom_R, nom_q, f_n_hat] = propagate_nominal_ins( ...
        nom_p, nom_v, nom_R, nom_q, nom_ba, nom_bg, imu_acc_m, imu_gyr_m, cfg);
    [F, Qd] = ins_15d_error_transition(f_n_hat, nom_R, cfg.dt, cfg);
    P_pred = project_spd_local(F * P * F' + Qd, 1e-12);

    [SigmaPred, SigmaDyn, pred_diag] = predict_sigma_points( ...
        SigmaPost, F, P_pred, alg, cfg, f_n_hat, nom_R);
    rf_predict_fallback_count = rf_predict_fallback_count + pred_diag.fallback;
    RefPred = propagate_postprop_reference(RefPost, F, Qd, P_pred, cfg, ...
        scene.run_idx, k, f_n_hat, nom_R);

    if scene.update_mask(k)
        update_count = update_count + 1;
        upd_id = scene.update_id_map(k);
        cfg_meas = cfg_for_update_measurement(cfg, scene, upd_id);
        z_meas = scene.measurement(:, upd_id);
        R = measurement_noise_covariance(nom_p, nom_v, cfg_meas);

        [z_pred, Pzz, Pxz, H] = tracking_ckf_measurement_statistics( ...
            SigmaPred, nom_p, nom_v, cfg_meas);
        S = project_spd_local(Pzz + R, 1e-12);
        innovation = measurement_residual(z_meas, z_pred, cfg_meas);
        K = Pxz / S;
        x_update = K * innovation;
        P_kalman_post = project_spd_local(P_pred - K * S * K', 1e-12);
        RefDiag = reference_measurement_diagnostic( ...
            SigmaPred, P_pred, nom_p, nom_v, R, cfg_meas, scene.run_idx, k);
        PostRefDiag = postprop_reference_measurement_diagnostic( ...
            SigmaPred, P_pred, nom_p, nom_v, R, cfg_meas, RefPred);
        FisherDiag = fisher_diagnostic(H, R);

        [cfg_update, OcState] = resolve_tracking_oc_weights( ...
            cfg_meas, alg, H, R, K, P_kalman_post, OcState);
        [SigmaPost, P, rec_diag] = reconstruct_posterior_sigma( ...
            SigmaDyn, P_pred, P_kalman_post, K, R, Qd, cfg_update, alg);

        nom_p = nom_p + x_update(1:3);
        nom_v = nom_v + x_update(4:6);
        nom_R = expm(skew_matrix_local(x_update(7:9))) * nom_R;
        nom_q = rotm2quat_local(nom_R);
        nom_ba = nom_ba + x_update(13:15);
        nom_bg = nom_bg + x_update(10:12);
        nis_hist(k) = real(innovation' * (S \ innovation));
        rf_cov_relerr_hist(k) = rec_diag.post_cov_relerr;
        oc_delta_pos_trace_hist(k) = trace(rec_diag.delta_E(1:3, 1:3));
        oc_delta_vel_trace_hist(k) = trace(rec_diag.delta_E(4:6, 4:6));
        obs_weight_hist(:, k) = cfg_update.obs_weights(:);
        ref_pzz_used_err_hist(k) = RefDiag.pzz_used_err;
        ref_pzz_std_err_hist(k) = RefDiag.pzz_std_err;
        ref_pxz_used_err_hist(k) = RefDiag.pxz_used_err;
        ref_pxz_std_err_hist(k) = RefDiag.pxz_std_err;
        ref_k_used_err_hist(k) = RefDiag.k_used_err;
        ref_k_std_err_hist(k) = RefDiag.k_std_err;
        ref_k_better_hist(k) = RefDiag.k_used_err < RefDiag.k_std_err;
        postref_pzz_used_err_hist(k) = PostRefDiag.pzz_used_err;
        postref_pzz_std_err_hist(k) = PostRefDiag.pzz_std_err;
        postref_pxz_used_err_hist(k) = PostRefDiag.pxz_used_err;
        postref_pxz_std_err_hist(k) = PostRefDiag.pxz_std_err;
        postref_k_used_err_hist(k) = PostRefDiag.k_used_err;
        postref_k_std_err_hist(k) = PostRefDiag.k_std_err;
        postref_k_better_hist(k) = PostRefDiag.k_used_err < PostRefDiag.k_std_err;
        sigma_gram_diff_hist(k) = RefDiag.sigma_gram_diff;
        sigma_pair_symmetry_err_hist(k) = RefDiag.sigma_pair_symmetry_err;
        pzz_used_std_diff_hist(k) = RefDiag.pzz_used_std_diff;
        pxz_used_std_diff_hist(k) = RefDiag.pxz_used_std_diff;
        k_used_std_diff_hist(k) = RefDiag.k_used_std_diff;
        fisher_rank_pos_hist(k) = FisherDiag.rank_pos;
        fisher_rank_vel_hist(k) = FisherDiag.rank_vel;
        fisher_trace_pos_hist(k) = FisherDiag.trace_pos;
        fisher_trace_vel_hist(k) = FisherDiag.trace_vel;
        pseudo_crlb_pos_hist(k) = FisherDiag.pseudo_crlb_pos;
        pseudo_crlb_vel_hist(k) = FisherDiag.pseudo_crlb_vel;
        [RefPost, PostUpdateDiag] = update_postprop_reference( ...
            RefPred, z_meas, nom_p, nom_v, R, x_update, P, cfg_meas, ...
            scene.run_idx, k);
        postref_eff_sample_size_hist(k) = PostUpdateDiag.eff_sample_size_fraction;
    else
        P = P_pred;
        SigmaPost = center_sigma_points(SigmaPred);
        RefPost = match_reference_covariance(RefPred, P, cfg);
    end

    est_p(:, k) = nom_p;
    est_v(:, k) = nom_v;
    P_hist(:, :, k) = P;
end

est = struct();
est.pos = est_p;
est.vel = est_v;
est.P = P_hist;

diag_out = struct();
diag_out.nis = nis_hist;
diag_out.rf_post_cov_relerr = rf_cov_relerr_hist;
diag_out.oc_delta_pos_trace = oc_delta_pos_trace_hist;
diag_out.oc_delta_vel_trace = oc_delta_vel_trace_hist;
diag_out.obs_weights = obs_weight_hist;
diag_out.ref_pzz_used_err = ref_pzz_used_err_hist;
diag_out.ref_pzz_std_err = ref_pzz_std_err_hist;
diag_out.ref_pxz_used_err = ref_pxz_used_err_hist;
diag_out.ref_pxz_std_err = ref_pxz_std_err_hist;
diag_out.ref_k_used_err = ref_k_used_err_hist;
diag_out.ref_k_std_err = ref_k_std_err_hist;
diag_out.ref_k_better = ref_k_better_hist;
diag_out.postref_pzz_used_err = postref_pzz_used_err_hist;
diag_out.postref_pzz_std_err = postref_pzz_std_err_hist;
diag_out.postref_pxz_used_err = postref_pxz_used_err_hist;
diag_out.postref_pxz_std_err = postref_pxz_std_err_hist;
diag_out.postref_k_used_err = postref_k_used_err_hist;
diag_out.postref_k_std_err = postref_k_std_err_hist;
diag_out.postref_k_better = postref_k_better_hist;
diag_out.postref_eff_sample_size = postref_eff_sample_size_hist;
diag_out.sigma_gram_diff = sigma_gram_diff_hist;
diag_out.sigma_pair_symmetry_err = sigma_pair_symmetry_err_hist;
diag_out.pzz_used_std_diff = pzz_used_std_diff_hist;
diag_out.pxz_used_std_diff = pxz_used_std_diff_hist;
diag_out.k_used_std_diff = k_used_std_diff_hist;
diag_out.fisher_rank_pos = fisher_rank_pos_hist;
diag_out.fisher_rank_vel = fisher_rank_vel_hist;
diag_out.fisher_trace_pos = fisher_trace_pos_hist;
diag_out.fisher_trace_vel = fisher_trace_vel_hist;
diag_out.pseudo_crlb_pos = pseudo_crlb_pos_hist;
diag_out.pseudo_crlb_vel = pseudo_crlb_vel_hist;
diag_out.update_count = update_count;
diag_out.rf_predict_fallback_count = rf_predict_fallback_count;
diag_out.nis_95_threshold = cfg.nis_95_threshold;
end

function [F, Qd] = cv_15d_transition(dt, cfg)
n = cfg.state_dim;
F = eye(n);
F(1:3, 4:6) = dt * eye(3);

q = cfg.q_acc^2;
Qpv = [dt^4 / 4, dt^3 / 2; dt^3 / 2, dt^2] * q;
Qd = zeros(n);
for i = 1:3
    idx = [i, i + 3];
    Qd(idx, idx) = Qpv;
end
Qd(7:9, 7:9) = (cfg.q_att^2 * dt) * eye(3);
Qd(10:12, 10:12) = (cfg.q_bg^2 * dt) * eye(3);
Qd(13:15, 13:15) = (cfg.q_ba^2 * dt) * eye(3);
Qd = project_spd_local(Qd, 1e-18);
end

function [nom_p, nom_v, nom_R, nom_q, f_n_hat] = propagate_nominal_ins( ...
    nom_p, nom_v, nom_R, nom_q, nom_ba, nom_bg, imu_acc_m, imu_gyr_m, cfg)
f_b_hat = imu_acc_m(:) - nom_ba(:);
omega_b_hat = imu_gyr_m(:) - nom_bg(:);
Omega = quat_omega_local(omega_b_hat);
nom_q_new = (eye(4) + 0.5 * Omega * cfg.dt) * nom_q(:);
nom_q_new = nom_q_new / norm(nom_q_new);
nom_R_new = quat2rotm_local(nom_q_new);
f_n_hat = nom_R_new * f_b_hat;
nom_p = nom_p + nom_v * cfg.dt + 0.5 * (f_n_hat + cfg.gravity) * cfg.dt^2;
nom_v = nom_v + (f_n_hat + cfg.gravity) * cfg.dt;
nom_q = nom_q_new;
nom_R = nom_R_new;
end

function [Phi, Qd] = ins_15d_error_transition(f_n_hat, nom_R, dt, cfg)
F = zeros(cfg.state_dim, cfg.state_dim);
F(1:3, 4:6) = eye(3);
F(4:6, 7:9) = -skew_matrix_local(f_n_hat);
F(4:6, 13:15) = -nom_R;
F(7:9, 10:12) = -nom_R;
Phi = eye(cfg.state_dim) + F * dt;

G = zeros(cfg.state_dim, 12);
G(4:6, 4:6) = -nom_R;
G(7:9, 1:3) = -nom_R;
G(10:12, 7:9) = eye(3);
G(13:15, 10:12) = eye(3);
Q_noise = diag([cfg.imu_gyro_noise_density * ones(1, 3), ...
    cfg.imu_acc_noise_density * ones(1, 3), ...
    cfg.q_bg * ones(1, 3), ...
    cfg.q_ba * ones(1, 3)].^2);
Qd = project_spd_local(G * Q_noise * G' * dt, 1e-18);
end

function [SigmaPred, SigmaDyn, diag_out] = predict_sigma_points(SigmaPost, F, P_pred, alg, cfg, f_n_hat, nom_R)
diag_out = struct('fallback', false);
if ~alg.use_rf
    SigmaDyn = F * center_sigma_points(SigmaPost);
    SigmaPred = cubature_pts_zero(P_pred);
    return;
end

if strcmpi(cfg.rf_predict_mode, 'nonlinear_error')
    SigmaDyn = nonlinear_error_sigma_propagation(SigmaPost, cfg, f_n_hat, nom_R);
else
    SigmaDyn = F * center_sigma_points(SigmaPost);
end

P_dyn = covariance_from_sigma(SigmaDyn);
if min(eig((P_dyn + P_dyn') / 2)) <= 1e-14
    SigmaPred = cubature_pts_zero(P_pred);
    SigmaDyn = SigmaPred;
    diag_out.fallback = true;
    return;
end
T = sqrt_spd_matrix(P_pred) * invsqrt_spd_matrix(P_dyn);
SigmaPred = center_sigma_points(T * SigmaDyn);
end

function SigmaDyn = nonlinear_error_sigma_propagation(SigmaPost, cfg, f_n_hat, nom_R)
Xi = center_sigma_points(SigmaPost);
SigmaDyn = zeros(size(Xi));
I3 = eye(3);
for i = 1:size(Xi, 2)
    dp = Xi(1:3, i);
    dv = Xi(4:6, i);
    dtheta = Xi(7:9, i);
    dbg = Xi(10:12, i);
    dba = Xi(13:15, i);

    dR = expm(skew_matrix_local(dtheta));
    acc_err = (dR - I3) * f_n_hat(:) - nom_R * dba;
    SigmaDyn(1:3, i) = dp + dv * cfg.dt + 0.5 * acc_err * cfg.dt^2;
    SigmaDyn(4:6, i) = dv + acc_err * cfg.dt;
    SigmaDyn(7:9, i) = dtheta - nom_R * dbg * cfg.dt;
    SigmaDyn(10:12, i) = dbg;
    SigmaDyn(13:15, i) = dba;
end
SigmaDyn = center_sigma_points(SigmaDyn);
end

function [z_pred, Pzz, Pxz, H] = tracking_ckf_measurement_statistics(SigmaPred, nom_p, nom_v, cfg)
n = size(SigmaPred, 1);
m = cfg.meas_dim;
num_pts = size(SigmaPred, 2);
Z = zeros(m, num_pts);
for i = 1:num_pts
    p_i = nom_p + SigmaPred(1:3, i);
    v_i = nom_v + SigmaPred(4:6, i);
    Z(:, i) = radar_measurement(p_i, v_i, cfg);
end

z_pred = measurement_mean(Z, cfg);
res_z = zeros(m, num_pts);
for i = 1:num_pts
    res_z(:, i) = measurement_residual(Z(:, i), z_pred, cfg);
end
Pzz = (res_z * res_z') / num_pts;
Pxz = (SigmaPred * res_z') / num_pts;
H = radar_measurement_jacobian(nom_p, nom_v, cfg, n);
end

function Diag = reference_measurement_diagnostic(SigmaUsed, P_pred, nom_p, nom_v, R, cfg, run_idx, k)
SigmaStd = cubature_pts_zero(P_pred);
SigmaRef = gaussian_reference_sigma(P_pred, cfg.reference_pairs, ...
    cfg.reference_seed + run_idx * 100000 + k, cfg.reference_normalize_sample_cov);

Diag = measurement_reference_error_diagnostic(SigmaUsed, SigmaStd, SigmaRef, nom_p, nom_v, R, cfg);
ShapeDiag = sigma_shape_diagnostic(SigmaUsed, SigmaStd, P_pred);
Diag.sigma_gram_diff = ShapeDiag.gram_diff;
Diag.sigma_pair_symmetry_err = ShapeDiag.pair_symmetry_err;
end

function Diag = postprop_reference_measurement_diagnostic(SigmaUsed, P_pred, nom_p, nom_v, R, cfg, RefPred)
SigmaStd = cubature_pts_zero(P_pred);
if ~cfg.postprop_reference_enabled || isempty(RefPred)
    Diag = empty_reference_error_diagnostic();
    return;
end
Diag = measurement_reference_error_diagnostic(SigmaUsed, SigmaStd, RefPred, nom_p, nom_v, R, cfg);
end

function Diag = measurement_reference_error_diagnostic(SigmaUsed, SigmaStd, SigmaRef, nom_p, nom_v, R, cfg)
[~, Pzz_used, Pxz_used] = tracking_ckf_measurement_statistics(SigmaUsed, nom_p, nom_v, cfg);
[~, Pzz_std, Pxz_std] = tracking_ckf_measurement_statistics(SigmaStd, nom_p, nom_v, cfg);
[~, Pzz_ref, Pxz_ref] = tracking_ckf_measurement_statistics(SigmaRef, nom_p, nom_v, cfg);

K_used = Pxz_used / project_spd_local(Pzz_used + R, 1e-12);
K_std = Pxz_std / project_spd_local(Pzz_std + R, 1e-12);
K_ref = Pxz_ref / project_spd_local(Pzz_ref + R, 1e-12);

Diag = struct();
Diag.pzz_used_err = relative_fro_error(Pzz_used, Pzz_ref);
Diag.pzz_std_err = relative_fro_error(Pzz_std, Pzz_ref);
Diag.pxz_used_err = relative_fro_error(Pxz_used, Pxz_ref);
Diag.pxz_std_err = relative_fro_error(Pxz_std, Pxz_ref);
Diag.k_used_err = relative_fro_error(K_used, K_ref);
Diag.k_std_err = relative_fro_error(K_std, K_ref);
Diag.pzz_used_std_diff = relative_fro_error(Pzz_used, Pzz_std);
Diag.pxz_used_std_diff = relative_fro_error(Pxz_used, Pxz_std);
Diag.k_used_std_diff = relative_fro_error(K_used, K_std);
end

function Diag = empty_reference_error_diagnostic()
Diag = struct();
Diag.pzz_used_err = NaN;
Diag.pzz_std_err = NaN;
Diag.pxz_used_err = NaN;
Diag.pxz_std_err = NaN;
Diag.k_used_err = NaN;
Diag.k_std_err = NaN;
Diag.pzz_used_std_diff = NaN;
Diag.pxz_used_std_diff = NaN;
Diag.k_used_std_diff = NaN;
end

function RefPost = init_postprop_reference(P, cfg, run_idx)
if ~cfg.postprop_reference_enabled
    RefPost = [];
    return;
end
RefPost = gaussian_reference_sigma(P, cfg.postprop_reference_pairs, ...
    cfg.postprop_reference_seed + run_idx * 100000, true);
RefPost = match_reference_covariance(RefPost, P, cfg);
end

function RefPred = propagate_postprop_reference(RefPost, F, Qd, P_pred, cfg, run_idx, k, f_n_hat, nom_R)
if ~cfg.postprop_reference_enabled || isempty(RefPost)
    RefPred = [];
    return;
end
if strcmpi(cfg.rf_predict_mode, 'nonlinear_error')
    RefDyn = nonlinear_error_sigma_propagation(RefPost, cfg, f_n_hat, nom_R);
else
    RefDyn = F * center_sigma_points(RefPost);
end
num_pairs = max(size(RefDyn, 2) / 2, 1);
Noise = gaussian_reference_sigma(Qd, num_pairs, ...
    cfg.postprop_reference_seed + run_idx * 100000 + k, true);
RefPred = center_sigma_points(RefDyn + Noise);
RefPred = match_reference_covariance(RefPred, P_pred, cfg);
end

function [RefPost, Diag] = update_postprop_reference(RefPred, z_meas, nom_p, nom_v, R, x_update, P_post, cfg, run_idx, k)
Diag = struct('eff_sample_size_fraction', NaN);
if ~cfg.postprop_reference_enabled || isempty(RefPred)
    RefPost = [];
    return;
end
num_pts = size(RefPred, 2);
R_safe = project_spd_local(R, 1e-12);
quad = nan(1, num_pts);
for i = 1:num_pts
    z_i = radar_measurement(nom_p + RefPred(1:3, i), nom_v + RefPred(4:6, i), cfg);
    res_i = measurement_residual(z_meas, z_i, cfg);
    quad(i) = real(res_i' * (R_safe \ res_i));
end
logw = -0.5 * quad;
finite_mask = isfinite(logw);
if ~any(finite_mask)
    RefPost = match_reference_covariance(RefPred - x_update(:), P_post, cfg);
    Diag.eff_sample_size_fraction = 0;
    return;
end
logw(~finite_mask) = -Inf;
logw = logw - max(logw);
w = exp(logw);
w_sum = sum(w);
if ~isfinite(w_sum) || w_sum <= realmin
    RefPost = match_reference_covariance(RefPred - x_update(:), P_post, cfg);
    Diag.eff_sample_size_fraction = 0;
    return;
end
w = w / w_sum;
Diag.eff_sample_size_fraction = 1 / sum(w.^2) / num_pts;
idx = systematic_resample_indices(w, cfg.postprop_reference_seed + run_idx * 100000 + k);
RefPost = RefPred(:, idx) - x_update(:);
RefPost = match_reference_covariance(RefPost, P_post, cfg);
end

function idx = systematic_resample_indices(w, seed)
w = w(:)' / sum(w);
num_pts = numel(w);
old_rng = rng;
rng(seed, 'twister');
u0 = rand() / num_pts;
rng(old_rng);
positions = u0 + (0:num_pts-1) / num_pts;
edges = cumsum(w);
idx = zeros(1, num_pts);
j = 1;
for i = 1:num_pts
    while j < num_pts && positions(i) > edges(j)
        j = j + 1;
    end
    idx(i) = j;
end
end

function Xi = match_reference_covariance(Xi, P_target, cfg)
if isempty(Xi)
    return;
end
Xi = center_sigma_points(Xi);
if ~cfg.postprop_reference_match_covariance
    return;
end
P_xi = covariance_from_sigma(Xi);
if any(~isfinite(P_xi), 'all') || min(eig((P_xi + P_xi') / 2)) <= 1e-14
    Xi = gaussian_reference_sigma(P_target, max(size(Xi, 2) / 2, 1), ...
        cfg.postprop_reference_seed, true);
    return;
end
T = sqrt_spd_matrix(P_target) * invsqrt_spd_matrix(P_xi);
Xi = center_sigma_points(T * Xi);
end

function Diag = sigma_shape_diagnostic(SigmaUsed, SigmaStd, P_pred)
W_used = invsqrt_spd_matrix(P_pred) * center_sigma_points(SigmaUsed);
W_std = invsqrt_spd_matrix(P_pred) * center_sigma_points(SigmaStd);
G_used = W_used' * W_used;
G_std = W_std' * W_std;
Diag = struct();
Diag.gram_diff = relative_fro_error(G_used, G_std);
num_pts = size(W_used, 2);
if mod(num_pts, 2) == 0
    half_pts = num_pts / 2;
    pair_sum = W_used(:, 1:half_pts) + W_used(:, half_pts + 1:end);
    Diag.pair_symmetry_err = norm(pair_sum, 'fro') / max(norm(W_used, 'fro'), realmin);
else
    Diag.pair_symmetry_err = NaN;
end
end

function Xi = gaussian_reference_sigma(P, num_pairs, seed, normalize_sample_cov)
if nargin < 4 || isempty(normalize_sample_cov)
    normalize_sample_cov = true;
end
old_rng = rng;
rng(seed, 'twister');
G = randn(size(P, 1), num_pairs);
rng(old_rng);
G = center_sigma_points([G, -G]);
if normalize_sample_cov
    sample_cov = (G * G') / size(G, 2);
    G = invsqrt_spd_matrix(sample_cov) * G;
end
S = sqrt_spd_matrix(P);
Xi = S * G;
Xi = center_sigma_points(Xi);
end

function e = relative_fro_error(A, B)
e = norm(A - B, 'fro') / max(norm(B, 'fro'), realmin);
end

function Diag = fisher_diagnostic(H, R)
Info = H' * (project_spd_local(R, 1e-12) \ H);
Info = real((Info + Info') / 2);
Info_pos = Info(1:3, 1:3);
Info_vel = Info(4:6, 4:6);
Diag = struct();
Diag.rank_pos = numerical_rank(Info_pos);
Diag.rank_vel = numerical_rank(Info_vel);
Diag.trace_pos = trace(Info_pos);
Diag.trace_vel = trace(Info_vel);
Diag.pseudo_crlb_pos = pseudo_crlb_trace(Info_pos);
Diag.pseudo_crlb_vel = pseudo_crlb_trace(Info_vel);
end

function r = numerical_rank(A)
s = svd(real((A + A') / 2));
tol = max(size(A)) * eps(max(s));
r = sum(s > max(tol, 1e-12));
end

function t = pseudo_crlb_trace(InfoBlock)
InfoBlock = real((InfoBlock + InfoBlock') / 2);
if numerical_rank(InfoBlock) == 0
    t = Inf;
else
    t = trace(pinv(InfoBlock));
end
end

function R = measurement_noise_covariance(p, v, cfg)
R = diag(cfg.radar_sigma(:).^2);
if strcmpi(cfg.measurement_model, 'sar_rd') && ...
        isfield(cfg, 'sar_landmark_std') && cfg.sar_landmark_std > 0
    [~, ~, J_lm] = sar_measurement_terms(p, v, cfg);
    R = R + cfg.sar_landmark_std^2 * (J_lm * J_lm');
end
R = project_spd_local(R, 1e-12);
end

function [z, H_small, J_lm] = sar_measurement_terms(p, v, cfg)
lambda = max(cfg.sar_lambda, 1e-9);
r = cfg.radar_position(:) - p(:);
rho = max(norm(r), 1e-9);
u = r / rho;
vr = v(:)' * u;
fd = (2 / lambda) * vr;

H_fd_p = (2 / (lambda * rho)) * (vr * u' - v(:)');
H_small = zeros(2, 6);
H_small(1, 1:3) = -u';
H_small(2, 1:3) = H_fd_p;
H_small(2, 4:6) = (2 / lambda) * u';

J_lm = [u'; -H_fd_p];
z = [rho; fd];
end

function z = radar_measurement(p, v, cfg)
rel = p(:) - cfg.radar_position(:);
x = rel(1);
y = rel(2);
zv = rel(3);
rho_xy = hypot(x, y);
rho = max(norm(rel), 1e-9);
theta = atan2(y, x);
phi = atan2(zv, rho_xy);
switch lower(string(cfg.measurement_model))
    case "rtp"
        z = [rho; theta; phi];
    case "rd"
        rhodot = rel(:)' * v(:) / rho;
        z = [rho; rhodot];
    case "sar_rd"
        z = sar_measurement_terms(p, v, cfg);
    case "rtpd"
        rhodot = rel(:)' * v(:) / rho;
        z = [rho; theta; phi; rhodot];
    case "rtpmd"
        stations = cfg.doppler_radar_positions;
        rhodot = zeros(size(stations, 2), 1);
        for j = 1:size(stations, 2)
            rel_j = p(:) - stations(:, j);
            rho_j = max(norm(rel_j), 1e-9);
            rhodot(j) = rel_j(:)' * v(:) / rho_j;
        end
        z = [rho; theta; phi; rhodot];
    otherwise
        error('Unknown measurement_model: %s', cfg.measurement_model);
end
end

function H = radar_measurement_jacobian(p, v, cfg, n)
rel = p(:) - cfg.radar_position(:);
x = rel(1);
y = rel(2);
zv = rel(3);
rho_xy2 = max(x^2 + y^2, 1e-12);
rho_xy = sqrt(rho_xy2);
rho2 = max(rho_xy2 + zv^2, 1e-12);
rho = sqrt(rho2);

H = zeros(cfg.meas_dim, n);
H(1, 1:3) = [x, y, zv] / rho;
if strcmpi(cfg.measurement_model, 'rtp')
    H(2, 1:3) = [-y / rho_xy2, x / rho_xy2, 0];
    H(3, 1:3) = [-x * zv / (rho2 * rho_xy), -y * zv / (rho2 * rho_xy), rho_xy / rho2];
elseif strcmpi(cfg.measurement_model, 'rd')
    u = rel(:) / rho;
    d_rhodot_dp = ((eye(3) - u * u') * v(:) / rho)';
    H(2, 1:3) = d_rhodot_dp;
    H(2, 4:6) = u';
elseif strcmpi(cfg.measurement_model, 'sar_rd')
    [~, H_small] = sar_measurement_terms(p, v, cfg);
    H(1:2, 1:6) = H_small;
elseif strcmpi(cfg.measurement_model, 'rtpd')
    H(2, 1:3) = [-y / rho_xy2, x / rho_xy2, 0];
    H(3, 1:3) = [-x * zv / (rho2 * rho_xy), -y * zv / (rho2 * rho_xy), rho_xy / rho2];
    u = rel(:) / rho;
    d_rhodot_dp = ((eye(3) - u * u') * v(:) / rho)';
    H(4, 1:3) = d_rhodot_dp;
    H(4, 4:6) = u';
elseif strcmpi(cfg.measurement_model, 'rtpmd')
    H(2, 1:3) = [-y / rho_xy2, x / rho_xy2, 0];
    H(3, 1:3) = [-x * zv / (rho2 * rho_xy), -y * zv / (rho2 * rho_xy), rho_xy / rho2];
    stations = cfg.doppler_radar_positions;
    for j = 1:size(stations, 2)
        row = 3 + j;
        rel_j = p(:) - stations(:, j);
        rho_j = max(norm(rel_j), 1e-9);
        u_j = rel_j(:) / rho_j;
        d_rhodot_dp = ((eye(3) - u_j * u_j') * v(:) / rho_j)';
        H(row, 1:3) = d_rhodot_dp;
        H(row, 4:6) = u_j';
    end
end
end

function z_mean = measurement_mean(Z, cfg)
z_mean = mean(Z, 2);
for idx = cfg.angle_indices(:)'
    z_mean(idx) = atan2(mean(sin(Z(idx, :))), mean(cos(Z(idx, :))));
end
end

function r = measurement_residual(z, z_ref, cfg)
r = z(:) - z_ref(:);
for idx = cfg.angle_indices(:)'
    r(idx) = wrap_to_pi_local(r(idx));
end
end

function z = normalize_measurement(z, cfg)
z = z(:);
for idx = cfg.angle_indices(:)'
    z(idx) = wrap_to_pi_local(z(idx));
end
end

function state = init_tracking_oc_state(cfg)
state = struct();
state.info_memory = zeros(cfg.state_dim, 1);
state.update_memory = zeros(cfg.state_dim, 1);
end

function [cfg_update, state] = resolve_tracking_oc_weights(cfg, alg, H, R, K, P_post, state)
if nargin < 7 || isempty(state)
    state = init_tracking_oc_state(cfg);
end
cfg_update = struct();
cfg_update.obs_weights = zeros(cfg.state_dim, 1);
if ~alg.use_oc
    return;
end
switch lower(string(alg.obs_weight_mode))
    case "fixed"
        cfg_update.obs_weights = alg.obs_weights(:);
    case "radar_geometry_jacobian"
        cfg_update.obs_weights = radar_geometry_obs_weights(H, R, cfg);
    case "indirect_update_energy"
        cfg_update.obs_weights = indirect_update_oc_weights(K, R, P_post, cfg);
    case "multiframe_info_oc"
        [cfg_update.obs_weights, state] = multiframe_info_oc_weights(H, R, K, P_post, cfg, state);
    otherwise
        error('Unknown obs_weight_mode: %s', alg.obs_weight_mode);
end
end

function [weights, state] = multiframe_info_oc_weights(H, R, K, P_post, cfg, state)
Info = H' * (project_spd_local(R, 1e-12) \ H);
direct_info = max(real(diag(Info)), 0);

KRK = real((K * R * K' + K * R' * K') / 2);
update_energy = max(real(diag(KRK)), 0);
posterior_scale = max(real(diag(P_post)), 1e-18);
relative_update = update_energy ./ posterior_scale;

decay = min(max(cfg.oc_multiframe_decay, 0), 0.999);
state.info_memory = decay * state.info_memory + direct_info(:);
state.update_memory = decay * state.update_memory + relative_update(:);

direct_score = normalize_score_vector(state.info_memory);
update_score = normalize_score_vector(state.update_memory);
blend = min(max(cfg.oc_multiframe_direct_blend, 0), 1);
score = blend * direct_score + (1 - blend) * update_score;

weights = zeros(cfg.state_dim, 1);
weights(1:3) = normalize_weight_block(score(1:3), cfg.oc_multiframe_pos_weight);
weights(4:6) = normalize_weight_block(score(4:6), cfg.oc_multiframe_vel_weight);
weights(7:end) = normalize_weight_block(score(7:end), cfg.oc_multiframe_indirect_weight);
end

function weights = indirect_update_oc_weights(K, R, P_post, cfg)
% Position is directly and nearly fully observable from rho/theta/phi, so this
% mode avoids position inflation and compensates only states updated indirectly
% through cross-covariance with position.
weights = zeros(cfg.state_dim, 1);
KRK = real((K * R * K' + K * R' * K') / 2);
energy = max(real(diag(KRK)), 0);
posterior_scale = max(real(diag(P_post)), 1e-18);
relative_energy = energy ./ posterior_scale;
relative_energy(1:3) = 0;
indirect = relative_energy(4:end);
den = max(indirect);
if isfinite(den) && den > 1e-12
    weights(4:end) = cfg.oc_indirect_max_weight * indirect / den;
end
weights = min(max(weights, 0), cfg.oc_indirect_max_weight);
end

function score = normalize_score_vector(x)
x = max(real(x(:)), 0);
score = zeros(size(x));
den = max(x);
if isfinite(den) && den > 1e-12
    score = x / den;
end
score = min(max(score, 0), 1);
end

function weights = radar_geometry_obs_weights(H, R, cfg)
weights = zeros(cfg.state_dim, 1);
Info = H' * (project_spd_local(R, 1e-12) \ H);
strength = max(real(diag(Info)), 0);
weights(1:3) = normalize_weight_block(strength(1:3), cfg.oc_max_weight);
if strcmpi(cfg.measurement_model, 'rtpd')
    weights(4:6) = normalize_weight_block(strength(4:6), 0.6 * cfg.oc_max_weight);
elseif strcmpi(cfg.measurement_model, 'rtpmd')
    weights(4:6) = normalize_weight_block(strength(4:6), 0.6 * cfg.oc_max_weight);
elseif strcmpi(cfg.measurement_model, 'sar_rd')
    weights(4:6) = normalize_weight_block(strength(4:6), 0.6 * cfg.oc_max_weight);
end
end

function block_weights = normalize_weight_block(strength, max_weight)
strength = max(real(strength(:)), 0);
block_weights = zeros(numel(strength), 1);
den = max(strength);
if isfinite(den) && den > 1e-12 && max_weight > 0
    block_weights = max_weight * strength / den;
end
block_weights = min(max(block_weights, 0), max_weight);
end

function [SigmaPost, P_post_out, rec_diag] = reconstruct_posterior_sigma( ...
    SigmaDyn, P_pred, P_post, K, R_used, Qd, cfg_update, alg)

rec_diag = struct();
rec_diag.post_cov_relerr = NaN;
rec_diag.delta_E = zeros(size(P_post));

if ~alg.use_rf
    delta_E = zeros(size(P_post));
    A_plus = project_spd_local(P_post, 1e-12);
    if isfield(alg, 'use_ckf_oc_like') && alg.use_ckf_oc_like && alg.use_oc
        sqrt_obs = diag(sqrt(max(cfg_update.obs_weights(:), 0)));
        delta_E = sqrt_obs * (K * R_used * K') * sqrt_obs;
        delta_E = project_spd_local(delta_E, 1e-18);
        A_plus = project_spd_local(P_post + delta_E, 1e-12);
    end
    SigmaPost = cubature_pts_zero(A_plus);
    P_post_out = project_spd_local(covariance_from_sigma(SigmaPost), 1e-12);
    rec_diag.post_cov_relerr = covariance_relative_error(P_post_out, A_plus);
    rec_diag.delta_E = delta_E;
    return;
end

delta_E = zeros(size(P_post));
if alg.use_oc
    sqrt_obs = diag(sqrt(max(cfg_update.obs_weights(:), 0)));
    delta_E = sqrt_obs * (K * R_used * K') * sqrt_obs;
    delta_E = project_spd_local(delta_E, 1e-18);
end

A_minus = project_spd_local(P_pred - Qd, 1e-12);
if min(eig((A_minus + A_minus') / 2)) <= 1e-12
    A_minus = project_spd_local(covariance_from_sigma(center_sigma_points(SigmaDyn)), 1e-12);
end
A_plus = project_spd_local(P_post + delta_E, 1e-12);

T = sqrt_spd_matrix(A_plus) * invsqrt_spd_matrix(A_minus);
SigmaPost = center_sigma_points(T * center_sigma_points(SigmaDyn));
P_post_out = project_spd_local(covariance_from_sigma(SigmaPost), 1e-12);
rec_diag.post_cov_relerr = covariance_relative_error(P_post_out, A_plus);
rec_diag.delta_E = delta_E;
end

function Xi = cubature_pts_zero(P)
n = size(P, 1);
S = sqrt_spd_matrix(P);
Xi = sqrt(n) * [S, -S];
Xi = center_sigma_points(Xi);
end

function Xi = center_sigma_points(Xi)
Xi = Xi - mean(Xi, 2);
end

function P = covariance_from_sigma(Xi)
Xi = center_sigma_points(Xi);
P = (Xi * Xi') / size(Xi, 2);
P = project_spd_local(P, 1e-14);
end

function S = sqrt_spd_matrix(P)
P = project_spd_local(P, 1e-14);
[V, D] = eig((P + P') / 2);
d = max(real(diag(D)), 1e-14);
S = V * diag(sqrt(d)) * V';
S = real((S + S') / 2);
end

function IS = invsqrt_spd_matrix(P)
P = project_spd_local(P, 1e-14);
[V, D] = eig((P + P') / 2);
d = max(real(diag(D)), 1e-14);
IS = V * diag(1 ./ sqrt(d)) * V';
IS = real((IS + IS') / 2);
end

function P = project_spd_local(P, floor_value)
if nargin < 2 || isempty(floor_value)
    floor_value = 1e-12;
end
P = real((P + P') / 2);
[V, D] = eig(P);
d = max(real(diag(D)), floor_value);
P = V * diag(d) * V';
P = real((P + P') / 2);
end

function e = covariance_relative_error(Pa, Pb)
den = max(norm(Pb, 'fro'), realmin);
e = norm(Pa - Pb, 'fro') / den;
end

function x = wrap_to_pi_local(x)
x = mod(x + pi, 2 * pi) - pi;
end

function S = skew_matrix_local(v)
v = v(:);
S = [0, -v(3), v(2); v(3), 0, -v(1); -v(2), v(1), 0];
end

function Omega = quat_omega_local(w)
w = w(:);
Omega = [0, -w(1), -w(2), -w(3); ...
    w(1), 0, w(3), -w(2); ...
    w(2), -w(3), 0, w(1); ...
    w(3), w(2), -w(1), 0];
end

function R = quat2rotm_local(q)
q = q(:) / norm(q);
w = q(1); x = q(2); y = q(3); z = q(4);
R = [1 - 2*y^2 - 2*z^2, 2*x*y - 2*z*w, 2*x*z + 2*y*w; ...
     2*x*y + 2*z*w, 1 - 2*x^2 - 2*z^2, 2*y*z - 2*x*w; ...
     2*x*z - 2*y*w, 2*y*z + 2*x*w, 1 - 2*x^2 - 2*y^2];
end

function q = rotm2quat_local(R)
tr = trace(R);
if tr > 0
    S = 2.0 * sqrt(max(1.0 + tr, realmin));
    qw = 0.25 * S;
    qx = (R(3, 2) - R(2, 3)) / S;
    qy = (R(1, 3) - R(3, 1)) / S;
    qz = (R(2, 1) - R(1, 2)) / S;
elseif R(1, 1) > R(2, 2) && R(1, 1) > R(3, 3)
    S = 2.0 * sqrt(max(1.0 + R(1, 1) - R(2, 2) - R(3, 3), realmin));
    qw = (R(3, 2) - R(2, 3)) / S;
    qx = 0.25 * S;
    qy = (R(1, 2) + R(2, 1)) / S;
    qz = (R(1, 3) + R(3, 1)) / S;
elseif R(2, 2) > R(3, 3)
    S = 2.0 * sqrt(max(1.0 + R(2, 2) - R(1, 1) - R(3, 3), realmin));
    qw = (R(1, 3) - R(3, 1)) / S;
    qx = (R(1, 2) + R(2, 1)) / S;
    qy = 0.25 * S;
    qz = (R(2, 3) + R(3, 2)) / S;
else
    S = 2.0 * sqrt(max(1.0 + R(3, 3) - R(1, 1) - R(2, 2), realmin));
    qw = (R(2, 1) - R(1, 2)) / S;
    qx = (R(1, 3) + R(3, 1)) / S;
    qy = (R(2, 3) + R(3, 2)) / S;
    qz = 0.25 * S;
end
q = [qw; qx; qy; qz];
q = q / norm(q);
end

function Acc = init_accumulator(num_alg, N)
template = struct();
template.valid_runs = 0;
template.time_sse_pos = zeros(1, N);
template.time_sse_vel = zeros(1, N);
template.full_sse_pos = 0;
template.full_sse_vel = 0;
template.full_count = 0;
template.nis_sum = 0;
template.nis_count = 0;
template.nis_coverage_count = 0;
template.nees_pos_sum = 0;
template.nees_vel_sum = 0;
template.nees_count = 0;
template.nees_pos_coverage_count = 0;
template.nees_vel_coverage_count = 0;
template.rf_post_cov_relerr_max = 0;
template.oc_delta_pos_trace_sum = 0;
template.oc_delta_vel_trace_sum = 0;
template.oc_delta_count = 0;
template.obs_pos_weight_sum = zeros(3, 1);
template.obs_weight_count = 0;
template.ref_pzz_used_err_sum = 0;
template.ref_pzz_std_err_sum = 0;
template.ref_pxz_used_err_sum = 0;
template.ref_pxz_std_err_sum = 0;
template.ref_k_used_err_sum = 0;
template.ref_k_std_err_sum = 0;
template.ref_k_better_count = 0;
template.ref_count = 0;
template.ref_k_used_err_time_sum = zeros(1, N);
template.ref_k_std_err_time_sum = zeros(1, N);
template.ref_k_better_time_count = zeros(1, N);
template.ref_time_count = zeros(1, N);
template.postref_pzz_used_err_sum = 0;
template.postref_pzz_std_err_sum = 0;
template.postref_pxz_used_err_sum = 0;
template.postref_pxz_std_err_sum = 0;
template.postref_k_used_err_sum = 0;
template.postref_k_std_err_sum = 0;
template.postref_k_better_count = 0;
template.postref_eff_sample_size_sum = 0;
template.postref_count = 0;
template.postref_ess_count = 0;
template.sigma_gram_diff_sum = 0;
template.sigma_pair_symmetry_err_sum = 0;
template.pzz_used_std_diff_sum = 0;
template.pxz_used_std_diff_sum = 0;
template.k_used_std_diff_sum = 0;
template.shape_count = 0;
template.pzz_used_std_diff_time_sum = zeros(1, N);
template.pxz_used_std_diff_time_sum = zeros(1, N);
template.k_used_std_diff_time_sum = zeros(1, N);
template.shape_time_count = zeros(1, N);
template.fisher_rank_pos_sum = 0;
template.fisher_rank_vel_sum = 0;
template.fisher_trace_pos_sum = 0;
template.fisher_trace_vel_sum = 0;
template.pseudo_crlb_pos_sum = 0;
template.pseudo_crlb_vel_sum = 0;
template.pseudo_crlb_pos_count = 0;
template.pseudo_crlb_vel_count = 0;
template.fisher_count = 0;
template.fisher_rank_pos_time_sum = zeros(1, N);
template.fisher_rank_vel_time_sum = zeros(1, N);
template.fisher_trace_pos_time_sum = zeros(1, N);
template.fisher_trace_vel_time_sum = zeros(1, N);
template.fisher_time_count = zeros(1, N);
template.update_count = 0;
template.rf_predict_fallback_count = 0;
Acc = repmat(template, 1, num_alg);
end

function A = add_run_to_accumulator(A, scene, est, diag_out, cfg)
pos_err = est.pos - scene.true_p;
vel_err = est.vel - scene.true_v;
A.valid_runs = A.valid_runs + 1;
A.time_sse_pos = A.time_sse_pos + sum(pos_err.^2, 1);
A.time_sse_vel = A.time_sse_vel + sum(vel_err.^2, 1);
A.full_sse_pos = A.full_sse_pos + sum(sum(pos_err.^2));
A.full_sse_vel = A.full_sse_vel + sum(sum(vel_err.^2));
A.full_count = A.full_count + numel(scene.time);
nis = diag_out.nis(isfinite(diag_out.nis));
A.nis_sum = A.nis_sum + sum(nis);
A.nis_count = A.nis_count + numel(nis);
A.nis_coverage_count = A.nis_coverage_count + sum(nis <= cfg.nis_95_threshold);
[nees_pos, nees_vel] = compute_nees_series(pos_err, vel_err, est.P);
valid_nees = isfinite(nees_pos) & isfinite(nees_vel);
A.nees_pos_sum = A.nees_pos_sum + sum(nees_pos(valid_nees));
A.nees_vel_sum = A.nees_vel_sum + sum(nees_vel(valid_nees));
A.nees_count = A.nees_count + nnz(valid_nees);
A.nees_pos_coverage_count = A.nees_pos_coverage_count + sum(nees_pos(valid_nees) <= 7.814727903251179);
A.nees_vel_coverage_count = A.nees_vel_coverage_count + sum(nees_vel(valid_nees) <= 7.814727903251179);
relerr = diag_out.rf_post_cov_relerr(isfinite(diag_out.rf_post_cov_relerr));
if ~isempty(relerr)
    A.rf_post_cov_relerr_max = max(A.rf_post_cov_relerr_max, max(relerr));
end
oc_trace = diag_out.oc_delta_pos_trace(isfinite(diag_out.oc_delta_pos_trace));
A.oc_delta_pos_trace_sum = A.oc_delta_pos_trace_sum + sum(oc_trace);
vel_oc_trace = diag_out.oc_delta_vel_trace(isfinite(diag_out.oc_delta_vel_trace));
A.oc_delta_vel_trace_sum = A.oc_delta_vel_trace_sum + sum(vel_oc_trace);
A.oc_delta_count = A.oc_delta_count + max(numel(oc_trace), numel(vel_oc_trace));
obs_mask = all(isfinite(diag_out.obs_weights(1:3, :)), 1);
if any(obs_mask)
    A.obs_pos_weight_sum = A.obs_pos_weight_sum + sum(diag_out.obs_weights(1:3, obs_mask), 2);
    A.obs_weight_count = A.obs_weight_count + nnz(obs_mask);
end
A = add_reference_stats(A, diag_out);
A = add_fisher_stats(A, diag_out);
A.update_count = A.update_count + diag_out.update_count;
A.rf_predict_fallback_count = A.rf_predict_fallback_count + diag_out.rf_predict_fallback_count;
end

function [nees_pos, nees_vel] = compute_nees_series(pos_err, vel_err, P_hist)
N = size(pos_err, 2);
nees_pos = nan(1, N);
nees_vel = nan(1, N);
for k = 1:N
    Pp = project_spd_local(P_hist(1:3, 1:3, k), 1e-12);
    Pv = project_spd_local(P_hist(4:6, 4:6, k), 1e-12);
    ep = pos_err(:, k);
    ev = vel_err(:, k);
    nees_pos(k) = real(ep' * (Pp \ ep));
    nees_vel(k) = real(ev' * (Pv \ ev));
end
end

function A = add_reference_stats(A, diag_out)
mask = isfinite(diag_out.ref_k_used_err) & isfinite(diag_out.ref_k_std_err);
if ~any(mask)
    return;
end
A.ref_pzz_used_err_sum = A.ref_pzz_used_err_sum + sum(diag_out.ref_pzz_used_err(mask));
A.ref_pzz_std_err_sum = A.ref_pzz_std_err_sum + sum(diag_out.ref_pzz_std_err(mask));
A.ref_pxz_used_err_sum = A.ref_pxz_used_err_sum + sum(diag_out.ref_pxz_used_err(mask));
A.ref_pxz_std_err_sum = A.ref_pxz_std_err_sum + sum(diag_out.ref_pxz_std_err(mask));
A.ref_k_used_err_sum = A.ref_k_used_err_sum + sum(diag_out.ref_k_used_err(mask));
A.ref_k_std_err_sum = A.ref_k_std_err_sum + sum(diag_out.ref_k_std_err(mask));
A.ref_k_better_count = A.ref_k_better_count + sum(diag_out.ref_k_better(mask));
A.ref_count = A.ref_count + nnz(mask);
A.ref_k_used_err_time_sum(mask) = A.ref_k_used_err_time_sum(mask) + diag_out.ref_k_used_err(mask);
A.ref_k_std_err_time_sum(mask) = A.ref_k_std_err_time_sum(mask) + diag_out.ref_k_std_err(mask);
A.ref_k_better_time_count(mask) = A.ref_k_better_time_count(mask) + diag_out.ref_k_better(mask);
A.ref_time_count(mask) = A.ref_time_count(mask) + 1;
if isfield(diag_out, 'postref_k_used_err')
    post_mask = isfinite(diag_out.postref_k_used_err) & isfinite(diag_out.postref_k_std_err);
    if any(post_mask)
        A.postref_pzz_used_err_sum = A.postref_pzz_used_err_sum + sum(diag_out.postref_pzz_used_err(post_mask));
        A.postref_pzz_std_err_sum = A.postref_pzz_std_err_sum + sum(diag_out.postref_pzz_std_err(post_mask));
        A.postref_pxz_used_err_sum = A.postref_pxz_used_err_sum + sum(diag_out.postref_pxz_used_err(post_mask));
        A.postref_pxz_std_err_sum = A.postref_pxz_std_err_sum + sum(diag_out.postref_pxz_std_err(post_mask));
        A.postref_k_used_err_sum = A.postref_k_used_err_sum + sum(diag_out.postref_k_used_err(post_mask));
        A.postref_k_std_err_sum = A.postref_k_std_err_sum + sum(diag_out.postref_k_std_err(post_mask));
        A.postref_k_better_count = A.postref_k_better_count + sum(diag_out.postref_k_better(post_mask));
        A.postref_count = A.postref_count + nnz(post_mask);
    end
    ess_mask = isfinite(diag_out.postref_eff_sample_size);
    if any(ess_mask)
        A.postref_eff_sample_size_sum = A.postref_eff_sample_size_sum + ...
            sum(diag_out.postref_eff_sample_size(ess_mask));
        A.postref_ess_count = A.postref_ess_count + nnz(ess_mask);
    end
end
shape_mask = mask & isfinite(diag_out.sigma_gram_diff) & ...
    isfinite(diag_out.sigma_pair_symmetry_err) & ...
    isfinite(diag_out.pzz_used_std_diff) & ...
    isfinite(diag_out.pxz_used_std_diff) & ...
    isfinite(diag_out.k_used_std_diff);
if any(shape_mask)
    A.sigma_gram_diff_sum = A.sigma_gram_diff_sum + sum(diag_out.sigma_gram_diff(shape_mask));
    A.sigma_pair_symmetry_err_sum = A.sigma_pair_symmetry_err_sum + ...
        sum(diag_out.sigma_pair_symmetry_err(shape_mask));
    A.pzz_used_std_diff_sum = A.pzz_used_std_diff_sum + sum(diag_out.pzz_used_std_diff(shape_mask));
    A.pxz_used_std_diff_sum = A.pxz_used_std_diff_sum + sum(diag_out.pxz_used_std_diff(shape_mask));
    A.k_used_std_diff_sum = A.k_used_std_diff_sum + sum(diag_out.k_used_std_diff(shape_mask));
    A.shape_count = A.shape_count + nnz(shape_mask);
    A.pzz_used_std_diff_time_sum(shape_mask) = A.pzz_used_std_diff_time_sum(shape_mask) + ...
        diag_out.pzz_used_std_diff(shape_mask);
    A.pxz_used_std_diff_time_sum(shape_mask) = A.pxz_used_std_diff_time_sum(shape_mask) + ...
        diag_out.pxz_used_std_diff(shape_mask);
    A.k_used_std_diff_time_sum(shape_mask) = A.k_used_std_diff_time_sum(shape_mask) + ...
        diag_out.k_used_std_diff(shape_mask);
    A.shape_time_count(shape_mask) = A.shape_time_count(shape_mask) + 1;
end
end

function A = add_fisher_stats(A, diag_out)
mask = isfinite(diag_out.fisher_trace_pos) & isfinite(diag_out.fisher_trace_vel);
if ~any(mask)
    return;
end
A.fisher_rank_pos_sum = A.fisher_rank_pos_sum + sum(diag_out.fisher_rank_pos(mask));
A.fisher_rank_vel_sum = A.fisher_rank_vel_sum + sum(diag_out.fisher_rank_vel(mask));
A.fisher_trace_pos_sum = A.fisher_trace_pos_sum + sum(diag_out.fisher_trace_pos(mask));
A.fisher_trace_vel_sum = A.fisher_trace_vel_sum + sum(diag_out.fisher_trace_vel(mask));
pos_mask = mask & isfinite(diag_out.pseudo_crlb_pos);
vel_mask = mask & isfinite(diag_out.pseudo_crlb_vel);
A.pseudo_crlb_pos_sum = A.pseudo_crlb_pos_sum + sum(diag_out.pseudo_crlb_pos(pos_mask));
A.pseudo_crlb_vel_sum = A.pseudo_crlb_vel_sum + sum(diag_out.pseudo_crlb_vel(vel_mask));
A.pseudo_crlb_pos_count = A.pseudo_crlb_pos_count + nnz(pos_mask);
A.pseudo_crlb_vel_count = A.pseudo_crlb_vel_count + nnz(vel_mask);
A.fisher_count = A.fisher_count + nnz(mask);
A.fisher_rank_pos_time_sum(mask) = A.fisher_rank_pos_time_sum(mask) + diag_out.fisher_rank_pos(mask);
A.fisher_rank_vel_time_sum(mask) = A.fisher_rank_vel_time_sum(mask) + diag_out.fisher_rank_vel(mask);
A.fisher_trace_pos_time_sum(mask) = A.fisher_trace_pos_time_sum(mask) + diag_out.fisher_trace_pos(mask);
A.fisher_trace_vel_time_sum(mask) = A.fisher_trace_vel_time_sum(mask) + diag_out.fisher_trace_vel(mask);
A.fisher_time_count(mask) = A.fisher_time_count(mask) + 1;
end

function Metrics = finalize_metrics(Acc, algorithms, mc_runs, time, cfg)
stress_mask = time >= cfg.stress_time_window(1) & time <= cfg.stress_time_window(2);
if ~any(stress_mask)
    stress_mask = true(size(time));
end
for a = 1:numel(algorithms)
    M = struct();
    M.id = algorithms(a).id;
    M.display_name = algorithms(a).display_name;
    M.valid_runs = Acc(a).valid_runs;
    M.full_pos_rmse = sqrt(Acc(a).full_sse_pos / max(Acc(a).full_count, 1));
    M.full_vel_rmse = sqrt(Acc(a).full_sse_vel / max(Acc(a).full_count, 1));
    M.time_pos_rmse = sqrt(Acc(a).time_sse_pos / max(mc_runs, 1));
    M.time_vel_rmse = sqrt(Acc(a).time_sse_vel / max(mc_runs, 1));
    stress_count = max(Acc(a).valid_runs * nnz(stress_mask), 1);
    M.stress_pos_rmse = sqrt(sum(Acc(a).time_sse_pos(stress_mask)) / stress_count);
    M.stress_vel_rmse = sqrt(sum(Acc(a).time_sse_vel(stress_mask)) / stress_count);
    M.mean_nis = Acc(a).nis_sum / max(Acc(a).nis_count, 1);
    M.nis_95_coverage = Acc(a).nis_coverage_count / max(Acc(a).nis_count, 1);
    M.mean_nees_pos = Acc(a).nees_pos_sum / max(Acc(a).nees_count, 1);
    M.mean_nees_vel = Acc(a).nees_vel_sum / max(Acc(a).nees_count, 1);
    M.nees_pos_95_coverage = Acc(a).nees_pos_coverage_count / max(Acc(a).nees_count, 1);
    M.nees_vel_95_coverage = Acc(a).nees_vel_coverage_count / max(Acc(a).nees_count, 1);
    M.rf_post_cov_relerr_max = Acc(a).rf_post_cov_relerr_max;
    M.mean_oc_delta_pos_trace = Acc(a).oc_delta_pos_trace_sum / max(Acc(a).oc_delta_count, 1);
    M.mean_oc_delta_vel_trace = Acc(a).oc_delta_vel_trace_sum / max(Acc(a).oc_delta_count, 1);
    M.mean_obs_pos_weight = Acc(a).obs_pos_weight_sum / max(Acc(a).obs_weight_count, 1);
    M.ref_pzz_used_err = Acc(a).ref_pzz_used_err_sum / max(Acc(a).ref_count, 1);
    M.ref_pzz_std_err = Acc(a).ref_pzz_std_err_sum / max(Acc(a).ref_count, 1);
    M.ref_pxz_used_err = Acc(a).ref_pxz_used_err_sum / max(Acc(a).ref_count, 1);
    M.ref_pxz_std_err = Acc(a).ref_pxz_std_err_sum / max(Acc(a).ref_count, 1);
    M.ref_k_used_err = Acc(a).ref_k_used_err_sum / max(Acc(a).ref_count, 1);
    M.ref_k_std_err = Acc(a).ref_k_std_err_sum / max(Acc(a).ref_count, 1);
    M.ref_k_better_fraction = Acc(a).ref_k_better_count / max(Acc(a).ref_count, 1);
    M.ref_k_gain = 1 - M.ref_k_used_err / max(M.ref_k_std_err, realmin);
    M.time_ref_k_used_err = time_average(Acc(a).ref_k_used_err_time_sum, Acc(a).ref_time_count);
    M.time_ref_k_std_err = time_average(Acc(a).ref_k_std_err_time_sum, Acc(a).ref_time_count);
    M.time_ref_k_better_fraction = time_average(Acc(a).ref_k_better_time_count, Acc(a).ref_time_count);
    M.time_ref_k_gain = time_gain(M.time_ref_k_used_err, M.time_ref_k_std_err);
    if Acc(a).postref_count > 0
        M.postref_pzz_used_err = Acc(a).postref_pzz_used_err_sum / Acc(a).postref_count;
        M.postref_pzz_std_err = Acc(a).postref_pzz_std_err_sum / Acc(a).postref_count;
        M.postref_pxz_used_err = Acc(a).postref_pxz_used_err_sum / Acc(a).postref_count;
        M.postref_pxz_std_err = Acc(a).postref_pxz_std_err_sum / Acc(a).postref_count;
        M.postref_k_used_err = Acc(a).postref_k_used_err_sum / Acc(a).postref_count;
        M.postref_k_std_err = Acc(a).postref_k_std_err_sum / Acc(a).postref_count;
        M.postref_k_better_fraction = Acc(a).postref_k_better_count / Acc(a).postref_count;
        M.postref_k_gain = 1 - M.postref_k_used_err / max(M.postref_k_std_err, realmin);
    else
        M.postref_pzz_used_err = NaN;
        M.postref_pzz_std_err = NaN;
        M.postref_pxz_used_err = NaN;
        M.postref_pxz_std_err = NaN;
        M.postref_k_used_err = NaN;
        M.postref_k_std_err = NaN;
        M.postref_k_better_fraction = NaN;
        M.postref_k_gain = NaN;
    end
    if Acc(a).postref_ess_count > 0
        M.postref_eff_sample_size = Acc(a).postref_eff_sample_size_sum / Acc(a).postref_ess_count;
    else
        M.postref_eff_sample_size = NaN;
    end
    M.sigma_gram_diff = Acc(a).sigma_gram_diff_sum / max(Acc(a).shape_count, 1);
    M.sigma_pair_symmetry_err = Acc(a).sigma_pair_symmetry_err_sum / max(Acc(a).shape_count, 1);
    M.pzz_used_std_diff = Acc(a).pzz_used_std_diff_sum / max(Acc(a).shape_count, 1);
    M.pxz_used_std_diff = Acc(a).pxz_used_std_diff_sum / max(Acc(a).shape_count, 1);
    M.k_used_std_diff = Acc(a).k_used_std_diff_sum / max(Acc(a).shape_count, 1);
    M.time_pzz_used_std_diff = time_average(Acc(a).pzz_used_std_diff_time_sum, Acc(a).shape_time_count);
    M.time_pxz_used_std_diff = time_average(Acc(a).pxz_used_std_diff_time_sum, Acc(a).shape_time_count);
    M.time_k_used_std_diff = time_average(Acc(a).k_used_std_diff_time_sum, Acc(a).shape_time_count);
    M.fisher_rank_pos = Acc(a).fisher_rank_pos_sum / max(Acc(a).fisher_count, 1);
    M.fisher_rank_vel = Acc(a).fisher_rank_vel_sum / max(Acc(a).fisher_count, 1);
    M.fisher_trace_pos = Acc(a).fisher_trace_pos_sum / max(Acc(a).fisher_count, 1);
    M.fisher_trace_vel = Acc(a).fisher_trace_vel_sum / max(Acc(a).fisher_count, 1);
    M.time_fisher_rank_pos = time_average(Acc(a).fisher_rank_pos_time_sum, Acc(a).fisher_time_count);
    M.time_fisher_rank_vel = time_average(Acc(a).fisher_rank_vel_time_sum, Acc(a).fisher_time_count);
    M.time_fisher_trace_pos = time_average(Acc(a).fisher_trace_pos_time_sum, Acc(a).fisher_time_count);
    M.time_fisher_trace_vel = time_average(Acc(a).fisher_trace_vel_time_sum, Acc(a).fisher_time_count);
    if Acc(a).pseudo_crlb_pos_count > 0
        M.pseudo_crlb_pos = Acc(a).pseudo_crlb_pos_sum / Acc(a).pseudo_crlb_pos_count;
    else
        M.pseudo_crlb_pos = Inf;
    end
    if Acc(a).pseudo_crlb_vel_count > 0
        M.pseudo_crlb_vel = Acc(a).pseudo_crlb_vel_sum / Acc(a).pseudo_crlb_vel_count;
    else
        M.pseudo_crlb_vel = Inf;
    end
    M.update_count = Acc(a).update_count;
    M.rf_predict_fallback_count = Acc(a).rf_predict_fallback_count;
    M.time = time;
    if a == 1
        Metrics = repmat(M, 1, numel(algorithms));
    else
        Metrics(a) = M;
    end
end
end

function avg = time_average(sum_vec, count_vec)
avg = nan(size(sum_vec));
mask = count_vec > 0;
avg(mask) = sum_vec(mask) ./ count_vec(mask);
end

function gain = time_gain(used_err, std_err)
gain = nan(size(used_err));
mask = isfinite(used_err) & isfinite(std_err) & std_err > realmin;
gain(mask) = 1 - used_err(mask) ./ std_err(mask);
end

function write_summary_csv(csv_file, Metrics)
fid = fopen(csv_file, 'w');
if fid < 0
    error('Cannot write CSV: %s', csv_file);
end
cleanup = onCleanup(@() fclose(fid));
fprintf(fid, ['id,display_name,valid_runs,full_pos_rmse_m,full_vel_rmse_mps,mean_nis,nis_95_coverage,' ...
    'stress_pos_rmse_m,stress_vel_rmse_mps,' ...
    'mean_nees_pos,mean_nees_vel,nees_pos_95_coverage,nees_vel_95_coverage,' ...
    'ref_pzz_used_err,ref_pzz_std_err,ref_pxz_used_err,ref_pxz_std_err,ref_k_used_err,ref_k_std_err,ref_k_better_fraction,ref_k_gain,' ...
    'postref_pzz_used_err,postref_pzz_std_err,postref_pxz_used_err,postref_pxz_std_err,postref_k_used_err,postref_k_std_err,postref_k_better_fraction,postref_k_gain,postref_eff_sample_size,' ...
    'sigma_gram_diff,sigma_pair_symmetry_err,pzz_used_std_diff,pxz_used_std_diff,k_used_std_diff,' ...
    'fisher_rank_pos,fisher_rank_vel,fisher_trace_pos,fisher_trace_vel,pseudo_crlb_pos,pseudo_crlb_vel,' ...
    'rf_post_cov_relerr_max,mean_oc_delta_pos_trace,mean_oc_delta_vel_trace,updates,rf_predict_fallback_count\n']);
for i = 1:numel(Metrics)
    fprintf(fid, ['%s,%s,%d,%.9g,%.9g,%.9g,%.9g,' ...
        '%.9g,%.9g,' ...
        '%.9g,%.9g,%.9g,%.9g,' ...
        '%.9g,%.9g,%.9g,%.9g,%.9g,%.9g,%.9g,%.9g,' ...
        '%.9g,%.9g,%.9g,%.9g,%.9g,%.9g,%.9g,%.9g,%.9g,' ...
        '%.9g,%.9g,%.9g,%.9g,%.9g,' ...
        '%.9g,%.9g,%.9g,%.9g,%.9g,%.9g,' ...
        '%.9g,%.9g,%.9g,%d,%d\n'], ...
        Metrics(i).id, Metrics(i).display_name, Metrics(i).valid_runs, ...
        Metrics(i).full_pos_rmse, Metrics(i).full_vel_rmse, ...
        Metrics(i).mean_nis, Metrics(i).nis_95_coverage, ...
        Metrics(i).stress_pos_rmse, Metrics(i).stress_vel_rmse, ...
        Metrics(i).mean_nees_pos, Metrics(i).mean_nees_vel, ...
        Metrics(i).nees_pos_95_coverage, Metrics(i).nees_vel_95_coverage, ...
        Metrics(i).ref_pzz_used_err, Metrics(i).ref_pzz_std_err, ...
        Metrics(i).ref_pxz_used_err, Metrics(i).ref_pxz_std_err, ...
        Metrics(i).ref_k_used_err, Metrics(i).ref_k_std_err, ...
        Metrics(i).ref_k_better_fraction, Metrics(i).ref_k_gain, ...
        Metrics(i).postref_pzz_used_err, Metrics(i).postref_pzz_std_err, ...
        Metrics(i).postref_pxz_used_err, Metrics(i).postref_pxz_std_err, ...
        Metrics(i).postref_k_used_err, Metrics(i).postref_k_std_err, ...
        Metrics(i).postref_k_better_fraction, Metrics(i).postref_k_gain, ...
        Metrics(i).postref_eff_sample_size, ...
        Metrics(i).sigma_gram_diff, Metrics(i).sigma_pair_symmetry_err, ...
        Metrics(i).pzz_used_std_diff, Metrics(i).pxz_used_std_diff, ...
        Metrics(i).k_used_std_diff, ...
        Metrics(i).fisher_rank_pos, Metrics(i).fisher_rank_vel, ...
        Metrics(i).fisher_trace_pos, Metrics(i).fisher_trace_vel, ...
        Metrics(i).pseudo_crlb_pos, Metrics(i).pseudo_crlb_vel, ...
        Metrics(i).rf_post_cov_relerr_max, ...
        Metrics(i).mean_oc_delta_pos_trace, Metrics(i).mean_oc_delta_vel_trace, ...
        Metrics(i).update_count, ...
        Metrics(i).rf_predict_fallback_count);
end
end

function write_rmse_plot(png_file, Results)
f = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 1100, 650]);
tiledlayout(2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');

nexttile;
hold on;
for i = 1:numel(Results.metrics)
    plot(Results.time, Results.metrics(i).time_pos_rmse, 'LineWidth', 1.5);
end
grid on;
ylabel('Position RMSE / m');
title(sprintf('CH03 RF-OC %s: radar %s', ...
    Results.scenario_id, Results.config.measurement_label), 'Interpreter', 'none');
legend({Results.metrics.display_name}, 'Location', 'best');

nexttile;
hold on;
for i = 1:numel(Results.metrics)
    plot(Results.time, Results.metrics(i).time_vel_rmse, 'LineWidth', 1.5);
end
grid on;
xlabel('Time / s');
ylabel('Velocity RMSE / m/s');

try
    exportgraphics(f, png_file, 'Resolution', 160);
catch
    saveas(f, png_file);
end
close(f);
end

function write_geometry_plot(png_file, Results, scene)
f = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 1100, 650]);
tiledlayout(1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');

nexttile;
plot3(scene.true_p(1, :), scene.true_p(2, :), scene.true_p(3, :), 'LineWidth', 1.5);
hold on;
scatter3(Results.radar_position(1), Results.radar_position(2), Results.radar_position(3), 70, 'filled');
legend_items = {'target truth', 'primary radar'};
if strcmpi(Results.config.measurement_station_mode, 'landmark_schedule') && ...
        isfield(Results, 'landmark_schedule') && ~isempty(Results.landmark_schedule)
    landmarks = Results.landmark_schedule.positions;
    [~, active_unique] = unique(landmarks', 'rows', 'stable');
    active_landmarks = landmarks(:, active_unique);
    scatter3(active_landmarks(1, :), active_landmarks(2, :), active_landmarks(3, :), ...
        42, 'filled', 'Marker', 's');
    legend_items{end + 1} = 'active matching area';
elseif strcmpi(Results.config.measurement_station_mode, 'switching')
    stations = Results.switching_radar_positions;
    scatter3(stations(1, :), stations(2, :), stations(3, :), 60, 'filled', 'Marker', '^');
    legend_items{end + 1} = 'switching range-Doppler station';
elseif strcmpi(Results.config.measurement_model, 'rtpmd')
    stations = Results.doppler_radar_positions;
    extra = stations(:, vecnorm(stations - Results.radar_position(:), 2, 1) > 1e-9);
    if ~isempty(extra)
        scatter3(extra(1, :), extra(2, :), extra(3, :), 60, 'filled', 'Marker', '^');
        legend_items{end + 1} = 'rhodot station';
    end
end
grid on;
axis equal;
xlabel('x / m');
ylabel('y / m');
zlabel('z / m');
title('Trajectory and measurement stations');
legend(legend_items, 'Location', 'best');

rel = scene.true_p - Results.radar_position(:);
range = vecnorm(rel, 2, 1);
horizontal = hypot(rel(1, :), rel(2, :));
nexttile;
plot(scene.time, range, 'LineWidth', 1.4);
hold on;
plot(scene.time, horizontal, 'LineWidth', 1.4);
legend_items = {'range from primary', 'horizontal range from primary', 'stress window'};
if any(strcmpi(Results.config.measurement_station_mode, {'switching', 'landmark_schedule'})) && ...
        isfield(Results, 'update_radar_positions') && ~isempty(Results.update_radar_positions)
    upd_idx = scene.update_indices;
    upd_rel = scene.true_p(:, upd_idx) - Results.update_radar_positions;
    upd_range = vecnorm(upd_rel, 2, 1);
    plot(scene.time(upd_idx), upd_range, '.', 'MarkerSize', 9);
    if strcmpi(Results.config.measurement_station_mode, 'landmark_schedule')
        update_label = 'selected landmark range';
    else
        update_label = 'effective update range';
    end
    legend_items = {'range from primary', 'horizontal range from primary', ...
        update_label, 'stress window'};
end
xline(Results.config.stress_time_window(1), '--k');
xline(Results.config.stress_time_window(2), '--k');
grid on;
xlabel('Time / s');
ylabel('Distance / m');
title('Range and horizontal range');
legend(legend_items, 'Location', 'best');

try
    exportgraphics(f, png_file, 'Resolution', 160);
catch
    saveas(f, png_file);
end
close(f);
end

function write_diagnostic_plot(png_file, Results)
names = {Results.metrics.display_name};
k_gain = [Results.metrics.ref_k_gain];
postref_k_gain = [Results.metrics.postref_k_gain];
nees_pos = [Results.metrics.mean_nees_pos];
nees_vel = [Results.metrics.mean_nees_vel];
cov_pos = [Results.metrics.nees_pos_95_coverage];
cov_vel = [Results.metrics.nees_vel_95_coverage];
rank_pos = [Results.metrics.fisher_rank_pos];
rank_vel = [Results.metrics.fisher_rank_vel];

f = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 1200, 720]);
tiledlayout(2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');

nexttile;
if Results.config.postprop_reference_enabled
    bar([k_gain(:), postref_k_gain(:)]);
    legend({'Gaussian', 'postprop'}, 'Location', 'best');
else
    bar(k_gain);
end
grid on;
ylabel('K gain vs reference');
title('Reference diagnostic');
set(gca, 'XTickLabel', names, 'XTickLabelRotation', 25);

nexttile;
bar([nees_pos(:), nees_vel(:)]);
hold on;
yline(3, '--k', 'df=3');
grid on;
ylabel('Mean NEES');
title('Consistency');
legend({'pos', 'vel'}, 'Location', 'best');
set(gca, 'XTickLabel', names, 'XTickLabelRotation', 25);

nexttile;
bar([cov_pos(:), cov_vel(:)]);
hold on;
yline(0.95, '--k', '0.95');
grid on;
ylabel('95% coverage');
title('Coverage');
legend({'pos', 'vel'}, 'Location', 'best');
set(gca, 'XTickLabel', names, 'XTickLabelRotation', 25);

nexttile;
bar([rank_pos(:), rank_vel(:)]);
grid on;
ylabel('Fisher rank');
title('Single-frame Fisher proxy');
legend({'pos', 'vel'}, 'Location', 'best');
set(gca, 'XTickLabel', names, 'XTickLabelRotation', 25);

try
    exportgraphics(f, png_file, 'Resolution', 160);
catch
    saveas(f, png_file);
end
close(f);
end

function write_update_profile_csv(csv_file, Results, scene)
fid = fopen(csv_file, 'w');
if fid < 0
    error('Cannot write update profile CSV: %s', csv_file);
end
cleanup = onCleanup(@() fclose(fid));

G = update_geometry_profile(Results, scene);
fprintf(fid, ['algorithm_id,display_name,update_no,time_s,in_stress_window,in_outage_recovery,' ...
    'range_m,horizontal_range_m,rhodot_mps,speed_mps,' ...
    'active_landmark_idx,visible_landmark_count,landmark_switch,' ...
    'fd_hz,r_trace,r_11,r_22,' ...
    'ref_k_better_fraction,ref_k_gain,ref_k_used_err,ref_k_std_err,' ...
    'pzz_used_std_diff,pxz_used_std_diff,k_used_std_diff,' ...
    'fisher_rank_pos,fisher_rank_vel,fisher_trace_pos,fisher_trace_vel,' ...
    'time_pos_rmse_m,time_vel_rmse_mps\n']);
for a = 1:numel(Results.metrics)
    M = Results.metrics(a);
    for j = 1:numel(G.update_indices)
        k = G.update_indices(j);
        fprintf(fid, ['%s,%s,%d,%.9g,%d,%d,' ...
            '%.9g,%.9g,%.9g,%.9g,' ...
            '%.9g,%.9g,%d,' ...
            '%.9g,%.9g,%.9g,%.9g,' ...
            '%.9g,%.9g,%.9g,%.9g,' ...
            '%.9g,%.9g,%.9g,' ...
            '%.9g,%.9g,%.9g,%.9g,' ...
            '%.9g,%.9g\n'], ...
            M.id, M.display_name, j, G.time(j), G.in_stress(j), G.in_recovery(j), ...
            G.range(j), G.horizontal_range(j), G.rhodot(j), G.speed(j), ...
            G.active_landmark_idx(j), G.visible_landmark_count(j), G.landmark_switch(j), ...
            G.fd_hz(j), G.r_trace(j), G.r_11(j), G.r_22(j), ...
            M.time_ref_k_better_fraction(k), M.time_ref_k_gain(k), ...
            M.time_ref_k_used_err(k), M.time_ref_k_std_err(k), ...
            M.time_pzz_used_std_diff(k), M.time_pxz_used_std_diff(k), ...
            M.time_k_used_std_diff(k), ...
            M.time_fisher_rank_pos(k), M.time_fisher_rank_vel(k), ...
            M.time_fisher_trace_pos(k), M.time_fisher_trace_vel(k), ...
            M.time_pos_rmse(k), M.time_vel_rmse(k));
    end
end
end

function write_update_profile_md(md_file, Results, scene)
fid = fopen(md_file, 'w');
if fid < 0
    error('Cannot write update profile: %s', md_file);
end
cleanup = onCleanup(@() fclose(fid));

idx = find(strcmp({Results.metrics.id}, 'rf_suf_only_15d_tracking'), 1);
if isempty(idx)
    idx = 1;
end
M = Results.metrics(idx);
G = update_geometry_profile(Results, scene);
k_idx = G.update_indices;
k_gain = M.time_ref_k_gain(k_idx);
k_better = M.time_ref_k_better_fraction(k_idx);
k_diff = M.time_k_used_std_diff(k_idx);

fprintf(fid, '# CH03 RF-OC Update-Level Profile\n\n');
fprintf(fid, '- Scenario: `%s` - %s\n', Results.scenario_id, Results.config.scenario_title);
fprintf(fid, '- Phase: `%s`\n', Results.phase);
fprintf(fid, '- Focus algorithm: `%s`\n\n', M.display_name);
fprintf(fid, '- Global reference diagnostic: `K_better_fraction=%.3f`, `K_gain=%.3f`\n\n', ...
    M.ref_k_better_fraction, M.ref_k_gain);

fprintf(fid, '## Group Means\n\n');
fprintf(fid, '| Group | updates | mean K better fraction | mean per-update K gain | K used/std diff | range / m | abs rhodot / m/s | R trace |\n');
fprintf(fid, '| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |\n');
write_update_profile_group(fid, 'all updates', true(size(k_gain)), k_better, k_gain, k_diff, G);
write_update_profile_group(fid, 'stress window', G.in_stress, k_better, k_gain, k_diff, G);
write_update_profile_group(fid, 'outage recovery', G.in_recovery, k_better, k_gain, k_diff, G);
if any(isfinite(G.active_landmark_idx))
    write_update_profile_group(fid, 'landmark switch update', G.landmark_switch, k_better, k_gain, k_diff, G);
    write_update_profile_group(fid, 'landmark keep update', ~G.landmark_switch, k_better, k_gain, k_diff, G);
end

finite = find(isfinite(k_gain));
if isempty(finite)
    fprintf(fid, '\nNo finite update-level K gain values were available.\n');
    return;
end
[~, desc_order] = sort(k_gain(finite), 'descend');
[~, asc_order] = sort(k_gain(finite), 'ascend');
top = finite(desc_order(1:min(8, numel(desc_order))));
bottom = finite(asc_order(1:min(8, numel(asc_order))));

fprintf(fid, '\n## Top K-Gain Updates\n\n');
write_update_rows(fid, top, k_better, k_gain, k_diff, G);
fprintf(fid, '\n## Bottom K-Gain Updates\n\n');
write_update_rows(fid, bottom, k_better, k_gain, k_diff, G);
end

function write_update_profile_group(fid, label, mask, k_better, k_gain, k_diff, G)
mask = mask(:)' & isfinite(k_gain);
fprintf(fid, '| %s | %d | %.3f | %.3f | %.3e | %.3f | %.3f | %.3e |\n', ...
    label, nnz(mask), mean_or_nan(k_better(mask)), mean_or_nan(k_gain(mask)), ...
    mean_or_nan(k_diff(mask)), mean_or_nan(G.range(mask)), ...
    mean_or_nan(abs(G.rhodot(mask))), mean_or_nan(G.r_trace(mask)));
end

function write_update_rows(fid, rows, k_better, k_gain, k_diff, G)
fprintf(fid, '| update | time / s | stress | recovery | landmark idx | visible | switch | range / m | rhodot / m/s | fd / Hz | R trace | K better fraction | K gain | K diff |\n');
fprintf(fid, '| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |\n');
for ii = 1:numel(rows)
    j = rows(ii);
    fprintf(fid, '| %d | %.2f | %d | %d | %.0f | %.0f | %d | %.3f | %.3f | %.3f | %.3e | %.3f | %.3f | %.3e |\n', ...
        j, G.time(j), G.in_stress(j), G.in_recovery(j), ...
        G.active_landmark_idx(j), G.visible_landmark_count(j), G.landmark_switch(j), ...
        G.range(j), G.rhodot(j), G.fd_hz(j), G.r_trace(j), ...
        k_better(j), k_gain(j), k_diff(j));
end
end

function G = update_geometry_profile(Results, scene)
update_indices = scene.update_indices(:)';
num_updates = numel(update_indices);
stations = repmat(Results.radar_position(:), 1, num_updates);
if isfield(Results, 'update_radar_positions') && ~isempty(Results.update_radar_positions)
    stations = Results.update_radar_positions(:, 1:num_updates);
end

range = zeros(1, num_updates);
horizontal_range = zeros(1, num_updates);
rhodot = zeros(1, num_updates);
fd_hz = nan(1, num_updates);
speed = zeros(1, num_updates);
r_trace = nan(1, num_updates);
r_11 = nan(1, num_updates);
r_22 = nan(1, num_updates);
active_landmark_idx = nan(1, num_updates);
visible_landmark_count = nan(1, num_updates);
landmark_switch = false(1, num_updates);
if isfield(Results, 'landmark_schedule') && ~isempty(Results.landmark_schedule)
    sched = Results.landmark_schedule;
    take = min(num_updates, numel(sched.indices));
    active_landmark_idx(1:take) = sched.indices(1:take);
    if isfield(sched, 'visible_count')
        visible_landmark_count(1:take) = sched.visible_count(1:take);
    end
    if take > 1
        landmark_switch(2:take) = diff(active_landmark_idx(1:take)) ~= 0;
    end
end
for j = 1:num_updates
    k = update_indices(j);
    rel = scene.true_p(:, k) - stations(:, j);
    rho = max(norm(rel), 1e-9);
    horizontal_range(j) = hypot(rel(1), rel(2));
    cfg_geo = Results.config;
    cfg_geo.radar_position = stations(:, j);
    z_geo = radar_measurement(scene.true_p(:, k), scene.true_v(:, k), cfg_geo);
    range(j) = z_geo(1);
    if strcmpi(cfg_geo.measurement_model, 'sar_rd')
        fd_hz(j) = z_geo(2);
        rhodot(j) = 0.5 * cfg_geo.sar_lambda * fd_hz(j);
    else
        rhodot(j) = rel(:)' * scene.true_v(:, k) / rho;
    end
    R_geo = measurement_noise_covariance(scene.true_p(:, k), scene.true_v(:, k), cfg_geo);
    r_trace(j) = trace(R_geo);
    r_11(j) = R_geo(1, 1);
    if size(R_geo, 1) >= 2
        r_22(j) = R_geo(2, 2);
    end
    speed(j) = norm(scene.true_v(:, k));
end

time = scene.time(update_indices);
in_stress = time >= Results.config.stress_time_window(1) & ...
    time <= Results.config.stress_time_window(2);
in_recovery = false(size(time));
recovery_duration = 5.0;
for w = 1:size(Results.config.radar_outage_windows, 1)
    outage_end = Results.config.radar_outage_windows(w, 2);
    in_recovery = in_recovery | (time > outage_end & time <= outage_end + recovery_duration);
end

G = struct();
G.update_indices = update_indices;
G.time = time;
G.range = range;
G.horizontal_range = horizontal_range;
G.rhodot = rhodot;
G.fd_hz = fd_hz;
G.speed = speed;
G.r_trace = r_trace;
G.r_11 = r_11;
G.r_22 = r_22;
G.active_landmark_idx = active_landmark_idx;
G.visible_landmark_count = visible_landmark_count;
G.landmark_switch = landmark_switch;
G.in_stress = in_stress;
G.in_recovery = in_recovery;
end

function v = mean_or_nan(x)
x = x(isfinite(x));
if isempty(x)
    v = NaN;
else
    v = mean(x);
end
end

function write_summary_md(md_file, Results)
fid = fopen(md_file, 'w');
if fid < 0
    error('Cannot write summary: %s', md_file);
end
cleanup = onCleanup(@() fclose(fid));

fprintf(fid, '# CH03 RF-OC Tracking Smoke\n\n');
fprintf(fid, '- Created at: `%s`\n', Results.created_at);
fprintf(fid, '- Scenario: `%s` - %s\n', Results.scenario_id, Results.config.scenario_title);
fprintf(fid, '- Phase: `%s`\n', Results.phase);
fprintf(fid, '- MC runs: `%d`\n', Results.config.mc_runs);
fprintf(fid, '- State: 15D INS-error-state skeleton `[dp,dv,dtheta,dbg,dba]`\n');
fprintf(fid, '- Motion: %s\n', Results.config.motion_label);
fprintf(fid, '- Measurement: %s `%s`\n', ...
    Results.config.measurement_platform_label, Results.config.measurement_label);
fprintf(fid, '- Radar position: `[%.3f, %.3f, %.3f]^T`\n\n', Results.radar_position);
write_landmark_schedule_summary(fid, Results);
if strcmpi(Results.config.measurement_station_mode, 'switching')
    fprintf(fid, '- Switching range-Doppler station positions: `%s`\n', ...
        mat2str(Results.switching_radar_positions, 4));
    fprintf(fid, '- Station switch period: `%d` radar updates\n\n', ...
        Results.config.station_switch_period_updates);
end
fprintf(fid, '- Reference samples: `%d` antithetic Gaussian pairs, sample-cov normalization `%d`\n\n', ...
    Results.config.reference_pairs, Results.config.reference_normalize_sample_cov);
if Results.config.postprop_reference_enabled
    fprintf(fid, '- Postprop reference samples: `%d` antithetic pairs, covariance matching `%d`\n\n', ...
        Results.config.postprop_reference_pairs, Results.config.postprop_reference_match_covariance);
end
if strcmpi(Results.config.measurement_model, 'rtpmd')
    fprintf(fid, '- Rangedot station positions: `%s`\n\n', ...
        mat2str(Results.doppler_radar_positions, 4));
end
fprintf(fid, '- Stress window: `[%.2f, %.2f] s`\n\n', ...
    Results.config.stress_time_window(1), Results.config.stress_time_window(2));
if ~isempty(Results.config.radar_outage_windows)
    fprintf(fid, '- Radar outage windows: `%s s`\n\n', mat2str(Results.config.radar_outage_windows, 4));
end
fprintf(fid, 'Design: %s\n\n', Results.config.scenario_design);
fprintf(fid, 'Hypothesis: %s\n\n', Results.config.scenario_hypothesis);

fprintf(fid, '## Summary Table\n\n');
fprintf(fid, '| Algorithm | valid runs | pos RMSE / m | vel RMSE / m/s | mean NIS | NIS 95%% | RF post cov relerr max | mean OC pos trace | mean OC vel trace |\n');
fprintf(fid, '| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |\n');
for i = 1:numel(Results.metrics)
    M = Results.metrics(i);
    fprintf(fid, '| %s | %d | %.6g | %.6g | %.6g | %.3f | %.3e | %.3e | %.3e |\n', ...
        M.display_name, M.valid_runs, M.full_pos_rmse, M.full_vel_rmse, ...
        M.mean_nis, M.nis_95_coverage, M.rf_post_cov_relerr_max, ...
        M.mean_oc_delta_pos_trace, M.mean_oc_delta_vel_trace);
end

fprintf(fid, '\n## Stress-Window RMSE\n\n');
fprintf(fid, '| Algorithm | stress pos RMSE / m | stress vel RMSE / m/s |\n');
fprintf(fid, '| --- | ---: | ---: |\n');
for i = 1:numel(Results.metrics)
    M = Results.metrics(i);
    fprintf(fid, '| %s | %.6g | %.6g |\n', ...
        M.display_name, M.stress_pos_rmse, M.stress_vel_rmse);
end

fprintf(fid, '\n## NEES / Coverage\n\n');
fprintf(fid, '| Algorithm | pos NEES | vel NEES | pos 95%% coverage | vel 95%% coverage |\n');
fprintf(fid, '| --- | ---: | ---: | ---: | ---: |\n');
for i = 1:numel(Results.metrics)
    M = Results.metrics(i);
    fprintf(fid, '| %s | %.6g | %.6g | %.3f | %.3f |\n', ...
        M.display_name, M.mean_nees_pos, M.mean_nees_vel, ...
        M.nees_pos_95_coverage, M.nees_vel_95_coverage);
end

fprintf(fid, '\n## RF Reference Diagnostic\n\n');
fprintf(fid, '| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain |\n');
fprintf(fid, '| --- | ---: | ---: | ---: | ---: | ---: |\n');
for i = 1:numel(Results.metrics)
    M = Results.metrics(i);
    fprintf(fid, '| %s | %.3e / %.3e | %.3e / %.3e | %.3e / %.3e | %.3f | %.3f |\n', ...
        M.display_name, M.ref_pzz_used_err, M.ref_pzz_std_err, ...
        M.ref_pxz_used_err, M.ref_pxz_std_err, ...
        M.ref_k_used_err, M.ref_k_std_err, ...
        M.ref_k_better_fraction, M.ref_k_gain);
end

if Results.config.postprop_reference_enabled
    fprintf(fid, '\n## Postprop Reference Diagnostic\n\n');
    fprintf(fid, '| Algorithm | Pzz used/std err | Pxz used/std err | K used/std err | K better fraction | K gain | ESS fraction |\n');
    fprintf(fid, '| --- | ---: | ---: | ---: | ---: | ---: | ---: |\n');
    for i = 1:numel(Results.metrics)
        M = Results.metrics(i);
        fprintf(fid, '| %s | %.3e / %.3e | %.3e / %.3e | %.3e / %.3e | %.3f | %.3f | %.3f |\n', ...
            M.display_name, M.postref_pzz_used_err, M.postref_pzz_std_err, ...
            M.postref_pxz_used_err, M.postref_pxz_std_err, ...
            M.postref_k_used_err, M.postref_k_std_err, ...
            M.postref_k_better_fraction, M.postref_k_gain, ...
            M.postref_eff_sample_size);
    end
end

fprintf(fid, '\n## RF Shape Diagnostic\n\n');
fprintf(fid, '| Algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff |\n');
fprintf(fid, '| --- | ---: | ---: | ---: | ---: | ---: |\n');
for i = 1:numel(Results.metrics)
    M = Results.metrics(i);
    fprintf(fid, '| %s | %.3e | %.3e | %.3e | %.3e | %.3e |\n', ...
        M.display_name, M.sigma_gram_diff, M.sigma_pair_symmetry_err, ...
        M.pzz_used_std_diff, M.pxz_used_std_diff, M.k_used_std_diff);
end

fprintf(fid, '\n## Fisher / pseudo-CRLB Proxy\n\n');
fprintf(fid, '| Algorithm | pos rank | vel rank | trace info pos | trace info vel | pseudo CRLB pos | pseudo CRLB vel |\n');
fprintf(fid, '| --- | ---: | ---: | ---: | ---: | ---: | ---: |\n');
for i = 1:numel(Results.metrics)
    M = Results.metrics(i);
    fprintf(fid, '| %s | %.3f | %.3f | %.3e | %.3e | %.3e | %.3e |\n', ...
        M.display_name, M.fisher_rank_pos, M.fisher_rank_vel, ...
        M.fisher_trace_pos, M.fisher_trace_vel, ...
        M.pseudo_crlb_pos, M.pseudo_crlb_vel);
end

fprintf(fid, '\n## Interpretation Boundary\n\n');
fprintf(fid, '- This run verifies that RF-SUF / RF-OC can be executed with radar `%s` measurements.\n', Results.config.measurement_label);
if strcmpi(Results.config.measurement_model, 'sar_rd') && ...
        strcmpi(Results.config.measurement_station_mode, 'landmark_schedule')
    fprintf(fid, '- RF13-B tests full SAR statistics necessity: Hz Doppler and landmark-std equivalent R are enabled, while the RF-SUF/OC algorithm body is unchanged.\n');
elseif isfield(Results.config, 'enable_multiframe_oc') && Results.config.enable_multiframe_oc
    fprintf(fid, '- RF14-A adds MultiFrameOC variants: OC weights use a sliding memory of Fisher information and update energy, with CKF+MultiFrameOC-like retained as the attribution control.\n');
elseif strcmpi(Results.config.measurement_model, 'rd') && ...
        strcmpi(Results.config.measurement_station_mode, 'landmark_schedule')
    fprintf(fid, '- RF13-A emulates SAR matching-area schedule semantics by selecting one ground landmark per update; it is still a proxy because it uses m/s range-rate and fixed R rather than full SAR Hz Doppler and landmark-std equivalent R.\n');
elseif strcmpi(Results.config.measurement_model, 'rd') && ...
        strcmpi(Results.config.measurement_station_mode, 'switching')
    fprintf(fid, '- Switching `range+Doppler` emulates SAR-like line-of-sight / matching-area changes inside the tracking runner; it is still a controlled proxy rather than the full Beijing SAR scene.\n');
elseif strcmpi(Results.config.measurement_model, 'rd')
    fprintf(fid, '- `range+Doppler` removes the angle channels and is used here as a SAR-like measurement-statistics probe; it is not yet a full SAR matching-area scene.\n');
elseif strcmpi(Results.config.measurement_model, 'rtpd')
    fprintf(fid, '- Doppler/range-rate gives the measurement model one direct radial-velocity channel; velocity OC weights are therefore enabled in GeomOC.\n');
elseif strcmpi(Results.config.measurement_model, 'rtpmd')
    fprintf(fid, '- Multi-view range-rate gives several direct velocity projections; this run tests whether lifting the velocity Fisher rank is enough to activate RF point inheritance.\n');
else
    fprintf(fid, '- `VelOC-like` is included only as a covariance-compensation control; `rho/theta/phi` has no direct Doppler/range-rate channel, so it is not original RF-OC evidence by itself.\n');
end
fprintf(fid, '- Reference diagnostics, NEES/coverage, and Fisher proxies are now included, but this is still a smoke migration rather than final RF-OC superiority evidence.\n');
end

function write_landmark_schedule_summary(fid, Results)
if ~strcmpi(Results.config.measurement_station_mode, 'landmark_schedule') || ...
        ~isfield(Results, 'landmark_schedule') || isempty(Results.landmark_schedule)
    return;
end
sched = Results.landmark_schedule;
unique_active = numel(unique(sched.indices));
fprintf(fid, '- Landmark schedule proxy: `%d` candidates, `%d` preloaded, `%d` active unique landmarks.\n', ...
    sched.total_candidate_count, sched.loaded_count, unique_active);
fprintf(fid, '- Landmark switch fraction: `%.3f`; visible preloaded count mean/min/max: `%.1f / %.0f / %.0f`.\n\n', ...
    sched.switch_fraction, mean_or_nan(sched.visible_count), ...
    min(sched.visible_count), max(sched.visible_count));
if strcmpi(Results.config.measurement_model, 'sar_rd')
    fprintf(fid, '- SAR statistics: `lambda=%.4g m`, `sigma_R=%.3g m`, `sigma_fd=%.3g Hz`, `landmark_std=%.3g m`.\n\n', ...
        Results.config.sar_lambda, Results.config.radar_sigma(1), ...
        Results.config.radar_sigma(2), Results.config.sar_landmark_std);
end
end

function write_activation_report(report_file, Results)
fid = fopen(report_file, 'w');
if fid < 0
    error('Cannot write activation report: %s', report_file);
end
cleanup = onCleanup(@() fclose(fid));

fprintf(fid, '# %s - %s Report\n\n', Results.scenario_id, Results.phase);
fprintf(fid, '- Created at: `%s`\n', Results.created_at);
fprintf(fid, '- Scenario title: %s\n', Results.config.scenario_title);
fprintf(fid, '- MC runs: `%d`\n', Results.config.mc_runs);
fprintf(fid, '- Stress window: `[%.2f, %.2f] s`\n', ...
    Results.config.stress_time_window(1), Results.config.stress_time_window(2));
fprintf(fid, '- Measurement boundary: %s `%s`.\n', ...
    Results.config.measurement_platform_label, Results.config.measurement_label);
write_landmark_schedule_summary(fid, Results);
if ~isempty(Results.config.radar_outage_windows)
    fprintf(fid, '- Radar outage windows: `%s s`.\n', mat2str(Results.config.radar_outage_windows, 4));
end
fprintf(fid, '\n');

fprintf(fid, '## Design Before Running\n\n');
fprintf(fid, '- Design: %s\n', Results.config.scenario_design);
fprintf(fid, '- Mechanism hypothesis: %s\n', Results.config.scenario_hypothesis);
fprintf(fid, '- Expected evidence: RF should improve reference `K` diagnostics and then improve stress-window RMSE or consistency.\n\n');

fprintf(fid, '## Acceptance Rule\n\n');
if strcmpi(Results.phase, 'formal')
    better_thr = 0.65;
    gain_thr = 0.05;
    rmse_thr = 0.05;
    fprintf(fid, '- Formal mechanism: `K_better_fraction >= %.2f` and `K_gain >= %.2f`.\n', better_thr, gain_thr);
    fprintf(fid, '- Formal performance: stress-window position or velocity RMSE improves by at least %.1f%%, while full-time RMSE worsens by no more than 2%%.\n\n', rmse_thr * 100);
else
    better_thr = 0.60;
    gain_thr = 0.02;
    rmse_thr = 0.00;
    fprintf(fid, '- Screen mechanism: `K_better_fraction >= %.2f` and `K_gain >= %.2f`.\n', better_thr, gain_thr);
    fprintf(fid, '- Screen performance: stress-window RMSE, NEES, or coverage is better than CKF in at least one relevant dimension.\n\n');
end

fprintf(fid, '## Metrics\n\n');
fprintf(fid, '| Algorithm | stress pos gain vs CKF | stress vel gain vs CKF | K better fraction | K gain | pos NEES | vel NEES | pos coverage | vel coverage |\n');
fprintf(fid, '| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |\n');

ckf = Results.metrics(1);
for i = 1:numel(Results.metrics)
    M = Results.metrics(i);
    pos_gain = 1 - M.stress_pos_rmse / max(ckf.stress_pos_rmse, realmin);
    vel_gain = 1 - M.stress_vel_rmse / max(ckf.stress_vel_rmse, realmin);
    fprintf(fid, '| %s | %.3f | %.3f | %.3f | %.3f | %.3f | %.3f | %.3f | %.3f |\n', ...
        M.display_name, pos_gain, vel_gain, M.ref_k_better_fraction, M.ref_k_gain, ...
        M.mean_nees_pos, M.mean_nees_vel, M.nees_pos_95_coverage, M.nees_vel_95_coverage);
end

if Results.config.postprop_reference_enabled
    fprintf(fid, '\n## Postprop Reference Metrics\n\n');
    fprintf(fid, '| Algorithm | postref K better fraction | postref K gain | postref Pzz used/std err | postref Pxz used/std err | postref K used/std err | ESS fraction |\n');
    fprintf(fid, '| --- | ---: | ---: | ---: | ---: | ---: | ---: |\n');
    for i = 1:numel(Results.metrics)
        M = Results.metrics(i);
        fprintf(fid, '| %s | %.3f | %.3f | %.3e / %.3e | %.3e / %.3e | %.3e / %.3e | %.3f |\n', ...
            M.display_name, M.postref_k_better_fraction, M.postref_k_gain, ...
            M.postref_pzz_used_err, M.postref_pzz_std_err, ...
            M.postref_pxz_used_err, M.postref_pxz_std_err, ...
            M.postref_k_used_err, M.postref_k_std_err, ...
            M.postref_eff_sample_size);
    end
    fprintf(fid, '\nThis diagnostic is not used by the filter update; it checks whether a propagated previous-posterior reference changes the RF mechanism judgement.\n');
end

fprintf(fid, '\n## RF Shape Diagnostic\n\n');
fprintf(fid, '| Algorithm | sigma Gram diff | pair symmetry err | Pzz used/std diff | Pxz used/std diff | K used/std diff |\n');
fprintf(fid, '| --- | ---: | ---: | ---: | ---: | ---: |\n');
for i = 1:numel(Results.metrics)
    M = Results.metrics(i);
    fprintf(fid, '| %s | %.3e | %.3e | %.3e | %.3e | %.3e |\n', ...
        M.display_name, M.sigma_gram_diff, M.sigma_pair_symmetry_err, ...
        M.pzz_used_std_diff, M.pxz_used_std_diff, M.k_used_std_diff);
end

fprintf(fid, '\n## Pass / Fail Judgement\n\n');
for idx = 2:numel(Results.metrics)
    M = Results.metrics(idx);
    Eval = evaluate_activation_candidate(M, ckf, better_thr, gain_thr, rmse_thr, Results.phase);
    fprintf(fid, '### %s\n\n', M.display_name);
    fprintf(fid, '- Mechanism pass: `%s` (`K_better_fraction=%.3f`, `K_gain=%.3f`).\n', ...
        bool_word(Eval.mechanism_pass), M.ref_k_better_fraction, M.ref_k_gain);
    fprintf(fid, '- Performance pass: `%s` (stress pos gain=%.3f, stress vel gain=%.3f, consistency gain=%.3f).\n', ...
        bool_word(Eval.performance_pass), Eval.pos_gain, Eval.vel_gain, Eval.consistency_gain);
    fprintf(fid, '- Overall: `%s`.\n', bool_word(Eval.overall_pass));
    if Eval.overall_pass
        fprintf(fid, '- Interpretation: this scenario has a credible mechanism-plus-performance signal and should be promoted or retained.\n\n');
    else
        fprintf(fid, '- Negative evidence: this scenario does not yet show both RF mechanism activation and useful performance improvement.\n\n');
    end
end

fprintf(fid, '## What This Step Rules Out Or Keeps\n\n');
fprintf(fid, '- If RF-SUF-only fails but an OC-like variant improves RMSE or consistency, treat the result as covariance-compensation evidence rather than pure RF-SUF evidence.\n');
fprintf(fid, '- CKF+VelOC-like is a mechanism-isolation control, not the original RF-OC algorithm.\n');
fprintf(fid, '- If RF-SUF-only passes reference diagnostics but not RMSE, keep it as a mechanism clue but not as a final scene.\n');
if strcmpi(Results.config.measurement_model, 'sar_rd') && ...
        strcmpi(Results.config.measurement_station_mode, 'landmark_schedule')
    fprintf(fid, '- RF13-B is a full SAR statistics necessity check: Hz Doppler and landmark-std equivalent R are enabled, but this is still not the complete Beijing INS/SAR pipeline.\n');
elseif isfield(Results.config, 'enable_multiframe_oc') && Results.config.enable_multiframe_oc
    fprintf(fid, '- RF14-A is a new OC-mechanism probe: any improvement must be compared against CKF+MultiFrameOC-like before attributing it to RF-SUF.\n');
elseif strcmpi(Results.config.measurement_station_mode, 'landmark_schedule')
    fprintf(fid, '- RF13-A is only a matching-area schedule proxy: it still uses m/s range-rate and fixed R, not full SAR Hz Doppler or landmark-std equivalent R.\n');
end
end

function Eval = evaluate_activation_candidate(M, ckf, better_thr, gain_thr, rmse_thr, phase)
Eval = struct();
Eval.pos_gain = 1 - M.stress_pos_rmse / max(ckf.stress_pos_rmse, realmin);
Eval.vel_gain = 1 - M.stress_vel_rmse / max(ckf.stress_vel_rmse, realmin);
nees_gain = abs(ckf.mean_nees_pos - 3) - abs(M.mean_nees_pos - 3);
nees_gain = max(nees_gain, abs(ckf.mean_nees_vel - 3) - abs(M.mean_nees_vel - 3));
coverage_gain = abs(ckf.nees_pos_95_coverage - 0.95) - abs(M.nees_pos_95_coverage - 0.95);
coverage_gain = max(coverage_gain, abs(ckf.nees_vel_95_coverage - 0.95) - abs(M.nees_vel_95_coverage - 0.95));
Eval.consistency_gain = max(nees_gain, coverage_gain);
Eval.mechanism_pass = M.ref_k_better_fraction >= better_thr && M.ref_k_gain >= gain_thr;
if strcmpi(phase, 'formal')
    full_pos_worse = M.full_pos_rmse / max(ckf.full_pos_rmse, realmin) - 1;
    full_vel_worse = M.full_vel_rmse / max(ckf.full_vel_rmse, realmin) - 1;
    no_full_regression = full_pos_worse <= 0.02 && full_vel_worse <= 0.02;
    Eval.performance_pass = max(Eval.pos_gain, Eval.vel_gain) >= rmse_thr && no_full_regression && Eval.consistency_gain >= 0;
else
    Eval.performance_pass = max([Eval.pos_gain, Eval.vel_gain, Eval.consistency_gain]) > rmse_thr;
end
Eval.overall_pass = Eval.mechanism_pass && Eval.performance_pass;
end

function s = bool_word(v)
if v
    s = 'pass';
else
    s = 'fail';
end
end
