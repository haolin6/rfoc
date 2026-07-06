function [Z_meas, Meta] = simulate_sar_measurement(Scene, full_step_idx, best_idx)
% SIMULATE_SAR_MEASUREMENT Create one SAR measurement from the shared scene.

update_idx = Scene.sar_update_id_map(full_step_idx);
if update_idx < 1
    error('simulate_sar_measurement:InvalidStep', '当前步不是 SAR 更新步。');
end

landmark_nominal = Scene.landmark_map.centers(:, best_idx);
landmark_noise = Scene.measurement.landmark_noise_draws(:, best_idx, update_idx);
actual_lm_pos = landmark_nominal + Scene.landmark_map.landmark_std * landmark_noise;

true_p = Scene.truth.p(:, full_step_idx);
true_v = Scene.truth.v(:, full_step_idx);
measurement_model = get_sar_measurement_model(Scene);
model_true = compute_sar_measurement_model( ...
    actual_lm_pos, true_p, true_v, Scene.measurement.lambda, measurement_model);

sigma_scale = Scene.measurement.sigma_scale_per_update(update_idx);
range_noise = sigma_scale * Scene.measurement.sigma_R * Scene.measurement.range_noise_draws(update_idx);
switch measurement_model
    case 'range_doppler'
        channel_noise = [range_noise; ...
            sigma_scale * Scene.measurement.sigma_fd * Scene.measurement.doppler_noise_draws(update_idx)];
    case {'rtp', 'range_angle', 'range_az_el'}
        channel_noise = [range_noise; ...
            sigma_scale * Scene.measurement.sigma_theta * Scene.measurement.angle_noise_draws(1, update_idx); ...
            sigma_scale * Scene.measurement.sigma_phi * Scene.measurement.angle_noise_draws(2, update_idx)];
    otherwise
        error('simulate_sar_measurement:UnknownModel', ...
            'Unknown SAR measurement model: %s', measurement_model);
end
mean_shift = get_outlier_mean_shift(Scene, update_idx);
Z_meas = model_true.z_pred + channel_noise + mean_shift;
Z_meas = wrap_sar_measurement_if_needed(Z_meas, measurement_model);

Meta = struct();
Meta.update_idx = update_idx;
Meta.actual_landmark_pos = actual_lm_pos;
Meta.true_measurement = model_true.z_pred;
Meta.range_noise = range_noise;
if strcmp(measurement_model, 'range_doppler')
    Meta.doppler_noise = channel_noise(2);
else
    Meta.azimuth_noise = channel_noise(2);
    Meta.elevation_noise = channel_noise(3);
end
Meta.mean_shift = mean_shift;
Meta.outlier_active = Scene.measurement.outlier_mask_update(update_idx);
Meta.sigma_scale = sigma_scale;
end

function measurement_model = get_sar_measurement_model(Scene)
measurement_model = 'range_doppler';
if isfield(Scene, 'measurement') && isfield(Scene.measurement, 'sar_measurement_model') && ...
        ~isempty(Scene.measurement.sar_measurement_model)
    measurement_model = lower(char(string(Scene.measurement.sar_measurement_model)));
end
end

function z = wrap_sar_measurement_if_needed(z, measurement_model)
if ismember(lower(char(string(measurement_model))), {'rtp', 'range_angle', 'range_az_el'}) && numel(z) >= 3
    z(2) = wrap_to_pi_local(z(2));
    z(3) = wrap_to_pi_local(z(3));
end
end

function angle = wrap_to_pi_local(angle)
angle = mod(angle + pi, 2 * pi) - pi;
end

function mean_shift = get_outlier_mean_shift(Scene, update_idx)
mean_shift = zeros(Scene.measurement.dim, 1);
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
