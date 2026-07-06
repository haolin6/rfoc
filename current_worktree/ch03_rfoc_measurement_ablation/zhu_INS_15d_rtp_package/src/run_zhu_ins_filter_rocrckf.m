function [Estimates, Diag] = run_zhu_ins_filter_rocrckf(Scene, FilterCfg)
% RUN_ZHU_INS_FILTER_ROCRCKF Migrated ROCRCKF for the current 15D SAR/INS setup.

cfg = merge_rocrckf_cfg(Scene, FilterCfg);
use_gnss_measurement = is_gnss_scene(Scene);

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
P = project_spd(Scene.init.P0, 1e-10);
SigmaPost = cubature_pts_zero(P);

vb_state = struct();
vb_state.t_post = cfg.meas_dim + 1 + cfg.tau;
vb_state.T_post = cfg.tau * cfg.nominal_radar_cov;
vb_state.r_gate_hold_remaining = 0;
vb_state.r_gate_nis_window = [];
vb_state.r_gate_u2_window = zeros(cfg.meas_dim, 0);
vb_state.r_gate_update_count = 0;
vb_state.r_gate_cusum = zeros(cfg.meas_dim, 1);
vb_state.r_gate_baseline_nis = cfg.meas_dim;
vb_state.r_gate_baseline_channel_energy = ones(cfg.meas_dim, 1);
vb_state.r_gate_baseline_count = 0;
vb_state.temporal_dcs = struct('s', 1.0, 's_raw', 1.0, 'scale_ratio', 1.0, ...
    'low_s_run_count', 0, 'update_count', 0);
vb_state.imm_mu = [];
if cfg.use_sar_common
    vb_state.sar_common_state = init_sar_common_error_state(cfg.sar_common, cfg.meas_dim, cfg.state_dim);
end
fixedlag_state = init_fixedlag_window();

pos_est_history = zeros(3, N);
vel_est_history = zeros(3, N);
pos_std_history = zeros(3, N);
R_est_history = zeros(3, 3, N);
q_est_history = zeros(4, N);
ba_est_history = zeros(3, N);
bg_est_history = zeros(3, N);
X_history = zeros(15, N);
P_history = zeros(15, 15, N);
Diag = init_filter_diag_rocrckf(N, Scene);

pos_est_history(:, 1) = nom_p;
vel_est_history(:, 1) = nom_v;
pos_std_history(:, 1) = sqrt(max(diag(P(1:3, 1:3)), 0));
R_est_history(:, :, 1) = nom_R;
q_est_history(:, 1) = nom_q;
ba_est_history(:, 1) = nom_ba;
bg_est_history(:, 1) = nom_bg;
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

    [Phi, Qd] = error_transition_local(f_n_hat, nom_R, dt_imu, Q_noise);
    P_pred = project_spd(Phi * P * Phi' + Qd, 1e-10);
    [SigmaPred, SigmaDynResidual, PredictDiag] = predict_sigma_points_rocrckf(SigmaPost, P, Phi, Qd, P_pred, cfg);
    Diag.rf_predict_resampled_history(k) = PredictDiag.resampled;
    Diag.rf_predict_fallback_history(k) = PredictDiag.fallback;
    Diag.rf_predict_reason_history(k) = PredictDiag.reason_code;
    Diag.rf_predict_p_res_trace_history(k) = PredictDiag.p_res_trace;
    Diag.rf_predict_dyn_cov_relerr_history(k) = PredictDiag.dyn_cov_relerr;
    Diag.rf_predict_cov_relerr_history(k) = PredictDiag.pred_cov_relerr;
    if cfg.use_sar_common && isfield(vb_state, 'sar_common_state')
        vb_state.sar_common_state = predict_sar_common_error_state( ...
            vb_state.sar_common_state, Phi, dt_imu, cfg.sar_common);
    end
    if cfg.use_fixedlag
        fixedlag_state = accumulate_fixedlag_bias_sensitivity(fixedlag_state, nom_R, dt_imu);
    end

    if Scene.sar_frame_mask(k)
        if use_gnss_measurement
            best_idx = 0;
        else
            best_idx = resolve_best_landmark(Scene, FilterCfg, k, nom_p, nom_v, P_pred);
        end
        Diag.selected_landmark_history(k) = best_idx;
        Diag.prior_pos_history(:, k) = nom_p;
        Diag.prior_vel_history(:, k) = nom_v;
        Diag.P_pred_pos_history(:, :, k) = P_pred(1:3, 1:3);
        Diag.P_pred_vel_history(:, :, k) = P_pred(4:6, 4:6);
        Diag.P_pred_att_history(:, :, k) = P_pred(7:9, 7:9);
        Diag.P_pred_bg_history(:, :, k) = P_pred(10:12, 10:12);
        Diag.P_pred_ba_history(:, :, k) = P_pred(13:15, 13:15);
        Diag.P_pred_history(:, :, k) = P_pred;

        if use_gnss_measurement
            update_idx = Scene.sar_update_id_map(k);
            if isfield(Scene.measurement, 'outage_mask_update') && ...
                    Scene.measurement.outage_mask_update(update_idx)
                P = P_pred;
                SigmaPost = center_sigma_points(SigmaPred);
            else
                [Z_meas, MeasMeta] = simulate_gnss_measurement(Scene, k);
                Diag.measurement_history(:, k) = Z_meas;
                Diag.true_measurement_history(:, k) = MeasMeta.true_measurement;
                meas_scale = 1.0;
                if cfg.use_known_sigma_scale
                    meas_scale = Scene.measurement.sigma_scale_per_update(update_idx)^2;
                end

                [X_update, P_post, SigmaPost, vb_state, UpdateDiag] = rocrckf_measurement_update_gnss( ...
                    SigmaPred, SigmaDynResidual, P_pred, Z_meas, nom_p, nom_v, vb_state, cfg, meas_scale, Qd);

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

                P = P_post;
                Diag.R_radar_eq_history(:, :, k) = UpdateDiag.R_radar_eq;
                Diag.R_geom_history(:, :, k) = UpdateDiag.R_geom;
                Diag.R_used_history(:, :, k) = UpdateDiag.R_used;
                Diag.Z_pred_history(:, k) = UpdateDiag.Z_pred;
                Diag.Pzz_prior_history(:, :, k) = UpdateDiag.Pzz_prior;
                Diag.Pxz_history(:, :, k) = UpdateDiag.Pxz;
                Diag.P_kalman_post_history(:, :, k) = UpdateDiag.P_kalman_post;
                Diag.lambda_bar_history(k) = UpdateDiag.lambda_bar;
                Diag.iter_count_history(k) = UpdateDiag.iter_count;
                Diag.innovation_history(:, k) = UpdateDiag.innovation;
                if isfield(UpdateDiag, 'K') && isequal(size(UpdateDiag.K), [cfg.state_dim, cfg.meas_dim])
                    Diag.K_history(:, :, k) = UpdateDiag.K;
                end
                Diag.y_inlier_history(k) = UpdateDiag.y_inlier;
                Diag.lambda_outlier_history(k) = UpdateDiag.lambda_outlier;
                Diag.trace_b_history(k) = UpdateDiag.trace_b;
                Diag.trace_pzz_post_history(k) = UpdateDiag.trace_pzz_post;
                Diag.trace_s_history(k) = UpdateDiag.trace_s;
                Diag.maha_history(k) = UpdateDiag.maha;
                Diag.radar_scale_ratio_history(k) = UpdateDiag.radar_scale_ratio;
                Diag.rf_post_cov_relerr_history(k) = UpdateDiag.rf_post_cov_relerr;
                Diag.rf_post_target_trace_history(k) = UpdateDiag.rf_post_target_trace;
                Diag.rf_post_denominator_trace_history(k) = UpdateDiag.rf_post_denominator_trace;
                Diag.rf_post_used_oc_history(k) = UpdateDiag.rf_post_used_oc;
                if isfield(UpdateDiag, 'obs_weights') && numel(UpdateDiag.obs_weights) == cfg.state_dim
                    Diag.obs_weights_history(:, k) = UpdateDiag.obs_weights(:);
                end
                Diag = attach_mechanism_diag_history(Diag, UpdateDiag, k);
                if isfield(UpdateDiag, 'r_gate_active')
                    Diag.r_gate_active_history(k) = UpdateDiag.r_gate_active;
                    Diag.r_gate_nis_history(k) = UpdateDiag.r_gate_nis;
                    Diag.r_gate_max_u_history(k) = UpdateDiag.r_gate_max_u;
                    if isfield(UpdateDiag, 'r_gate_window_nis')
                        Diag.r_gate_window_nis_history(k) = UpdateDiag.r_gate_window_nis;
                        Diag.r_gate_window_max_channel_energy_history(k) = UpdateDiag.r_gate_window_max_channel_energy;
                        Diag.r_gate_persist_count_history(k) = UpdateDiag.r_gate_persist_count;
                        if isfield(UpdateDiag, 'r_gate_channel_active') && ...
                                numel(UpdateDiag.r_gate_channel_active) == cfg.meas_dim
                            Diag.r_gate_channel_active_history(:, k) = UpdateDiag.r_gate_channel_active(:);
                            Diag.r_gate_channel_energy_history(:, k) = UpdateDiag.r_gate_channel_energy(:);
                            Diag.r_gate_channel_relative_ratio_history(:, k) = UpdateDiag.r_gate_channel_relative_ratio(:);
                            Diag.r_gate_channel_glr_history(:, k) = UpdateDiag.r_gate_channel_glr(:);
                            Diag.r_gate_channel_cusum_history(:, k) = UpdateDiag.r_gate_channel_cusum(:);
                        end
                        if isfield(UpdateDiag, 'r_gate_relative_nis_ratio')
                            Diag.r_gate_relative_nis_ratio_history(k) = UpdateDiag.r_gate_relative_nis_ratio;
                            Diag.r_gate_relative_channel_ratio_history(k) = UpdateDiag.r_gate_relative_channel_ratio;
                        end
                    end
                end
                if isfield(UpdateDiag, 'robust_weights')
                    Diag.robust_weights_history(:, k) = UpdateDiag.robust_weights;
                end
                if isfield(UpdateDiag, 'standardized_innovation')
                    Diag.standardized_innovation_history(:, k) = UpdateDiag.standardized_innovation;
                end
                Diag = attach_s5s6_diag_history(Diag, UpdateDiag, k);
                Diag = attach_sar_common_diag_history(Diag, UpdateDiag, k);
            end
        elseif best_idx > 0
            [Z_meas, MeasMeta] = simulate_sar_measurement(Scene, k, best_idx);
            Diag.measurement_history(:, k) = Z_meas;
            Diag.true_measurement_history(:, k) = MeasMeta.true_measurement;
            radar_scale = 1.0;
            if cfg.use_known_sigma_scale
                update_idx = Scene.sar_update_id_map(k);
                radar_scale = known_sigma_channel_scale( ...
                    Scene.measurement.sigma_scale_per_update(update_idx)^2, cfg);
            end

            [X_update, P_post, SigmaPost, vb_state, UpdateDiag] = rocrckf_measurement_update( ...
                SigmaPred, SigmaDynResidual, P_pred, best_idx, Scene.landmark_map.centers, ...
                Scene.landmark_map.landmark_std, Scene.measurement.sigma_R, ...
                Scene.measurement.sigma_fd, Scene.measurement.lambda, ...
                Z_meas, nom_p, nom_v, vb_state, cfg, radar_scale, Qd);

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

            P = P_post;
            Diag.R_radar_eq_history(:, :, k) = UpdateDiag.R_radar_eq;
            Diag.R_geom_history(:, :, k) = UpdateDiag.R_geom;
            Diag.R_used_history(:, :, k) = UpdateDiag.R_used;
            Diag.Z_pred_history(:, k) = UpdateDiag.Z_pred;
            Diag.Pzz_prior_history(:, :, k) = UpdateDiag.Pzz_prior;
            Diag.Pxz_history(:, :, k) = UpdateDiag.Pxz;
            Diag.P_kalman_post_history(:, :, k) = UpdateDiag.P_kalman_post;
            Diag.lambda_bar_history(k) = UpdateDiag.lambda_bar;
            Diag.iter_count_history(k) = UpdateDiag.iter_count;
            Diag.innovation_history(:, k) = UpdateDiag.innovation;
            if isfield(UpdateDiag, 'K') && isequal(size(UpdateDiag.K), [cfg.state_dim, cfg.meas_dim])
                Diag.K_history(:, :, k) = UpdateDiag.K;
            end
            Diag.y_inlier_history(k) = UpdateDiag.y_inlier;
            Diag.lambda_outlier_history(k) = UpdateDiag.lambda_outlier;
            Diag.trace_b_history(k) = UpdateDiag.trace_b;
            Diag.trace_pzz_post_history(k) = UpdateDiag.trace_pzz_post;
            Diag.trace_s_history(k) = UpdateDiag.trace_s;
            Diag.maha_history(k) = UpdateDiag.maha;
            Diag.radar_scale_ratio_history(k) = UpdateDiag.radar_scale_ratio;
            Diag.rf_post_cov_relerr_history(k) = UpdateDiag.rf_post_cov_relerr;
            Diag.rf_post_target_trace_history(k) = UpdateDiag.rf_post_target_trace;
            Diag.rf_post_denominator_trace_history(k) = UpdateDiag.rf_post_denominator_trace;
            Diag.rf_post_used_oc_history(k) = UpdateDiag.rf_post_used_oc;
            if isfield(UpdateDiag, 'obs_weights') && numel(UpdateDiag.obs_weights) == cfg.state_dim
                Diag.obs_weights_history(:, k) = UpdateDiag.obs_weights(:);
            end
            Diag = attach_mechanism_diag_history(Diag, UpdateDiag, k);
            if isfield(UpdateDiag, 'r_gate_active')
                Diag.r_gate_active_history(k) = UpdateDiag.r_gate_active;
                Diag.r_gate_nis_history(k) = UpdateDiag.r_gate_nis;
                Diag.r_gate_max_u_history(k) = UpdateDiag.r_gate_max_u;
                if isfield(UpdateDiag, 'r_gate_window_nis')
                    Diag.r_gate_window_nis_history(k) = UpdateDiag.r_gate_window_nis;
                    Diag.r_gate_window_max_channel_energy_history(k) = UpdateDiag.r_gate_window_max_channel_energy;
                    Diag.r_gate_persist_count_history(k) = UpdateDiag.r_gate_persist_count;
                    if isfield(UpdateDiag, 'r_gate_channel_active') && ...
                            numel(UpdateDiag.r_gate_channel_active) == cfg.meas_dim
                        Diag.r_gate_channel_active_history(:, k) = UpdateDiag.r_gate_channel_active(:);
                        Diag.r_gate_channel_energy_history(:, k) = UpdateDiag.r_gate_channel_energy(:);
                        Diag.r_gate_channel_relative_ratio_history(:, k) = UpdateDiag.r_gate_channel_relative_ratio(:);
                        Diag.r_gate_channel_glr_history(:, k) = UpdateDiag.r_gate_channel_glr(:);
                        Diag.r_gate_channel_cusum_history(:, k) = UpdateDiag.r_gate_channel_cusum(:);
                    end
                    if isfield(UpdateDiag, 'r_gate_relative_nis_ratio')
                        Diag.r_gate_relative_nis_ratio_history(k) = UpdateDiag.r_gate_relative_nis_ratio;
                        Diag.r_gate_relative_channel_ratio_history(k) = UpdateDiag.r_gate_relative_channel_ratio;
                    end
                end
            end
            if isfield(UpdateDiag, 'robust_weights')
                Diag.robust_weights_history(:, k) = UpdateDiag.robust_weights;
            end
            if isfield(UpdateDiag, 'standardized_innovation')
                Diag.standardized_innovation_history(:, k) = UpdateDiag.standardized_innovation;
            end
            Diag = attach_s5s6_diag_history(Diag, UpdateDiag, k);
            Diag = attach_sar_common_diag_history(Diag, UpdateDiag, k);
                if cfg.use_fixedlag
                    [fixedlag_state, FLCorrection, FLDiag] = update_fixedlag_window_and_feedback( ...
                        fixedlag_state, Scene, cfg, k, best_idx, Z_meas, nom_p, nom_v, nom_R, ...
                        UpdateDiag.innovation);
                if FLCorrection.active
                    nom_p = nom_p + FLCorrection.dp;
                    nom_v = nom_v + FLCorrection.dv;
                    nom_ba = nom_ba + FLCorrection.dba;
                    fixedlag_state.pos(:, end) = nom_p;
                    fixedlag_state.vel(:, end) = nom_v;
                end
                Diag.fixedlag_active_history(k) = FLCorrection.active;
                Diag.fixedlag_window_length_history(k) = FLDiag.window_length;
                Diag.fixedlag_pos_correction_norm_history(k) = norm(FLCorrection.dp);
                Diag.fixedlag_vel_correction_norm_history(k) = norm(FLCorrection.dv);
                Diag.fixedlag_ba_correction_norm_history(k) = norm(FLCorrection.dba);
                    Diag.fixedlag_range_switch_history(k) = FLDiag.range_switch;
                    Diag.fixedlag_doppler_switch_history(k) = FLDiag.doppler_switch;
                    Diag.fixedlag_mean_switch_history(k) = FLDiag.mean_switch;
                    Diag.fixedlag_feedback_scale_history(k) = FLDiag.feedback_scale;
                    Diag.fixedlag_iter_count_history(k) = FLDiag.iter_count;
                    Diag.fixedlag_cost_history(k) = FLDiag.cost;
                end
        else
            P = P_pred;
            SigmaPost = center_sigma_points(SigmaPred);
        end
    else
        P = P_pred;
        SigmaPost = center_sigma_points(SigmaPred);
    end

    pos_est_history(:, k) = nom_p;
    vel_est_history(:, k) = nom_v;
    pos_std_history(:, k) = sqrt(max(diag(P(1:3, 1:3)), 0));
    R_est_history(:, :, k) = nom_R;
    q_est_history(:, k) = nom_q;
    ba_est_history(:, k) = nom_ba;
    bg_est_history(:, k) = nom_bg;
    P_history(:, :, k) = P;
end

Estimates = struct();
Estimates.time_vector = time_vector;
Estimates.pos = pos_est_history;
Estimates.vel = vel_est_history;
Estimates.pos_std = pos_std_history;
Estimates.R = R_est_history;
Estimates.q = q_est_history;
Estimates.ba = ba_est_history;
Estimates.bg = bg_est_history;
Estimates.X_history = X_history;
Estimates.P_history = P_history;

if isfield(cfg, 'use_output_smoother') && cfg.use_output_smoother
    Estimates = apply_polynomial_output_smoother(Estimates, time_vector, cfg.output_smoother);
end
end

function Estimates = apply_polynomial_output_smoother(Estimates, time_vector, smoother_cfg)
if ~isfield(smoother_cfg, 'enable') || ~logical(smoother_cfg.enable)
    return;
end
window_seconds = max(get_cfg_value(smoother_cfg, 'window_seconds', 1.2), 0);
if window_seconds <= 0
    return;
end
poly_degree = max(0, round(get_cfg_value(smoother_cfg, 'poly_degree', 2)));
start_time = get_cfg_value(smoother_cfg, 'start_time', time_vector(1));
time_vector = time_vector(:)';
dt = median(diff(time_vector));
half_window = max(1, round(0.5 * window_seconds / max(dt, eps)));
active_mask = time_vector >= start_time;

Estimates.pos(:, active_mask) = smooth_state_series(Estimates.pos, time_vector, half_window, poly_degree, active_mask);
if ~isfield(smoother_cfg, 'smooth_velocity') || logical(smoother_cfg.smooth_velocity)
    Estimates.vel(:, active_mask) = smooth_state_series(Estimates.vel, time_vector, half_window, poly_degree, active_mask);
end
end

function smoothed_active = smooth_state_series(series, time_vector, half_window, poly_degree, active_mask)
n = numel(time_vector);
idx_active = find(active_mask);
smoothed_active = series(:, active_mask);
for out_idx = 1:numel(idx_active)
    k = idx_active(out_idx);
    left = max(1, k - half_window);
    right = min(n, k + half_window);
    idx = left:right;
    t_rel = time_vector(idx) - time_vector(k);
    degree = min(poly_degree, numel(idx) - 1);
    A = zeros(numel(idx), degree + 1);
    for p = 0:degree
        A(:, p + 1) = t_rel(:) .^ p;
    end
    for dim = 1:size(series, 1)
        coeff = A \ series(dim, idx)';
        smoothed_active(dim, out_idx) = coeff(1);
    end
end
end

function cfg = merge_rocrckf_cfg(Scene, FilterCfg)
cfg = FilterCfg.rocrckf;
cfg.state_dim = 15;
cfg.meas_dim = Scene.measurement.dim;
cfg.sar_measurement_model = 'range_doppler';
if isfield(Scene.measurement, 'sar_measurement_model') && ~isempty(Scene.measurement.sar_measurement_model)
    cfg.sar_measurement_model = lower(char(string(Scene.measurement.sar_measurement_model)));
end
cfg.filter_variant = lower(string(FilterCfg.filter_mode));
cfg.use_fixedlag = false;
if isfield(FilterCfg, 'fixedlag')
    cfg.fixedlag = FilterCfg.fixedlag;
else
    cfg.fixedlag = struct();
end
ckf_like_modes = ["ckf", "ckf_3sigma_skip", "huber_ckf", "ckf_gain_gate", "ckf_schmidt_common", ...
    "ckf_temporal_dcs", "ckf_geometry_info_scaling", "ckf_geom_info", ...
    "ckf_dcs_geom_info", "ckf_dual_r_imm", "huber_rckf", "studentt_ckf", ...
    "studentt_rckf", "rckf", "fixedlag_robust", "ckf_output_smoother", ...
    "block_huber_rfoc", "block_huber_ckf", "md_scale_ckf", ...
    "beta_bernoulli_ckf", "mcc_ckf", "mcc_rfoc_ckf"];
if ismember(cfg.filter_variant, ckf_like_modes) && isfield(FilterCfg, 'ckf')
    if isfield(FilterCfg.ckf, 'geom_scale') && isfinite(FilterCfg.ckf.geom_scale)
        cfg.geom_scale = FilterCfg.ckf.geom_scale;
    end
    if isfield(FilterCfg.ckf, 'radar_nominal_scale') && isfinite(FilterCfg.ckf.radar_nominal_scale)
        cfg.radar_nominal_scale = FilterCfg.ckf.radar_nominal_scale;
    end
    if isfield(FilterCfg.ckf, 'use_known_sigma_scale')
        cfg.use_known_sigma_scale = logical(FilterCfg.ckf.use_known_sigma_scale);
    else
        cfg.use_known_sigma_scale = false;
    end
    cfg.known_sigma_channel_mask = true(cfg.meas_dim, 1);
    if isfield(FilterCfg.ckf, 'known_sigma_channel_mask') && ...
            ~isempty(FilterCfg.ckf.known_sigma_channel_mask)
        cfg.known_sigma_channel_mask = logical(FilterCfg.ckf.known_sigma_channel_mask(:));
        if numel(cfg.known_sigma_channel_mask) ~= cfg.meas_dim
            error('run_zhu_ins_filter_rocrckf:InvalidKnownSigmaMask', ...
                'known_sigma_channel_mask must contain %d entries.', cfg.meas_dim);
        end
    end
    cfg.known_sigma_cov_scale_override = NaN;
    if isfield(FilterCfg.ckf, 'known_sigma_cov_scale_override') && ...
            isfinite(FilterCfg.ckf.known_sigma_cov_scale_override)
        cfg.known_sigma_cov_scale_override = max(real(FilterCfg.ckf.known_sigma_cov_scale_override), 1.0);
    end
else
    cfg.use_known_sigma_scale = false;
end
if ~isfield(cfg, 'geom_scale') || ~isfinite(cfg.geom_scale)
    cfg.geom_scale = cfg.nominal_scale;
end
if ~isfield(cfg, 'radar_nominal_scale') || ~isfinite(cfg.radar_nominal_scale)
    cfg.radar_nominal_scale = cfg.nominal_scale;
end
cfg.nominal_radar_cov = cfg.radar_nominal_scale * Scene.measurement.nominal_cov;
if ~isfield(cfg, 'obs_weight_mode') || isempty(cfg.obs_weight_mode)
    cfg.obs_weight_mode = 'fixed';
else
    cfg.obs_weight_mode = char(string(cfg.obs_weight_mode));
end
if ~isfield(cfg, 'obs_geometry_max_weight') || ~isfinite(cfg.obs_geometry_max_weight)
    cfg.obs_geometry_max_weight = 1.0;
end
if ~isfield(cfg, 'use_ckf_oc_like_compensation')
    cfg.use_ckf_oc_like_compensation = false;
end
if ~isfield(cfg, 'post_reconstruct_denominator_mode') || isempty(cfg.post_reconstruct_denominator_mode)
    cfg.post_reconstruct_denominator_mode = 'theory_split';
else
    cfg.post_reconstruct_denominator_mode = char(string(cfg.post_reconstruct_denominator_mode));
end
if isfield(cfg, 'obs_weights') && ~isempty(cfg.obs_weights)
    cfg.obs_weights = cfg.obs_weights(:);
    if numel(cfg.obs_weights) ~= cfg.state_dim
        error('run_zhu_ins_filter_rocrckf:InvalidObsWeights', ...
            'obs_weights must contain %d entries.', cfg.state_dim);
    end
else
    cfg.obs_weights = [cfg.obsv_posvel_weight * ones(6, 1); zeros(9, 1)];
end
cfg.eq23_covariance_split = false;
cfg.use_vb_outlier = true;
cfg.use_huber = false;
cfg.use_gain_gate = false;
cfg.use_temporal_dcs = false;
cfg.use_geometry_info_scaling = false;
cfg.use_sar_common = false;
cfg.huber = FilterCfg.huber;
cfg.studentt = FilterCfg.studentt;
cfg.md_scale = FilterCfg.md_scale;
cfg.mcc = FilterCfg.mcc;
cfg.beta_bernoulli = FilterCfg.beta_bernoulli;
if isfield(FilterCfg, 'output_smoother')
    cfg.output_smoother = FilterCfg.output_smoother;
else
    cfg.output_smoother = struct();
end
if isfield(FilterCfg, 'ckf') && isfield(FilterCfg.ckf, 'sar_common')
    cfg.sar_common = FilterCfg.ckf.sar_common;
else
    cfg.sar_common = struct();
end
cfg.sar_common.dt_sar = Scene.config.sim.dt_sar;
if isfield(FilterCfg, 'ckf') && isfield(FilterCfg.ckf, 'temporal_dcs')
    cfg.temporal_dcs = FilterCfg.ckf.temporal_dcs;
end
if isfield(FilterCfg, 'ckf') && isfield(FilterCfg.ckf, 'geometry_info')
    cfg.geometry_info_scaling = FilterCfg.ckf.geometry_info;
end
if isfield(FilterCfg, 'temporal_dcs')
    cfg.temporal_dcs = FilterCfg.temporal_dcs;
end
if isfield(FilterCfg, 'geometry_info_scaling')
    cfg.geometry_info_scaling = FilterCfg.geometry_info_scaling;
end
if isfield(FilterCfg, 'ckf_imm')
    cfg.ckf_imm = FilterCfg.ckf_imm;
elseif isfield(FilterCfg, 'imm')
    cfg.ckf_imm = FilterCfg.imm;
else
    cfg.ckf_imm = struct();
end
if strcmpi(cfg.filter_variant, "ckf")
    cfg.use_vb_outlier = false;
    cfg.use_resampling_free = false;
    cfg.use_observability_constraint = false;
elseif strcmpi(cfg.filter_variant, "ckf_3sigma_skip")
    cfg.use_vb_outlier = false;
    cfg.use_3sigma_skip_gate = true;
    cfg.use_resampling_free = false;
    cfg.use_observability_constraint = false;
    cfg = set_default_cfg_value(cfg, 'sigma_skip_threshold', 3.0);
elseif strcmpi(cfg.filter_variant, "ckf_output_smoother")
    cfg.use_vb_outlier = false;
    cfg.use_resampling_free = false;
    cfg.use_observability_constraint = false;
    cfg.use_output_smoother = true;
    cfg.output_smoother.enable = true;
elseif strcmpi(cfg.filter_variant, "ckf_dual_r_imm")
    cfg.use_vb_outlier = false;
    cfg.use_resampling_free = false;
    cfg.use_observability_constraint = false;
    cfg.use_dual_r_imm = true;
    cfg.ckf_imm = fill_ckf_imm_defaults(cfg.ckf_imm);
elseif strcmpi(cfg.filter_variant, "ckf_temporal_dcs")
    cfg.use_vb_outlier = false;
    cfg.use_temporal_dcs = true;
    cfg.use_resampling_free = false;
    cfg.use_observability_constraint = false;
elseif strcmpi(cfg.filter_variant, "ckf_geometry_info_scaling") || strcmpi(cfg.filter_variant, "ckf_geom_info")
    cfg.use_vb_outlier = false;
    cfg.use_geometry_info_scaling = true;
    cfg.use_resampling_free = false;
    cfg.use_observability_constraint = false;
elseif strcmpi(cfg.filter_variant, "ckf_dcs_geom_info")
    cfg.use_vb_outlier = false;
    cfg.use_temporal_dcs = true;
    cfg.use_geometry_info_scaling = true;
    cfg.use_resampling_free = false;
    cfg.use_observability_constraint = false;
elseif strcmpi(cfg.filter_variant, "ckf_schmidt_common")
    cfg.use_vb_outlier = false;
    cfg.use_sar_common = true;
    cfg.use_resampling_free = false;
    cfg.use_observability_constraint = false;
elseif strcmpi(cfg.filter_variant, "fixedlag_robust")
    cfg.use_vb_outlier = false;
    cfg.use_resampling_free = false;
    cfg.use_observability_constraint = false;
    cfg.use_fixedlag = true;
elseif strcmpi(cfg.filter_variant, "huber_ckf")
    cfg.use_vb_outlier = false;
    cfg.use_huber = true;
    cfg.use_studentt = false;
    cfg.use_resampling_free = false;
    cfg.use_observability_constraint = false;
elseif strcmpi(cfg.filter_variant, "huber_rckf")
    cfg.use_vb_outlier = false;
    cfg.use_huber = true;
    cfg.use_studentt = false;
    cfg.use_resampling_free = true;
    cfg.use_observability_constraint = true;
elseif strcmpi(cfg.filter_variant, "block_huber_rfoc")
    cfg.use_vb_outlier = false;
    cfg.use_huber = false;
    cfg.use_studentt = false;
    cfg.use_block_huber_rfoc = true;
    cfg.use_resampling_free = true;
    cfg.use_observability_constraint = true;
elseif strcmpi(cfg.filter_variant, "block_huber_ckf")
    cfg.use_vb_outlier = false;
    cfg.use_huber = false;
    cfg.use_studentt = false;
    cfg.use_block_huber_rfoc = true;
    cfg.use_resampling_free = false;
    cfg.use_observability_constraint = false;
elseif strcmpi(cfg.filter_variant, "studentt_ckf")
    cfg.use_vb_outlier = false;
    cfg.use_huber = false;
    cfg.use_studentt = true;
    cfg.use_resampling_free = false;
    cfg.use_observability_constraint = false;
elseif strcmpi(cfg.filter_variant, "studentt_rckf")
    cfg.use_vb_outlier = false;
    cfg.use_huber = false;
    cfg.use_studentt = true;
    cfg.use_resampling_free = true;
    cfg.use_observability_constraint = true;
elseif strcmpi(cfg.filter_variant, "md_scale_ckf")
    cfg.use_vb_outlier = false;
    cfg.use_huber = false;
    cfg.use_md_scale = true;
    cfg.use_resampling_free = false;
    cfg.use_observability_constraint = false;
elseif strcmpi(cfg.filter_variant, "beta_bernoulli_ckf")
    cfg.use_vb_outlier = false;
    cfg.use_huber = false;
    cfg.use_beta_bernoulli = true;
    cfg.use_resampling_free = false;
    cfg.use_observability_constraint = false;
elseif strcmpi(cfg.filter_variant, "mcc_ckf")
    cfg.use_vb_outlier = false;
    cfg.use_huber = false;
    cfg.use_mcc = true;
    cfg.use_resampling_free = false;
    cfg.use_observability_constraint = false;
elseif strcmpi(cfg.filter_variant, "mcc_rfoc_ckf")
    cfg.use_vb_outlier = false;
    cfg.use_huber = false;
    cfg.use_mcc = true;
    cfg.use_resampling_free = true;
    cfg.use_observability_constraint = true;
elseif strcmpi(cfg.filter_variant, "ckf_gain_gate")
    cfg.use_vb_outlier = false;
    cfg.use_huber = false;
    cfg.use_gain_gate = true;
    cfg.use_resampling_free = false;
    cfg.use_observability_constraint = false;
    cfg.r_gate_enable = true;
    cfg.r_gate_mode = 'window_credibility';
    cfg = set_default_cfg_value(cfg, 'r_gate_warmup_updates', 8);
    cfg = set_default_cfg_value(cfg, 'r_gate_window_size', 3);
    cfg = set_default_cfg_value(cfg, 'r_gate_window_min_count', 2);
    cfg = set_default_cfg_value(cfg, 'r_gate_global_window_enable', false);
    cfg = set_default_cfg_value(cfg, 'r_gate_window_nis_on', 4.50);
    cfg = set_default_cfg_value(cfg, 'r_gate_window_channel_energy_on', 3.20);
    cfg = set_default_cfg_value(cfg, 'r_gate_persist_nis_on', 5.00);
    cfg = set_default_cfg_value(cfg, 'r_gate_persist_count_on', 2);
    cfg = set_default_cfg_value(cfg, 'r_gate_nis_hard_on', 12.00);
    cfg = set_default_cfg_value(cfg, 'r_gate_u_hard_on', 3.50);
    cfg = set_default_cfg_value(cfg, 'r_gate_relative_enable', true);
    cfg = set_default_cfg_value(cfg, 'r_gate_relative_nis_ratio_on', 2.60);
    cfg = set_default_cfg_value(cfg, 'r_gate_relative_channel_ratio_on', 3.00);
    cfg = set_default_cfg_value(cfg, 'r_gate_baseline_alpha', 0.08);
    cfg = set_default_cfg_value(cfg, 'r_gate_baseline_min_count', 6);
    cfg = set_default_cfg_value(cfg, 'r_gate_baseline_update_ratio_cap', 1.30);
    cfg = set_default_cfg_value(cfg, 'r_gate_baseline_abs_nis_cap', 5.50);
    cfg = set_default_cfg_value(cfg, 'r_gate_baseline_abs_channel_cap', 3.00);
    cfg = set_default_cfg_value(cfg, 'r_gate_hold_updates', 0);
    cfg = set_default_cfg_value(cfg, 'r_gate_reset_on_inactive', true);
    cfg = set_default_cfg_value(cfg, 'r_gain_shrink_factor', 0.30);
elseif strcmpi(cfg.filter_variant, "rckf")
    cfg.use_vb_outlier = false;
    cfg.use_huber = false;
    cfg.use_resampling_free = true;
    cfg.use_observability_constraint = true;
elseif strcmpi(cfg.filter_variant, "rckf_eq23")
    cfg.use_vb_outlier = false;
    cfg.use_huber = false;
    cfg.use_resampling_free = true;
    cfg.use_observability_constraint = true;
    cfg.eq23_covariance_split = true;
elseif strcmpi(cfg.filter_variant, "rocrckf_eq23")
    cfg.use_vb_outlier = true;
    cfg.use_huber = false;
    cfg.use_resampling_free = true;
    cfg.use_observability_constraint = true;
    cfg.eq23_covariance_split = true;
elseif strcmpi(cfg.filter_variant, "rocrckf_tuned")
    cfg.use_vb_outlier = true;
    cfg.use_huber = false;
    cfg.use_resampling_free = true;
    cfg.use_observability_constraint = true;
    cfg.eq23_covariance_split = true;
    cfg.r_learning_mode = 'scalar_ratio';
    cfg.effective_r_mode = 'iw_mean';
    cfg.min_r_scale_ratio = max(cfg.min_r_scale_ratio, 1.0);
elseif strcmpi(cfg.filter_variant, "rocrckf_tuned_logit")
    cfg.use_vb_outlier = true;
    cfg.use_huber = false;
    cfg.use_resampling_free = true;
    cfg.use_observability_constraint = true;
    cfg.eq23_covariance_split = true;
    cfg.r_learning_mode = 'scalar_ratio';
    cfg.effective_r_mode = 'iw_mean';
    cfg.min_r_scale_ratio = max(cfg.min_r_scale_ratio, 1.0);
    cfg.bernoulli_prior_mode = 'logit_fixed';
    cfg.initial_inlier_mode = 'prior';
    cfg.e0 = 0.95;
elseif strcmpi(cfg.filter_variant, "rocrckf_tuned_gated")
    cfg.use_vb_outlier = true;
    cfg.use_huber = false;
    cfg.use_resampling_free = true;
    cfg.use_observability_constraint = true;
    cfg.eq23_covariance_split = true;
    cfg.r_learning_mode = 'scalar_ratio';
    cfg.effective_r_mode = 'iw_mean';
    cfg.min_r_scale_ratio = max(cfg.min_r_scale_ratio, 1.0);
    cfg.r_gate_enable = true;
    cfg = set_default_cfg_value(cfg, 'r_gate_nis_on', 5.00);
    cfg = set_default_cfg_value(cfg, 'r_gate_u_on', Inf);
    cfg = set_default_cfg_value(cfg, 'r_gate_hold_updates', 1);
    cfg = set_default_cfg_value(cfg, 'r_gate_reset_on_inactive', true);
elseif strcmpi(cfg.filter_variant, "rocrckf_credibility_gated")
    cfg.use_vb_outlier = true;
    cfg.use_huber = false;
    cfg.use_resampling_free = true;
    cfg.use_observability_constraint = true;
    cfg.eq23_covariance_split = true;
    cfg.r_learning_mode = 'diag_ratio';
    cfg.effective_r_mode = 'iw_mean';
    cfg.min_r_scale_ratio = max(cfg.min_r_scale_ratio, 1.0);
    cfg.bernoulli_prior_mode = 'logit_fixed';
    cfg.initial_inlier_mode = 'prior';
    cfg.e0 = 0.85;
    cfg.r_gate_enable = true;
    cfg.r_gate_mode = 'window_credibility';
    cfg = set_default_cfg_value(cfg, 'r_gate_warmup_updates', 8);
    cfg = set_default_cfg_value(cfg, 'r_gate_window_size', 3);
    cfg = set_default_cfg_value(cfg, 'r_gate_window_min_count', 2);
    cfg = set_default_cfg_value(cfg, 'r_gate_window_nis_on', 4.50);
    cfg = set_default_cfg_value(cfg, 'r_gate_window_channel_energy_on', 3.20);
    cfg = set_default_cfg_value(cfg, 'r_gate_persist_nis_on', 5.00);
    cfg = set_default_cfg_value(cfg, 'r_gate_persist_count_on', 2);
    cfg = set_default_cfg_value(cfg, 'r_gate_nis_hard_on', 12.00);
    cfg = set_default_cfg_value(cfg, 'r_gate_u_hard_on', 3.50);
    cfg = set_default_cfg_value(cfg, 'r_gate_relative_enable', true);
    cfg = set_default_cfg_value(cfg, 'r_gate_relative_nis_ratio_on', 2.60);
    cfg = set_default_cfg_value(cfg, 'r_gate_relative_channel_ratio_on', 3.00);
    cfg = set_default_cfg_value(cfg, 'r_gate_channel_enable', true);
    cfg = set_default_cfg_value(cfg, 'r_gate_channel_relative_ratio_on', 2.00);
    cfg = set_default_cfg_value(cfg, 'r_gate_channel_glr_on', 0.70);
    cfg = set_default_cfg_value(cfg, 'r_gate_channel_cusum_on', 1.50);
    cfg = set_default_cfg_value(cfg, 'r_gate_channel_cusum_drift', 0.30);
    cfg = set_default_cfg_value(cfg, 'r_gate_baseline_alpha', 0.08);
    cfg = set_default_cfg_value(cfg, 'r_gate_baseline_min_count', 6);
    cfg = set_default_cfg_value(cfg, 'r_gate_baseline_update_ratio_cap', 1.30);
    cfg = set_default_cfg_value(cfg, 'r_gate_baseline_abs_nis_cap', 5.50);
    cfg = set_default_cfg_value(cfg, 'r_gate_baseline_abs_channel_cap', 3.00);
    cfg = set_default_cfg_value(cfg, 'r_gate_hold_updates', 0);
    cfg = set_default_cfg_value(cfg, 'r_gate_reset_on_inactive', true);
elseif strcmpi(cfg.filter_variant, "vrf_switch_ckf")
    cfg.use_vb_outlier = true;
    cfg.use_huber = false;
    cfg.use_resampling_free = true;
    cfg.use_observability_constraint = true;
    cfg.eq23_covariance_split = true;
    cfg.r_learning_mode = 'scalar_ratio';
    cfg.effective_r_mode = 'iw_mean';
    cfg.min_r_scale_ratio = max(cfg.min_r_scale_ratio, 1.0);
    cfg.bernoulli_prior_mode = 'logit_fixed';
    cfg.initial_inlier_mode = 'prior';
    cfg.e0 = 0.85;
    cfg.r_gate_enable = true;
    cfg.r_gate_mode = 'window_credibility';
    cfg = set_default_cfg_value(cfg, 'r_gate_warmup_updates', 8);
    cfg = set_default_cfg_value(cfg, 'r_gate_window_size', 3);
    cfg = set_default_cfg_value(cfg, 'r_gate_window_min_count', 2);
    cfg = set_default_cfg_value(cfg, 'r_gate_window_nis_on', 4.50);
    cfg = set_default_cfg_value(cfg, 'r_gate_window_channel_energy_on', 3.20);
    cfg = set_default_cfg_value(cfg, 'r_gate_persist_nis_on', 5.00);
    cfg = set_default_cfg_value(cfg, 'r_gate_persist_count_on', 2);
    cfg = set_default_cfg_value(cfg, 'r_gate_nis_hard_on', 12.00);
    cfg = set_default_cfg_value(cfg, 'r_gate_u_hard_on', 3.50);
    cfg = set_default_cfg_value(cfg, 'r_gate_relative_enable', true);
    cfg = set_default_cfg_value(cfg, 'r_gate_relative_nis_ratio_on', 2.60);
    cfg = set_default_cfg_value(cfg, 'r_gate_relative_channel_ratio_on', 3.00);
    cfg = set_default_cfg_value(cfg, 'r_gate_global_window_enable', false);
    cfg = set_default_cfg_value(cfg, 'r_gate_channel_enable', false);
    cfg = set_default_cfg_value(cfg, 'r_gate_hold_updates', 0);
    cfg = set_default_cfg_value(cfg, 'r_gate_reset_on_inactive', true);
end

% Optional diagnostic overrides. Normal algorithm presets above remain the
% default; experiments can explicitly ablate these two ROCRCKF mechanisms.
if isfield(cfg, 'force_resampling_free') && ~isempty(cfg.force_resampling_free)
    cfg.use_resampling_free = logical(cfg.force_resampling_free);
end
if isfield(cfg, 'force_observability_constraint') && ~isempty(cfg.force_observability_constraint)
    cfg.use_observability_constraint = logical(cfg.force_observability_constraint);
end
if isfield(cfg, 'force_ckf_oc_like_compensation') && ~isempty(cfg.force_ckf_oc_like_compensation)
    cfg.use_ckf_oc_like_compensation = logical(cfg.force_ckf_oc_like_compensation);
end
if isfield(cfg, 'force_vb_outlier') && ~isempty(cfg.force_vb_outlier)
    cfg.use_vb_outlier = logical(cfg.force_vb_outlier);
end
if isfield(cfg, 'force_r_learning_mode') && ~isempty(cfg.force_r_learning_mode)
    cfg.r_learning_mode = char(string(cfg.force_r_learning_mode));
end
if isfield(cfg, 'force_r_gate_enable') && ~isempty(cfg.force_r_gate_enable)
    cfg.r_gate_enable = logical(cfg.force_r_gate_enable);
end
if isfield(cfg, 'force_r_gate_channel_enable') && ~isempty(cfg.force_r_gate_channel_enable)
    cfg.r_gate_channel_enable = logical(cfg.force_r_gate_channel_enable);
end
end

function imm = fill_ckf_imm_defaults(imm)
imm = set_default_cfg_value(imm, 'inflation_factor', 9.0);
imm = set_default_cfg_value(imm, 'p_stay_nominal', 0.995);
imm = set_default_cfg_value(imm, 'p_stay_inflated', 0.90);
imm = set_default_cfg_value(imm, 'initial_inflated_prob', 0.02);
imm.inflation_factor = max(real(imm.inflation_factor), 1.0);
imm.p_stay_nominal = min(max(real(imm.p_stay_nominal), 0.0), 1.0);
imm.p_stay_inflated = min(max(real(imm.p_stay_inflated), 0.0), 1.0);
imm.initial_inflated_prob = min(max(real(imm.initial_inflated_prob), 0.0), 1.0);
end

function tf = is_gnss_scene(Scene)
tf = isfield(Scene, 'measurement_type') && strcmpi(Scene.measurement_type, 'gnss');
if ~tf && isfield(Scene, 'measurement') && isfield(Scene.measurement, 'measurement_type')
    tf = strcmpi(Scene.measurement.measurement_type, 'gnss');
end
end

function radar_scale = known_sigma_channel_scale(base_scale, cfg)
if isfield(cfg, 'known_sigma_cov_scale_override') && ...
        isfinite(cfg.known_sigma_cov_scale_override) && base_scale > 1.0
    base_scale = cfg.known_sigma_cov_scale_override;
end
radar_scale = base_scale;
if ~isfield(cfg, 'known_sigma_channel_mask') || isempty(cfg.known_sigma_channel_mask)
    return;
end
mask = logical(cfg.known_sigma_channel_mask(:));
if numel(mask) ~= cfg.meas_dim || all(mask)
    return;
end
radar_scale = ones(cfg.meas_dim, 1);
radar_scale(mask) = base_scale;
end

function [X_update, P_post_out, SigmaPost, VBState, Diag] = rocrckf_measurement_update( ...
    SigmaPred, SigmaDynResidual, P_pred, best_idx, landmarks, landmark_std, sigma_R, sigma_fd, wavelength, ...
    Z_meas, nom_p_prior, nom_v_prior, VBState, cfg, radar_scale, Qd)

landmark_pos = landmarks(:, best_idx);
model_mean = compute_sar_measurement_model( ...
    landmark_pos, nom_p_prior, nom_v_prior, wavelength, cfg.sar_measurement_model);
R_geom = cfg.geom_scale * (landmark_std^2) * (model_mean.J_lm * model_mean.J_lm');
nominal_radar_cov = scale_nominal_radar_cov(cfg.nominal_radar_cov, radar_scale);

[Z_pred, Pzz_prior, Pxz] = ckf_measurement_statistics_local( ...
    SigmaPred, nom_p_prior, nom_v_prior, landmark_pos, wavelength, cfg);

if cfg.use_vb_outlier
    [VBState, VBOut] = vb_outlier_update_local( ...
        SigmaPred, P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, ...
        nom_p_prior, nom_v_prior, landmark_pos, wavelength, ...
        R_geom, cfg, VBState);
elseif cfg.use_sar_common
    [VBState, VBOut] = schmidt_common_ckf_measurement_update_local( ...
        P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, ...
        model_mean.H, cfg, VBState);
elseif cfg.use_temporal_dcs && cfg.use_geometry_info_scaling
    [VBState, VBOut] = dcs_geometry_ckf_measurement_update_local( ...
        P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, model_mean.H, cfg, VBState);
elseif cfg.use_temporal_dcs
    [VBState, VBOut] = temporal_dcs_ckf_measurement_update_local( ...
        P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, cfg, VBState);
elseif cfg.use_geometry_info_scaling
    VBOut = geometry_scaled_ckf_measurement_update_local( ...
        P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, model_mean.H, cfg);
elseif isfield(cfg, 'use_block_huber_rfoc') && cfg.use_block_huber_rfoc
    VBOut = block_huber_rfoc_measurement_update_local(P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, cfg);
elseif cfg.use_huber
    VBOut = huber_ckf_measurement_update_local(P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, cfg);
elseif isfield(cfg, 'use_studentt') && cfg.use_studentt
    VBOut = studentt_ckf_measurement_update_local(P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, cfg);
elseif isfield(cfg, 'use_md_scale') && cfg.use_md_scale
    VBOut = md_scale_ckf_measurement_update_local(P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, cfg);
elseif isfield(cfg, 'use_beta_bernoulli') && cfg.use_beta_bernoulli
    [VBState, VBOut] = beta_bernoulli_ckf_measurement_update_local( ...
        P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, cfg, VBState);
elseif isfield(cfg, 'use_mcc') && cfg.use_mcc
    VBOut = mcc_ckf_measurement_update_local(P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, cfg);
elseif cfg.use_gain_gate
    [VBState, VBOut] = gain_gated_ckf_measurement_update_local( ...
        P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, cfg, VBState);
elseif isfield(cfg, 'use_3sigma_skip_gate') && cfg.use_3sigma_skip_gate
    VBOut = sigma_skip_ckf_measurement_update_local( ...
        P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, cfg);
elseif isfield(cfg, 'use_dual_r_imm') && logical(cfg.use_dual_r_imm)
    [VBState, VBOut] = dual_r_imm_ckf_measurement_update_local( ...
        P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, cfg, VBState);
else
    VBOut = ckf_measurement_update_local(P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, cfg);
end

function R_scaled = scale_nominal_radar_cov(R_nominal, radar_scale)
if isscalar(radar_scale)
    R_scaled = radar_scale * R_nominal;
    return;
end
radar_scale = radar_scale(:);
if numel(radar_scale) ~= size(R_nominal, 1)
    error('run_zhu_ins_filter_rocrckf:InvalidRadarScale', ...
        'radar_scale must be scalar or contain %d entries.', size(R_nominal, 1));
end
D = diag(sqrt(max(real(radar_scale), 0)));
R_scaled = D * R_nominal * D;
R_scaled = (R_scaled + R_scaled') / 2;
end

MechanismDiag = sar_mechanism_diagnostics( ...
    SigmaPred, P_pred, Z_pred, Pzz_prior, Pxz, model_mean, ...
    nom_p_prior, nom_v_prior, landmark_pos, wavelength, VBOut.R_used, VBOut.K, cfg);

X_update = VBOut.x_post;
cfg_update = resolve_oc_weights_for_update(cfg, model_mean.H, P_pred, VBOut.R_used);
[SigmaPost, P_sigma_post, ReconstructDiag] = reconstruct_posterior_sigma_local( ...
    SigmaDynResidual, P_pred, VBOut.P_post, VBOut.K, VBOut.R_used, reconstruction_qd(VBOut.Qd_equiv, Qd, cfg), cfg_update);
P_post_out = choose_filter_covariance(VBOut.P_post, P_sigma_post, cfg);

Diag = struct();
Diag.R_radar_eq = VBOut.R_radar_eq;
Diag.R_geom = R_geom;
Diag.R_used = VBOut.R_used;
Diag.K = VBOut.K;
Diag.Z_pred = Z_pred;
Diag.Pzz_prior = Pzz_prior;
Diag.Pxz = Pxz;
Diag.lambda_bar = VBOut.mix_scale;
Diag.iter_count = VBOut.iter_count;
Diag.innovation = measurement_residual_local(Z_meas, Z_pred, cfg);
Diag.P_post = P_post_out;
Diag.P_kalman_post = VBOut.P_post;
Diag.P_sigma_post = P_sigma_post;
Diag.rf_post_cov_relerr = ReconstructDiag.post_cov_relerr;
Diag.rf_post_target_trace = ReconstructDiag.target_trace;
Diag.rf_post_denominator_trace = ReconstructDiag.denominator_trace;
Diag.rf_post_used_oc = ReconstructDiag.used_oc;
Diag.obs_weights = cfg_update.obs_weights;
Diag.mech_std_pred_cov_relerr = MechanismDiag.std_pred_cov_relerr;
Diag.mech_rf_pred_cov_relerr = MechanismDiag.rf_pred_cov_relerr;
Diag.mech_pzz_relerr = MechanismDiag.pzz_relerr;
Diag.mech_pxz_relerr = MechanismDiag.pxz_relerr;
Diag.mech_k_relerr = MechanismDiag.k_relerr;
Diag.mech_zpred_diff_norm = MechanismDiag.zpred_diff_norm;
Diag.mech_nonlinear_rms_rf = MechanismDiag.nonlinear_rms_rf;
Diag.mech_nonlinear_rms_ckf = MechanismDiag.nonlinear_rms_ckf;
Diag.mech_pxz_rf_blocks = MechanismDiag.pxz_rf_blocks;
Diag.mech_pxz_ckf_blocks = MechanismDiag.pxz_ckf_blocks;
Diag.mech_k_rf_blocks = MechanismDiag.k_rf_blocks;
Diag.mech_k_ckf_blocks = MechanismDiag.k_ckf_blocks;
Diag.mech_fisher_rank = MechanismDiag.fisher_rank;
Diag.mech_fisher_trace = MechanismDiag.fisher_trace;
Diag.mech_fisher_cond = MechanismDiag.fisher_cond;
Diag.mech_pseudo_crlb_trace = MechanismDiag.pseudo_crlb_trace;
Diag.oc_delta_block_trace = ReconstructDiag.delta_block_trace;
Diag.oc_p_post_block_trace = ReconstructDiag.p_post_block_trace;
Diag.oc_a_plus_block_trace = ReconstructDiag.a_plus_block_trace;
Diag.oc_post_shrink_ratio = ReconstructDiag.post_shrink_ratio;
Diag.oc_a_plus_shrink_ratio = ReconstructDiag.a_plus_shrink_ratio;
Diag.y_inlier = VBOut.y_inlier;
Diag.lambda_outlier = VBOut.lambda_outlier;
Diag.trace_b = VBOut.trace_b;
Diag.trace_pzz_post = VBOut.trace_pzz_post;
Diag.trace_s = VBOut.trace_s;
Diag.maha = VBOut.maha;
Diag.radar_scale_ratio = VBOut.radar_scale_ratio;
if isfield(VBOut, 'r_gate_active')
    Diag.r_gate_active = VBOut.r_gate_active;
    Diag.r_gate_nis = VBOut.r_gate_nis;
    Diag.r_gate_max_u = VBOut.r_gate_max_u;
    if isfield(VBOut, 'r_gate_window_nis')
        Diag.r_gate_window_nis = VBOut.r_gate_window_nis;
        Diag.r_gate_window_max_channel_energy = VBOut.r_gate_window_max_channel_energy;
        Diag.r_gate_persist_count = VBOut.r_gate_persist_count;
        if isfield(VBOut, 'r_gate_channel_active') && numel(VBOut.r_gate_channel_active) == cfg.meas_dim
            Diag.r_gate_channel_active = VBOut.r_gate_channel_active;
            Diag.r_gate_channel_energy = VBOut.r_gate_channel_energy;
            Diag.r_gate_channel_relative_ratio = VBOut.r_gate_channel_relative_ratio;
            Diag.r_gate_channel_glr = VBOut.r_gate_channel_glr;
            Diag.r_gate_channel_cusum = VBOut.r_gate_channel_cusum;
        end
        if isfield(VBOut, 'r_gate_relative_nis_ratio')
            Diag.r_gate_relative_nis_ratio = VBOut.r_gate_relative_nis_ratio;
            Diag.r_gate_relative_channel_ratio = VBOut.r_gate_relative_channel_ratio;
        end
    end
end
if isfield(VBOut, 'robust_weights')
    Diag.robust_weights = VBOut.robust_weights;
end
if isfield(VBOut, 'standardized_innovation')
    Diag.standardized_innovation = VBOut.standardized_innovation;
end
Diag = attach_s5s6_update_diag(Diag, VBOut);
Diag = attach_sar_common_update_diag(Diag, VBOut);
end

function [X_update, P_post_out, SigmaPost, VBState, Diag] = rocrckf_measurement_update_gnss( ...
    SigmaPred, SigmaDynResidual, P_pred, Z_meas, nom_p_prior, nom_v_prior, VBState, cfg, meas_scale, Qd)

model_mean = compute_gnss_measurement_model(nom_p_prior, nom_v_prior);
R_geom = model_mean.R_geom;
nominal_meas_cov = meas_scale * cfg.nominal_radar_cov;

[Z_pred, Pzz_prior, Pxz] = ckf_measurement_statistics_gnss_local( ...
    SigmaPred, nom_p_prior, nom_v_prior);

if cfg.use_vb_outlier
    [VBState, VBOut] = vb_outlier_update_gnss_local( ...
        SigmaPred, P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, ...
        nom_p_prior, nom_v_prior, R_geom, cfg, VBState);
elseif isfield(cfg, 'use_block_huber_rfoc') && cfg.use_block_huber_rfoc
    VBOut = block_huber_rfoc_measurement_update_local(P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_meas_cov, cfg);
elseif cfg.use_huber
    VBOut = huber_ckf_measurement_update_local(P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_meas_cov, cfg);
elseif isfield(cfg, 'use_studentt') && cfg.use_studentt
    VBOut = studentt_ckf_measurement_update_local(P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_meas_cov, cfg);
elseif isfield(cfg, 'use_md_scale') && cfg.use_md_scale
    VBOut = md_scale_ckf_measurement_update_local(P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_meas_cov, cfg);
elseif isfield(cfg, 'use_beta_bernoulli') && cfg.use_beta_bernoulli
    [VBState, VBOut] = beta_bernoulli_ckf_measurement_update_local( ...
        P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_meas_cov, cfg, VBState);
elseif isfield(cfg, 'use_mcc') && cfg.use_mcc
    VBOut = mcc_ckf_measurement_update_local(P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_meas_cov, cfg);
elseif cfg.use_gain_gate
    [VBState, VBOut] = gain_gated_ckf_measurement_update_local( ...
        P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_meas_cov, cfg, VBState);
elseif isfield(cfg, 'use_dual_r_imm') && logical(cfg.use_dual_r_imm)
    [VBState, VBOut] = dual_r_imm_ckf_measurement_update_local( ...
        P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_meas_cov, cfg, VBState);
else
    VBOut = ckf_measurement_update_local(P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_meas_cov, cfg);
end

X_update = VBOut.x_post;
cfg_update = cfg;
[SigmaPost, P_sigma_post, ReconstructDiag] = reconstruct_posterior_sigma_local( ...
    SigmaDynResidual, P_pred, VBOut.P_post, VBOut.K, VBOut.R_used, reconstruction_qd(VBOut.Qd_equiv, Qd, cfg), cfg_update);
P_post_out = choose_filter_covariance(VBOut.P_post, P_sigma_post, cfg);

Diag = struct();
Diag.R_radar_eq = VBOut.R_radar_eq;
Diag.R_geom = R_geom;
Diag.R_used = VBOut.R_used;
Diag.K = VBOut.K;
Diag.Z_pred = Z_pred;
Diag.Pzz_prior = Pzz_prior;
Diag.Pxz = Pxz;
Diag.lambda_bar = VBOut.mix_scale;
Diag.iter_count = VBOut.iter_count;
Diag.innovation = Z_meas - Z_pred;
Diag.P_post = P_post_out;
Diag.P_kalman_post = VBOut.P_post;
Diag.P_sigma_post = P_sigma_post;
Diag.rf_post_cov_relerr = ReconstructDiag.post_cov_relerr;
Diag.rf_post_target_trace = ReconstructDiag.target_trace;
Diag.rf_post_denominator_trace = ReconstructDiag.denominator_trace;
Diag.rf_post_used_oc = ReconstructDiag.used_oc;
Diag.obs_weights = cfg_update.obs_weights;
Diag.y_inlier = VBOut.y_inlier;
Diag.lambda_outlier = VBOut.lambda_outlier;
Diag.trace_b = VBOut.trace_b;
Diag.trace_pzz_post = VBOut.trace_pzz_post;
Diag.trace_s = VBOut.trace_s;
Diag.maha = VBOut.maha;
Diag.radar_scale_ratio = VBOut.radar_scale_ratio;
if isfield(VBOut, 'r_gate_active')
    Diag.r_gate_active = VBOut.r_gate_active;
    Diag.r_gate_nis = VBOut.r_gate_nis;
    Diag.r_gate_max_u = VBOut.r_gate_max_u;
    if isfield(VBOut, 'r_gate_window_nis')
        Diag.r_gate_window_nis = VBOut.r_gate_window_nis;
        Diag.r_gate_window_max_channel_energy = VBOut.r_gate_window_max_channel_energy;
        Diag.r_gate_persist_count = VBOut.r_gate_persist_count;
        if isfield(VBOut, 'r_gate_channel_active') && numel(VBOut.r_gate_channel_active) == cfg.meas_dim
            Diag.r_gate_channel_active = VBOut.r_gate_channel_active;
            Diag.r_gate_channel_energy = VBOut.r_gate_channel_energy;
            Diag.r_gate_channel_relative_ratio = VBOut.r_gate_channel_relative_ratio;
            Diag.r_gate_channel_glr = VBOut.r_gate_channel_glr;
            Diag.r_gate_channel_cusum = VBOut.r_gate_channel_cusum;
        end
        if isfield(VBOut, 'r_gate_relative_nis_ratio')
            Diag.r_gate_relative_nis_ratio = VBOut.r_gate_relative_nis_ratio;
            Diag.r_gate_relative_channel_ratio = VBOut.r_gate_relative_channel_ratio;
        end
    end
end
if isfield(VBOut, 'robust_weights')
    Diag.robust_weights = VBOut.robust_weights;
end
if isfield(VBOut, 'standardized_innovation')
    Diag.standardized_innovation = VBOut.standardized_innovation;
end
Diag = attach_s5s6_update_diag(Diag, VBOut);
end

function Out = ckf_measurement_update_local(P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, cfg)
R_radar_eq = nominal_radar_cov;
R_used = stabilize_meas_cov(Pzz_prior + R_geom + R_radar_eq) - Pzz_prior;
S = stabilize_meas_cov(Pzz_prior + R_geom + R_radar_eq);
K = Pxz / S;
innovation = measurement_residual_local(Z_meas, Z_pred, cfg);
x_post = K * innovation;
P_post = project_spd(P_pred - K * S * K', 1e-10);

Out = struct();
Out.x_post = x_post;
Out.P_post = P_post;
Out.K = K;
Out.R_radar_eq = R_radar_eq;
Out.R_used = R_geom + R_radar_eq;
Out.mix_scale = 1.0;
Out.iter_count = 1;
Out.y_inlier = 1.0;
Out.lambda_outlier = 1.0;
Out.trace_b = NaN;
Out.trace_pzz_post = NaN;
Out.trace_s = trace(S);
Out.maha = NaN;
Out.radar_scale_ratio = 1.0;
Out.Qd_equiv = zeros(cfg.state_dim);
end

function Out = sigma_skip_ckf_measurement_update_local(P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, cfg)
R_radar_eq = nominal_radar_cov;
R_used = stabilize_meas_cov(Pzz_prior + R_geom + R_radar_eq) - Pzz_prior;
S = stabilize_meas_cov(Pzz_prior + R_geom + R_radar_eq);
innovation = Z_meas - Z_pred;
nis = real(innovation' * (S \ innovation));
sqrt_nis = sqrt(max(nis, 0));
threshold = get_cfg_value(cfg, 'sigma_skip_threshold', 3.0);
skip_update = sqrt_nis > threshold;

if skip_update
    K = zeros(cfg.state_dim, cfg.meas_dim);
    x_post = zeros(cfg.state_dim, 1);
    P_post = project_spd(P_pred, 1e-10);
else
    K = Pxz / S;
    x_post = K * innovation;
    P_post = project_spd(P_pred - K * S * K', 1e-10);
end

std_innov = innovation ./ sqrt(max(real(diag(S)), realmin));
Out = struct();
Out.x_post = x_post;
Out.P_post = P_post;
Out.K = K;
Out.R_radar_eq = R_radar_eq;
Out.R_used = R_geom + R_radar_eq;
Out.mix_scale = double(~skip_update);
Out.iter_count = 1;
Out.y_inlier = double(~skip_update);
Out.lambda_outlier = double(skip_update);
Out.trace_b = NaN;
Out.trace_pzz_post = NaN;
Out.trace_s = trace(S);
Out.maha = nis;
Out.radar_scale_ratio = 1.0;
Out.standardized_innovation = std_innov;
Out.Qd_equiv = zeros(cfg.state_dim);
Out.r_gate_active = double(skip_update);
Out.r_gate_nis = nis;
Out.r_gate_max_u = max(abs(std_innov));
Out.r_gate_window_nis = nis;
Out.r_gate_window_max_channel_energy = max(abs(std_innov).^2);
Out.r_gate_persist_count = double(skip_update);
Out.r_gate_channel_active = double(abs(std_innov(:)) > threshold);
Out.r_gate_channel_energy = abs(std_innov(:)).^2;
Out.r_gate_channel_relative_ratio = nan(cfg.meas_dim, 1);
Out.r_gate_channel_glr = nan(cfg.meas_dim, 1);
Out.r_gate_channel_cusum = nan(cfg.meas_dim, 1);
Out.r_gate_relative_nis_ratio = NaN;
Out.r_gate_relative_channel_ratio = NaN;
end

function [VBState, Out] = dual_r_imm_ckf_measurement_update_local( ...
    P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, cfg, VBState)

imm = fill_ckf_imm_defaults(cfg.ckf_imm);
mu_prev = get_imm_mu(VBState, imm);
mu_prior = [ ...
    imm.p_stay_nominal * mu_prev(1) + (1 - imm.p_stay_inflated) * mu_prev(2); ...
    (1 - imm.p_stay_nominal) * mu_prev(1) + imm.p_stay_inflated * mu_prev(2)];
mu_prior = normalize_probability(mu_prior);

R_nominal = nominal_radar_cov;
R_inflated = imm.inflation_factor * nominal_radar_cov;
[OutNominal, log_like_nominal] = ckf_update_with_loglike( ...
    P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, R_nominal, cfg);
[OutInflated, log_like_inflated] = ckf_update_with_loglike( ...
    P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, R_inflated, cfg);

log_weight = log(max(mu_prior, realmin)) + [log_like_nominal; log_like_inflated];
mu_post = normalize_log_probability(log_weight);
VBState.imm_mu = mu_post;

x_nom = OutNominal.x_post;
x_inf = OutInflated.x_post;
x_post = mu_post(1) * x_nom + mu_post(2) * x_inf;
P_post = mix_covariance_pair(OutNominal.P_post, x_nom, OutInflated.P_post, x_inf, x_post, mu_post);
K = mu_post(1) * OutNominal.K + mu_post(2) * OutInflated.K;
R_radar_eq = project_spd(mu_post(1) * R_nominal + mu_post(2) * R_inflated, 1e-10);
R_used = R_geom + R_radar_eq;
S_eff = stabilize_meas_cov(Pzz_prior + R_used);
innovation = Z_meas - Z_pred;

Out = struct();
Out.x_post = x_post;
Out.P_post = P_post;
Out.K = K;
Out.R_radar_eq = R_radar_eq;
Out.R_used = R_used;
Out.mix_scale = mu_post(1);
Out.iter_count = 1;
Out.y_inlier = mu_post(1);
Out.lambda_outlier = mu_post(2);
Out.trace_b = NaN;
Out.trace_pzz_post = NaN;
Out.trace_s = trace(S_eff);
Out.maha = innovation' * (S_eff \ innovation);
Out.radar_scale_ratio = trace(nominal_radar_cov \ R_radar_eq) / cfg.meas_dim;
Out.standardized_innovation = innovation ./ sqrt(max(real(diag(Pzz_prior + R_geom + R_nominal)), realmin));
Out.Qd_equiv = zeros(cfg.state_dim);
Out.r_gate_active = mu_post(2);
Out.r_gate_nis = Out.maha;
Out.r_gate_max_u = max(abs(Out.standardized_innovation));
Out.imm_nominal_prob = mu_post(1);
Out.imm_inflated_prob = mu_post(2);
Out.imm_prior_nominal_prob = mu_prior(1);
Out.imm_prior_inflated_prob = mu_prior(2);
Out.imm_log_like_nominal = log_like_nominal;
Out.imm_log_like_inflated = log_like_inflated;
end

function mu = get_imm_mu(VBState, imm)
if isfield(VBState, 'imm_mu') && numel(VBState.imm_mu) == 2 && all(isfinite(VBState.imm_mu))
    mu = VBState.imm_mu(:);
else
    mu = [1 - imm.initial_inflated_prob; imm.initial_inflated_prob];
end
mu = normalize_probability(mu);
end

function [Out, log_like] = ckf_update_with_loglike( ...
    P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, radar_cov, cfg)
Out = ckf_measurement_update_local(P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, radar_cov, cfg);
innovation = Z_meas - Z_pred;
S = stabilize_meas_cov(Pzz_prior + R_geom + radar_cov);
log_like = gaussian_log_likelihood(innovation, S);
end

function log_like = gaussian_log_likelihood(innovation, S)
S = stabilize_meas_cov(S);
m = numel(innovation);
[L, p] = chol(S, 'lower');
if p == 0
    y = L \ innovation;
    d2 = y' * y;
    logdet = 2 * sum(log(max(diag(L), realmin)));
else
    d2 = innovation' * (S \ innovation);
    d = max(real(eig(S)), realmin);
    logdet = sum(log(d));
end
log_like = -0.5 * (real(d2) + real(logdet) + m * log(2 * pi));
end

function mu = normalize_log_probability(log_weight)
log_weight = real(log_weight(:));
max_log = max(log_weight);
weights = exp(log_weight - max_log);
mu = normalize_probability(weights);
end

function mu = normalize_probability(weights)
weights = real(weights(:));
weights(~isfinite(weights) | weights < 0) = 0;
total = sum(weights);
if total <= 0
    mu = ones(numel(weights), 1) / max(numel(weights), 1);
else
    mu = weights / total;
end
end

function P_mix = mix_covariance_pair(P1, x1, P2, x2, x_mix, mu)
d1 = x1 - x_mix;
d2 = x2 - x_mix;
P_mix = mu(1) * (P1 + d1 * d1') + mu(2) * (P2 + d2 * d2');
P_mix = project_spd(P_mix, 1e-10);
end

function [VBState, Out] = temporal_dcs_ckf_measurement_update_local( ...
    P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, cfg, VBState)
innovation = Z_meas - Z_pred;
S_nom = stabilize_meas_cov(Pzz_prior + R_geom + nominal_radar_cov);
if ~isfield(VBState, 'temporal_dcs') || isempty(VBState.temporal_dcs)
    VBState.temporal_dcs = struct('s', 1.0);
end
[scale_ratio, VBState.temporal_dcs, DCSDiag] = apply_temporal_dcs_scale( ...
    innovation, S_nom, VBState.temporal_dcs, cfg.temporal_dcs);
R_radar_eq = scale_ratio * nominal_radar_cov;
S = stabilize_meas_cov(Pzz_prior + R_geom + R_radar_eq);
K = Pxz / S;
x_post = K * innovation;
P_post = project_spd(P_pred - K * S * K', 1e-10);

Out = struct();
Out.x_post = x_post;
Out.P_post = P_post;
Out.K = K;
Out.R_radar_eq = R_radar_eq;
Out.R_used = R_geom + R_radar_eq;
Out.mix_scale = DCSDiag.s;
Out.iter_count = 1;
Out.y_inlier = DCSDiag.s;
Out.lambda_outlier = 1.0;
Out.trace_b = NaN;
Out.trace_pzz_post = NaN;
Out.trace_s = trace(S);
Out.maha = innovation' * (S \ innovation);
Out.radar_scale_ratio = scale_ratio;
Out.standardized_innovation = innovation ./ sqrt(max(real(diag(S_nom)), realmin));
Out.Qd_equiv = zeros(cfg.state_dim);
Out.temporal_dcs_s = DCSDiag.s;
Out.temporal_dcs_s_raw = DCSDiag.s_raw;
Out.temporal_dcs_d2 = DCSDiag.d2;
Out.temporal_dcs_scale_ratio = DCSDiag.scale_ratio;
Out.temporal_dcs_switch_active = DCSDiag.switch_active;
Out.temporal_dcs_low_s_run_count = DCSDiag.low_s_run_count;
Out.temporal_dcs_residual_cost = DCSDiag.residual_cost;
Out.temporal_dcs_switch_prior_cost = DCSDiag.switch_prior_cost;
Out.temporal_dcs_information_ratio = DCSDiag.information_ratio;
end

function [VBState, Out] = schmidt_common_ckf_measurement_update_local( ...
    P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, H, cfg, VBState)
if ~isfield(VBState, 'sar_common_state') || isempty(VBState.sar_common_state)
    VBState.sar_common_state = init_sar_common_error_state(cfg.sar_common, cfg.meas_dim, cfg.state_dim);
end
if ~get_struct_bool(cfg.sar_common, 'update_cross_cov', false)
    VBState.sar_common_state.Pxc(:) = 0;
end
G = compute_sar_common_error_map();
[~, ~, CommonPost, CommonDiag, Out] = schmidt_common_error_ckf_update_local( ...
    P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, ...
    VBState.sar_common_state, H, G);
if ~get_struct_bool(cfg.sar_common, 'update_cross_cov', false)
    CommonPost.Pxc(:) = 0;
end
VBState.sar_common_state = CommonPost;
Out.Qd_equiv = zeros(cfg.state_dim);
Out.sar_common_contrib_ratio = CommonDiag.common_contrib_ratio;
Out.sar_common_total_contrib_ratio = CommonDiag.common_total_contrib_ratio;
Out.sar_common_Pxc_norm = CommonDiag.Pxc_norm;
Out.sar_common_Pcc_trace = CommonDiag.Pcc_trace;
Out.sar_common_nis = CommonDiag.schmidt_nis;
Out.sar_common_whitened_innovation = CommonDiag.whitened_innovation;
end

function tf = get_struct_bool(S, field_name, default_value)
if isstruct(S) && isfield(S, field_name) && ~isempty(S.(field_name))
    tf = logical(S.(field_name));
else
    tf = logical(default_value);
end
end

function Out = geometry_scaled_ckf_measurement_update_local( ...
    P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, H, cfg)
innovation = Z_meas - Z_pred;
[alpha, R_radar_eq, GeomDiag] = apply_geometry_info_scaling( ...
    H, P_pred, nominal_radar_cov, cfg.geometry_info_scaling);
S = stabilize_meas_cov(Pzz_prior + R_geom + R_radar_eq);
K = Pxz / S;
x_post = K * innovation;
P_post = project_spd(P_pred - K * S * K', 1e-10);

Out = struct();
Out.x_post = x_post;
Out.P_post = P_post;
Out.K = K;
Out.R_radar_eq = R_radar_eq;
Out.R_used = R_geom + R_radar_eq;
Out.mix_scale = mean(alpha);
Out.iter_count = 1;
Out.y_inlier = 1.0;
Out.lambda_outlier = 1.0;
Out.trace_b = NaN;
Out.trace_pzz_post = NaN;
Out.trace_s = trace(S);
Out.maha = innovation' * (S \ innovation);
Out.radar_scale_ratio = mean(1 ./ max(alpha, realmin));
Out.standardized_innovation = innovation ./ sqrt(max(real(diag(S)), realmin));
Out.Qd_equiv = zeros(cfg.state_dim);
Out.geometry_alpha = alpha;
Out.geometry_alpha_range = GeomDiag.alpha_range;
Out.geometry_alpha_doppler = GeomDiag.alpha_doppler;
Out.geometry_info_ratio = GeomDiag.info_ratio;
Out.geometry_predicted_channel_variance = GeomDiag.predicted_channel_variance;
Out.geometry_cond_H = GeomDiag.cond_H;
Out.geometry_cond_scale = GeomDiag.cond_scale;
Out.geometry_lambda_pos_min = GeomDiag.lambda_pos_min;
Out.geometry_lambda_vel_min = GeomDiag.lambda_vel_min;
Out.geometry_degraded = GeomDiag.geometry_degraded;
end

function [VBState, Out] = dcs_geometry_ckf_measurement_update_local( ...
    P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, H, cfg, VBState)
innovation = Z_meas - Z_pred;
[alpha, R_geom_scaled, GeomDiag] = apply_geometry_info_scaling( ...
    H, P_pred, nominal_radar_cov, cfg.geometry_info_scaling);
S_nom = stabilize_meas_cov(Pzz_prior + R_geom + nominal_radar_cov);
if ~isfield(VBState, 'temporal_dcs') || isempty(VBState.temporal_dcs)
    VBState.temporal_dcs = struct('s', 1.0);
end
[dcs_scale_ratio, VBState.temporal_dcs, DCSDiag] = apply_temporal_dcs_scale( ...
    innovation, S_nom, VBState.temporal_dcs, cfg.temporal_dcs);
R_radar_eq = dcs_scale_ratio * R_geom_scaled;
S = stabilize_meas_cov(Pzz_prior + R_geom + R_radar_eq);
K = Pxz / S;
x_post = K * innovation;
P_post = project_spd(P_pred - K * S * K', 1e-10);

Out = struct();
Out.x_post = x_post;
Out.P_post = P_post;
Out.K = K;
Out.R_radar_eq = R_radar_eq;
Out.R_used = R_geom + R_radar_eq;
Out.mix_scale = DCSDiag.s;
Out.iter_count = 1;
Out.y_inlier = DCSDiag.s;
Out.lambda_outlier = 1.0;
Out.trace_b = NaN;
Out.trace_pzz_post = NaN;
Out.trace_s = trace(S);
Out.maha = innovation' * (S \ innovation);
Out.radar_scale_ratio = dcs_scale_ratio * mean(1 ./ max(alpha, realmin));
Out.standardized_innovation = innovation ./ sqrt(max(real(diag(S_nom)), realmin));
Out.Qd_equiv = zeros(cfg.state_dim);
Out.temporal_dcs_s = DCSDiag.s;
Out.temporal_dcs_s_raw = DCSDiag.s_raw;
Out.temporal_dcs_d2 = DCSDiag.d2;
Out.temporal_dcs_scale_ratio = DCSDiag.scale_ratio;
Out.temporal_dcs_switch_active = DCSDiag.switch_active;
Out.temporal_dcs_low_s_run_count = DCSDiag.low_s_run_count;
Out.temporal_dcs_residual_cost = DCSDiag.residual_cost;
Out.temporal_dcs_switch_prior_cost = DCSDiag.switch_prior_cost;
Out.temporal_dcs_information_ratio = DCSDiag.information_ratio;
Out.geometry_alpha = alpha;
Out.geometry_alpha_range = GeomDiag.alpha_range;
Out.geometry_alpha_doppler = GeomDiag.alpha_doppler;
Out.geometry_info_ratio = GeomDiag.info_ratio;
Out.geometry_predicted_channel_variance = GeomDiag.predicted_channel_variance;
Out.geometry_cond_H = GeomDiag.cond_H;
Out.geometry_cond_scale = GeomDiag.cond_scale;
Out.geometry_lambda_pos_min = GeomDiag.lambda_pos_min;
Out.geometry_lambda_vel_min = GeomDiag.lambda_vel_min;
Out.geometry_degraded = GeomDiag.geometry_degraded;
end

function Out = huber_ckf_measurement_update_local(P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, cfg)
innovation = Z_meas - Z_pred;
S_nom = stabilize_meas_cov(Pzz_prior + R_geom + nominal_radar_cov);
[weights, scales, standardized_innovation] = compute_huber_measurement_scaling(innovation, S_nom, cfg.huber);
R_radar_eq = diag(diag(nominal_radar_cov) .* scales);
R_used = stabilize_meas_cov(Pzz_prior + R_geom + R_radar_eq) - Pzz_prior;
S = stabilize_meas_cov(Pzz_prior + R_geom + R_radar_eq);
K = Pxz / S;
x_post = K * innovation;
P_post = project_spd(P_pred - K * S * K', 1e-10);

Out = struct();
Out.x_post = x_post;
Out.P_post = P_post;
Out.K = K;
Out.R_radar_eq = R_radar_eq;
Out.R_used = R_geom + R_radar_eq;
Out.mix_scale = mean(weights);
Out.iter_count = 1;
Out.y_inlier = 1.0;
Out.lambda_outlier = 1.0;
Out.trace_b = NaN;
Out.trace_pzz_post = NaN;
Out.trace_s = trace(S);
Out.maha = innovation' * (S \ innovation);
Out.radar_scale_ratio = mean(scales);
Out.robust_weights = weights;
Out.standardized_innovation = standardized_innovation;
Out.Qd_equiv = zeros(cfg.state_dim);
end

function Out = block_huber_rfoc_measurement_update_local(P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, cfg)
% Position rows use Huber-CKF gain; velocity and remaining rows use nominal RFOC gain.
innovation = Z_meas - Z_pred;
NominalOut = ckf_measurement_update_local(P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, cfg);
HuberOut = huber_ckf_measurement_update_local(P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, cfg);

K = NominalOut.K;
K(1:3, :) = HuberOut.K(1:3, :);
x_post = K * innovation;

S_nom = stabilize_meas_cov(Pzz_prior + NominalOut.R_used);
P_post = P_pred - K * Pxz' - Pxz * K' + K * S_nom * K';
P_post = project_spd(P_post, 1e-10);

Out = NominalOut;
Out.x_post = x_post;
Out.P_post = P_post;
Out.K = K;
Out.mix_scale = mean(HuberOut.robust_weights);
Out.y_inlier = mean(HuberOut.robust_weights);
Out.robust_weights = HuberOut.robust_weights;
Out.standardized_innovation = HuberOut.standardized_innovation;
Out.radar_scale_ratio = mean(HuberOut.radar_scale_ratio);
Out.state_block_rows_huber = 1:3;
Out.state_block_rows_nominal = 4:cfg.state_dim;
end

function Out = studentt_ckf_measurement_update_local(P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, cfg)
innovation = Z_meas - Z_pred;
S_nom = stabilize_meas_cov(Pzz_prior + R_geom + nominal_radar_cov);
[weights, scales, standardized_innovation] = compute_studentt_measurement_scaling(innovation, S_nom, cfg.studentt);
R_radar_eq = diag(diag(nominal_radar_cov) .* scales);
R_used = stabilize_meas_cov(Pzz_prior + R_geom + R_radar_eq) - Pzz_prior;
S = stabilize_meas_cov(Pzz_prior + R_geom + R_radar_eq);
K = Pxz / S;
x_post = K * innovation;
P_post = project_spd(P_pred - K * S * K', 1e-10);

Out = struct();
Out.x_post = x_post;
Out.P_post = P_post;
Out.K = K;
Out.R_radar_eq = R_radar_eq;
Out.R_used = R_used;
Out.mix_scale = mean(weights);
Out.iter_count = 1;
Out.y_inlier = mean(weights);
Out.lambda_outlier = 1.0;
Out.trace_b = NaN;
Out.trace_pzz_post = NaN;
Out.trace_s = trace(S);
Out.maha = innovation' * (S \ innovation);
Out.radar_scale_ratio = mean(scales);
Out.robust_weights = weights;
Out.standardized_innovation = standardized_innovation;
Out.Qd_equiv = zeros(cfg.state_dim);
end

function [weights, scales, standardized_innovation] = compute_studentt_measurement_scaling(innovation, S_nom, studentt_cfg)
nu = max(get_cfg_value(studentt_cfg, 'dof', 1.0), 1e-6);
min_scale = max(get_cfg_value(studentt_cfg, 'min_scale', 1.0), 1e-6);
max_scale = max(get_cfg_value(studentt_cfg, 'max_scale', 9.0), min_scale);
mode_name = get_cfg_string(studentt_cfg, 'scale_mode', 'channel');

S_nom = stabilize_meas_cov(S_nom);
innovation = innovation(:);
standardized_innovation = innovation ./ sqrt(max(real(diag(S_nom)), realmin));
if strcmpi(mode_name, "radial")
    d2 = max(real(innovation' * (S_nom \ innovation)), 0);
    scale = (nu + d2) / (nu + numel(innovation));
    scales = repmat(scale, numel(innovation), 1);
else
    u2 = abs(standardized_innovation).^2;
    scales = (nu + u2) ./ (nu + 1);
end
scales = min(max(real(scales(:)), min_scale), max_scale);
weights = 1 ./ max(scales, realmin);
end

function Out = md_scale_ckf_measurement_update_local(P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, cfg)
innovation = Z_meas - Z_pred;
S_nom = stabilize_meas_cov(Pzz_prior + R_geom + nominal_radar_cov);
d2 = max(real(innovation' * (S_nom \ innovation)), 0);
threshold = max(get_cfg_value(cfg.md_scale, 'threshold', 5.99), eps);
scale_power = max(get_cfg_value(cfg.md_scale, 'scale_power', 1.0), 0);
max_scale = max(get_cfg_value(cfg.md_scale, 'max_scale', 100.0), 1.0);
scale = min(max((d2 / threshold) ^ scale_power, 1.0), max_scale);
R_radar_eq = scale * nominal_radar_cov;

Out = scaled_r_ckf_measurement_update_local( ...
    P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, R_radar_eq, cfg);
Out.mix_scale = 1 / max(scale, realmin);
Out.y_inlier = double(scale <= 1.0 + 1e-12);
Out.lambda_outlier = scale;
Out.robust_weights = repmat(Out.mix_scale, cfg.meas_dim, 1);
Out.standardized_innovation = innovation ./ sqrt(max(real(diag(S_nom)), realmin));
end

function [VBState, Out] = beta_bernoulli_ckf_measurement_update_local( ...
    P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, cfg, VBState)

bb = cfg.beta_bernoulli;
alpha0 = max(get_cfg_value(bb, 'alpha0', 9.0), 1e-6);
beta0 = max(get_cfg_value(bb, 'beta0', 1.0), 1e-6);
rho = min(max(get_cfg_value(bb, 'rho', 0.98), 0.0), 1.0);
outlier_scale = max(get_cfg_value(bb, 'outlier_scale', 100.0), 1.0);
min_prob = min(max(get_cfg_value(bb, 'min_prob', 1e-3), 0), 0.49);

if ~isfield(VBState, 'bb_alpha') || ~isfinite(VBState.bb_alpha)
    VBState.bb_alpha = alpha0;
end
if ~isfield(VBState, 'bb_beta') || ~isfinite(VBState.bb_beta)
    VBState.bb_beta = beta0;
end
prior_inlier = min(max(VBState.bb_alpha / max(VBState.bb_alpha + VBState.bb_beta, realmin), ...
    min_prob), 1 - min_prob);

R_nominal = nominal_radar_cov;
R_inflated = outlier_scale * nominal_radar_cov;
[OutNominal, log_like_nominal] = ckf_update_with_loglike( ...
    P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, R_nominal, cfg);
[OutInflated, log_like_inflated] = ckf_update_with_loglike( ...
    P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, R_inflated, cfg);

mu = normalize_log_probability([ ...
    log(max(prior_inlier, realmin)) + log_like_nominal; ...
    log(max(1 - prior_inlier, realmin)) + log_like_inflated]);
p_inlier = min(max(mu(1), min_prob), 1 - min_prob);

VBState.bb_alpha = rho * VBState.bb_alpha + p_inlier;
VBState.bb_beta = rho * VBState.bb_beta + (1 - p_inlier);

x_nom = OutNominal.x_post;
x_inf = OutInflated.x_post;
x_post = p_inlier * x_nom + (1 - p_inlier) * x_inf;
P_post = mix_covariance_pair(OutNominal.P_post, x_nom, OutInflated.P_post, x_inf, ...
    x_post, [p_inlier; 1 - p_inlier]);
K = p_inlier * OutNominal.K + (1 - p_inlier) * OutInflated.K;
R_radar_eq = project_spd(p_inlier * R_nominal + (1 - p_inlier) * R_inflated, 1e-10);
innovation = Z_meas - Z_pred;
S_eff = stabilize_meas_cov(Pzz_prior + R_geom + R_radar_eq);

Out = struct();
Out.x_post = x_post;
Out.P_post = P_post;
Out.K = K;
Out.R_radar_eq = R_radar_eq;
Out.R_used = R_geom + R_radar_eq;
Out.mix_scale = p_inlier;
Out.iter_count = 1;
Out.y_inlier = p_inlier;
Out.lambda_outlier = 1 - p_inlier;
Out.trace_b = NaN;
Out.trace_pzz_post = NaN;
Out.trace_s = trace(S_eff);
Out.maha = innovation' * (S_eff \ innovation);
Out.radar_scale_ratio = trace(nominal_radar_cov \ R_radar_eq) / cfg.meas_dim;
Out.robust_weights = repmat(p_inlier, cfg.meas_dim, 1);
Out.standardized_innovation = innovation ./ sqrt(max(real(diag(Pzz_prior + R_geom + R_nominal)), realmin));
Out.Qd_equiv = zeros(cfg.state_dim);
Out.r_gate_active = 1 - p_inlier;
Out.r_gate_nis = Out.maha;
Out.r_gate_max_u = max(abs(Out.standardized_innovation));
Out.bb_prior_inlier = prior_inlier;
Out.bb_alpha = VBState.bb_alpha;
Out.bb_beta = VBState.bb_beta;
Out.bb_log_like_nominal = log_like_nominal;
Out.bb_log_like_outlier = log_like_inflated;
end

function Out = mcc_ckf_measurement_update_local(P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, cfg)
innovation = Z_meas - Z_pred;
S_nom = stabilize_meas_cov(Pzz_prior + R_geom + nominal_radar_cov);
[weights, scales, standardized_innovation] = compute_mcc_measurement_scaling(innovation, S_nom, cfg.mcc);
R_radar_eq = diag(diag(nominal_radar_cov) .* scales);

Out = scaled_r_ckf_measurement_update_local( ...
    P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, R_radar_eq, cfg);
Out.mix_scale = mean(weights);
Out.y_inlier = mean(weights);
Out.lambda_outlier = 1.0;
Out.robust_weights = weights;
Out.standardized_innovation = standardized_innovation;
end

function [weights, scales, standardized_innovation] = compute_mcc_measurement_scaling(innovation, S_nom, mcc_cfg)
kernel_width = max(get_cfg_value(mcc_cfg, 'kernel_width', 2.5), 1e-6);
min_weight = min(max(get_cfg_value(mcc_cfg, 'min_weight', 0.05), 1e-6), 1.0);
max_scale = max(get_cfg_value(mcc_cfg, 'max_scale', 50.0), 1.0);
mode_name = get_cfg_string(mcc_cfg, 'scale_mode', 'channel');

S_nom = stabilize_meas_cov(S_nom);
innovation = innovation(:);
standardized_innovation = innovation ./ sqrt(max(real(diag(S_nom)), realmin));
if strcmpi(mode_name, "radial")
    d2 = max(real(innovation' * (S_nom \ innovation)), 0);
    weight = exp(-0.5 * d2 / kernel_width^2);
    weights = repmat(weight, numel(innovation), 1);
else
    weights = exp(-0.5 * abs(standardized_innovation).^2 / kernel_width^2);
end
weights = min(max(real(weights(:)), min_weight), 1.0);
scales = min(max(1 ./ max(weights, realmin), 1.0), max_scale);
end

function Out = scaled_r_ckf_measurement_update_local( ...
    P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, R_radar_eq, cfg)
innovation = Z_meas - Z_pred;
S = stabilize_meas_cov(Pzz_prior + R_geom + R_radar_eq);
K = Pxz / S;
x_post = K * innovation;
P_post = project_spd(P_pred - K * S * K', 1e-10);

Out = struct();
Out.x_post = x_post;
Out.P_post = P_post;
Out.K = K;
Out.R_radar_eq = R_radar_eq;
Out.R_used = R_geom + R_radar_eq;
Out.mix_scale = 1.0;
Out.iter_count = 1;
Out.y_inlier = 1.0;
Out.lambda_outlier = 1.0;
Out.trace_b = NaN;
Out.trace_pzz_post = NaN;
Out.trace_s = trace(S);
Out.maha = innovation' * (S \ innovation);
Out.radar_scale_ratio = trace(nominal_radar_cov \ R_radar_eq) / cfg.meas_dim;
Out.Qd_equiv = zeros(cfg.state_dim);
end

function [VBState, Out] = gain_gated_ckf_measurement_update_local( ...
    P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, nominal_radar_cov, cfg, VBState)

innovation = Z_meas - Z_pred;
R_radar_eq = nominal_radar_cov;
R_used = R_geom + R_radar_eq;
S = stabilize_meas_cov(Pzz_prior + R_used);
K_nominal = Pxz / S;

Gate = default_r_gate_info();
if is_r_gate_enabled(cfg)
    [VBState, Gate] = update_r_gate_state(VBState, innovation, S, cfg);
end

shrink_factor = 1.0;
if Gate.active
    shrink_factor = min(max(get_cfg_value(cfg, 'r_gain_shrink_factor', 0.30), 0), 1);
end
K = shrink_factor * K_nominal;
x_post = K * innovation;

P_post = P_pred - K * Pxz' - Pxz * K' + K * S * K';
P_post = project_spd(P_post, 1e-10);

Out = struct();
Out.x_post = x_post;
Out.P_post = P_post;
Out.K = K;
Out.R_radar_eq = R_radar_eq;
Out.R_used = R_used;
Out.mix_scale = shrink_factor;
Out.iter_count = 1;
Out.y_inlier = 1.0;
Out.lambda_outlier = 1.0;
Out.trace_b = NaN;
Out.trace_pzz_post = NaN;
Out.trace_s = trace(S);
Out.maha = innovation' * (S \ innovation);
Out.radar_scale_ratio = 1.0;
Out.standardized_innovation = innovation ./ sqrt(max(real(diag(S)), realmin));
Out.Qd_equiv = zeros(cfg.state_dim);
Out = attach_r_gate_info(Out, Gate);
end

function [VBState, Out] = vb_outlier_update_local( ...
    SigmaPred, P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, ...
    nom_p_prior, nom_v_prior, landmark_pos, wavelength, ...
    R_geom, cfg, VBState)

m = cfg.meas_dim;
t_prior = cfg.rho * (VBState.t_post - m - 1) + m + 1;
T_prior = cfg.rho * VBState.T_post;
T_prior = project_spd(T_prior, 1e-10);
E_Rinv = t_prior * pinv(T_prior);
t_eff = t_prior;
T_eff = T_prior;
E_y = initial_inlier_probability(cfg);
E_lambda = 1.0;
E_log_lambda = 0.0;

a_pi = cfg.e0;
b_pi = 1 - cfg.e0;
[E_log_pi, E_log_1m_pi] = bernoulli_log_expectations(a_pi, b_pi, cfg);

x_post = zeros(cfg.state_dim, 1);
P_post = P_pred;
K = zeros(cfg.state_dim, m);
R_radar_eq = cfg.nominal_radar_cov;
R_used = R_geom + R_radar_eq;
mix_scale = 1.0;
radar_scale_ratio = 1.0;

Gate = default_r_gate_info();
if is_r_gate_enabled(cfg)
    S_gate = stabilize_meas_cov(Pzz_prior + R_geom + cfg.nominal_radar_cov);
    [VBState, Gate] = update_r_gate_state(VBState, measurement_residual_local(Z_meas, Z_pred, cfg), S_gate, cfg);
    if ~Gate.active
        if isfield(cfg, 'r_gate_reset_on_inactive') && logical(cfg.r_gate_reset_on_inactive)
            VBState = reset_vb_iw_state(VBState, cfg);
        end
        Out = ckf_measurement_update_local( ...
            P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, cfg.nominal_radar_cov, cfg);
        Out = attach_r_gate_info(Out, Gate);
        return;
    end
end

for iter = 1:cfg.vb_max_iters
    mix_scale = E_y + (1 - E_y) * E_lambda;
    mix_scale = min(max(mix_scale, cfg.min_inlier_prob), cfg.max_scale_mix);
    raw_radar_cov = vb_effective_measurement_covariance(E_Rinv, T_eff, t_eff, m, cfg) / mix_scale;
    [R_radar_eq, radar_scale_ratio] = project_radar_covariance(raw_radar_cov, cfg);
    R_radar_eq = apply_r_gate_channel_mask(R_radar_eq, cfg.nominal_radar_cov, Gate);
    radar_scale_ratio = trace(cfg.nominal_radar_cov \ R_radar_eq) / m;
    R_used = stabilize_meas_cov(Pzz_prior + R_geom + R_radar_eq) - Pzz_prior;
    S = stabilize_meas_cov(Pzz_prior + R_geom + R_radar_eq);
    K = Pxz / S;
    x_prev = x_post;
    x_post = K * measurement_residual_local(Z_meas, Z_pred, cfg);
    P_post = project_spd(P_pred - K * S * K', 1e-10);

    [res_post, Pzz_post] = posterior_measurement_scatter_local( ...
        x_post, P_post, Z_meas, nom_p_prior, nom_v_prior, landmark_pos, wavelength, cfg);
    B_mat = project_spd(res_post * res_post' + Pzz_post, 1e-10);
    B_eff = project_radar_learning_statistic(B_mat, cfg);
    B_eff = apply_r_gate_channel_mask(B_eff, cfg.nominal_radar_cov, Gate);
    maha = max(real(trace(B_mat * E_Rinv)), 1e-10);

    logit_denom = 0.5 * m * E_log_lambda - 0.5 * (E_lambda - 1) * maha + ...
        E_log_1m_pi - E_log_pi;
    E_y = 1 / (1 + exp(min(max(logit_denom, -60), 60)));
    E_y = min(max(E_y, cfg.min_inlier_prob), 1 - cfg.min_inlier_prob);

    a_pi = cfg.e0 + E_y;
    b_pi = (1 - cfg.e0) + (1 - E_y);
    [E_log_pi, E_log_1m_pi] = bernoulli_log_expectations(a_pi, b_pi, cfg);

    a_lambda = 0.5 * cfg.nu + 0.5 * m * (1 - E_y);
    b_lambda = 0.5 * cfg.nu + 0.5 * (1 - E_y) * maha;
    b_lambda = max(b_lambda, 1e-10);
    E_lambda = min(max(a_lambda / b_lambda, cfg.min_lambda), cfg.max_lambda);
    E_log_lambda = psi(a_lambda) - log(b_lambda);

    t_post = t_prior + 1;
    T_post = project_spd(T_prior + (E_y + (1 - E_y) * E_lambda) * B_eff, 1e-10);
    E_Rinv = t_post * pinv(T_post);
    t_eff = t_post;
    T_eff = T_post;

    if norm(x_post - x_prev) < 1e-5 && iter > 2
        break;
    end
end

VBState.t_post = t_post;
VBState.T_post = T_post;

Out = struct();
Out.x_post = x_post;
Out.P_post = P_post;
Out.K = K;
Out.R_radar_eq = R_radar_eq;
Out.R_used = R_geom + R_radar_eq;
Out.mix_scale = mix_scale;
Out.iter_count = iter;
Out.y_inlier = E_y;
Out.lambda_outlier = E_lambda;
Out.trace_b = trace(B_mat);
Out.trace_pzz_post = trace(Pzz_post);
Out.trace_s = trace(S);
Out.maha = maha;
Out.radar_scale_ratio = radar_scale_ratio;
Out.Qd_equiv = zeros(cfg.state_dim);
Out = attach_r_gate_info(Out, Gate);
end

function tf = is_r_gate_enabled(cfg)
tf = isfield(cfg, 'r_gate_enable') && logical(cfg.r_gate_enable);
end

function Gate = default_r_gate_info()
Gate = struct( ...
    'active', false, ...
    'nis', NaN, ...
    'max_u', NaN, ...
    'triggered', false, ...
    'update_count', 0, ...
    'warmup_ready', true, ...
    'window_nis', NaN, ...
    'channel_energy', [], ...
    'window_max_channel_energy', NaN, ...
    'persist_count', 0, ...
    'relative_nis_ratio', NaN, ...
    'channel_relative_ratio', [], ...
    'relative_channel_ratio', NaN, ...
    'channel_glr', [], ...
    'channel_cusum', [], ...
    'channel_active', [], ...
    'baseline_ready', false);
end

function [VBState, Gate] = update_r_gate_state(VBState, innovation, S_gate, cfg)
if ~isfield(VBState, 'r_gate_hold_remaining') || ~isfinite(VBState.r_gate_hold_remaining)
    VBState.r_gate_hold_remaining = 0;
end
if ~isfield(VBState, 'r_gate_update_count') || ~isfinite(VBState.r_gate_update_count)
    VBState.r_gate_update_count = 0;
end
if ~isfield(VBState, 'r_gate_cusum') || numel(VBState.r_gate_cusum) ~= cfg.meas_dim
    VBState.r_gate_cusum = zeros(cfg.meas_dim, 1);
end

S_gate = stabilize_meas_cov(S_gate);
innovation = innovation(:);
u_diag = innovation ./ sqrt(max(real(diag(S_gate)), realmin));
nis = real(innovation' * (S_gate \ innovation));
max_u = max(abs(u_diag));

nis_on = get_cfg_value(cfg, 'r_gate_nis_on', inf);
u_on = get_cfg_value(cfg, 'r_gate_u_on', inf);
hold_updates = max(0, round(get_cfg_value(cfg, 'r_gate_hold_updates', 0)));
warmup_updates = max(0, round(get_cfg_value(cfg, 'r_gate_warmup_updates', 0)));
VBState.r_gate_update_count = VBState.r_gate_update_count + 1;
update_count = VBState.r_gate_update_count;
warmup_ready = update_count > warmup_updates;

VBState = update_r_gate_windows(VBState, nis, u_diag, cfg);
[window_nis, channel_energy, window_max_channel_energy, persist_count, window_ready, window_count] = ...
    summarize_r_gate_windows(VBState, cfg);
[relative_nis_ratio, channel_relative_ratio, relative_channel_ratio, baseline_ready] = ...
    summarize_r_gate_relative_evidence(VBState, window_nis, channel_energy, cfg);
[VBState, channel_glr, channel_cusum] = update_r_gate_channel_likelihood( ...
    VBState, channel_energy, window_ready, window_count, warmup_ready, cfg);
if ~baseline_ready
    VBState.r_gate_cusum = zeros(cfg.meas_dim, 1);
    channel_cusum = zeros(cfg.meas_dim, 1);
end
channel_active = false(cfg.meas_dim, 1);

mode_name = get_cfg_string(cfg, 'r_gate_mode', 'single_frame');
if ismember(mode_name, ["window_credibility", "sliding_window", "window"])
    nis_hard_on = get_cfg_value(cfg, 'r_gate_nis_hard_on', inf);
    u_hard_on = get_cfg_value(cfg, 'r_gate_u_hard_on', inf);
    window_nis_on = get_cfg_value(cfg, 'r_gate_window_nis_on', inf);
    channel_energy_on = get_cfg_value(cfg, 'r_gate_window_channel_energy_on', inf);
    persist_count_on = max(1, round(get_cfg_value(cfg, 'r_gate_persist_count_on', inf)));
    relative_enabled = isfield(cfg, 'r_gate_relative_enable') && logical(cfg.r_gate_relative_enable);
    relative_nis_on = get_cfg_value(cfg, 'r_gate_relative_nis_ratio_on', inf);
    relative_channel_on = get_cfg_value(cfg, 'r_gate_relative_channel_ratio_on', inf);
    channel_enabled = isfield(cfg, 'r_gate_channel_enable') && logical(cfg.r_gate_channel_enable);
    global_window_enabled = ~isfield(cfg, 'r_gate_global_window_enable') || ...
        logical(cfg.r_gate_global_window_enable);
    channel_relative_on = get_cfg_value(cfg, 'r_gate_channel_relative_ratio_on', relative_channel_on);
    channel_glr_on = get_cfg_value(cfg, 'r_gate_channel_glr_on', inf);
    channel_cusum_on = get_cfg_value(cfg, 'r_gate_channel_cusum_on', inf);
    hard_triggered = (nis > nis_hard_on) || (max_u > u_hard_on);
    window_triggered = global_window_enabled && window_ready && ...
        (((window_nis > window_nis_on) && ...
          (window_max_channel_energy > channel_energy_on)) || ...
         (persist_count >= persist_count_on));
    relative_triggered = relative_enabled && window_ready && baseline_ready && ...
        (relative_nis_ratio > relative_nis_on) && ...
        (relative_channel_ratio > relative_channel_on);
    if channel_enabled && window_ready && baseline_ready
        channel_active = ...
            (abs(u_diag(:)) > u_hard_on) | ...
            ((channel_relative_ratio(:) > channel_relative_on) & ...
             ((channel_glr(:) > channel_glr_on) | ...
              (channel_cusum(:) > channel_cusum_on)));
    end
    if ~warmup_ready
        hard_triggered = false;
        window_triggered = false;
        relative_triggered = false;
        channel_active(:) = false;
    end
    triggered = hard_triggered || window_triggered || relative_triggered || any(channel_active);
    if triggered && ~any(channel_active)
        channel_active(:) = true;
    end
else
    triggered = warmup_ready && ((nis > nis_on) || (max_u > u_on));
    if triggered
        channel_active(:) = true;
    end
end

if triggered
    active = true;
    VBState.r_gate_hold_remaining = hold_updates;
elseif VBState.r_gate_hold_remaining > 0
    active = true;
    VBState.r_gate_hold_remaining = VBState.r_gate_hold_remaining - 1;
else
    active = false;
end
VBState = update_r_gate_baseline(VBState, active, window_nis, cfg);

Gate = struct( ...
    'active', active, ...
    'nis', nis, ...
    'max_u', max_u, ...
    'triggered', triggered, ...
    'update_count', update_count, ...
    'warmup_ready', warmup_ready, ...
    'window_nis', window_nis, ...
    'channel_energy', channel_energy, ...
    'window_max_channel_energy', window_max_channel_energy, ...
    'persist_count', persist_count, ...
    'relative_nis_ratio', relative_nis_ratio, ...
    'channel_relative_ratio', channel_relative_ratio, ...
    'relative_channel_ratio', relative_channel_ratio, ...
    'channel_glr', channel_glr, ...
    'channel_cusum', channel_cusum, ...
    'channel_active', channel_active, ...
    'baseline_ready', baseline_ready);
end

function VBState = update_r_gate_windows(VBState, nis, u_diag, cfg)
window_size = max(1, round(get_cfg_value(cfg, 'r_gate_window_size', 1)));
if ~isfield(VBState, 'r_gate_nis_window') || isempty(VBState.r_gate_nis_window)
    VBState.r_gate_nis_window = [];
end
if ~isfield(VBState, 'r_gate_u2_window') || isempty(VBState.r_gate_u2_window)
    VBState.r_gate_u2_window = zeros(numel(u_diag), 0);
end
VBState.r_gate_nis_window = [VBState.r_gate_nis_window(:); nis];
VBState.r_gate_u2_window = [VBState.r_gate_u2_window, abs(u_diag(:)).^2];
if numel(VBState.r_gate_nis_window) > window_size
    VBState.r_gate_nis_window = VBState.r_gate_nis_window(end - window_size + 1:end);
end
if size(VBState.r_gate_u2_window, 2) > window_size
    VBState.r_gate_u2_window = VBState.r_gate_u2_window(:, end - window_size + 1:end);
end
end

function [window_nis, channel_energy, window_max_channel_energy, persist_count, window_ready, window_count] = summarize_r_gate_windows(VBState, cfg)
nis_window = VBState.r_gate_nis_window(:);
nis_window = nis_window(isfinite(nis_window));
min_count = max(1, round(get_cfg_value(cfg, 'r_gate_window_min_count', 1)));
window_count = numel(nis_window);
window_ready = window_count >= min_count;
if isempty(nis_window)
    window_nis = NaN;
    persist_count = 0;
else
    window_nis = mean(nis_window);
    persist_nis_on = get_cfg_value(cfg, 'r_gate_persist_nis_on', inf);
    persist_count = nnz(nis_window > persist_nis_on);
end
u2_window = VBState.r_gate_u2_window;
u2_window = u2_window(:, all(isfinite(u2_window), 1));
if isempty(u2_window)
    channel_energy = nan(cfg.meas_dim, 1);
    window_max_channel_energy = NaN;
else
    channel_energy = mean(u2_window, 2);
    window_max_channel_energy = max(channel_energy);
end
end

function [relative_nis_ratio, channel_relative_ratio, relative_channel_ratio, baseline_ready] = summarize_r_gate_relative_evidence( ...
    VBState, window_nis, channel_energy, cfg)
baseline_nis = get_state_value(VBState, 'r_gate_baseline_nis', cfg.meas_dim);
baseline_channel = get_state_value(VBState, 'r_gate_baseline_channel_energy', ones(cfg.meas_dim, 1));
baseline_nis = max(baseline_nis, cfg.meas_dim);
baseline_channel = max(baseline_channel(:), ones(cfg.meas_dim, 1));
baseline_count = get_state_value(VBState, 'r_gate_baseline_count', 0);
min_count = max(1, round(get_cfg_value(cfg, 'r_gate_baseline_min_count', 1)));
baseline_ready = baseline_count >= min_count;
relative_nis_ratio = window_nis / max(baseline_nis, realmin);
channel_relative_ratio = channel_energy(:) ./ max(baseline_channel(:), realmin);
relative_channel_ratio = max(channel_relative_ratio);
end

function [VBState, channel_glr, channel_cusum] = update_r_gate_channel_likelihood( ...
    VBState, channel_energy, window_ready, window_count, warmup_ready, cfg)
channel_energy = channel_energy(:);
baseline_channel = get_state_value(VBState, 'r_gate_baseline_channel_energy', ones(cfg.meas_dim, 1));
baseline_channel = max(baseline_channel(:), ones(cfg.meas_dim, 1));
ratio = channel_energy ./ max(baseline_channel(:), realmin);
ratio = max(ratio, realmin);
channel_glr = zeros(cfg.meas_dim, 1);
if window_ready && all(isfinite(ratio))
    inflation = ratio > 1;
    channel_glr(inflation) = 0.5 * max(window_count, 1) * ...
        (ratio(inflation) - 1 - log(ratio(inflation)));
end
drift = max(get_cfg_value(cfg, 'r_gate_channel_cusum_drift', 0.0), 0);
if warmup_ready && window_ready
    VBState.r_gate_cusum = max(0, VBState.r_gate_cusum(:) + channel_glr - drift);
else
    VBState.r_gate_cusum = zeros(cfg.meas_dim, 1);
end
channel_cusum = VBState.r_gate_cusum(:);
end

function VBState = update_r_gate_baseline(VBState, active, window_nis, cfg)
if active || ~isfinite(window_nis)
    return;
end
if ~isfield(VBState, 'r_gate_baseline_nis') || ~isfinite(VBState.r_gate_baseline_nis)
    VBState.r_gate_baseline_nis = cfg.meas_dim;
end
if ~isfield(VBState, 'r_gate_baseline_channel_energy') || isempty(VBState.r_gate_baseline_channel_energy)
    VBState.r_gate_baseline_channel_energy = ones(cfg.meas_dim, 1);
end
if ~isfield(VBState, 'r_gate_baseline_count') || ~isfinite(VBState.r_gate_baseline_count)
    VBState.r_gate_baseline_count = 0;
end

u2_window = VBState.r_gate_u2_window;
u2_window = u2_window(:, all(isfinite(u2_window), 1));
if isempty(u2_window)
    return;
end
window_channel = mean(u2_window, 2);
update_ratio_cap = get_cfg_value(cfg, 'r_gate_baseline_update_ratio_cap', inf);
abs_nis_cap = get_cfg_value(cfg, 'r_gate_baseline_abs_nis_cap', inf);
abs_channel_cap = get_cfg_value(cfg, 'r_gate_baseline_abs_channel_cap', inf);
min_count = max(1, round(get_cfg_value(cfg, 'r_gate_baseline_min_count', 1)));
if VBState.r_gate_baseline_count >= min_count
    if window_nis > update_ratio_cap * max(VBState.r_gate_baseline_nis, realmin)
        return;
    end
    if max(window_channel) > update_ratio_cap * max(VBState.r_gate_baseline_channel_energy)
        return;
    end
end
if window_nis > abs_nis_cap || max(window_channel) > abs_channel_cap
    return;
end

alpha = min(max(get_cfg_value(cfg, 'r_gate_baseline_alpha', 0.05), 0), 1);
VBState.r_gate_baseline_nis = (1 - alpha) * VBState.r_gate_baseline_nis + alpha * window_nis;
VBState.r_gate_baseline_channel_energy = ...
    (1 - alpha) * VBState.r_gate_baseline_channel_energy + alpha * window_channel;
VBState.r_gate_baseline_count = VBState.r_gate_baseline_count + 1;
end

function value = get_state_value(State, field_name, default_value)
if isfield(State, field_name) && ~isempty(State.(field_name))
    value = State.(field_name);
else
    value = default_value;
end
end

function VBState = reset_vb_iw_state(VBState, cfg)
hold_remaining = 0;
if isfield(VBState, 'r_gate_hold_remaining')
    hold_remaining = VBState.r_gate_hold_remaining;
end
update_count = 0;
if isfield(VBState, 'r_gate_update_count')
    update_count = VBState.r_gate_update_count;
end
nis_window = [];
u2_window = zeros(cfg.meas_dim, 0);
cusum_state = zeros(cfg.meas_dim, 1);
baseline_nis = cfg.meas_dim;
baseline_channel = ones(cfg.meas_dim, 1);
baseline_count = 0;
if isfield(VBState, 'r_gate_nis_window')
    nis_window = VBState.r_gate_nis_window;
end
if isfield(VBState, 'r_gate_u2_window')
    u2_window = VBState.r_gate_u2_window;
end
if isfield(VBState, 'r_gate_cusum') && numel(VBState.r_gate_cusum) == cfg.meas_dim
    cusum_state = VBState.r_gate_cusum(:);
end
if isfield(VBState, 'r_gate_baseline_nis')
    baseline_nis = VBState.r_gate_baseline_nis;
end
if isfield(VBState, 'r_gate_baseline_channel_energy')
    baseline_channel = VBState.r_gate_baseline_channel_energy;
end
if isfield(VBState, 'r_gate_baseline_count')
    baseline_count = VBState.r_gate_baseline_count;
end
VBState.t_post = cfg.meas_dim + 1 + cfg.tau;
VBState.T_post = cfg.tau * cfg.nominal_radar_cov;
VBState.r_gate_hold_remaining = hold_remaining;
VBState.r_gate_update_count = update_count;
VBState.r_gate_nis_window = nis_window;
VBState.r_gate_u2_window = u2_window;
VBState.r_gate_cusum = cusum_state;
VBState.r_gate_baseline_nis = baseline_nis;
VBState.r_gate_baseline_channel_energy = baseline_channel;
VBState.r_gate_baseline_count = baseline_count;
end

function Out = attach_r_gate_info(Out, Gate)
Out.r_gate_active = double(Gate.active);
Out.r_gate_nis = Gate.nis;
Out.r_gate_max_u = Gate.max_u;
Out.r_gate_update_count = Gate.update_count;
Out.r_gate_warmup_ready = double(Gate.warmup_ready);
Out.r_gate_window_nis = Gate.window_nis;
Out.r_gate_channel_energy = Gate.channel_energy;
Out.r_gate_window_max_channel_energy = Gate.window_max_channel_energy;
Out.r_gate_persist_count = Gate.persist_count;
Out.r_gate_relative_nis_ratio = Gate.relative_nis_ratio;
Out.r_gate_channel_relative_ratio = Gate.channel_relative_ratio;
Out.r_gate_relative_channel_ratio = Gate.relative_channel_ratio;
Out.r_gate_channel_glr = Gate.channel_glr;
Out.r_gate_channel_cusum = Gate.channel_cusum;
Out.r_gate_channel_active = double(Gate.channel_active);
end

function value = get_cfg_value(cfg, field_name, default_value)
if isfield(cfg, field_name) && isfinite(cfg.(field_name))
    value = cfg.(field_name);
else
    value = default_value;
end
end

function value = get_cfg_string(cfg, field_name, default_value)
if isfield(cfg, field_name) && ~isempty(cfg.(field_name))
    value = lower(string(cfg.(field_name)));
else
    value = lower(string(default_value));
end
end

function cfg = set_default_cfg_value(cfg, field_name, default_value)
if ~isfield(cfg, field_name) || isempty(cfg.(field_name))
    cfg.(field_name) = default_value;
end
end

function residual = measurement_residual_local(z, z_ref, cfg)
residual = z(:) - z_ref(:);
if is_sar_rtp_model(cfg) && numel(residual) >= 3
    residual(2) = wrap_to_pi_local(residual(2));
    residual(3) = wrap_to_pi_local(residual(3));
end
end

function z_mean = measurement_mean_local(Z_sigma, cfg)
if is_sar_rtp_model(cfg) && size(Z_sigma, 1) >= 3
    z_mean = mean(Z_sigma, 2);
    z_mean(2) = circular_mean_local(Z_sigma(2, :));
    z_mean(3) = circular_mean_local(Z_sigma(3, :));
else
    z_mean = mean(Z_sigma, 2);
end
end

function Z_dev = measurement_deviation_matrix_local(Z_sigma, z_mean, cfg)
Z_dev = Z_sigma - z_mean(:);
if is_sar_rtp_model(cfg) && size(Z_dev, 1) >= 3
    Z_dev(2, :) = wrap_to_pi_local(Z_dev(2, :));
    Z_dev(3, :) = wrap_to_pi_local(Z_dev(3, :));
end
end

function tf = is_sar_rtp_model(cfg)
tf = isfield(cfg, 'sar_measurement_model') && ...
    ismember(lower(char(string(cfg.sar_measurement_model))), {'rtp', 'range_angle', 'range_az_el'});
end

function mu = circular_mean_local(angle_row)
mu = atan2(mean(sin(angle_row), 'omitnan'), mean(cos(angle_row), 'omitnan'));
end

function angle = wrap_to_pi_local(angle)
angle = mod(angle + pi, 2 * pi) - pi;
end

function Diag = sar_mechanism_diagnostics( ...
    SigmaPred, P_pred, Z_pred_rf, Pzz_rf, Pxz_rf, model_mean, ...
    nom_p_prior, nom_v_prior, landmark_pos, wavelength, R_used, K_rf, cfg)

SigmaCkf = cubature_pts_zero(P_pred);
[Z_pred_ckf, Pzz_ckf, Pxz_ckf] = ckf_measurement_statistics_local( ...
    SigmaCkf, nom_p_prior, nom_v_prior, landmark_pos, wavelength, cfg);
S_ckf = stabilize_meas_cov(Pzz_ckf + R_used);
K_ckf = Pxz_ckf / S_ckf;
if isempty(K_rf) || any(~isfinite(K_rf(:)))
    K_rf = Pxz_rf / stabilize_meas_cov(Pzz_rf + R_used);
end

Info = model_mean.H' * (project_spd(R_used, 1e-10) \ model_mean.H);
[full_rank, full_trace, full_cond, full_crlb] = fisher_block_stats(Info(1:6, 1:6));
[pos_rank, pos_trace, pos_cond, pos_crlb] = fisher_block_stats(Info(1:3, 1:3));
[vel_rank, vel_trace, vel_cond, vel_crlb] = fisher_block_stats(Info(4:6, 4:6));

Diag = struct();
Diag.std_pred_cov_relerr = covariance_relative_error(covariance_from_sigma(SigmaCkf), P_pred);
Diag.rf_pred_cov_relerr = covariance_relative_error(covariance_from_sigma(SigmaPred), P_pred);
Diag.pzz_relerr = safe_matrix_relerr(Pzz_rf, Pzz_ckf);
Diag.pxz_relerr = safe_matrix_relerr(Pxz_rf, Pxz_ckf);
Diag.k_relerr = safe_matrix_relerr(K_rf, K_ckf);
Diag.zpred_diff_norm = norm(measurement_residual_local(Z_pred_rf, Z_pred_ckf, cfg));
Diag.nonlinear_rms_rf = sar_linearization_residual_rms( ...
    SigmaPred, model_mean, nom_p_prior, nom_v_prior, landmark_pos, wavelength, cfg);
Diag.nonlinear_rms_ckf = sar_linearization_residual_rms( ...
    SigmaCkf, model_mean, nom_p_prior, nom_v_prior, landmark_pos, wavelength, cfg);
Diag.pxz_rf_blocks = state_measurement_block_norms(Pxz_rf);
Diag.pxz_ckf_blocks = state_measurement_block_norms(Pxz_ckf);
Diag.k_rf_blocks = state_measurement_block_norms(K_rf);
Diag.k_ckf_blocks = state_measurement_block_norms(K_ckf);
Diag.fisher_rank = [full_rank; pos_rank; vel_rank];
Diag.fisher_trace = [full_trace; pos_trace; vel_trace];
Diag.fisher_cond = [full_cond; pos_cond; vel_cond];
Diag.pseudo_crlb_trace = [full_crlb; pos_crlb; vel_crlb];
end

function rms_by_channel = sar_linearization_residual_rms( ...
    Sigma, model_mean, nom_p_prior, nom_v_prior, landmark_pos, wavelength, cfg)
Sigma = center_sigma_points(Sigma);
n_pts = size(Sigma, 2);
residuals = nan(cfg.meas_dim, n_pts);
for i = 1:n_pts
    model_i = compute_sar_measurement_model( ...
        landmark_pos, nom_p_prior + Sigma(1:3, i), ...
        nom_v_prior + Sigma(4:6, i), wavelength, cfg.sar_measurement_model);
    z_linear = model_mean.z_pred + model_mean.H * Sigma(:, i);
    residuals(:, i) = measurement_residual_local(model_i.z_pred, z_linear, cfg);
end
rms_by_channel = sqrt(mean(residuals .^ 2, 2, 'omitnan'));
end

function vals = state_measurement_block_norms(M)
vals = nan(4, 1);
if size(M, 1) < 6 || size(M, 2) < 2
    return;
end
vals(1) = norm(M(1:3, 1));
vals(2) = norm(M(4:6, 1));
vals(3) = norm(M(1:3, 2));
vals(4) = norm(M(4:6, 2));
end

function relerr = safe_matrix_relerr(A, B)
if any(~isfinite(A(:))) || any(~isfinite(B(:)))
    relerr = NaN;
    return;
end
relerr = norm(A - B, 'fro') / max(norm(B, 'fro'), 1e-12);
end

function [rank_val, trace_val, cond_val, pseudo_crlb_trace] = fisher_block_stats(InfoBlock)
InfoBlock = (InfoBlock + InfoBlock') / 2;
s = svd(InfoBlock);
trace_val = real(trace(InfoBlock));
tol = max(size(InfoBlock)) * eps(max(max(s), 1));
rank_val = sum(s > max(tol, 1e-12));
if rank_val > 0
    s_pos = s(s > max(tol, 1e-12));
    cond_val = max(s_pos) / max(min(s_pos), realmin);
else
    cond_val = Inf;
end
pseudo_crlb_trace = real(trace(pinv(InfoBlock)));
end

function blocks = state_block_indices()
blocks = {1:3, 4:6, 7:9, 10:12, 13:15};
end

function [SigmaPost, P_post_out, Diag] = reconstruct_posterior_sigma_local( ...
    SigmaDynResidual, P_pred, P_post, K, R_used, Qd_equiv, cfg)

Diag = struct();
Diag.post_cov_relerr = NaN;
Diag.target_trace = NaN;
Diag.denominator_trace = NaN;
Diag.used_oc = false;
Diag.delta_block_trace = nan(5, 1);
Diag.p_post_block_trace = nan(5, 1);
Diag.a_plus_block_trace = nan(5, 1);
Diag.post_shrink_ratio = nan(5, 1);
Diag.a_plus_shrink_ratio = nan(5, 1);

if ~cfg.use_resampling_free
    delta_E = zeros(cfg.state_dim);
    A_plus = project_spd(P_post, 1e-10);
    if isfield(cfg, 'use_ckf_oc_like_compensation') && logical(cfg.use_ckf_oc_like_compensation)
        sqrt_obs = diag(sqrt(max(cfg.obs_weights, 0)));
        delta_E = sqrt_obs * (K * R_used * K') * sqrt_obs;
        delta_E = project_spd(delta_E, 1e-10);
        A_plus = project_spd(P_post + delta_E, 1e-10);
        Diag.used_oc = true;
    end
    SigmaPost = cubature_pts_zero(A_plus);
    P_post_out = covariance_from_sigma(SigmaPost);
    Diag.post_cov_relerr = covariance_relative_error(P_post_out, A_plus);
    Diag.target_trace = trace(A_plus);
    Diag.denominator_trace = trace(P_pred);
    [Diag.delta_block_trace, Diag.p_post_block_trace, Diag.a_plus_block_trace, ...
        Diag.post_shrink_ratio, Diag.a_plus_shrink_ratio] = ...
        posterior_reconstruct_block_diag(delta_E, P_post, A_plus, P_pred);
    return;
end

delta_E = zeros(cfg.state_dim);
if cfg.use_observability_constraint
    sqrt_obs = diag(sqrt(max(cfg.obs_weights, 0)));
    delta_E = sqrt_obs * (K * R_used * K') * sqrt_obs;
    delta_E = project_spd(delta_E, 1e-10);
    Diag.used_oc = true;
end

denominator_mode = lower(string(cfg.post_reconstruct_denominator_mode));
switch denominator_mode
    case {"theory_split", "pred_minus_q"}
        A_minus = project_spd(P_pred - Qd_equiv, 1e-10);
    case {"sample_cov", "dyn_sample_cov"}
        A_minus = project_spd(covariance_from_sigma(center_sigma_points(SigmaDynResidual)), 1e-10);
    otherwise
        error('run_zhu_ins_filter_rocrckf:UnknownPostDenominatorMode', ...
            'Unknown post_reconstruct_denominator_mode: %s', char(denominator_mode));
end
if min(eig(A_minus)) < 1e-8
    A_minus = project_spd(P_pred, 1e-10);
end
A_plus = project_spd(P_post + delta_E, 1e-10);

Transform = sqrt_spd_matrix(A_plus) * invsqrt_spd_matrix(A_minus);
SigmaPost = Transform * center_sigma_points(SigmaDynResidual);
SigmaPost = center_sigma_points(SigmaPost);
P_post_out = covariance_from_sigma(SigmaPost);
Diag.post_cov_relerr = covariance_relative_error(P_post_out, A_plus);
Diag.target_trace = trace(A_plus);
Diag.denominator_trace = trace(A_minus);
[Diag.delta_block_trace, Diag.p_post_block_trace, Diag.a_plus_block_trace, ...
    Diag.post_shrink_ratio, Diag.a_plus_shrink_ratio] = ...
    posterior_reconstruct_block_diag(delta_E, P_post, A_plus, P_pred);
end

function [delta_trace, p_post_trace, a_plus_trace, post_ratio, a_plus_ratio] = ...
    posterior_reconstruct_block_diag(delta_E, P_post, A_plus, P_pred)
blocks = state_block_indices();
num_blocks = numel(blocks);
delta_trace = nan(num_blocks, 1);
p_post_trace = nan(num_blocks, 1);
a_plus_trace = nan(num_blocks, 1);
post_ratio = nan(num_blocks, 1);
a_plus_ratio = nan(num_blocks, 1);
for b = 1:num_blocks
    idx = blocks{b};
    pred_trace = max(real(trace(P_pred(idx, idx))), 1e-12);
    delta_trace(b) = real(trace(delta_E(idx, idx)));
    p_post_trace(b) = real(trace(P_post(idx, idx)));
    a_plus_trace(b) = real(trace(A_plus(idx, idx)));
    post_ratio(b) = p_post_trace(b) / pred_trace;
    a_plus_ratio(b) = a_plus_trace(b) / pred_trace;
end
end

function cfg_update = resolve_oc_weights_for_update(cfg, H, ~, R_used)
cfg_update = cfg;
if ~cfg.use_observability_constraint
    return;
end
mode_name = lower(string(cfg.obs_weight_mode));
switch mode_name
    case "fixed"
        return;
    case "sar_geometry_jacobian"
        cfg_update.obs_weights = sar_geometry_jacobian_obs_weights(H, R_used, cfg);
    otherwise
        error('run_zhu_ins_filter_rocrckf:UnknownObsWeightMode', ...
            'Unknown obs_weight_mode: %s', char(mode_name));
end
end

function weights = sar_geometry_jacobian_obs_weights(H, R_used, cfg)
weights = zeros(cfg.state_dim, 1);
if isempty(H) || any(~isfinite(H(:))) || any(~isfinite(R_used(:)))
    return;
end
Info = H' * (project_spd(R_used, 1e-10) \ H);
strength = max(real(diag(Info)), 0);
max_weight = min(max(real(cfg.obs_geometry_max_weight), 0), 10);
weights(1:3) = normalize_weight_block(strength(1:3), max_weight);
weights(4:6) = normalize_weight_block(strength(4:6), max_weight);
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

function Qd_reconstruct = reconstruction_qd(Qd_legacy, Qd_current, cfg)
if isfield(cfg, 'eq23_covariance_split') && logical(cfg.eq23_covariance_split)
    Qd_reconstruct = Qd_current;
else
    Qd_reconstruct = Qd_legacy;
end
end

function P_filter = choose_filter_covariance(P_post, P_sigma_post, cfg)
if isfield(cfg, 'eq23_covariance_split') && logical(cfg.eq23_covariance_split)
    P_filter = project_spd(P_post, 1e-10);
else
    P_filter = project_spd(P_sigma_post, 1e-10);
end
end

function [Z_pred, Pzz_prior, Pxz] = ckf_measurement_statistics_local( ...
    SigmaPred, nom_p_prior, nom_v_prior, landmark_pos, wavelength, cfg)

SigmaPred = center_sigma_points(SigmaPred);
n_pts = size(SigmaPred, 2);
Z_sigma = zeros(cfg.meas_dim, n_pts);
for i = 1:n_pts
    model = compute_sar_measurement_model( ...
        landmark_pos, nom_p_prior + SigmaPred(1:3, i), ...
        nom_v_prior + SigmaPred(4:6, i), wavelength, cfg.sar_measurement_model);
    Z_sigma(:, i) = model.z_pred;
end
Z_pred = measurement_mean_local(Z_sigma, cfg);
X_dev = SigmaPred;
Z_dev = measurement_deviation_matrix_local(Z_sigma, Z_pred, cfg);
Pzz_prior = stabilize_meas_cov((Z_dev * Z_dev') / n_pts);
Pxz = (X_dev * Z_dev') / n_pts;
end

function [res_post, Pzz_post] = posterior_measurement_scatter_local( ...
    x_post, P_post, Z_meas, nom_p_prior, nom_v_prior, landmark_pos, wavelength, cfg)

SigmaPost = cubature_pts_around_mean(x_post, P_post);
n_pts = size(SigmaPost, 2);
Z_sigma = zeros(cfg.meas_dim, n_pts);
for i = 1:n_pts
    model = compute_sar_measurement_model( ...
        landmark_pos, nom_p_prior + SigmaPost(1:3, i), ...
        nom_v_prior + SigmaPost(4:6, i), wavelength, cfg.sar_measurement_model);
    Z_sigma(:, i) = model.z_pred;
end
Z_post = measurement_mean_local(Z_sigma, cfg);
Z_dev = measurement_deviation_matrix_local(Z_sigma, Z_post, cfg);
Pzz_post = stabilize_meas_cov((Z_dev * Z_dev') / n_pts);
res_post = measurement_residual_local(Z_meas, Z_post, cfg);
end

function [VBState, Out] = vb_outlier_update_gnss_local( ...
    SigmaPred, P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, ...
    nom_p_prior, nom_v_prior, R_geom, cfg, VBState)

m = cfg.meas_dim;
t_prior = cfg.rho * (VBState.t_post - m - 1) + m + 1;
T_prior = cfg.rho * VBState.T_post;
T_prior = project_spd(T_prior, 1e-10);
E_Rinv = t_prior * pinv(T_prior);
t_eff = t_prior;
T_eff = T_prior;
E_y = initial_inlier_probability(cfg);
E_lambda = 1.0;
E_log_lambda = 0.0;

a_pi = cfg.e0;
b_pi = 1 - cfg.e0;
[E_log_pi, E_log_1m_pi] = bernoulli_log_expectations(a_pi, b_pi, cfg);

x_post = zeros(cfg.state_dim, 1);
P_post = P_pred;
K = zeros(cfg.state_dim, m);
R_radar_eq = cfg.nominal_radar_cov;
R_used = R_geom + R_radar_eq;
mix_scale = 1.0;
radar_scale_ratio = 1.0;
B_mat = stabilize_meas_cov(Pzz_prior);
Pzz_post = Pzz_prior;
maha = NaN;

Gate = default_r_gate_info();
if is_r_gate_enabled(cfg)
    S_gate = stabilize_meas_cov(Pzz_prior + R_geom + cfg.nominal_radar_cov);
    [VBState, Gate] = update_r_gate_state(VBState, Z_meas - Z_pred, S_gate, cfg);
    if ~Gate.active
        if isfield(cfg, 'r_gate_reset_on_inactive') && logical(cfg.r_gate_reset_on_inactive)
            VBState = reset_vb_iw_state(VBState, cfg);
        end
        Out = ckf_measurement_update_local( ...
            P_pred, Z_meas, Z_pred, Pzz_prior, Pxz, R_geom, cfg.nominal_radar_cov, cfg);
        Out = attach_r_gate_info(Out, Gate);
        return;
    end
end

for iter = 1:cfg.vb_max_iters
    mix_scale = E_y + (1 - E_y) * E_lambda;
    mix_scale = min(max(mix_scale, cfg.min_inlier_prob), cfg.max_scale_mix);
    raw_radar_cov = vb_effective_measurement_covariance(E_Rinv, T_eff, t_eff, m, cfg) / mix_scale;
    [R_radar_eq, radar_scale_ratio] = project_radar_covariance(raw_radar_cov, cfg);
    R_radar_eq = apply_r_gate_channel_mask(R_radar_eq, cfg.nominal_radar_cov, Gate);
    radar_scale_ratio = trace(cfg.nominal_radar_cov \ R_radar_eq) / m;
    R_used = stabilize_meas_cov(Pzz_prior + R_geom + R_radar_eq) - Pzz_prior;
    S = stabilize_meas_cov(Pzz_prior + R_geom + R_radar_eq);
    K = Pxz / S;
    x_prev = x_post;
    x_post = K * (Z_meas - Z_pred);
    P_post = project_spd(P_pred - K * S * K', 1e-10);

    [res_post, Pzz_post] = posterior_measurement_scatter_gnss_local( ...
        x_post, P_post, Z_meas, nom_p_prior, nom_v_prior);
    B_mat = project_spd(res_post * res_post' + Pzz_post, 1e-10);
    B_eff = project_radar_learning_statistic(B_mat, cfg);
    B_eff = apply_r_gate_channel_mask(B_eff, cfg.nominal_radar_cov, Gate);
    maha = max(real(trace(B_mat * E_Rinv)), 1e-10);

    logit_denom = 0.5 * m * E_log_lambda - 0.5 * (E_lambda - 1) * maha + ...
        E_log_1m_pi - E_log_pi;
    E_y = 1 / (1 + exp(min(max(logit_denom, -60), 60)));
    E_y = min(max(E_y, cfg.min_inlier_prob), 1 - cfg.min_inlier_prob);

    a_pi = cfg.e0 + E_y;
    b_pi = (1 - cfg.e0) + (1 - E_y);
    [E_log_pi, E_log_1m_pi] = bernoulli_log_expectations(a_pi, b_pi, cfg);

    a_lambda = 0.5 * cfg.nu + 0.5 * m * (1 - E_y);
    b_lambda = 0.5 * cfg.nu + 0.5 * (1 - E_y) * maha;
    b_lambda = max(b_lambda, 1e-10);
    E_lambda = min(max(a_lambda / b_lambda, cfg.min_lambda), cfg.max_lambda);
    E_log_lambda = psi(a_lambda) - log(b_lambda);

    t_post = t_prior + 1;
    T_post = project_spd(T_prior + (E_y + (1 - E_y) * E_lambda) * B_eff, 1e-10);
    E_Rinv = t_post * pinv(T_post);
    t_eff = t_post;
    T_eff = T_post;

    if norm(x_post - x_prev) < 1e-5 && iter > 2
        break;
    end
end

VBState.t_post = t_post;
VBState.T_post = T_post;

Out = struct();
Out.x_post = x_post;
Out.P_post = P_post;
Out.K = K;
Out.R_radar_eq = R_radar_eq;
Out.R_used = R_geom + R_radar_eq;
Out.mix_scale = mix_scale;
Out.iter_count = iter;
Out.y_inlier = E_y;
Out.lambda_outlier = E_lambda;
Out.trace_b = trace(B_mat);
Out.trace_pzz_post = trace(Pzz_post);
Out.trace_s = trace(S);
Out.maha = maha;
Out.radar_scale_ratio = radar_scale_ratio;
Out.Qd_equiv = zeros(cfg.state_dim);
Out = attach_r_gate_info(Out, Gate);
end

function [Z_pred, Pzz_prior, Pxz] = ckf_measurement_statistics_gnss_local( ...
    SigmaPred, nom_p_prior, nom_v_prior)

SigmaPred = center_sigma_points(SigmaPred);
n_pts = size(SigmaPred, 2);
Z_sigma = zeros(6, n_pts);
for i = 1:n_pts
    model = compute_gnss_measurement_model( ...
        nom_p_prior + SigmaPred(1:3, i), ...
        nom_v_prior + SigmaPred(4:6, i));
    Z_sigma(:, i) = model.z_pred;
end
Z_pred = mean(Z_sigma, 2);
X_dev = SigmaPred;
Z_dev = Z_sigma - Z_pred;
Pzz_prior = stabilize_meas_cov((Z_dev * Z_dev') / n_pts);
Pxz = (X_dev * Z_dev') / n_pts;
end

function [res_post, Pzz_post] = posterior_measurement_scatter_gnss_local( ...
    x_post, P_post, Z_meas, nom_p_prior, nom_v_prior)

SigmaPost = cubature_pts_around_mean(x_post, P_post);
n_pts = size(SigmaPost, 2);
Z_sigma = zeros(6, n_pts);
for i = 1:n_pts
    model = compute_gnss_measurement_model( ...
        nom_p_prior + SigmaPost(1:3, i), ...
        nom_v_prior + SigmaPost(4:6, i));
    Z_sigma(:, i) = model.z_pred;
end
Z_post = mean(Z_sigma, 2);
Z_dev = Z_sigma - Z_post;
Pzz_post = stabilize_meas_cov((Z_dev * Z_dev') / n_pts);
res_post = Z_meas - Z_post;
end

function [Phi, Qd] = error_transition_local(f_n_hat, nom_R, dt, Q_noise)
F = zeros(15, 15);
F(1:3, 4:6) = eye(3);
F(4:6, 7:9) = -skew_matrix(f_n_hat);
F(4:6, 13:15) = -nom_R;
F(7:9, 10:12) = -nom_R;
Phi = eye(15) + F * dt;

G = zeros(15, 12);
G(4:6, 4:6) = -nom_R;
G(7:9, 1:3) = -nom_R;
G(10:12, 7:9) = eye(3);
G(13:15, 10:12) = eye(3);
Qd = project_spd(G * Q_noise * G' * dt, 1e-12);
end

function [SigmaPred, SigmaDynResidual, Diag] = predict_sigma_points_rocrckf(SigmaPost, ~, Phi, Qd, P_pred, cfg)
Diag = default_rf_predict_diag();
SigmaPost = center_sigma_points(SigmaPost);
P_dyn_target = project_spd(P_pred - Qd, 1e-10);
if ~cfg.use_resampling_free
    SigmaPred = cubature_pts_zero(P_pred);
    SigmaDynResidual = cubature_pts_zero(P_dyn_target);
    Diag.resampled = true;
    Diag.reason_code = 1;
    Diag.p_res_trace = trace(P_dyn_target);
    Diag.dyn_cov_relerr = covariance_relative_error(covariance_from_sigma(SigmaDynResidual), P_dyn_target);
    Diag.pred_cov_relerr = covariance_relative_error(covariance_from_sigma(SigmaPred), P_pred);
    return;
end

Propagated = Phi * SigmaPost;
Propagated = center_sigma_points(Propagated);
P_res = covariance_from_sigma(Propagated);
Diag.p_res_trace = trace(P_res);
Diag.dyn_cov_relerr = covariance_relative_error(P_res, P_dyn_target);
if any(~isfinite(P_res(:))) || trace(P_res) < max(1e-12, 1e-12 * trace(P_pred))
    SigmaPred = cubature_pts_zero(P_pred);
    SigmaDynResidual = cubature_pts_zero(P_dyn_target);
    Diag.resampled = true;
    Diag.fallback = true;
    Diag.reason_code = 2;
    Diag.pred_cov_relerr = covariance_relative_error(covariance_from_sigma(SigmaPred), P_pred);
    return;
end

Transform = sqrt_spd_matrix(P_pred) * invsqrt_spd_matrix(P_res);
SigmaPred = Transform * Propagated;
SigmaPred = center_sigma_points(SigmaPred);
SigmaDynResidual = Propagated;
Diag.pred_cov_relerr = covariance_relative_error(covariance_from_sigma(SigmaPred), P_pred);
if abs(trace(covariance_from_sigma(SigmaPred)) - trace(P_pred)) > 0.05 * max(trace(P_pred), 1e-8)
    SigmaPred = cubature_pts_zero(P_pred);
    SigmaDynResidual = cubature_pts_zero(P_dyn_target);
    Diag.resampled = true;
    Diag.fallback = true;
    Diag.reason_code = 3;
    Diag.pred_cov_relerr = covariance_relative_error(covariance_from_sigma(SigmaPred), P_pred);
end
end

function Diag = default_rf_predict_diag()
Diag = struct();
Diag.resampled = false;
Diag.fallback = false;
Diag.reason_code = 0;
Diag.p_res_trace = NaN;
Diag.dyn_cov_relerr = NaN;
Diag.pred_cov_relerr = NaN;
end

function Sigma = cubature_pts_zero(P)
n = size(P, 1);
S = sqrt_spd_matrix(P);
Xi = sqrt(n) * [eye(n), -eye(n)];
Sigma = S * Xi;
end

function Sigma = cubature_pts_around_mean(x_mean, P)
Sigma = x_mean + cubature_pts_zero(P);
end

function Sigma = center_sigma_points(Sigma)
Sigma = Sigma - mean(Sigma, 2);
end

function P = covariance_from_sigma(Sigma)
Sigma = center_sigma_points(Sigma);
n_pts = size(Sigma, 2);
P = project_spd((Sigma * Sigma') / max(n_pts, 1), 1e-10);
end

function relerr = covariance_relative_error(P_actual, P_target)
den = max(norm(P_target, 'fro'), 1e-10);
relerr = norm(P_actual - P_target, 'fro') / den;
end

function S = sqrt_spd_matrix(P)
P = project_spd(P, 1e-10);
[V, D] = eig(P);
d = max(real(diag(D)), 1e-10);
S = real(V * diag(sqrt(d)));
end

function S_inv = invsqrt_spd_matrix(P)
P = project_spd(P, 1e-10);
[V, D] = eig(P);
d = max(real(diag(D)), 1e-10);
S_inv = real(V * diag(1 ./ sqrt(d)) * V');
end

function Cov = cap_trace_relative(Cov, nominal_cov, ratio_cap)
Cov = project_spd(Cov, 1e-10);
base_trace = max(trace(nominal_cov), 1e-10);
curr_ratio = trace(Cov) / base_trace;
if curr_ratio > ratio_cap
    Cov = project_spd((ratio_cap / curr_ratio) * Cov, 1e-10);
end
end

function [Cov, scale_ratio] = project_radar_covariance(CovIn, cfg)
mode_name = lower(string(cfg.r_learning_mode));
switch char(mode_name)
    case 'matrix'
        Cov = cap_trace_relative(CovIn, cfg.nominal_radar_cov, cfg.max_r_trace_ratio);
        scale_ratio = trace(Cov) / max(trace(cfg.nominal_radar_cov), 1e-10);
    case {'diag', 'diag_ratio', 'channel_ratio'}
        base_diag = max(real(diag(cfg.nominal_radar_cov)), realmin);
        cov_diag = max(real(diag(CovIn)), realmin);
        ratios = cov_diag ./ base_diag;
        ratios = min(max(ratios, cfg.min_r_scale_ratio), cfg.max_r_scale_ratio);
        Cov = project_spd(diag(base_diag .* ratios), 1e-10);
        scale_ratio = mean(ratios);
    case {'scalar', 'scalar_ratio'}
        whitened_trace = trace(cfg.nominal_radar_cov \ CovIn);
        scale_ratio = whitened_trace / size(CovIn, 1);
        scale_ratio = min(max(scale_ratio, cfg.min_r_scale_ratio), cfg.max_r_scale_ratio);
        Cov = project_spd(scale_ratio * cfg.nominal_radar_cov, 1e-10);
    otherwise
        error('未知 r_learning_mode: %s', char(mode_name));
end
end

function Cov = vb_effective_measurement_covariance(E_Rinv, T_eff, t_eff, m, cfg)
mode_name = "precision_inverse";
if isfield(cfg, 'effective_r_mode') && ~isempty(cfg.effective_r_mode)
    mode_name = lower(string(cfg.effective_r_mode));
end

switch char(mode_name)
    case {'precision_inverse', 'legacy'}
        Cov = project_spd(pinv(E_Rinv), 1e-10);
    case {'iw_mean', 'mean'}
        dof = max(real(t_eff) - m - 1, 1e-6);
        Cov = project_spd(T_eff / dof, 1e-10);
    otherwise
        error('未知 effective_r_mode: %s', char(mode_name));
end
end

function E_y0 = initial_inlier_probability(cfg)
mode_name = "one";
if isfield(cfg, 'initial_inlier_mode') && ~isempty(cfg.initial_inlier_mode)
    mode_name = lower(string(cfg.initial_inlier_mode));
end

switch char(mode_name)
    case {'one', 'legacy'}
        E_y0 = 1.0;
    case {'prior', 'e0'}
        E_y0 = min(max(cfg.e0, cfg.min_inlier_prob), 1 - cfg.min_inlier_prob);
    otherwise
        error('未知 initial_inlier_mode: %s', char(mode_name));
end
end

function [E_log_pi, E_log_1m_pi] = bernoulli_log_expectations(a_pi, b_pi, cfg)
mode_name = "beta_digamma";
if isfield(cfg, 'bernoulli_prior_mode') && ~isempty(cfg.bernoulli_prior_mode)
    mode_name = lower(string(cfg.bernoulli_prior_mode));
end

switch char(mode_name)
    case {'beta_digamma', 'legacy'}
        E_log_pi = psi(a_pi) - psi(a_pi + b_pi);
        E_log_1m_pi = psi(b_pi) - psi(a_pi + b_pi);
    case {'logit_fixed', 'fixed_logit'}
        p_inlier = min(max(cfg.e0, cfg.min_inlier_prob), 1 - cfg.min_inlier_prob);
        E_log_pi = log(p_inlier);
        E_log_1m_pi = log(1 - p_inlier);
    case {'logit_posterior', 'posterior_logit'}
        p_inlier = a_pi / max(a_pi + b_pi, realmin);
        p_inlier = min(max(p_inlier, cfg.min_inlier_prob), 1 - cfg.min_inlier_prob);
        E_log_pi = log(p_inlier);
        E_log_1m_pi = log(1 - p_inlier);
    otherwise
        error('未知 bernoulli_prior_mode: %s', char(mode_name));
end
end

function Cov = project_radar_learning_statistic(CovIn, cfg)
mode_name = lower(string(cfg.r_learning_mode));
switch char(mode_name)
    case 'matrix'
        Cov = CovIn;
    case {'scalar', 'scalar_ratio', 'diag', 'diag_ratio', 'channel_ratio'}
        [Cov, ~] = project_radar_covariance(CovIn, cfg);
    otherwise
        error('未知 r_learning_mode: %s', char(mode_name));
end
end

function Cov = apply_r_gate_channel_mask(CovIn, nominal_cov, Gate)
Cov = project_spd(CovIn, 1e-10);
if ~isfield(Gate, 'channel_active') || isempty(Gate.channel_active)
    return;
end
mask = logical(Gate.channel_active(:));
m = size(Cov, 1);
if numel(mask) ~= m || ~any(mask) || all(mask)
    return;
end
cov_diag = real(diag(Cov));
nom_diag = real(diag(nominal_cov));
cov_diag(~mask) = nom_diag(~mask);
Cov = project_spd(diag(cov_diag), 1e-10);
end

function Cov = stabilize_meas_cov(Cov)
Cov = project_spd(Cov, 1e-10);
jitter = max(1e-8, 1e-10 * trace(Cov));
Cov = project_spd(Cov + jitter * eye(size(Cov)), 1e-10);
end

function P = project_spd(P, floor_value)
P = 0.5 * (P + P');
[V, D] = eig(P);
D = diag(max(real(diag(D)), floor_value));
P = real(V * D * V');
P = 0.5 * (P + P');
end

function Window = init_fixedlag_window()
Window = struct();
Window.time = zeros(1, 0);
Window.pos = zeros(3, 0);
Window.vel = zeros(3, 0);
Window.R = zeros(3, 3, 0);
Window.landmark = zeros(3, 0);
Window.meas = zeros(2, 0);
Window.prefit_residual = zeros(2, 0);
Window.meas_cov = zeros(2, 2, 0);
Window.ba_pos_coeff = zeros(3, 3, 0);
Window.ba_vel_coeff = zeros(3, 3, 0);
Window.pending_ba_pos_jac = zeros(3, 3);
Window.pending_ba_vel_jac = zeros(3, 3);
Window.pending_interval_dt = 0;
Window.wavelength = NaN;
end

function Window = accumulate_fixedlag_bias_sensitivity(Window, nom_R, dt_imu)
if ~isfield(Window, 'pending_ba_pos_jac')
    Window.pending_ba_pos_jac = zeros(3, 3);
    Window.pending_ba_vel_jac = zeros(3, 3);
    Window.pending_interval_dt = 0;
end
dt = max(dt_imu, eps);
Window.pending_ba_pos_jac = Window.pending_ba_pos_jac + ...
    Window.pending_ba_vel_jac * dt - 0.5 * nom_R * dt^2;
Window.pending_ba_vel_jac = Window.pending_ba_vel_jac - nom_R * dt;
Window.pending_interval_dt = Window.pending_interval_dt + dt;
end

function [Window, Correction, FLDiag] = update_fixedlag_window_and_feedback( ...
    Window, Scene, cfg, k, best_idx, Z_meas, nom_p, nom_v, nom_R, prefit_residual)
landmark_pos = Scene.landmark_map.centers(:, best_idx);
model = compute_sar_measurement_model( ...
    landmark_pos, nom_p, nom_v, Scene.measurement.lambda, cfg.sar_measurement_model);
R_geom = cfg.geom_scale * (Scene.landmark_map.landmark_std^2) * (model.J_lm * model.J_lm');
meas_cov = stabilize_meas_cov(cfg.nominal_radar_cov + R_geom);
if ~isfield(Window, 'pending_ba_pos_jac')
    Window.pending_ba_pos_jac = zeros(3, 3);
    Window.pending_ba_vel_jac = zeros(3, 3);
    Window.pending_interval_dt = 0;
end

Window.wavelength = Scene.measurement.lambda;
Window.time(:, end + 1) = Scene.time_vector(k);
Window.pos(:, end + 1) = nom_p;
Window.vel(:, end + 1) = nom_v;
Window.R(:, :, end + 1) = nom_R;
Window.landmark(:, end + 1) = landmark_pos;
Window.meas(:, end + 1) = Z_meas;
Window.prefit_residual(:, end + 1) = prefit_residual(:);
Window.meas_cov(:, :, end + 1) = meas_cov;
Window.ba_pos_coeff(:, :, end + 1) = -Window.pending_ba_pos_jac;
Window.ba_vel_coeff(:, :, end + 1) = -Window.pending_ba_vel_jac;
Window.pending_ba_pos_jac = zeros(3, 3);
Window.pending_ba_vel_jac = zeros(3, 3);
Window.pending_interval_dt = 0;

max_updates = max(2, round(get_cfg_value(cfg.fixedlag, 'window_updates', 8)));
if numel(Window.time) > max_updates
    keep = (numel(Window.time) - max_updates + 1):numel(Window.time);
    Window.time = Window.time(keep);
    Window.pos = Window.pos(:, keep);
    Window.vel = Window.vel(:, keep);
    Window.R = Window.R(:, :, keep);
    Window.landmark = Window.landmark(:, keep);
    Window.meas = Window.meas(:, keep);
    Window.prefit_residual = Window.prefit_residual(:, keep);
    Window.meas_cov = Window.meas_cov(:, :, keep);
    Window.ba_pos_coeff = Window.ba_pos_coeff(:, :, keep);
    Window.ba_vel_coeff = Window.ba_vel_coeff(:, :, keep);
end

[Correction, FLDiag] = fixedlag_robust_sar_smoother(Window, cfg.fixedlag);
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

function Diag = attach_s5s6_update_diag(Diag, UpdateOut)
if isfield(UpdateOut, 'temporal_dcs_s')
    Diag.temporal_dcs_s = UpdateOut.temporal_dcs_s;
    Diag.temporal_dcs_s_raw = UpdateOut.temporal_dcs_s_raw;
    Diag.temporal_dcs_d2 = UpdateOut.temporal_dcs_d2;
    Diag.temporal_dcs_scale_ratio = UpdateOut.temporal_dcs_scale_ratio;
    Diag.temporal_dcs_switch_active = UpdateOut.temporal_dcs_switch_active;
    Diag.temporal_dcs_low_s_run_count = UpdateOut.temporal_dcs_low_s_run_count;
    Diag.temporal_dcs_residual_cost = UpdateOut.temporal_dcs_residual_cost;
    Diag.temporal_dcs_switch_prior_cost = UpdateOut.temporal_dcs_switch_prior_cost;
    Diag.temporal_dcs_information_ratio = UpdateOut.temporal_dcs_information_ratio;
end
if isfield(UpdateOut, 'geometry_alpha')
    Diag.geometry_alpha = UpdateOut.geometry_alpha;
    Diag.geometry_alpha_range = UpdateOut.geometry_alpha_range;
    Diag.geometry_alpha_doppler = UpdateOut.geometry_alpha_doppler;
    Diag.geometry_info_ratio = UpdateOut.geometry_info_ratio;
    Diag.geometry_predicted_channel_variance = UpdateOut.geometry_predicted_channel_variance;
    Diag.geometry_cond_H = UpdateOut.geometry_cond_H;
    Diag.geometry_cond_scale = UpdateOut.geometry_cond_scale;
    Diag.geometry_lambda_pos_min = UpdateOut.geometry_lambda_pos_min;
    Diag.geometry_lambda_vel_min = UpdateOut.geometry_lambda_vel_min;
    Diag.geometry_degraded = UpdateOut.geometry_degraded;
end
end

function Diag = attach_sar_common_update_diag(Diag, UpdateOut)
if isfield(UpdateOut, 'sar_common_contrib_ratio')
    Diag.sar_common_contrib_ratio = UpdateOut.sar_common_contrib_ratio;
    Diag.sar_common_total_contrib_ratio = UpdateOut.sar_common_total_contrib_ratio;
    Diag.sar_common_Pxc_norm = UpdateOut.sar_common_Pxc_norm;
    Diag.sar_common_Pcc_trace = UpdateOut.sar_common_Pcc_trace;
    Diag.sar_common_nis = UpdateOut.sar_common_nis;
    Diag.sar_common_whitened_innovation = UpdateOut.sar_common_whitened_innovation;
end
if isfield(UpdateOut, 'imm_nominal_prob')
    Diag.imm_nominal_prob = UpdateOut.imm_nominal_prob;
    Diag.imm_inflated_prob = UpdateOut.imm_inflated_prob;
    Diag.imm_prior_nominal_prob = UpdateOut.imm_prior_nominal_prob;
    Diag.imm_prior_inflated_prob = UpdateOut.imm_prior_inflated_prob;
    Diag.imm_log_like_nominal = UpdateOut.imm_log_like_nominal;
    Diag.imm_log_like_inflated = UpdateOut.imm_log_like_inflated;
end
end

function Diag = attach_s5s6_diag_history(Diag, UpdateDiag, k)
if isfield(UpdateDiag, 'temporal_dcs_s')
    Diag.temporal_dcs_s_history(k) = UpdateDiag.temporal_dcs_s;
    Diag.temporal_dcs_s_raw_history(k) = UpdateDiag.temporal_dcs_s_raw;
    Diag.temporal_dcs_d2_history(k) = UpdateDiag.temporal_dcs_d2;
    Diag.temporal_dcs_scale_ratio_history(k) = UpdateDiag.temporal_dcs_scale_ratio;
    Diag.temporal_dcs_switch_active_history(k) = UpdateDiag.temporal_dcs_switch_active;
    Diag.temporal_dcs_low_s_run_count_history(k) = UpdateDiag.temporal_dcs_low_s_run_count;
    Diag.temporal_dcs_residual_cost_history(k) = UpdateDiag.temporal_dcs_residual_cost;
    Diag.temporal_dcs_switch_prior_cost_history(k) = UpdateDiag.temporal_dcs_switch_prior_cost;
    Diag.temporal_dcs_information_ratio_history(k) = UpdateDiag.temporal_dcs_information_ratio;
end
if isfield(UpdateDiag, 'geometry_alpha')
    alpha = UpdateDiag.geometry_alpha(:);
    m = min(numel(alpha), size(Diag.geometry_alpha_history, 1));
    Diag.geometry_alpha_history(1:m, k) = alpha(1:m);
    Diag.geometry_alpha_range_history(k) = UpdateDiag.geometry_alpha_range;
    Diag.geometry_alpha_doppler_history(k) = UpdateDiag.geometry_alpha_doppler;
    info_ratio = UpdateDiag.geometry_info_ratio(:);
    m = min(numel(info_ratio), size(Diag.geometry_info_ratio_history, 1));
    Diag.geometry_info_ratio_history(1:m, k) = info_ratio(1:m);
    pred_var = UpdateDiag.geometry_predicted_channel_variance(:);
    m = min(numel(pred_var), size(Diag.geometry_predicted_channel_variance_history, 1));
    Diag.geometry_predicted_channel_variance_history(1:m, k) = pred_var(1:m);
    Diag.geometry_cond_H_history(k) = UpdateDiag.geometry_cond_H;
    Diag.geometry_cond_scale_history(k) = UpdateDiag.geometry_cond_scale;
    Diag.geometry_lambda_pos_min_history(k) = UpdateDiag.geometry_lambda_pos_min;
    Diag.geometry_lambda_vel_min_history(k) = UpdateDiag.geometry_lambda_vel_min;
    Diag.geometry_degraded_history(k) = UpdateDiag.geometry_degraded;
end
end

function Diag = attach_mechanism_diag_history(Diag, UpdateDiag, k)
scalar_fields = { ...
    'mech_std_pred_cov_relerr', 'mech_rf_pred_cov_relerr', ...
    'mech_pzz_relerr', 'mech_pxz_relerr', 'mech_k_relerr', ...
    'mech_zpred_diff_norm'};
history_fields = { ...
    'mech_std_pred_cov_relerr_history', 'mech_rf_pred_cov_relerr_history', ...
    'mech_pzz_relerr_history', 'mech_pxz_relerr_history', 'mech_k_relerr_history', ...
    'mech_zpred_diff_norm_history'};
for i = 1:numel(scalar_fields)
    if isfield(UpdateDiag, scalar_fields{i})
        Diag.(history_fields{i})(k) = UpdateDiag.(scalar_fields{i});
    end
end

vector_pairs = { ...
    'mech_nonlinear_rms_rf', 'mech_nonlinear_rms_rf_history'; ...
    'mech_nonlinear_rms_ckf', 'mech_nonlinear_rms_ckf_history'; ...
    'mech_pxz_rf_blocks', 'mech_pxz_rf_block_history'; ...
    'mech_pxz_ckf_blocks', 'mech_pxz_ckf_block_history'; ...
    'mech_k_rf_blocks', 'mech_k_rf_block_history'; ...
    'mech_k_ckf_blocks', 'mech_k_ckf_block_history'; ...
    'mech_fisher_rank', 'mech_fisher_rank_history'; ...
    'mech_fisher_trace', 'mech_fisher_trace_history'; ...
    'mech_fisher_cond', 'mech_fisher_cond_history'; ...
    'mech_pseudo_crlb_trace', 'mech_pseudo_crlb_trace_history'; ...
    'oc_delta_block_trace', 'oc_delta_block_trace_history'; ...
    'oc_p_post_block_trace', 'oc_p_post_block_trace_history'; ...
    'oc_a_plus_block_trace', 'oc_a_plus_block_trace_history'; ...
    'oc_post_shrink_ratio', 'oc_post_shrink_ratio_history'; ...
    'oc_a_plus_shrink_ratio', 'oc_a_plus_shrink_ratio_history'};
for i = 1:size(vector_pairs, 1)
    source = vector_pairs{i, 1};
    target = vector_pairs{i, 2};
    if isfield(UpdateDiag, source)
        vals = UpdateDiag.(source)(:);
        m = min(numel(vals), size(Diag.(target), 1));
        Diag.(target)(1:m, k) = vals(1:m);
    end
end
end

function Diag = attach_sar_common_diag_history(Diag, UpdateDiag, k)
if isfield(UpdateDiag, 'sar_common_contrib_ratio')
    Diag.sar_common_contrib_ratio_history(k) = UpdateDiag.sar_common_contrib_ratio;
    Diag.sar_common_total_contrib_ratio_history(k) = UpdateDiag.sar_common_total_contrib_ratio;
    Diag.sar_common_Pxc_norm_history(k) = UpdateDiag.sar_common_Pxc_norm;
    Diag.sar_common_Pcc_trace_history(k) = UpdateDiag.sar_common_Pcc_trace;
    Diag.sar_common_nis_history(k) = UpdateDiag.sar_common_nis;
    white = UpdateDiag.sar_common_whitened_innovation(:);
    m = min(numel(white), size(Diag.sar_common_whitened_innovation_history, 1));
    Diag.sar_common_whitened_innovation_history(1:m, k) = white(1:m);
end
if isfield(UpdateDiag, 'imm_nominal_prob')
    Diag.imm_nominal_prob_history(k) = UpdateDiag.imm_nominal_prob;
    Diag.imm_inflated_prob_history(k) = UpdateDiag.imm_inflated_prob;
    Diag.imm_prior_nominal_prob_history(k) = UpdateDiag.imm_prior_nominal_prob;
    Diag.imm_prior_inflated_prob_history(k) = UpdateDiag.imm_prior_inflated_prob;
    Diag.imm_log_like_nominal_history(k) = UpdateDiag.imm_log_like_nominal;
    Diag.imm_log_like_inflated_history(k) = UpdateDiag.imm_log_like_inflated;
end
end

function Diag = init_filter_diag_rocrckf(N, Scene)
Diag = struct();
m = Scene.measurement.dim;
Diag.R_radar_eq_history = nan(m, m, N);
Diag.R_geom_history = nan(m, m, N);
Diag.R_used_history = nan(m, m, N);
Diag.lambda_bar_history = nan(1, N);
Diag.iter_count_history = zeros(1, N);
Diag.innovation_history = nan(m, N);
Diag.K_history = nan(15, m, N);
Diag.Z_pred_history = nan(m, N);
Diag.Pzz_prior_history = nan(m, m, N);
Diag.Pxz_history = nan(15, m, N);
Diag.P_kalman_post_history = nan(15, 15, N);
Diag.selected_landmark_history = zeros(1, N);
Diag.outlier_mask_history = Scene.measurement.outlier_mask_full;
if isfield(Scene.measurement, 'outage_mask_full')
    Diag.outage_mask_history = Scene.measurement.outage_mask_full;
else
    Diag.outage_mask_history = false(1, N);
end
Diag.measurement_history = nan(m, N);
Diag.true_measurement_history = nan(m, N);
Diag.prior_pos_history = nan(3, N);
Diag.prior_vel_history = nan(3, N);
Diag.P_pred_pos_history = nan(3, 3, N);
Diag.P_pred_vel_history = nan(3, 3, N);
Diag.P_pred_att_history = nan(3, 3, N);
Diag.P_pred_bg_history = nan(3, 3, N);
Diag.P_pred_ba_history = nan(3, 3, N);
Diag.P_pred_history = nan(15, 15, N);
Diag.rf_predict_resampled_history = false(1, N);
Diag.rf_predict_fallback_history = false(1, N);
Diag.rf_predict_reason_history = zeros(1, N);
Diag.rf_predict_p_res_trace_history = nan(1, N);
Diag.rf_predict_dyn_cov_relerr_history = nan(1, N);
Diag.rf_predict_cov_relerr_history = nan(1, N);
Diag.rf_post_cov_relerr_history = nan(1, N);
Diag.rf_post_target_trace_history = nan(1, N);
Diag.rf_post_denominator_trace_history = nan(1, N);
Diag.rf_post_used_oc_history = false(1, N);
Diag.obs_weights_history = nan(15, N);
Diag.mech_std_pred_cov_relerr_history = nan(1, N);
Diag.mech_rf_pred_cov_relerr_history = nan(1, N);
Diag.mech_pzz_relerr_history = nan(1, N);
Diag.mech_pxz_relerr_history = nan(1, N);
Diag.mech_k_relerr_history = nan(1, N);
Diag.mech_zpred_diff_norm_history = nan(1, N);
Diag.mech_nonlinear_rms_rf_history = nan(m, N);
Diag.mech_nonlinear_rms_ckf_history = nan(m, N);
Diag.mech_pxz_rf_block_history = nan(4, N);
Diag.mech_pxz_ckf_block_history = nan(4, N);
Diag.mech_k_rf_block_history = nan(4, N);
Diag.mech_k_ckf_block_history = nan(4, N);
Diag.mech_fisher_rank_history = nan(3, N);
Diag.mech_fisher_trace_history = nan(3, N);
Diag.mech_fisher_cond_history = nan(3, N);
Diag.mech_pseudo_crlb_trace_history = nan(3, N);
Diag.oc_delta_block_trace_history = nan(5, N);
Diag.oc_p_post_block_trace_history = nan(5, N);
Diag.oc_a_plus_block_trace_history = nan(5, N);
Diag.oc_post_shrink_ratio_history = nan(5, N);
Diag.oc_a_plus_shrink_ratio_history = nan(5, N);
Diag.y_inlier_history = nan(1, N);
Diag.lambda_outlier_history = nan(1, N);
Diag.trace_b_history = nan(1, N);
Diag.trace_pzz_post_history = nan(1, N);
Diag.trace_s_history = nan(1, N);
Diag.maha_history = nan(1, N);
Diag.radar_scale_ratio_history = nan(1, N);
Diag.r_gate_active_history = false(1, N);
Diag.r_gate_nis_history = nan(1, N);
Diag.r_gate_max_u_history = nan(1, N);
Diag.r_gate_window_nis_history = nan(1, N);
Diag.r_gate_window_max_channel_energy_history = nan(1, N);
Diag.r_gate_persist_count_history = nan(1, N);
Diag.r_gate_relative_nis_ratio_history = nan(1, N);
Diag.r_gate_relative_channel_ratio_history = nan(1, N);
Diag.r_gate_channel_active_history = nan(m, N);
Diag.r_gate_channel_energy_history = nan(m, N);
Diag.r_gate_channel_relative_ratio_history = nan(m, N);
Diag.r_gate_channel_glr_history = nan(m, N);
Diag.r_gate_channel_cusum_history = nan(m, N);
Diag.robust_weights_history = nan(m, N);
Diag.standardized_innovation_history = nan(m, N);
Diag.fixedlag_active_history = false(1, N);
Diag.fixedlag_window_length_history = zeros(1, N);
Diag.fixedlag_pos_correction_norm_history = nan(1, N);
Diag.fixedlag_vel_correction_norm_history = nan(1, N);
Diag.fixedlag_ba_correction_norm_history = nan(1, N);
Diag.fixedlag_range_switch_history = nan(1, N);
Diag.fixedlag_doppler_switch_history = nan(1, N);
Diag.fixedlag_mean_switch_history = nan(1, N);
Diag.fixedlag_feedback_scale_history = nan(1, N);
Diag.fixedlag_iter_count_history = zeros(1, N);
Diag.fixedlag_cost_history = nan(1, N);
Diag.temporal_dcs_s_history = nan(1, N);
Diag.temporal_dcs_s_raw_history = nan(1, N);
Diag.temporal_dcs_d2_history = nan(1, N);
Diag.temporal_dcs_scale_ratio_history = nan(1, N);
Diag.temporal_dcs_switch_active_history = false(1, N);
Diag.temporal_dcs_low_s_run_count_history = nan(1, N);
Diag.temporal_dcs_residual_cost_history = nan(1, N);
Diag.temporal_dcs_switch_prior_cost_history = nan(1, N);
Diag.temporal_dcs_information_ratio_history = nan(1, N);
Diag.geometry_alpha_history = nan(m, N);
Diag.geometry_alpha_range_history = nan(1, N);
Diag.geometry_alpha_doppler_history = nan(1, N);
Diag.geometry_info_ratio_history = nan(m, N);
Diag.geometry_predicted_channel_variance_history = nan(m, N);
Diag.geometry_cond_H_history = nan(1, N);
Diag.geometry_cond_scale_history = nan(1, N);
Diag.geometry_lambda_pos_min_history = nan(1, N);
Diag.geometry_lambda_vel_min_history = nan(1, N);
Diag.geometry_degraded_history = false(1, N);
Diag.sar_common_contrib_ratio_history = nan(1, N);
Diag.sar_common_total_contrib_ratio_history = nan(1, N);
Diag.sar_common_Pxc_norm_history = nan(1, N);
Diag.sar_common_Pcc_trace_history = nan(1, N);
Diag.sar_common_nis_history = nan(1, N);
Diag.sar_common_whitened_innovation_history = nan(m, N);
Diag.imm_nominal_prob_history = nan(1, N);
Diag.imm_inflated_prob_history = nan(1, N);
Diag.imm_prior_nominal_prob_history = nan(1, N);
Diag.imm_prior_inflated_prob_history = nan(1, N);
Diag.imm_log_like_nominal_history = nan(1, N);
Diag.imm_log_like_inflated_history = nan(1, N);
end
