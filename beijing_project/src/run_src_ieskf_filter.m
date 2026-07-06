function [Estimates, Diag] = run_src_ieskf_filter(Scene, FilterCfg)
% RUN_SRC_IESKF_FILTER Run the original src 15D IESKF on a shared Scene.

setup_src_filter_suite_paths();
N = Scene.N;
time_vector = Scene.time_vector;
gravity = Scene.config.sim.gravity;
Q_noise = Scene.config.noise.Q_noise;
dt_imu = Scene.config.sim.dt_imu;

nom_p = Scene.init.nom_p;
nom_v = Scene.init.nom_v;
nom_R = Scene.init.nom_R;
nom_q = Scene.init.nom_q;
nom_ba = Scene.init.nom_ba;
nom_bg = Scene.init.nom_bg;
X = Scene.init.X0;
P = Scene.init.P0;

pos_est_history = zeros(3, N);
vel_est_history = zeros(3, N);
pos_std_history = zeros(3, N);
P_history = zeros(15, 15, N);
Diag = init_diag(N, Scene);

pos_est_history(:, 1) = nom_p;
vel_est_history(:, 1) = nom_v;
pos_std_history(:, 1) = sqrt(diag(P(1:3, 1:3)));
P_history(:, :, 1) = P;

for k = 2:N
    imu_acc_m = Scene.imu_stream.acc_meas(:, k - 1);
    imu_gyr_m = Scene.imu_stream.gyr_meas(:, k - 1);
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

    if Scene.sar_frame_mask(k)
        best_idx = resolve_fixed_or_select(Scene, FilterCfg, k, nom_p, nom_v, P_pred);
        Diag.selected_landmark_history(k) = best_idx;
        if best_idx > 0
            [Z_meas, MeasMeta] = simulate_sar_measurement(Scene, k, best_idx);
            [X_update, P, UpdateDiag] = ieskf_update_sar_from_measurement( ...
                P_pred, best_idx, Scene.landmark_map.centers, ...
                Scene.landmark_map.landmark_std, Scene.measurement.sigma_R, ...
                Scene.measurement.sigma_fd, Scene.measurement.lambda, ...
                Z_meas, nom_p, nom_v);
            nom_p = nom_p + X_update(1:3);
            nom_v = nom_v + X_update(4:6);
            nom_R = expm(skew_matrix(X_update(7:9))) * nom_R;
            nom_q = rotm2quat(nom_R)';
            nom_q = nom_q / norm(nom_q);
            nom_bg = nom_bg + X_update(10:12);
            nom_ba = nom_ba + X_update(13:15);
            X = zeros(15, 1);
            Diag.measurement_history(:, k) = Z_meas;
            Diag.true_measurement_history(:, k) = MeasMeta.true_measurement;
            Diag.innovation_history(:, k) = UpdateDiag.innovation;
            Diag.R_radar_eq_history(:, :, k) = UpdateDiag.R_radar_eq;
            Diag.iter_count_history(k) = UpdateDiag.iter_count;
        else
            X = X_pred;
            P = P_pred;
        end
    else
        X = X_pred;
        P = P_pred;
    end

    pos_est_history(:, k) = nom_p;
    vel_est_history(:, k) = nom_v;
    pos_std_history(:, k) = sqrt(max(diag(P(1:3, 1:3)), 0));
    P_history(:, :, k) = P;
end

Estimates = struct();
Estimates.time_vector = time_vector;
Estimates.pos = pos_est_history;
Estimates.vel = vel_est_history;
Estimates.pos_std = pos_std_history;
Estimates.P_history = P_history;
end

function best_idx = resolve_fixed_or_select(Scene, FilterCfg, k, nom_p, nom_v, P_pred)
best_idx = [];
if isfield(FilterCfg, 'fixed_landmark_history') && ~isempty(FilterCfg.fixed_landmark_history)
    fixed_history = FilterCfg.fixed_landmark_history(:);
    if numel(fixed_history) == Scene.N
        best_idx = fixed_history(k);
    elseif numel(fixed_history) == numel(Scene.sar_frame_indices)
        update_idx = Scene.sar_update_id_map(k);
        best_idx = fixed_history(update_idx);
    end
end
if ~isempty(best_idx)
    return;
end
best_idx = select_optimal_landmark_sar(nom_p, nom_v, ...
    Scene.truth.p(:, k), Scene.truth.v(:, k), P_pred, ...
    Scene.landmark_map.centers, Scene.landmark_map.landmark_std, ...
    Scene.measurement.sigma_R, Scene.measurement.sigma_fd, ...
    Scene.measurement.lambda, Scene.measurement.radar_max_range, ...
    Scene.measurement.radar_look_angle, Scene.measurement.radar_beam_width);
end

function Diag = init_diag(N, Scene)
Diag = struct();
Diag.selected_landmark_history = zeros(1, N);
Diag.measurement_history = nan(2, N);
Diag.true_measurement_history = nan(2, N);
Diag.innovation_history = nan(2, N);
Diag.R_radar_eq_history = nan(2, 2, N);
Diag.iter_count_history = zeros(1, N);
Diag.outlier_mask_history = Scene.measurement.outlier_mask_full;
end
