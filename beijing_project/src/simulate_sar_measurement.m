function [Z_meas, Meta] = simulate_sar_measurement(Scene, full_step_idx, best_idx)
% SIMULATE_SAR_MEASUREMENT Create one SAR measurement from the shared scene.

update_idx = Scene.sar_update_id_map(full_step_idx);
if update_idx < 1
    error('simulate_sar_measurement:InvalidStep', 'Current step is not a SAR update step.');
end

assumed_idx = best_idx;
actual_idx = best_idx;
wrong_match_active = false;
if isfield(Scene.measurement, 'wrong_match') && ...
        isfield(Scene.measurement.wrong_match, 'actual_idx_update')
    Plan = Scene.measurement.wrong_match;
    if update_idx <= numel(Plan.actual_idx_update) && Plan.actual_idx_update(update_idx) > 0
        actual_idx = Plan.actual_idx_update(update_idx);
        wrong_match_active = isfield(Plan, 'wrong_mask_update') && Plan.wrong_mask_update(update_idx);
    end
    if update_idx <= numel(Plan.assumed_idx_update) && Plan.assumed_idx_update(update_idx) > 0
        assumed_idx = Plan.assumed_idx_update(update_idx);
    end
end

[actual_lm_pos, actual_lm_nominal] = landmark_position(Scene, actual_idx, update_idx);
[assumed_lm_pos, assumed_lm_nominal] = landmark_position(Scene, assumed_idx, update_idx);

true_p = Scene.truth.p(:, full_step_idx);
true_v = Scene.truth.v(:, full_step_idx);
z_true_actual = sar_measurement_from_landmark(true_p, true_v, actual_lm_pos, Scene.measurement.lambda);
z_true_assumed = sar_measurement_from_landmark(true_p, true_v, assumed_lm_pos, Scene.measurement.lambda);
z_nom_actual = sar_measurement_from_landmark(true_p, true_v, actual_lm_nominal, Scene.measurement.lambda);
z_nom_assumed = sar_measurement_from_landmark(true_p, true_v, assumed_lm_nominal, Scene.measurement.lambda);

sigma_scale = Scene.measurement.sigma_scale_per_update(update_idx);
range_noise = sigma_scale * Scene.measurement.sigma_R * Scene.measurement.range_noise_draws(update_idx);
doppler_noise = sigma_scale * Scene.measurement.sigma_fd * Scene.measurement.doppler_noise_draws(update_idx);
mean_shift = get_outlier_mean_shift(Scene, update_idx);
Z_meas = z_true_actual + [range_noise; doppler_noise] + mean_shift;

Meta = struct();
Meta.update_idx = update_idx;
Meta.actual_landmark_pos = actual_lm_pos;
Meta.assumed_landmark_pos = assumed_lm_pos;
Meta.actual_landmark_nominal = actual_lm_nominal;
Meta.assumed_landmark_nominal = assumed_lm_nominal;
Meta.true_measurement = z_true_actual;
Meta.assumed_true_measurement = z_true_assumed;
Meta.range_noise = range_noise;
Meta.doppler_noise = doppler_noise;
Meta.mean_shift = mean_shift;
Meta.outlier_active = Scene.measurement.outlier_mask_update(update_idx);
Meta.sigma_scale = sigma_scale;
Meta.assumed_idx = assumed_idx;
Meta.actual_idx = actual_idx;
Meta.filter_requested_idx = best_idx;
Meta.wrong_match_active = wrong_match_active;
Meta.delta_z_wrong_match = z_true_actual - z_true_assumed;
Meta.delta_z_wrong_match_nominal = z_nom_actual - z_nom_assumed;
end

function [actual_lm_pos, landmark_nominal] = landmark_position(Scene, landmark_idx, update_idx)
landmark_nominal = Scene.landmark_map.centers(:, landmark_idx);
landmark_noise = Scene.measurement.landmark_noise_draws(:, landmark_idx, update_idx);
actual_lm_pos = landmark_nominal + Scene.landmark_map.landmark_std * landmark_noise;
end

function z = sar_measurement_from_landmark(true_p, true_v, landmark_pos, lambda)
r_true = landmark_pos - true_p;
R_true = max(norm(r_true), 1e-8);
u_R_true = r_true / R_true;
fd_true = (2 / lambda) * (true_v' * u_R_true);
z = [R_true; fd_true];
end

function mean_shift = get_outlier_mean_shift(Scene, update_idx)
mean_shift = zeros(2, 1);
if ~Scene.measurement.outlier_mask_update(update_idx)
    return;
end
if ~isfield(Scene.measurement, 'outlier_model') || ~ismember( ...
        lower(char(string(Scene.measurement.outlier_model))), {'mean_shift', 'mean_shift_variance', 'mixed'})
    return;
end
if isfield(Scene.measurement, 'outlier_mean_shift')
    mean_shift = Scene.measurement.outlier_mean_shift(:);
end
end
