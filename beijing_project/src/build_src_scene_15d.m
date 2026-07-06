function Scene = build_src_scene_15d(run_idx, opts)
% BUILD_SRC_SCENE_15D Build a package-compatible Scene using src/main.m setup.

setup_src_filter_suite_paths();
if nargin < 1 || isempty(run_idx)
    run_idx = 1;
end
if nargin < 2 || isempty(opts)
    opts = struct();
end

base_seed = get_opt(opts, 'base_seed', 1);
rng(base_seed + run_idx - 1, 'twister');

dt_imu = 0.01;
dt_sar = 0.6;
update_ratio = round(dt_sar / dt_imu);
t_total = 36;
time_vector = 0:dt_imu:t_total;
N = numel(time_vector);
gravity = [0; 0; -9.81];
target_pos = [20000; 37500; 0];
sigma = 30 * pi / 180;
traj = build_src_traj_params(t_total, target_pos, sigma);

[truth, imu_stream] = build_src_truth_and_imu(time_vector, traj, gravity, dt_imu, N);
[landmark_map, sensor] = build_src_landmark_map_and_sensor(target_pos);

sar_frame_mask = false(1, N);
sar_frame_mask(1 + update_ratio:update_ratio:N) = true;
sar_frame_indices = find(sar_frame_mask);
num_sar_frames = numel(sar_frame_indices);
sar_update_id_map = zeros(1, N);
sar_update_id_map(sar_frame_indices) = 1:num_sar_frames;

if get_opt(opts, 'use_loaded_map', true)
    num_load = get_opt(opts, 'num_load', 50);
    selected_landmarks = get_opt(opts, 'loaded_landmarks', []);
    landmark_map.full_centers = landmark_map.centers;
    if isempty(selected_landmarks)
        true_p_sar = truth.p(:, sar_frame_indices);
        true_v_sar = truth.v(:, sar_frame_indices);
        [valid_indices, candidate_landmarks] = first_select(landmark_map.centers, ...
            true_p_sar, true_v_sar, sensor.radar_max_range, ...
            sensor.radar_look_angle, sensor.radar_beam_width);
        P_select = diag([1154, 1154, 1154, 1.5, 1.5, 1.5]);
        F_select = [eye(3), dt_sar * eye(3); zeros(3, 3), eye(3)];
        selected_landmarks = greedy_rec(P_select, candidate_landmarks, num_load, ...
            valid_indices, true_p_sar, true_v_sar, landmark_map.landmark_std, ...
            sensor.sar_range_std, sensor.sar_doppler_std, sensor.lambda, ...
            F_select, zeros(6, 6));
        landmark_map.candidate_centers = candidate_landmarks;
        landmark_map.selection = struct();
        landmark_map.selection.num_candidates_after_first_select = size(candidate_landmarks, 2);
        landmark_map.selection.method = 'first_select + greedy_rec';
        landmark_map.selection.propagation_dt = dt_sar;
    else
        landmark_map.candidate_centers = [];
        landmark_map.selection = get_opt(opts, 'loaded_landmark_selection', struct());
        if ~isfield(landmark_map.selection, 'method')
            landmark_map.selection.method = 'preselected loaded_landmarks';
        end
    end
    landmark_map.centers = selected_landmarks;
    landmark_map.selection.num_load = size(selected_landmarks, 2);
end

measurement = build_src_measurement(sensor, landmark_map, truth, ...
    sar_frame_indices, num_sar_frames, N, opts);
init_state = build_src_initial_state(truth);
Config = build_src_config_struct(dt_imu, dt_sar, t_total, gravity, traj, ...
    landmark_map, sensor);

Scene = struct();
Scene.config = Config;
Scene.run_idx = run_idx;
Scene.time_vector = time_vector;
Scene.N = N;
Scene.update_ratio = update_ratio;
Scene.measurement_type = 'sar';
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
Scene.range_noise_draws = measurement.range_noise_draws;
Scene.doppler_noise_draws = measurement.doppler_noise_draws;
if get_opt(opts, 'wrong_match_enable', false)
    Scene.measurement.wrong_match = build_src_wrong_match_plan(Scene, opts);
end
end

function traj = build_src_traj_params(t_total, target_pos, sigma)
v_start = 3500;
v_dive = 1128;
t_dive = 8.64;
a1 = (v_dive - v_start) / t_dive;
t_phase2 = t_total - t_dive;
dive_path_len = 25000;
v_end = (2 * dive_path_len / t_phase2) - v_dive;
a2 = (v_end - v_dive) / t_phase2;
S1 = (v_start + v_dive) / 2 * t_dive;
S2 = S1 + dive_path_len;
h0 = 15000;
dive_angle = -45 * pi / 180;
angle_mag = abs(dive_angle);
num_R = dive_path_len * sin(angle_mag) - h0;
den_R = angle_mag * sin(angle_mag) - (1 - cos(angle_mag));
R_v = num_R / den_R;
L_arc = R_v * angle_mag;
S_arc_end = S1 + L_arc;
L_straight = dive_path_len - L_arc;
Z_P2 = L_straight * sin(angle_mag);
X_straight = L_straight * cos(angle_mag);
X_arc = R_v * sin(angle_mag);
X_level = S1;
X_P2 = -X_straight;
X_C = X_P2 - X_arc;
X_P0 = X_C - X_level;

traj = struct();
traj.S1 = S1;
traj.S_arc_end = S_arc_end;
traj.S2 = S2;
traj.t_dive = t_dive;
traj.a1 = a1;
traj.a2 = a2;
traj.v_start = v_start;
traj.v_dive = v_dive;
traj.h0 = h0;
traj.R_v = R_v;
traj.dive_angle = dive_angle;
traj.X_P0 = X_P0;
traj.X_C = X_C;
traj.X_P2 = X_P2;
traj.Z_P2 = Z_P2;
traj.sigma = sigma;
traj.target_pos = target_pos;
traj.dive_path_len = dive_path_len;
end

function [truth, imu_stream] = build_src_truth_and_imu(time_vector, traj, gravity, dt_imu, N)
true_p_all = zeros(3, N);
true_v_all = zeros(3, N);
f_n_all = zeros(3, N);
true_R_all = zeros(3, 3, N);
true_omega_all = zeros(3, N);
true_q_all = zeros(4, N);

for k = 1:N
    [p, v, f, R, q_true, omega] = generate_trajectory(time_vector(k), traj, gravity);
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
        omega_vec = [skew_u(3,2); skew_u(1,3); skew_u(2,1)];
        true_omega_all(:, k) = omega_vec * (theta / dt_imu);
    else
        true_omega_all(:, k) = zeros(3, 1);
    end
    f_n_all(:, k) = (true_v_all(:, k + 1) - true_v_all(:, k)) / dt_imu - gravity;
end

true_ba = [0.05; -0.02; 0.03];
true_bg = [0.001; -0.002; 0.0015];
imu_acc_meas = zeros(3, N - 1);
imu_gyr_meas = zeros(3, N - 1);
true_ba_hist = repmat(true_ba, 1, N - 1);
true_bg_hist = repmat(true_bg, 1, N - 1);
for k = 1:N-1
    f_b_true = true_R_all(:, :, k)' * f_n_all(:, k);
    omega_b_true = true_omega_all(:, k);
    imu_acc_meas(:, k) = f_b_true + true_ba;
    imu_gyr_meas(:, k) = omega_b_true + true_bg;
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

function [landmark_map, sensor] = build_src_landmark_map_and_sensor(target_pos)
num_landmarks = 2000;
grid_size = 1500;
nx = 40;
ny = 50;
[X_idx, Y_idx] = meshgrid(1:nx, 1:ny);
x_coords = (X_idx(:)' - nx/2 - 0.5) * grid_size;
y_coords = (Y_idx(:)' - ny/2 - 0.5) * grid_size;
landmarks = repmat(target_pos, 1, num_landmarks) + ...
    [x_coords; y_coords; zeros(1, num_landmarks)];

landmark_map = struct();
landmark_map.centers = landmarks;
landmark_map.landmark_std = 8;

sensor = struct();
sensor.sar_range_std = 3;
sensor.sar_doppler_std = 20;
sensor.lambda = 0.03;
sensor.radar_max_range = 40000;
sensor.radar_look_angle = 45 * pi / 180;
sensor.radar_beam_width = 30 * pi / 180;
end

function measurement = build_src_measurement(sensor, landmark_map, truth, ...
    sar_frame_indices, num_sar_frames, N, opts)
scenario_name = lower(char(string(get_opt(opts, 'measurement_scenario', 'clean'))));
outlier_model = lower(char(string(get_opt(opts, 'outlier_model', 'variance_burst'))));
outlier_sigma_scale = get_opt(opts, 'outlier_sigma_scale', 3.0);
outlier_frame_ranges = get_opt(opts, 'outlier_frame_ranges', zeros(0, 2));
wrong_match_ranges = get_opt(opts, 'wrong_match_episode_ranges', zeros(0, 2));
if get_opt(opts, 'wrong_match_enable', false) && ~isempty(wrong_match_ranges)
    outlier_frame_ranges = wrong_match_ranges;
end
if strcmp(scenario_name, 'outlier_only') && isempty(outlier_frame_ranges)
    outlier_frame_ranges = build_window_schedule(num_sar_frames, 5, 8, [0.25, 0.50, 0.75]);
end
outlier_mask_update = ranges_to_mask(outlier_frame_ranges, num_sar_frames);
if ~strcmp(scenario_name, 'outlier_only')
    outlier_mask_update(:) = false;
    outlier_frame_ranges = zeros(0, 2);
end
sigma_scale_per_update = ones(1, num_sar_frames);
if ismember(outlier_model, {'variance_burst', 'mean_shift_variance', 'mixed'})
    sigma_scale_per_update(outlier_mask_update) = outlier_sigma_scale;
end

outlier_mask_full = false(1, N);
outlier_mask_full(sar_frame_indices(outlier_mask_update)) = true;
phase_masks_update = build_phase_masks(num_sar_frames, outlier_frame_ranges, 5);
phase_masks_full = map_phase_masks_to_full(phase_masks_update, N, sar_frame_indices);

measurement = struct();
measurement.measurement_type = 'sar';
measurement.dim = 2;
measurement.sigma_R = sensor.sar_range_std;
measurement.sigma_fd = sensor.sar_doppler_std;
measurement.lambda = sensor.lambda;
measurement.radar_max_range = sensor.radar_max_range;
measurement.radar_look_angle = sensor.radar_look_angle;
measurement.radar_beam_width = sensor.radar_beam_width;
measurement.measurement_scenario = scenario_name;
measurement.outlier_model = outlier_model;
measurement.outlier_sigma_scale = outlier_sigma_scale;
measurement.outlier_mean_shift = normalize_mean_shift(get_opt(opts, 'outlier_mean_shift', [50; 0]));
measurement.outlier_frame_ranges = outlier_frame_ranges;
measurement.outlier_mask_update = outlier_mask_update;
measurement.outlier_mask_full = outlier_mask_full;
measurement.outage_mask_update = false(1, num_sar_frames);
measurement.outage_mask_full = false(1, N);
measurement.phase_masks_update = phase_masks_update;
measurement.phase_masks_full = phase_masks_full;
measurement.sigma_scale_per_update = sigma_scale_per_update;
measurement.nominal_cov = diag([sensor.sar_range_std^2, sensor.sar_doppler_std^2]);
measurement.range_noise_draws = randn(1, num_sar_frames);
measurement.doppler_noise_draws = randn(1, num_sar_frames);
measurement.landmark_noise_draws = randn(3, size(landmark_map.centers, 2), num_sar_frames);
measurement.sar_frame_truth_pos = truth.p(:, sar_frame_indices);
measurement.sar_frame_truth_vel = truth.v(:, sar_frame_indices);
measurement.recovery_length = 5;
end

function init_state = build_src_initial_state(truth)
nom_p = truth.p(:, 1) + rand(3, 1) * 1154;
nom_v = truth.v(:, 1) + rand(3, 1) * 1.5;
init_att_err = randn(3, 1) * (1 * pi / 180);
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
init_state.P0 = diag([1500*ones(1,3), 1.5*ones(1,3), ...
    (1*pi/180)*ones(1,3), (0.1*pi/180/3600)*ones(1,3), ...
    (1e-3)*ones(1,3)].^2);
end

function Config = build_src_config_struct(dt_imu, dt_sar, t_total, gravity, traj, ...
    landmark_map, sensor)
Config = struct();
Config.sim = struct();
Config.sim.num_runs = 20;
Config.sim.base_seed = 1;
Config.sim.dt_imu = dt_imu;
Config.sim.dt_sar = dt_sar;
Config.sim.dt_gnss = dt_sar;
Config.sim.t_total = t_total;
Config.sim.gravity = gravity;
Config.traj = traj;
Config.landmarks = struct();
Config.landmarks.num_landmarks = size(landmark_map.centers, 2);
Config.landmarks.grid_size = 1500;
Config.landmarks.nx = 40;
Config.landmarks.ny = 50;
Config.landmarks.shift = [0; 0; 0];
Config.landmarks.landmark_std = landmark_map.landmark_std;
Config.sensor = sensor;
Config.noise = struct();
Config.noise.Q_noise = diag([(0.01*pi/180/sqrt(3600))*ones(1,3), ...
    (20e-6*9.81)*ones(1,3), (0.01*pi/180/3600)*ones(1,3), ...
    (10e-6*9.81)*ones(1,3)].^2);
Config.noise.true_ba0 = [0.05; -0.02; 0.03];
Config.noise.true_bg0 = [0.001; -0.002; 0.0015];
Config.init = struct();
Config.init.pos_sigma = 1154;
Config.init.vel_sigma = 1.5;
Config.init.att_sigma = 1 * pi / 180;
Config.init.P0 = diag([1500*ones(1,3), 1.5*ones(1,3), ...
    (1*pi/180)*ones(1,3), (0.1*pi/180/3600)*ones(1,3), ...
    (1e-3)*ones(1,3)].^2);
Config.measurement = struct();
Config.measurement.measurement_type = 'sar';
Config.measurement.measurement_scenario = 'clean';
Config.measurement.outlier_model = 'variance_burst';
Config.measurement.outlier_sigma_scale = 3.0;
Config.measurement.outlier_mean_shift = [50; 0];
Config.measurement.outlier_window_duration = 5;
Config.measurement.outlier_warmup_frames = 8;
Config.measurement.outlier_center_fractions = [0.25, 0.50, 0.75];
Config.measurement.outlier_frame_ranges = zeros(0, 2);
Config.measurement.recovery_length = 5;
end

function shift = normalize_mean_shift(raw_shift)
shift = raw_shift(:);
if numel(shift) < 2
    shift(end + 1:2, 1) = 0;
elseif numel(shift) > 2
    shift = shift(1:2);
end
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

function value = get_opt(opts, name, default_value)
value = default_value;
if isstruct(opts) && isfield(opts, name) && ~isempty(opts.(name))
    value = opts.(name);
end
end
