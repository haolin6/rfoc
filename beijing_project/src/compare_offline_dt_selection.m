% Compare offline matching-area selection using 0.01 s vs 0.6 s propagation.
clear; clc; close all;

script_dir = fileparts(mfilename('fullpath'));
addpath(script_dir);

num_runs = 10;
dt_imu = 0.01;
dt_sar = 0.6;
update_ratio = round(dt_sar / dt_imu);
t_total = 36;
time_vector = 0:dt_imu:t_total;
N = numel(time_vector);
target_pos = [20000; 37500; 0];
gravity = [0; 0; -9.81];
sigma = 30 * pi / 180;

traj = build_traj_params(t_total, target_pos, sigma);
[true_p_all, true_v_all, f_n_all, true_R_all, true_omega_all, true_q_all] = ...
    build_truth(time_vector, traj, gravity, dt_imu);

[landmarks, landmark_std, sar_range_std, sar_doppler_std, lambda, ...
    radar_max_range, radar_look_angle, radar_beam_width] = build_landmarks_and_sensor(target_pos);

num_load = 50;
true_p_sar = true_p_all(:, 1+update_ratio:update_ratio:end);
true_v_sar = true_v_all(:, 1+update_ratio:update_ratio:end);
[valid_indices, new_landmarks] = first_select(landmarks, true_p_sar, true_v_sar, ...
    radar_max_range, radar_look_angle, radar_beam_width);
cost = calculate_cost(new_landmarks, true_p_sar, true_v_sar, valid_indices, ...
    landmark_std, sar_range_std, sar_doppler_std, lambda);

P_ini = diag([1154, 1154, 1154, 1.5, 1.5, 1.5]);
F_001 = make_pv_transition(dt_imu);
F_06 = make_pv_transition(dt_sar);
Q_select = zeros(6, 6);

fprintf('Offline selection starts: %d candidates after first_select, load %d.\n', ...
    size(new_landmarks, 2), num_load);
tic;
load_landmarks_001 = greedy_rec(P_ini, new_landmarks, num_load, valid_indices, ...
    true_p_sar, true_v_sar, landmark_std, sar_range_std, sar_doppler_std, ...
    lambda, F_001, Q_select);
time_select_001 = toc;
tic;
load_landmarks_06 = greedy_rec(P_ini, new_landmarks, num_load, valid_indices, ...
    true_p_sar, true_v_sar, landmark_std, sar_range_std, sar_doppler_std, ...
    lambda, F_06, Q_select);
time_select_06 = toc;

idx_001 = landmark_indices(load_landmarks_001, new_landmarks);
idx_06 = landmark_indices(load_landmarks_06, new_landmarks);
overlap_idx = intersect(idx_001, idx_06);
only_001 = setdiff(idx_001, idx_06);
only_06 = setdiff(idx_06, idx_001);

eval_001_on_001 = evaluate_loaded_set(P_ini, new_landmarks, idx_001, valid_indices, ...
    true_p_sar, true_v_sar, landmark_std, sar_range_std, sar_doppler_std, lambda, F_001, Q_select);
eval_06_on_001 = evaluate_loaded_set(P_ini, new_landmarks, idx_001, valid_indices, ...
    true_p_sar, true_v_sar, landmark_std, sar_range_std, sar_doppler_std, lambda, F_06, Q_select);
eval_001_on_06 = evaluate_loaded_set(P_ini, new_landmarks, idx_06, valid_indices, ...
    true_p_sar, true_v_sar, landmark_std, sar_range_std, sar_doppler_std, lambda, F_001, Q_select);
eval_06_on_06 = evaluate_loaded_set(P_ini, new_landmarks, idx_06, valid_indices, ...
    true_p_sar, true_v_sar, landmark_std, sar_range_std, sar_doppler_std, lambda, F_06, Q_select);

Q_noise = diag([(0.01*pi/180/sqrt(3600))*ones(1,3), (20e-6*9.81)*ones(1,3), ...
    (0.01*pi/180/3600)*ones(1,3), (10e-6*9.81)*ones(1,3)].^2);

fprintf('Online MC starts: %d runs for dt=0.01 selected map.\n', num_runs);
online_001 = run_online_mc(load_landmarks_001, num_runs, time_vector, update_ratio, ...
    true_p_all, true_v_all, f_n_all, true_R_all, true_omega_all, true_q_all, ...
    gravity, dt_imu, Q_noise, landmark_std, sar_range_std, sar_doppler_std, ...
    lambda, radar_max_range, radar_look_angle, radar_beam_width, 100000);

fprintf('Online MC starts: %d runs for dt=0.6 selected map.\n', num_runs);
online_06 = run_online_mc(load_landmarks_06, num_runs, time_vector, update_ratio, ...
    true_p_all, true_v_all, f_n_all, true_R_all, true_omega_all, true_q_all, ...
    gravity, dt_imu, Q_noise, landmark_std, sar_range_std, sar_doppler_std, ...
    lambda, radar_max_range, radar_look_angle, radar_beam_width, 100000);

Results = struct();
Results.created_at = datestr(now, 'yyyy-mm-dd HH:MM:SS');
Results.num_runs = num_runs;
Results.dt_imu = dt_imu;
Results.dt_sar = dt_sar;
Results.num_candidates_after_first_select = size(new_landmarks, 2);
Results.num_load = num_load;
Results.idx_001 = idx_001;
Results.idx_06 = idx_06;
Results.overlap_idx = overlap_idx;
Results.only_001 = only_001;
Results.only_06 = only_06;
Results.time_select_001 = time_select_001;
Results.time_select_06 = time_select_06;
Results.eval_001_on_001 = eval_001_on_001;
Results.eval_06_on_001 = eval_06_on_001;
Results.eval_001_on_06 = eval_001_on_06;
Results.eval_06_on_06 = eval_06_on_06;
Results.online_001 = online_001;
Results.online_06 = online_06;

mat_file = fullfile(script_dir, 'offline_dt_selection_compare_results.mat');
save(mat_file, 'Results');
md_file = fullfile(script_dir, 'offline_dt_selection_compare_summary.md');
write_summary(md_file, Results);

fprintf('\nSummary:\n');
fprintf('  candidates after first_select: %d\n', Results.num_candidates_after_first_select);
fprintf('  selected overlap: %d/%d\n', numel(overlap_idx), num_load);
fprintf('  0.01-only: %d, 0.6-only: %d\n', numel(only_001), numel(only_06));
fprintf('  online whole pos RMSE: dt0.01 %.3f m, dt0.6 %.3f m\n', ...
    online_001.pos_rmse_whole, online_06.pos_rmse_whole);
fprintf('  online whole vel RMSE: dt0.01 %.3f m/s, dt0.6 %.3f m/s\n', ...
    online_001.vel_rmse_whole, online_06.vel_rmse_whole);
fprintf('Saved: %s\n', mat_file);
fprintf('Saved: %s\n', md_file);

function traj = build_traj_params(t_total, target_pos, sigma)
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
end

function [true_p_all, true_v_all, f_n_all, true_R_all, true_omega_all, true_q_all] = ...
    build_truth(time_vector, traj, gravity, dt_imu)
N = numel(time_vector);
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
    R_next = true_R_all(:, :, k+1);
    delta_R = R_curr' * R_next;
    theta = acos(max(min((trace(delta_R) - 1) / 2, 1), -1));
    if theta > 1e-8
        skew_u = (delta_R - delta_R') / (2 * sin(theta));
        omega_vec = [skew_u(3,2); skew_u(1,3); skew_u(2,1)];
        true_omega_all(:, k) = omega_vec * (theta / dt_imu);
    else
        true_omega_all(:, k) = zeros(3, 1);
    end
    v_curr = true_v_all(:, k);
    v_next = true_v_all(:, k+1);
    f_n_all(:, k) = (v_next - v_curr) / dt_imu - gravity;
end
end

function [landmarks, landmark_std, sar_range_std, sar_doppler_std, lambda, ...
    radar_max_range, radar_look_angle, radar_beam_width] = build_landmarks_and_sensor(target_pos)
num_landmarks = 2000;
grid_size = 1500;
nx = 40;
ny = 50;
[X_idx, Y_idx] = meshgrid(1:nx, 1:ny);
x_coords = (X_idx(:)' - nx/2 - 0.5) * grid_size;
y_coords = (Y_idx(:)' - ny/2 - 0.5) * grid_size;
landmarks = repmat(target_pos, 1, num_landmarks) + ...
    [x_coords; y_coords; zeros(1, num_landmarks)];
landmark_std = 8;
sar_range_std = 3;
sar_doppler_std = 20;
lambda = 0.03;
radar_max_range = 40000;
radar_look_angle = 45 * pi / 180;
radar_beam_width = 30 * pi / 180;
end

function F = make_pv_transition(dt)
F = [eye(3), dt * eye(3); zeros(3, 3), eye(3)];
end

function idx = landmark_indices(selected_landmarks, all_landmarks)
[tf, loc] = ismember(selected_landmarks', all_landmarks', 'rows');
if any(~tf)
    error('Selected landmark coordinates were not found in the candidate set.');
end
idx = sort(loc(:)');
end

function Eval = evaluate_loaded_set(P_ini, landmarks, loaded_idx, valid_indices, ...
    true_p_list, true_v_list, landmark_std, sigma_R, sigma_fd, lambda, F, Q)
K = size(true_p_list, 2);
P = P_ini;
trace_pos = nan(1, K);
trace_pv = nan(1, K);
used = zeros(1, K);
loaded_mask = false(1, size(landmarks, 2));
loaded_mask(loaded_idx) = true;
for k = 1:K
    P = F * P * F' + Q;
    valid_k = valid_indices{k};
    valid_k = valid_k(loaded_mask(valid_k));
    best_gain = 0;
    best_J = [];
    for i = 1:numel(valid_k)
        J = calculate_fisher(true_p_list(:, k), true_v_list(:, k), landmarks(:, valid_k(i)), ...
            landmark_std, sigma_R, sigma_fd, lambda);
        gain = det(eye(6) + P * J);
        if gain > best_gain
            best_gain = gain;
            best_J = J;
        end
    end
    if ~isempty(best_J)
        P = inv(inv(P) + best_J);
        used(k) = 1;
    end
    trace_pos(k) = trace(P(1:3, 1:3));
    trace_pv(k) = trace(P);
end
Eval = struct();
Eval.used_frames = sum(used);
Eval.total_frames = K;
Eval.coverage_fraction = sum(used) / max(K, 1);
Eval.mean_pos_trace = mean(trace_pos, 'omitnan');
Eval.final_pos_trace = trace_pos(end);
Eval.mean_pv_trace = mean(trace_pv, 'omitnan');
Eval.final_pv_trace = trace_pv(end);
Eval.trace_pos = trace_pos;
Eval.trace_pv = trace_pv;
Eval.used = used;
end

function Online = run_online_mc(landmarks, num_runs, time_vector, update_ratio, ...
    true_p_all, true_v_all, f_n_all, true_R_all, true_omega_all, true_q_all, ...
    gravity, dt_imu, Q_noise, landmark_std, sar_range_std, sar_doppler_std, ...
    lambda, radar_max_range, radar_look_angle, radar_beam_width, seed_base)
N = numel(time_vector);
mc_err_p = zeros(3, N, num_runs);
mc_err_v = zeros(3, N, num_runs);
selected_count = zeros(1, num_runs);
skip_count = zeros(1, num_runs);
diverged = false(1, num_runs);

for run = 1:num_runs
    rng(seed_base + run, 'twister');
    true_ba = [0.05; -0.02; 0.03];
    true_bg = [0.001; -0.002; 0.0015];
    nom_p = true_p_all(:, 1) + rand(3, 1) * 1154;
    nom_v = true_v_all(:, 1) + rand(3, 1) * 1.5;
    init_att_err = randn(3, 1) * (1 * pi / 180);
    nom_R = expm(skew_matrix(init_att_err)) * true_R_all(:, :, 1);
    nom_q = rotm2quat(nom_R)';
    nom_ba = zeros(3, 1);
    nom_bg = zeros(3, 1);
    X = zeros(15, 1);
    P = diag([1500*ones(1,3), 1.5*ones(1,3), (1*pi/180)*ones(1,3), ...
        (0.1*pi/180/3600)*ones(1,3), (1e-3)*ones(1,3)].^2);
    mc_err_p(:, 1, run) = nom_p - true_p_all(:, 1);
    mc_err_v(:, 1, run) = nom_v - true_v_all(:, 1);

    for k = 2:N
        f_b_true = true_R_all(:, :, k-1)' * f_n_all(:, k-1);
        omega_b_true = true_omega_all(:, k-1);
        imu_acc_m = f_b_true + true_ba;
        imu_gyr_m = omega_b_true + true_bg;
        f_b_hat = imu_acc_m - nom_ba;
        omega_b_hat = imu_gyr_m - nom_bg;
        f_n_hat = nom_R * f_b_hat;
        nom_v_new = nom_v + (f_n_hat + gravity) * dt_imu;
        nom_p_new = nom_p + nom_v * dt_imu + 0.5 * (f_n_hat + gravity) * dt_imu^2;
        Omega = quat_omega(omega_b_hat);
        nom_q_new = (eye(4) + 0.5 * Omega * dt_imu) * nom_q;
        nom_q_new = nom_q_new / norm(nom_q_new);
        nom_R_new = quat2rotm(nom_q_new);
        nom_p = nom_p_new;
        nom_v = nom_v_new;
        nom_q = nom_q_new;
        nom_R = nom_R_new;
        [X_pred, P_pred] = eskf_predict(X, P, f_n_hat, nom_R, omega_b_hat, dt_imu, Q_noise);

        if mod(k-1, update_ratio) == 0
            best_idx = select_optimal_landmark_sar(nom_p, nom_v, true_p_all(:, k), true_v_all(:, k), ...
                P_pred, landmarks, landmark_std, sar_range_std, sar_doppler_std, lambda, ...
                radar_max_range, radar_look_angle, radar_beam_width);
            if best_idx > 0
                selected_count(run) = selected_count(run) + 1;
                [X_update, P] = ieskf_update_sar(X_pred, P_pred, best_idx, landmarks, landmark_std, ...
                    sar_range_std, sar_doppler_std, lambda, true_p_all(:, k), true_v_all(:, k), ...
                    nom_p, nom_v);
                nom_p = nom_p + X_update(1:3);
                nom_v = nom_v + X_update(4:6);
                nom_R = expm(skew_matrix(X_update(7:9))) * nom_R;
                nom_q = rotm2quat(nom_R)';
                nom_q = nom_q / norm(nom_q);
                nom_bg = nom_bg + X_update(10:12);
                nom_ba = nom_ba + X_update(13:15);
                X = zeros(15, 1);
            else
                skip_count(run) = skip_count(run) + 1;
                X = X_pred;
                P = P_pred;
            end
        else
            X = X_pred;
            P = P_pred;
        end

        mc_err_p(:, k, run) = nom_p - true_p_all(:, k);
        mc_err_v(:, k, run) = nom_v - true_v_all(:, k);
        if any(~isfinite(nom_p)) || any(~isfinite(nom_v)) || norm(nom_p - true_p_all(:, k)) > 1e6
            diverged(run) = true;
            mc_err_p(:, k:end, run) = nan;
            mc_err_v(:, k:end, run) = nan;
            break;
        end
    end
    fprintf('  run %d/%d finished, updates=%d, skips=%d, diverged=%d.\n', ...
        run, num_runs, selected_count(run), skip_count(run), diverged(run));
end

pos_norm_sq = squeeze(sum(mc_err_p.^2, 1));
vel_norm_sq = squeeze(sum(mc_err_v.^2, 1));
Online = struct();
Online.valid_runs = sum(~diverged);
Online.diverged_runs = sum(diverged);
Online.selected_count = selected_count;
Online.skip_count = skip_count;
Online.pos_rmse_curve = sqrt(mean(pos_norm_sq, 2, 'omitnan'))';
Online.vel_rmse_curve = sqrt(mean(vel_norm_sq, 2, 'omitnan'))';
Online.pos_rmse_whole = sqrt(mean(pos_norm_sq(:), 'omitnan'));
Online.vel_rmse_whole = sqrt(mean(vel_norm_sq(:), 'omitnan'));
Online.final_pos_rmse = Online.pos_rmse_curve(end);
Online.final_vel_rmse = Online.vel_rmse_curve(end);
Online.mean_updates = mean(selected_count);
Online.mean_skips = mean(skip_count);
end

function write_summary(md_file, Results)
fid = fopen(md_file, 'w');
if fid < 0
    error('Cannot write summary file: %s', md_file);
end
cleanup = onCleanup(@() fclose(fid));
fprintf(fid, '# Offline Matching Interval Comparison\n\n');
fprintf(fid, '- Created: %s\n', Results.created_at);
fprintf(fid, '- Monte Carlo runs: %d\n', Results.num_runs);
fprintf(fid, '- Loaded matching areas: %d\n', Results.num_load);
fprintf(fid, '- Candidates after `first_select`: %d\n\n', Results.num_candidates_after_first_select);
fprintf(fid, '## Selected Set Difference\n\n');
fprintf(fid, '| Item | Value |\n|---|---:|\n');
fprintf(fid, '| overlap | %d / %d |\n', numel(Results.overlap_idx), Results.num_load);
fprintf(fid, '| only dt=0.01s | %d |\n', numel(Results.only_001));
fprintf(fid, '| only dt=0.6s | %d |\n', numel(Results.only_06));
fprintf(fid, '| selection time dt=0.01s | %.2f s |\n', Results.time_select_001);
fprintf(fid, '| selection time dt=0.6s | %.2f s |\n\n', Results.time_select_06);

fprintf(fid, '## Offline Evaluation\n\n');
fprintf(fid, '| Selected set | Evaluation F | coverage | mean pos trace | final pos trace | mean p/v trace | final p/v trace |\n');
fprintf(fid, '|---|---|---:|---:|---:|---:|---:|\n');
write_eval_row(fid, 'dt=0.01s', '0.01s', Results.eval_001_on_001);
write_eval_row(fid, 'dt=0.01s', '0.6s', Results.eval_06_on_001);
write_eval_row(fid, 'dt=0.6s', '0.01s', Results.eval_001_on_06);
write_eval_row(fid, 'dt=0.6s', '0.6s', Results.eval_06_on_06);

fprintf(fid, '\n## Online MC RMSE\n\n');
fprintf(fid, '| Selected set | valid runs | mean updates | mean skips | whole pos RMSE/m | final pos RMSE/m | whole vel RMSE/(m/s) | final vel RMSE/(m/s) |\n');
fprintf(fid, '|---|---:|---:|---:|---:|---:|---:|---:|\n');
write_online_row(fid, 'dt=0.01s', Results.online_001);
write_online_row(fid, 'dt=0.6s', Results.online_06);
end

function write_eval_row(fid, selected_name, eval_name, Eval)
fprintf(fid, '| %s | %s | %.3f | %.6g | %.6g | %.6g | %.6g |\n', ...
    selected_name, eval_name, Eval.coverage_fraction, Eval.mean_pos_trace, ...
    Eval.final_pos_trace, Eval.mean_pv_trace, Eval.final_pv_trace);
end

function write_online_row(fid, selected_name, Online)
fprintf(fid, '| %s | %d | %.1f | %.1f | %.6g | %.6g | %.6g | %.6g |\n', ...
    selected_name, Online.valid_runs, Online.mean_updates, Online.mean_skips, ...
    Online.pos_rmse_whole, Online.final_pos_rmse, ...
    Online.vel_rmse_whole, Online.final_vel_rmse);
end
