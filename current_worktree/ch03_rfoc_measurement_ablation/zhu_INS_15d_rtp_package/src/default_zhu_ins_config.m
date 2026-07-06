function Config = default_zhu_ins_config()
% DEFAULT_ZHU_INS_CONFIG Shared configuration for zhu_INS experiments.

src_dir = fileparts(mfilename('fullpath'));
zhu_root = fileparts(src_dir);
repo_root = fileparts(zhu_root);

Config = struct();
Config.paths = struct( ...
    'repo_root', repo_root, ...
    'zhu_root', zhu_root, ...
    'src_root', src_dir, ...
    'results_latest_dir', fullfile(zhu_root, 'results', 'latest'));

Config.sim = struct();
Config.sim.num_runs = 100;
Config.sim.base_seed = 20260420;
Config.sim.dt_imu = 0.01;
Config.sim.dt_sar = 0.6;
Config.sim.dt_gnss = Config.sim.dt_sar;
Config.sim.t_total = 36;
Config.sim.gravity = [0; 0; -9.81];

Config.traj = struct();
Config.traj.target_pos = [20000; 37500; 0];
Config.traj.sigma = -30 * pi / 180;
Config.traj.v_start = 3500;
Config.traj.v_dive = 1128;
Config.traj.t_dive = 8.64;
Config.traj.dive_path_len = 25000;
Config.traj.h0 = 15000;
Config.traj.dive_angle = -45 * pi / 180;

Config.landmarks = struct();
Config.landmarks.num_landmarks = 2000;
Config.landmarks.grid_size = 1500;
Config.landmarks.nx = 40;
Config.landmarks.ny = 50;
Config.landmarks.shift = [15000; 15000; 0];
Config.landmarks.landmark_std = 8;

Config.sensor = struct();
Config.sensor.sar_range_std = 3;
Config.sensor.sar_doppler_std = 20;
Config.sensor.sar_azimuth_std = 0.02 * pi / 180;
Config.sensor.sar_elevation_std = 0.02 * pi / 180;
Config.sensor.lambda = 0.03;
Config.sensor.radar_max_range = 40000;
Config.sensor.radar_look_angle = 45 * pi / 180;
Config.sensor.radar_beam_width = 30 * pi / 180;
Config.sensor.gnss_pos_std = [3; 3; 5];
Config.sensor.gnss_vel_std = [0.1; 0.1; 0.2];
Config.sensor.gnss_lever_arm_b = [0; 0; 0];

Config.noise = struct();
Config.noise.Q_noise = diag([(0.01*pi/180/sqrt(3600))*ones(1,3), ...
    (20e-6*9.81)*ones(1,3), ...
    (0.01*pi/180/3600)*ones(1,3), ...
    (10e-6*9.81)*ones(1,3)].^2);
Config.noise.true_ba0 = [0.05; -0.02; 0.03];
Config.noise.true_bg0 = [0.001; -0.002; 0.0015];

Config.init = struct();
Config.init.pos_sigma = 1500;
Config.init.vel_sigma = 1.5;
Config.init.att_sigma = 1 * pi / 180;
Config.init.P0 = diag([1500*ones(1,3), 1.5*ones(1,3), ...
    (1*pi/180)*ones(1,3), (0.1*pi/180/3600)*ones(1,3), ...
    (1e-3)*ones(1,3)].^2);

Config.measurement = struct();
Config.measurement.measurement_type = 'sar';
Config.measurement.sar_measurement_model = 'range_doppler';
Config.measurement.measurement_scenario = 'clean';
Config.measurement.outlier_model = 'variance_burst';
Config.measurement.outlier_sigma_scale = 3.0;
Config.measurement.outlier_mean_shift = [50; 0];
Config.measurement.outlier_window_duration = 5;
Config.measurement.outlier_warmup_frames = 8;
Config.measurement.outlier_center_fractions = [0.25, 0.50, 0.75];
Config.measurement.outlier_frame_ranges = zeros(0, 2);
Config.measurement.recovery_length = 5;

Config.filter = struct();
Config.filter.filter_mode = 'ieskf';
Config.filter.max_iters = 10;
Config.filter.tol = 1e-3;

Config.filter.vb = struct();
Config.filter.vb.max_iters = 10;
Config.filter.vb.tol = 1e-3;
Config.filter.vb.rho_r = 0.90;
Config.filter.vb.u0 = 6.0;
Config.filter.vb.a0 = 1.0;
Config.filter.vb.b0 = 1.0;
Config.filter.vb.nominal_scale = 3.0;
Config.filter.vb.U0 = Config.filter.vb.u0 * Config.filter.vb.nominal_scale * ...
    diag([Config.sensor.sar_range_std^2, Config.sensor.sar_doppler_std^2]);

Config.filter.huber = struct();
Config.filter.huber.c = 1.5;
Config.filter.huber.min_weight = 0.05;
Config.filter.huber.max_scale = 25.0;

Config.filter.studentt = struct();
Config.filter.studentt.dof = 1.0;
Config.filter.studentt.min_scale = 1.0;
Config.filter.studentt.max_scale = 9.0;
Config.filter.studentt.scale_mode = 'channel';

Config.filter.md_scale = struct();
Config.filter.md_scale.threshold = 5.99;
Config.filter.md_scale.max_scale = 100.0;
Config.filter.md_scale.scale_power = 1.0;

Config.filter.mcc = struct();
Config.filter.mcc.kernel_width = 2.5;
Config.filter.mcc.min_weight = 0.05;
Config.filter.mcc.max_scale = 50.0;
Config.filter.mcc.scale_mode = 'channel';

Config.filter.beta_bernoulli = struct();
Config.filter.beta_bernoulli.alpha0 = 9.0;
Config.filter.beta_bernoulli.beta0 = 1.0;
Config.filter.beta_bernoulli.rho = 0.98;
Config.filter.beta_bernoulli.outlier_scale = 100.0;
Config.filter.beta_bernoulli.min_prob = 1e-3;

Config.filter.ckf = struct();
Config.filter.ckf.radar_nominal_scale = 1.0;
Config.filter.ckf.geom_scale = 1.0;
Config.filter.ckf.use_known_sigma_scale = false;

Config.filter.output_smoother = struct();
Config.filter.output_smoother.enable = false;
Config.filter.output_smoother.window_seconds = 1.2;
Config.filter.output_smoother.poly_degree = 2;
Config.filter.output_smoother.start_time = 6.0;
Config.filter.output_smoother.smooth_velocity = true;

Config.filter.ckf_imm = struct();
Config.filter.ckf_imm.inflation_factor = 9.0;
Config.filter.ckf_imm.p_stay_nominal = 0.995;
Config.filter.ckf_imm.p_stay_inflated = 0.90;
Config.filter.ckf_imm.initial_inflated_prob = 0.02;

Config.filter.temporal_dcs = struct();
Config.filter.temporal_dcs.Phi = 5.99;
Config.filter.temporal_dcs.alpha = 0.80;
Config.filter.temporal_dcs.reopen_alpha = 0.25;
Config.filter.temporal_dcs.s_min = 0.10;
Config.filter.temporal_dcs.active_threshold = 0.98;
Config.filter.temporal_dcs.low_s_threshold = 0.80;

Config.filter.geometry_info_scaling = struct();
Config.filter.geometry_info_scaling.alpha_min = 0.25;
Config.filter.geometry_info_scaling.alpha_max = 1.0;
Config.filter.geometry_info_scaling.target_pred_ratio = 1.0;
Config.filter.geometry_info_scaling.weak_pred_ratio = 0.20;
Config.filter.geometry_info_scaling.cond_ref = 100.0;
Config.filter.geometry_info_scaling.cond_power = 0.25;

Config.filter.ckf.sar_common = struct();
Config.filter.ckf.sar_common.enable = false;
Config.filter.ckf.sar_common.mode = 'schmidt';
Config.filter.ckf.sar_common.common_dim = 2;
Config.filter.ckf.sar_common.G_mode = 'identity';
Config.filter.ckf.sar_common.tau_updates = 10;
Config.filter.ckf.sar_common.sigma_c0 = [5; 30];
Config.filter.ckf.sar_common.sigma_c_ss = [5; 30];
Config.filter.ckf.sar_common.update_cross_cov = false;

Config.filter.ckf.temporal_dcs = struct();
Config.filter.ckf.temporal_dcs.enable = false;
Config.filter.ckf.temporal_dcs.phi = 5.99;
Config.filter.ckf.temporal_dcs.smoothing_alpha = 0.70;
Config.filter.ckf.temporal_dcs.min_switch = 0.20;
Config.filter.ckf.temporal_dcs.max_scale = 25.0;
Config.filter.ckf.temporal_dcs.active_threshold = 0.85;

Config.filter.ckf.geometry_info = struct();
Config.filter.ckf.geometry_info.enable = false;
Config.filter.ckf.geometry_info.target_info_ratio = [0.95; 0.95];
Config.filter.ckf.geometry_info.min_alpha = 0.35;
Config.filter.ckf.geometry_info.max_scale = 8.0;

Config.filter.fixedlag = struct();
Config.filter.fixedlag.window_updates = 16;
Config.filter.fixedlag.min_updates = 6;
Config.filter.fixedlag.max_iters = 5;
Config.filter.fixedlag.robust_loss = 'cauchy';
Config.filter.fixedlag.robust_c = 2.5;
Config.filter.fixedlag.switch_residual_mode = 'prefit';
Config.filter.fixedlag.feedback_gain = 0.30;
Config.filter.fixedlag.pos_feedback_gain = 0.02;
Config.filter.fixedlag.vel_feedback_gain = 0.0;
Config.filter.fixedlag.ba_feedback_gain = 0.60;
Config.filter.fixedlag.feedback_switch_enable = true;
Config.filter.fixedlag.feedback_switch_power = 1.0;
Config.filter.fixedlag.feedback_switch_floor = 0.30;
Config.filter.fixedlag.pos_prior_sigma = 300;
Config.filter.fixedlag.vel_prior_sigma = 4.0;
Config.filter.fixedlag.motion_pos_sigma = 60;
Config.filter.fixedlag.motion_vel_sigma = 1.0;
Config.filter.fixedlag.ba_prior_sigma = 0.10;
Config.filter.fixedlag.max_pos_correction = 250;
Config.filter.fixedlag.max_vel_correction = 5.0;
Config.filter.fixedlag.max_ba_correction = 0.025;

Config.filter.rocrckf = struct();
Config.filter.rocrckf.vb_max_iters = 10;
Config.filter.rocrckf.rho = 1 - exp(-4);
Config.filter.rocrckf.e0 = 0.85;
Config.filter.rocrckf.nu = 5.0;
Config.filter.rocrckf.tau = 3.0;
Config.filter.rocrckf.nominal_scale = 3.0;
Config.filter.rocrckf.geom_scale = Config.filter.rocrckf.nominal_scale;
Config.filter.rocrckf.radar_nominal_scale = Config.filter.rocrckf.nominal_scale;
Config.filter.rocrckf.obsv_posvel_weight = 1.01;
Config.filter.rocrckf.use_resampling_free = true;
Config.filter.rocrckf.use_observability_constraint = true;
Config.filter.rocrckf.min_inlier_prob = 1e-3;
Config.filter.rocrckf.min_lambda = 1e-3;
Config.filter.rocrckf.max_lambda = 25.0;
Config.filter.rocrckf.max_r_trace_ratio = 250.0;
Config.filter.rocrckf.max_scale_mix = 1.0;
Config.filter.rocrckf.r_learning_mode = 'matrix';
Config.filter.rocrckf.effective_r_mode = 'precision_inverse';
Config.filter.rocrckf.bernoulli_prior_mode = 'beta_digamma';
Config.filter.rocrckf.initial_inlier_mode = 'one';
Config.filter.rocrckf.min_r_scale_ratio = 0.25;
Config.filter.rocrckf.max_r_scale_ratio = Config.filter.rocrckf.max_r_trace_ratio;
Config.filter.rocrckf.r_gate_enable = false;
Config.filter.rocrckf.r_gate_mode = 'single_frame';
Config.filter.rocrckf.r_gate_nis_on = 5.00;
Config.filter.rocrckf.r_gate_u_on = Inf;
Config.filter.rocrckf.r_gate_hold_updates = 0;
Config.filter.rocrckf.r_gate_reset_on_inactive = true;
Config.filter.rocrckf.r_gate_window_size = 3;
Config.filter.rocrckf.r_gate_warmup_updates = 8;
Config.filter.rocrckf.r_gate_window_min_count = 2;
Config.filter.rocrckf.r_gate_global_window_enable = false;
Config.filter.rocrckf.r_gate_window_nis_on = 4.50;
Config.filter.rocrckf.r_gate_window_channel_energy_on = 3.20;
Config.filter.rocrckf.r_gate_persist_nis_on = 5.00;
Config.filter.rocrckf.r_gate_persist_count_on = 2;
Config.filter.rocrckf.r_gate_nis_hard_on = 12.00;
Config.filter.rocrckf.r_gate_u_hard_on = 3.50;
Config.filter.rocrckf.r_gate_relative_enable = true;
Config.filter.rocrckf.r_gate_relative_nis_ratio_on = 2.60;
Config.filter.rocrckf.r_gate_relative_channel_ratio_on = 3.00;
Config.filter.rocrckf.r_gate_channel_enable = true;
Config.filter.rocrckf.r_gate_channel_relative_ratio_on = 2.00;
Config.filter.rocrckf.r_gate_channel_glr_on = 0.70;
Config.filter.rocrckf.r_gate_channel_cusum_on = 1.50;
Config.filter.rocrckf.r_gate_channel_cusum_drift = 0.30;
Config.filter.rocrckf.r_gate_baseline_alpha = 0.08;
Config.filter.rocrckf.r_gate_baseline_min_count = 6;
Config.filter.rocrckf.r_gate_baseline_update_ratio_cap = 1.30;
Config.filter.rocrckf.r_gate_baseline_abs_nis_cap = 5.50;
Config.filter.rocrckf.r_gate_baseline_abs_channel_cap = 3.00;
Config.filter.rocrckf.r_gain_shrink_factor = 0.30;
Config.filter.rocrckf.use_huber = false;
Config.filter.rocrckf.huber = Config.filter.huber;
Config.filter.rocrckf.temporal_dcs = Config.filter.temporal_dcs;
Config.filter.rocrckf.geometry_info_scaling = Config.filter.geometry_info_scaling;

Config.lowdim = struct();
Config.lowdim.landmark_std_near_zero = 1e-3;
Config.lowdim.direct_q_acc_std = 1e-2;
Config.lowdim.bias_q_floor = [1e-3; 1e-3; 1e-3; 1e-4; 1e-4; 1e-4];
Config.lowdim.bias_acc_q_floor = [1e-2; 1e-2; 1e-2];
Config.lowdim.bias_P0 = diag([1500, 1500, 1500, 5, 5, 5].^2);

Config.lowdim.vb = struct();
Config.lowdim.vb.max_iters = 5;
Config.lowdim.vb.rho_lambda = 0.90;
Config.lowdim.vb.lambda_min = 0.75;
Config.lowdim.vb.lambda_max = 1.80;
Config.lowdim.vb.alpha_nis = 0.30;
Config.lowdim.vb.beta_dx = 0.55;
Config.lowdim.vb.excess_cap = 1.50;
Config.lowdim.vb.eta_r_eff = 0.13;
Config.lowdim.vb.learn_rate_r = 0.01;
Config.lowdim.vb.gamma_guard = 7.00;
Config.lowdim.vb.gamma_q_gate = 1.00;
Config.lowdim.vb.r_stable_ratio_cap = 1.05;
Config.lowdim.vb.stable_run_required = 3;
Config.lowdim.vb.robust_gain = 0.35;
Config.lowdim.vb.robust_max = 15.0;
Config.lowdim.vb.base_ratio_cap = 12.0;

end
