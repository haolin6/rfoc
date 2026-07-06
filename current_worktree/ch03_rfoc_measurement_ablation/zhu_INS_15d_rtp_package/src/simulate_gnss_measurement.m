function [Z_meas, Meta] = simulate_gnss_measurement(Scene, full_step_idx)
% SIMULATE_GNSS_MEASUREMENT Create one 6D GNSS position/velocity measurement.

update_idx = Scene.sar_update_id_map(full_step_idx);
if update_idx < 1
    error('simulate_gnss_measurement:InvalidStep', '当前步不是 GNSS 更新步。');
end

if isfield(Scene.measurement, 'outage_mask_update') && ...
        Scene.measurement.outage_mask_update(update_idx)
    error('simulate_gnss_measurement:OutageStep', '当前 GNSS 更新步处于 outage 窗口。');
end

true_p = Scene.truth.p(:, full_step_idx);
true_v = Scene.truth.v(:, full_step_idx);
true_measurement = [true_p; true_v];

std_vec = [Scene.measurement.gnss_pos_std(:); Scene.measurement.gnss_vel_std(:)];
sigma_scale = Scene.measurement.sigma_scale_per_update(update_idx);
noise_vec = sigma_scale * (std_vec .* Scene.measurement.gnss_noise_draws(:, update_idx));
Z_meas = true_measurement + noise_vec;

Meta = struct();
Meta.update_idx = update_idx;
Meta.true_measurement = true_measurement;
Meta.noise = noise_vec;
Meta.outlier_active = Scene.measurement.outlier_mask_update(update_idx);
Meta.outage_active = false;
Meta.sigma_scale = sigma_scale;
end

