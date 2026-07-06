function Scene = generate_zhu_ins_scene(Config, run_idx)
% GENERATE_ZHU_INS_SCENE Build a reproducible shared scene for one MC run.

if nargin < 2
    run_idx = 1;
end

rng(Config.sim.base_seed + run_idx - 1, 'twister');

traj = build_traj_params(Config);
dt_imu = Config.sim.dt_imu;
measurement_type = get_measurement_type(Config);
dt_update = get_measurement_dt(Config, measurement_type);
t_total = Config.sim.t_total;
gravity = Config.sim.gravity;
time_vector = 0:dt_imu:t_total;
N = numel(time_vector);
update_ratio = round(dt_update / dt_imu);
sar_frame_mask = false(1, N);
sar_frame_mask(1 + update_ratio:update_ratio:N) = true;
sar_frame_indices = find(sar_frame_mask);
num_sar_frames = numel(sar_frame_indices);
sar_update_id_map = zeros(1, N);
sar_update_id_map(sar_frame_indices) = 1:num_sar_frames;

[truth, imu_stream] = build_truth_and_imu(Config, traj, time_vector, gravity, N);
landmark_map = build_landmark_map(Config);
measurement = build_measurement_stream(Config, truth, landmark_map, sar_frame_indices, num_sar_frames, N);
init_state = build_initial_state(Config, truth);

Scene = struct();
Scene.config = Config;
Scene.run_idx = run_idx;
Scene.time_vector = time_vector;
Scene.N = N;
Scene.update_ratio = update_ratio;
Scene.measurement_type = measurement_type;
Scene.sar_frame_mask = sar_frame_mask;
Scene.sar_frame_indices = sar_frame_indices;
Scene.sar_update_id_map = sar_update_id_map;
Scene.truth = truth;
Scene.imu_stream = imu_stream;
Scene.landmark_map = landmark_map;
Scene.measurement = measurement;
Scene.init = init_state;
Scene.outlier_frame_ranges = measurement.outlier_frame_ranges;
Scene.outlier_sigma_scale = measurement.outlier_sigma_scale;
if isfield(measurement, 'range_noise_draws')
    Scene.range_noise_draws = measurement.range_noise_draws;
end
if isfield(measurement, 'doppler_noise_draws')
    Scene.doppler_noise_draws = measurement.doppler_noise_draws;
end

end

function measurement_type = get_measurement_type(Config)
measurement_type = 'sar';
if isfield(Config, 'measurement') && isfield(Config.measurement, 'measurement_type') && ...
        ~isempty(Config.measurement.measurement_type)
    measurement_type = lower(char(string(Config.measurement.measurement_type)));
end
if ~ismember(measurement_type, {'sar', 'gnss'})
    error('generate_zhu_ins_scene:InvalidMeasurementType', ...
        '未知 measurement_type: %s', measurement_type);
end
end

function dt_update = get_measurement_dt(Config, measurement_type)
switch measurement_type
    case 'gnss'
        if isfield(Config.sim, 'dt_gnss') && isfinite(Config.sim.dt_gnss)
            dt_update = Config.sim.dt_gnss;
        else
            dt_update = Config.sim.dt_sar;
        end
    otherwise
        dt_update = Config.sim.dt_sar;
end
dt_update = max(dt_update, Config.sim.dt_imu);
end

function traj = build_traj_params(Config)
traj = struct();
traj.target_pos = Config.traj.target_pos;
traj.sigma = Config.traj.sigma;

traj.v_start = Config.traj.v_start;
traj.v_dive = Config.traj.v_dive;
traj.t_dive = Config.traj.t_dive;
traj.dive_path_len = Config.traj.dive_path_len;
traj.h0 = Config.traj.h0;
traj.dive_angle = Config.traj.dive_angle;

a1 = (traj.v_dive - traj.v_start) / traj.t_dive;
t_phase2 = Config.sim.t_total - traj.t_dive;
v_end = (2 * traj.dive_path_len / t_phase2) - traj.v_dive;
a2 = (v_end - traj.v_dive) / t_phase2;

S1 = (traj.v_start + traj.v_dive) / 2 * traj.t_dive;
S2 = S1 + traj.dive_path_len;
angle_mag = abs(traj.dive_angle);
num_R = traj.dive_path_len * sin(angle_mag) - traj.h0;
den_R = angle_mag * sin(angle_mag) - (1 - cos(angle_mag));
R_v = num_R / den_R;
L_arc = R_v * angle_mag;
S_arc_end = S1 + L_arc;
L_straight = traj.dive_path_len - L_arc;
Z_P2 = L_straight * sin(angle_mag);
X_straight = L_straight * cos(angle_mag);
X_arc = R_v * sin(angle_mag);
X_level = S1;
X_P2 = -X_straight;
X_C = X_P2 - X_arc;
X_P0 = X_C - X_level;

traj.S1 = S1;
traj.S2 = S2;
traj.S_arc_end = S_arc_end;
traj.a1 = a1;
traj.a2 = a2;
traj.R_v = R_v;
traj.X_P0 = X_P0;
traj.X_C = X_C;
traj.X_P2 = X_P2;
traj.Z_P2 = Z_P2;
end

function [truth, imu_stream] = build_truth_and_imu(Config, traj, time_vector, gravity, N)
true_p_all = zeros(3, N);
true_v_all = zeros(3, N);
f_n_all = zeros(3, N);
true_R_all = zeros(3, 3, N);
true_omega_all = zeros(3, N);
true_q_all = zeros(4, N);

for k = 1:N
    t = time_vector(k);
    [p, v, f, R, q_true, omega] = generate_trajectory(t, traj, gravity);
    true_p_all(:, k) = p;
    true_v_all(:, k) = v;
    f_n_all(:, k) = f;
    true_R_all(:, :, k) = R;
    true_omega_all(:, k) = omega;
    true_q_all(:, k) = q_true;
end

for k = 1:N-1
    R_curr = true_R_all(:, :, k);
    R_next = true_R_all(:, :, k + 1);
    delta_R = R_curr' * R_next;
    theta = acos(max(min((trace(delta_R) - 1) / 2, 1), -1));
    if theta > 1e-8
        skew_u = (delta_R - delta_R') / (2 * sin(theta));
        omega_vec = [skew_u(3, 2); skew_u(1, 3); skew_u(2, 1)];
        true_omega_all(:, k) = omega_vec * (theta / Config.sim.dt_imu);
    else
        true_omega_all(:, k) = zeros(3, 1);
    end
    v_curr = true_v_all(:, k);
    v_next = true_v_all(:, k + 1);
    f_n_all(:, k) = (v_next - v_curr) / Config.sim.dt_imu - gravity;
end

imu_acc_meas = zeros(3, N-1);
imu_gyr_meas = zeros(3, N-1);
true_ba_hist = zeros(3, N-1);
true_bg_hist = zeros(3, N-1);
true_ba = Config.noise.true_ba0;
true_bg = Config.noise.true_bg0;
Q_noise = Config.noise.Q_noise;
dt_imu = Config.sim.dt_imu;

for k = 1:N-1
    true_ba = true_ba + randn(3,1) * sqrt(Q_noise(10, 10) * dt_imu);
    true_bg = true_bg + randn(3,1) * sqrt(Q_noise(7, 7) * dt_imu);
    f_b_true = true_R_all(:, :, k)' * f_n_all(:, k);
    omega_b_true = true_omega_all(:, k);
    imu_acc_meas(:, k) = f_b_true + true_ba + randn(3,1) * sqrt(Q_noise(4, 4) / dt_imu);
    imu_gyr_meas(:, k) = omega_b_true + true_bg + randn(3,1) * sqrt(Q_noise(1, 1) / dt_imu);
    true_ba_hist(:, k) = true_ba;
    true_bg_hist(:, k) = true_bg;
end

truth = struct();
truth.p = true_p_all;
truth.v = true_v_all;
truth.f_n = f_n_all;
truth.R = true_R_all;
truth.omega = true_omega_all;
truth.q = true_q_all;

imu_stream = struct();
imu_stream.acc_meas = imu_acc_meas;
imu_stream.gyr_meas = imu_gyr_meas;
imu_stream.true_ba_hist = true_ba_hist;
imu_stream.true_bg_hist = true_bg_hist;
end

function landmark_map = build_landmark_map(Config)
num_landmarks = Config.landmarks.num_landmarks;
grid_size = Config.landmarks.grid_size;
nx = Config.landmarks.nx;
ny = Config.landmarks.ny;

[X_idx, Y_idx] = meshgrid(1:nx, 1:ny);
x_coords = (X_idx(:)' - nx/2 - 0.5) * grid_size;
y_coords = (Y_idx(:)' - ny/2 - 0.5) * grid_size;
grid_center = Config.traj.target_pos - Config.landmarks.shift;
landmarks = repmat(grid_center, 1, num_landmarks) + [x_coords; y_coords; zeros(1, num_landmarks)];

landmark_map = struct();
landmark_map.centers = landmarks;
landmark_map.landmark_std = Config.landmarks.landmark_std;
end

function measurement = build_measurement_stream(Config, truth, landmark_map, sar_frame_indices, num_sar_frames, N)
sensor = Config.sensor;
meas_cfg = Config.measurement;
measurement_type = get_measurement_type(Config);
sar_measurement_model = get_sar_measurement_model(meas_cfg);

scenario_name = lower(char(string(meas_cfg.measurement_scenario)));
outlier_model = lower(char(string(meas_cfg.outlier_model)));
uses_window = ismember(scenario_name, {'outlier_only', 'gnss_outlier', ...
    'gnss_outage', 'gnss_outage_plus_outlier'});
if uses_window
    outlier_frame_ranges = meas_cfg.outlier_frame_ranges;
    if isempty(outlier_frame_ranges)
        outlier_frame_ranges = build_window_schedule(num_sar_frames, ...
            meas_cfg.outlier_window_duration, ...
            meas_cfg.outlier_warmup_frames, ...
            meas_cfg.outlier_center_fractions);
    end
else
    outlier_frame_ranges = zeros(0, 2);
end

sigma_scale_per_update = ones(1, num_sar_frames);
outlier_mask_update = false(1, num_sar_frames);
outage_mask_update = false(1, num_sar_frames);
window_mask = ranges_to_mask(outlier_frame_ranges, num_sar_frames);
if ismember(scenario_name, {'outlier_only', 'gnss_outlier', 'gnss_outage_plus_outlier'})
    outlier_mask_update = window_mask;
    if ismember(outlier_model, {'variance_burst', 'mean_shift_variance', 'mixed'})
        sigma_scale_per_update(outlier_mask_update) = meas_cfg.outlier_sigma_scale;
    end
end
if ismember(scenario_name, {'gnss_outage', 'gnss_outage_plus_outlier'})
    outage_mask_update = window_mask;
end

outlier_mask_full = false(1, N);
outlier_mask_full(sar_frame_indices(outlier_mask_update)) = true;
outage_mask_full = false(1, N);
outage_mask_full(sar_frame_indices(outage_mask_update)) = true;
phase_masks_update = build_phase_masks(num_sar_frames, outlier_frame_ranges, meas_cfg.recovery_length);
phase_masks_full = map_phase_masks_to_full(phase_masks_update, N, sar_frame_indices);

measurement = struct();
measurement.measurement_type = measurement_type;
measurement.sar_measurement_model = sar_measurement_model;
measurement.dim = measurement_dimension(measurement_type, sar_measurement_model);
measurement.sigma_R = sensor.sar_range_std;
measurement.sigma_fd = sensor.sar_doppler_std;
measurement.sigma_theta = sensor.sar_azimuth_std;
measurement.sigma_phi = sensor.sar_elevation_std;
measurement.lambda = sensor.lambda;
measurement.radar_max_range = sensor.radar_max_range;
measurement.radar_look_angle = sensor.radar_look_angle;
measurement.radar_beam_width = sensor.radar_beam_width;
measurement.measurement_scenario = meas_cfg.measurement_scenario;
measurement.outlier_model = meas_cfg.outlier_model;
measurement.outlier_sigma_scale = meas_cfg.outlier_sigma_scale;
measurement.outlier_mean_shift = get_outlier_mean_shift(meas_cfg, measurement.dim);
measurement.outlier_frame_ranges = outlier_frame_ranges;
measurement.outlier_mask_update = outlier_mask_update;
measurement.outlier_mask_full = outlier_mask_full;
measurement.outage_mask_update = outage_mask_update;
measurement.outage_mask_full = outage_mask_full;
measurement.phase_masks_update = phase_masks_update;
measurement.phase_masks_full = phase_masks_full;
measurement.sigma_scale_per_update = sigma_scale_per_update;
measurement.nominal_cov = nominal_measurement_covariance(sensor, measurement_type, sar_measurement_model);
measurement.gnss_pos_std = sensor.gnss_pos_std(:);
measurement.gnss_vel_std = sensor.gnss_vel_std(:);
measurement.gnss_lever_arm_b = sensor.gnss_lever_arm_b(:);
if strcmp(measurement_type, 'sar')
    measurement.range_noise_draws = randn(1, num_sar_frames);
    measurement.doppler_noise_draws = randn(1, num_sar_frames);
    measurement.angle_noise_draws = randn(2, num_sar_frames);
    measurement.landmark_noise_draws = randn(3, size(landmark_map.centers, 2), num_sar_frames);
else
    measurement.gnss_noise_draws = randn(6, num_sar_frames);
end
measurement.sar_frame_truth_pos = truth.p(:, sar_frame_indices);
measurement.sar_frame_truth_vel = truth.v(:, sar_frame_indices);
    measurement.recovery_length = meas_cfg.recovery_length;
end

function sar_measurement_model = get_sar_measurement_model(meas_cfg)
sar_measurement_model = 'range_doppler';
if isfield(meas_cfg, 'sar_measurement_model') && ~isempty(meas_cfg.sar_measurement_model)
    sar_measurement_model = lower(char(string(meas_cfg.sar_measurement_model)));
end
end

function shift = get_outlier_mean_shift(meas_cfg, meas_dim)
shift = zeros(meas_dim, 1);
if ~isfield(meas_cfg, 'outlier_mean_shift') || isempty(meas_cfg.outlier_mean_shift)
    return;
end
raw_shift = meas_cfg.outlier_mean_shift(:);
copy_dim = min(meas_dim, numel(raw_shift));
shift(1:copy_dim) = raw_shift(1:copy_dim);
end

function dim = measurement_dimension(measurement_type, sar_measurement_model)
switch measurement_type
    case 'gnss'
        dim = 6;
    otherwise
        switch lower(char(string(sar_measurement_model)))
            case 'range_doppler'
                dim = 2;
            case {'rtp', 'range_angle', 'range_az_el'}
                dim = 3;
            otherwise
                error('generate_zhu_ins_scene:InvalidSarMeasurementModel', ...
                    '未知 sar_measurement_model: %s', sar_measurement_model);
        end
end
end

function R = nominal_measurement_covariance(sensor, measurement_type, sar_measurement_model)
switch measurement_type
    case 'gnss'
        std_vec = [sensor.gnss_pos_std(:); sensor.gnss_vel_std(:)];
        R = diag(std_vec .^ 2);
    otherwise
        switch lower(char(string(sar_measurement_model)))
            case 'range_doppler'
                R = diag([sensor.sar_range_std^2, sensor.sar_doppler_std^2]);
            case {'rtp', 'range_angle', 'range_az_el'}
                R = diag([sensor.sar_range_std^2, ...
                    sensor.sar_azimuth_std^2, sensor.sar_elevation_std^2]);
            otherwise
                error('generate_zhu_ins_scene:InvalidSarMeasurementModel', ...
                    '未知 sar_measurement_model: %s', sar_measurement_model);
        end
end
end

function init_state = build_initial_state(Config, truth)
nom_p = truth.p(:, 1) + randn(3, 1) * Config.init.pos_sigma;
nom_v = truth.v(:, 1) + randn(3, 1) * Config.init.vel_sigma;
init_att_err = randn(3, 1) * Config.init.att_sigma;
nom_R = expm(skew_matrix(init_att_err)) * truth.R(:, :, 1);
nom_q = rotm2quat(nom_R)';

init_state = struct();
init_state.nom_p = nom_p;
init_state.nom_v = nom_v;
init_state.nom_R = nom_R;
init_state.nom_q = nom_q / norm(nom_q);
init_state.nom_ba = zeros(3, 1);
init_state.nom_bg = zeros(3, 1);
init_state.X0 = zeros(15, 1);
init_state.P0 = Config.init.P0;
end

function frame_ranges = build_window_schedule(total_frames, window_duration, warmup_frames, center_fractions)
window_duration = max(1, min(total_frames, round(window_duration)));
warmup_frames = max(0, min(total_frames - 1, round(warmup_frames)));
center_frames = round(center_fractions(:)' * total_frames);
half_left = floor((window_duration - 1) / 2);
half_right = window_duration - 1 - half_left;

frame_ranges = zeros(numel(center_frames), 2);
for i = 1:numel(center_frames)
    start_idx = center_frames(i) - half_left;
    end_idx = center_frames(i) + half_right;
    if i == 1
        start_idx = max(start_idx, warmup_frames + 1);
        end_idx = start_idx + window_duration - 1;
    end
    if i > 1
        start_idx = max(start_idx, frame_ranges(i - 1, 2) + 1);
        end_idx = start_idx + window_duration - 1;
    end
    if end_idx > total_frames
        end_idx = total_frames;
        start_idx = max(1, end_idx - window_duration + 1);
    end
    frame_ranges(i, :) = [start_idx, end_idx];
end
frame_ranges = unique(frame_ranges, 'rows', 'stable');
end

function mask = ranges_to_mask(ranges, total_frames)
mask = false(1, total_frames);
for i = 1:size(ranges, 1)
    start_idx = max(1, min(total_frames, ranges(i, 1)));
    end_idx = max(1, min(total_frames, ranges(i, 2)));
    if end_idx >= start_idx
        mask(start_idx:end_idx) = true;
    end
end
end

function phase_masks = build_phase_masks(total_frames, outlier_frame_ranges, recovery_length)
outlier_mask = ranges_to_mask(outlier_frame_ranges, total_frames);
recovery_mask = false(1, total_frames);
for i = 1:size(outlier_frame_ranges, 1)
    start_idx = max(1, outlier_frame_ranges(i, 2) + 1);
    end_idx = min(total_frames, outlier_frame_ranges(i, 2) + recovery_length);
    if end_idx >= start_idx
        recovery_mask(start_idx:end_idx) = true;
    end
end
recovery_mask(outlier_mask) = false;

phase_masks = struct();
phase_masks.whole = true(1, total_frames);
phase_masks.outlier = outlier_mask;
phase_masks.recovery = recovery_mask;
phase_masks.clean = ~outlier_mask & ~recovery_mask;
end

function phase_masks_full = map_phase_masks_to_full(phase_masks_update, total_frames, sar_frame_indices)
fields = fieldnames(phase_masks_update);
phase_masks_full = struct();
for i = 1:numel(fields)
    field_name = fields{i};
    mask_full = false(1, total_frames);
    mask_full(sar_frame_indices(logical(phase_masks_update.(field_name)))) = true;
    phase_masks_full.(field_name) = mask_full;
end
end
