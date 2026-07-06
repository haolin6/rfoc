function [Estimates, Diag] = run_zhu_ins_filter(Scene, FilterCfg)
% RUN_ZHU_INS_FILTER Run one zhu_INS filter on one shared scene.

if isstruct(FilterCfg) && isfield(FilterCfg, 'filter_mode')
    filter_mode = lower(string(FilterCfg.filter_mode));
    rocrckf_modes = ["rocrckf", "rocrckf_eq23", "rocrckf_tuned", ...
        "rocrckf_tuned_logit", "rocrckf_tuned_gated", ...
        "rocrckf_credibility_gated", "ckf", "huber_ckf", ...
        "ckf_gain_gate", "ckf_schmidt_common", "ckf_temporal_dcs", ...
        "ckf_geometry_info_scaling", "ckf_geom_info", "ckf_dcs_geom_info", ...
        "ckf_dual_r_imm", "fixedlag_robust", "rckf", "rckf_eq23"];
    if any(filter_mode == rocrckf_modes)
    [Estimates, Diag] = run_zhu_ins_filter_rocrckf(Scene, FilterCfg);
    return;
    end
end

N = Scene.N;
time_vector = Scene.time_vector;
gravity = Scene.config.sim.gravity;
Q_noise = Scene.config.noise.Q_noise;
dt_imu = Scene.config.sim.dt_imu;
use_truth_att_bias = isfield(FilterCfg, 'use_truth_att_bias') && logical(FilterCfg.use_truth_att_bias);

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
X_history = zeros(15, N);
P_history = zeros(15, 15, N);

Diag = init_filter_diag(N, Scene);
vb_state = struct();

pos_est_history(:, 1) = nom_p;
vel_est_history(:, 1) = nom_v;
pos_std_history(:, 1) = sqrt(diag(P(1:3, 1:3)));
X_history(:, 1) = X;
P_history(:, :, 1) = P;

for k = 2:N
    imu_acc_m = Scene.imu_stream.acc_meas(:, k - 1);
    imu_gyr_m = Scene.imu_stream.gyr_meas(:, k - 1);
    oracle_ba = nom_ba;
    oracle_bg = nom_bg;

    if use_truth_att_bias
        oracle_ba = Scene.imu_stream.true_ba_hist(:, k - 1);
        oracle_bg = Scene.imu_stream.true_bg_hist(:, k - 1);
        f_b_hat = imu_acc_m - oracle_ba;
        omega_b_hat = imu_gyr_m - oracle_bg;
        nom_q_new = Scene.truth.q(:, k);
        nom_q_new = nom_q_new / norm(nom_q_new);
        nom_R_new = Scene.truth.R(:, :, k);
    else
        f_b_hat = imu_acc_m - nom_ba;
        omega_b_hat = imu_gyr_m - nom_bg;
        Omega = quat_omega(omega_b_hat);
        nom_q_new = (eye(4) + 0.5 * Omega * dt_imu) * nom_q;
        nom_q_new = nom_q_new / norm(nom_q_new);
        nom_R_new = quat2rotm(nom_q_new);
    end

    f_n_hat = nom_R_new * f_b_hat;
    nom_v_new = nom_v + (f_n_hat + gravity) * dt_imu;
    nom_p_new = nom_p + nom_v * dt_imu + 0.5 * (f_n_hat + gravity) * dt_imu^2;

    nom_p = nom_p_new;
    nom_v = nom_v_new;
    nom_q = nom_q_new;
    nom_R = nom_R_new;
    if use_truth_att_bias
        nom_ba = oracle_ba;
        nom_bg = oracle_bg;
    end

    [X_pred, P_pred] = eskf_predict(X, P, f_n_hat, nom_R, omega_b_hat, dt_imu, Q_noise);

    if Scene.sar_frame_mask(k)
        best_idx = resolve_best_landmark(Scene, FilterCfg, k, nom_p, nom_v, P_pred);
        Diag.selected_landmark_history(k) = best_idx;

        if best_idx > 0
            [Z_meas, MeasMeta] = simulate_sar_measurement(Scene, k, best_idx);
            Diag.measurement_history(:, k) = Z_meas;
            Diag.true_measurement_history(:, k) = MeasMeta.true_measurement;

            switch lower(FilterCfg.filter_mode)
                case 'ieskf'
                    [X_update, P, UpdateDiag] = ieskf_update_sar( ...
                        P_pred, best_idx, Scene.landmark_map.centers, ...
                        Scene.landmark_map.landmark_std, Scene.measurement.sigma_R, ...
                        Scene.measurement.sigma_fd, Scene.measurement.lambda, ...
                        Z_meas, nom_p, nom_v, FilterCfg);
                case 'huber_ieskf'
                    [X_update, P, UpdateDiag] = ieskf_update_sar_huber( ...
                        P_pred, best_idx, Scene.landmark_map.centers, ...
                        Scene.landmark_map.landmark_std, Scene.measurement.sigma_R, ...
                        Scene.measurement.sigma_fd, Scene.measurement.lambda, ...
                        Z_meas, nom_p, nom_v, FilterCfg);
                case 'ieskf_vbst'
                    [X_update, P, vb_state, UpdateDiag] = ieskf_update_sar_vbst( ...
                        P_pred, best_idx, Scene.landmark_map.centers, ...
                        Scene.landmark_map.landmark_std, Scene.measurement.sigma_R, ...
                        Scene.measurement.sigma_fd, Scene.measurement.lambda, ...
                        Z_meas, nom_p, nom_v, vb_state, FilterCfg.vb);
                otherwise
                    error('未知 filter_mode: %s', FilterCfg.filter_mode);
            end

            nom_p = nom_p + X_update(1:3);
            nom_v = nom_v + X_update(4:6);
            if use_truth_att_bias
                nom_R = Scene.truth.R(:, :, k);
                nom_q = Scene.truth.q(:, k);
                nom_q = nom_q / norm(nom_q);
                nom_bg = oracle_bg;
                nom_ba = oracle_ba;
            else
                nom_R = expm(skew_matrix(X_update(7:9))) * nom_R;
                nom_q = rotm2quat(nom_R)';
                nom_q = nom_q / norm(nom_q);
                nom_bg = nom_bg + X_update(10:12);
                nom_ba = nom_ba + X_update(13:15);
            end

            X = zeros(15, 1);
            Diag.R_radar_eq_history(:, :, k) = UpdateDiag.R_radar_eq;
            Diag.R_geom_history(:, :, k) = UpdateDiag.R_geom;
            Diag.lambda_bar_history(k) = UpdateDiag.lambda_bar;
            Diag.iter_count_history(k) = UpdateDiag.iter_count;
            Diag.innovation_history(:, k) = UpdateDiag.innovation;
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
    pos_std_history(:, k) = sqrt(diag(P(1:3, 1:3)));
    X_history(:, k) = X;
    P_history(:, :, k) = P;
end

Estimates = struct();
Estimates.time_vector = time_vector;
Estimates.pos = pos_est_history;
Estimates.vel = vel_est_history;
Estimates.pos_std = pos_std_history;
Estimates.X_history = X_history;
Estimates.P_history = P_history;

end

function best_idx = resolve_best_landmark(Scene, FilterCfg, k, nom_p, nom_v, P_pred)
best_idx = resolve_fixed_landmark(Scene, FilterCfg, k);
if ~isempty(best_idx)
    return;
end

best_idx = select_optimal_landmark_sar(nom_p, nom_v, ...
    Scene.truth.p(:, k), Scene.truth.v(:, k), ...
    P_pred, Scene.landmark_map.centers, Scene.landmark_map.landmark_std, ...
    Scene.measurement.sigma_R, Scene.measurement.sigma_fd, ...
    Scene.measurement.lambda, Scene.measurement.radar_max_range, ...
    Scene.measurement.radar_look_angle, Scene.measurement.radar_beam_width);
end

function best_idx = resolve_fixed_landmark(Scene, FilterCfg, k)
best_idx = [];
if ~isstruct(FilterCfg) || ~isfield(FilterCfg, 'fixed_landmark_history') || isempty(FilterCfg.fixed_landmark_history)
    return;
end

fixed_history = FilterCfg.fixed_landmark_history(:);
if numel(fixed_history) == Scene.N
    best_idx = fixed_history(k);
    return;
end

num_sar = numel(Scene.sar_frame_indices);
if numel(fixed_history) == num_sar
    update_idx = Scene.sar_update_id_map(k);
    if update_idx > 0
        best_idx = fixed_history(update_idx);
    else
        best_idx = 0;
    end
    return;
end

error('fixed_landmark_history 长度必须等于 Scene.N 或 SAR 更新帧数。');
end

function Diag = init_filter_diag(N, Scene)
Diag = struct();
Diag.R_radar_eq_history = nan(2, 2, N);
Diag.R_geom_history = nan(2, 2, N);
Diag.lambda_bar_history = nan(1, N);
Diag.iter_count_history = zeros(1, N);
Diag.innovation_history = nan(2, N);
Diag.selected_landmark_history = zeros(1, N);
Diag.outlier_mask_history = Scene.measurement.outlier_mask_full;
Diag.measurement_history = nan(2, N);
Diag.true_measurement_history = nan(2, N);
end
