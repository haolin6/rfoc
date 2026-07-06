function [Correction, Diag] = fixedlag_robust_sar_smoother(Window, Cfg)
% FIXEDLAG_ROBUST_SAR_SMOOTHER Robust fixed-lag p/v/ba correction.
%
% Recent SAR p/v states are corrected in a fixed-lag batch and tied by a
% shared accelerometer-bias correction. The motion factors use the
% preintegrated bias-to-p/v sensitivity accumulated during IMU propagation
% when it is available; otherwise they fall back to a one-frame approximation.
% Range and Doppler channels receive separate switch-like robust weights.

M = numel(Window.time);
min_updates = max(2, round(get_cfg_value(Cfg, 'min_updates', 4)));
if M < min_updates
    Correction = empty_correction();
    Diag = empty_diag(M);
    return;
end

state_dim = 6 * M + 3;
x = zeros(state_dim, 1);
weights = ones(2, M);
cost_history = nan(1, max(1, round(get_cfg_value(Cfg, 'max_iters', 5))));
weights = update_switch_weights(Window, Cfg, x);

max_iters = max(1, round(get_cfg_value(Cfg, 'max_iters', 5)));
for iter = 1:max_iters
    [A, b, row_sigma, meas_row_map] = build_linear_system(Window, Cfg, x, weights);
    x_new = solve_damped_ls(A, b, state_dim);
    cost_history(iter) = norm(A * x_new - b)^2;
    x = x_new;
    weights = update_switch_weights(Window, Cfg, x);
    weights = min(max(weights, 0.02), 1.0);
end

last_idx = M;
dp = x(block_index(last_idx, 1:3));
dv = x(block_index(last_idx, 4:6));
dba = x(6 * M + (1:3));

dp = limit_norm(dp, get_cfg_value(Cfg, 'max_pos_correction', 250));
dv = limit_norm(dv, get_cfg_value(Cfg, 'max_vel_correction', 5.0));
dba = limit_norm(dba, get_cfg_value(Cfg, 'max_ba_correction', 0.025));
fallback_gain = min(max(get_cfg_value(Cfg, 'feedback_gain', 0.45), 0), 1);
pos_gain = min(max(get_cfg_value(Cfg, 'pos_feedback_gain', fallback_gain), 0), 1);
vel_gain = min(max(get_cfg_value(Cfg, 'vel_feedback_gain', fallback_gain), 0), 1);
ba_gain = min(max(get_cfg_value(Cfg, 'ba_feedback_gain', fallback_gain), 0), 1);
feedback_scale = compute_feedback_scale(weights, Cfg);

Correction = struct();
Correction.active = true;
Correction.dp = feedback_scale * pos_gain * dp;
Correction.dv = feedback_scale * vel_gain * dv;
Correction.dba = feedback_scale * ba_gain * dba;
Correction.dbg = zeros(3, 1);
Correction.raw_dp = dp;
Correction.raw_dv = dv;
Correction.raw_dba = dba;
Correction.feedback_scale = feedback_scale;

Diag = struct();
Diag.window_length = M;
Diag.iter_count = max_iters;
Diag.cost = cost_history(find(isfinite(cost_history), 1, 'last'));
if isempty(Diag.cost)
    Diag.cost = NaN;
end
Diag.switch_weights = weights;
Diag.last_switch = weights(:, end);
Diag.mean_switch = mean(weights(:), 'omitnan');
Diag.range_switch = mean(weights(1, :), 'omitnan');
Diag.doppler_switch = mean(weights(2, :), 'omitnan');
Diag.feedback_scale = feedback_scale;
Diag.meas_row_map = meas_row_map;
Diag.row_sigma = row_sigma;
end

function feedback_scale = compute_feedback_scale(weights, Cfg)
if ~logical(get_cfg_value(Cfg, 'feedback_switch_enable', false))
    feedback_scale = 1.0;
    return;
end
last_switch = weights(:, end);
raw_scale = min(last_switch(:));
power_value = max(get_cfg_value(Cfg, 'feedback_switch_power', 1.0), 0);
floor_value = min(max(get_cfg_value(Cfg, 'feedback_switch_floor', 0.0), 0), 1);
feedback_scale = max(floor_value, raw_scale ^ power_value);
feedback_scale = min(max(feedback_scale, 0), 1);
end

function [A, b, row_sigma, meas_row_map] = build_linear_system(Window, Cfg, x, weights)
M = numel(Window.time);
state_dim = 6 * M + 3;
rows_max = 2 * M + 6 * max(M - 1, 0) + 6 * M + 3;
A = zeros(rows_max, state_dim);
b = zeros(rows_max, 1);
row_sigma = nan(rows_max, 1);
meas_row_map = zeros(rows_max, 2);
row = 0;

for idx = 1:M
    pos = Window.pos(:, idx);
    vel = Window.vel(:, idx);
    landmark = Window.landmark(:, idx);
    model = compute_sar_measurement_model(landmark, pos, vel, Window.wavelength);
    H = model.H_small;
    innov = Window.meas(:, idx) - model.z_pred;
    cov_diag = max(real(diag(Window.meas_cov(:, :, idx))), realmin);
    delta = x(block_index(idx, 1:6));
    residual = innov - H * delta;
    channel_sigma = sqrt(cov_diag);
    for ch = 1:2
        row = row + 1;
        scale = sqrt(max(weights(ch, idx), 0.02)) / channel_sigma(ch);
        A(row, block_index(idx, 1:6)) = scale * H(ch, :);
        b(row) = scale * innov(ch);
        row_sigma(row) = channel_sigma(ch);
        meas_row_map(row, :) = [idx, ch];
        if ~isfinite(residual(ch))
            b(row) = 0;
        end
    end
end

motion_pos_sigma = get_cfg_value(Cfg, 'motion_pos_sigma', 180);
motion_vel_sigma = get_cfg_value(Cfg, 'motion_vel_sigma', 3.0);
for idx = 1:(M - 1)
    dt = max(Window.time(idx + 1) - Window.time(idx), eps);
    [ba_pos_coeff, ba_vel_coeff] = get_bias_motion_coeff(Window, idx);
    pos_scale = 1 / max(motion_pos_sigma, realmin);
    vel_scale = 1 / max(motion_vel_sigma, realmin);
    for dim = 1:3
        row = row + 1;
        A(row, block_index(idx + 1, dim)) = pos_scale;
        A(row, block_index(idx, dim)) = -pos_scale;
        A(row, block_index(idx, 3 + dim)) = -dt * pos_scale;
        A(row, 6 * M + (1:3)) = ba_pos_coeff(dim, :) * pos_scale;
        b(row) = 0;
        row_sigma(row) = motion_pos_sigma;
    end
    for dim = 1:3
        row = row + 1;
        A(row, block_index(idx + 1, 3 + dim)) = vel_scale;
        A(row, block_index(idx, 3 + dim)) = -vel_scale;
        A(row, 6 * M + (1:3)) = ba_vel_coeff(dim, :) * vel_scale;
        b(row) = 0;
        row_sigma(row) = motion_vel_sigma;
    end
end

pos_prior_sigma = get_cfg_value(Cfg, 'pos_prior_sigma', 300);
vel_prior_sigma = get_cfg_value(Cfg, 'vel_prior_sigma', 4.0);
for idx = 1:M
    for dim = 1:3
        row = row + 1;
        A(row, block_index(idx, dim)) = 1 / max(pos_prior_sigma, realmin);
        b(row) = 0;
        row_sigma(row) = pos_prior_sigma;
    end
    for dim = 1:3
        row = row + 1;
        A(row, block_index(idx, 3 + dim)) = 1 / max(vel_prior_sigma, realmin);
        b(row) = 0;
        row_sigma(row) = vel_prior_sigma;
    end
end

ba_prior_sigma = get_cfg_value(Cfg, 'ba_prior_sigma', 0.05);
for dim = 1:3
    row = row + 1;
    A(row, 6 * M + dim) = 1 / max(ba_prior_sigma, realmin);
    b(row) = 0;
    row_sigma(row) = ba_prior_sigma;
end

A = A(1:row, :);
b = b(1:row);
row_sigma = row_sigma(1:row);
meas_row_map = meas_row_map(1:row, :);
end

function weights = update_switch_weights(Window, Cfg, x)
M = numel(Window.time);
weights = ones(2, M);
robust_c = max(get_cfg_value(Cfg, 'robust_c', 2.5), 1e-3);
loss_name = string(get_cfg_value(Cfg, 'robust_loss', 'cauchy'));
residual_mode = string(get_cfg_value(Cfg, 'switch_residual_mode', 'prefit'));
for idx = 1:M
    model = compute_sar_measurement_model( ...
        Window.landmark(:, idx), Window.pos(:, idx), Window.vel(:, idx), Window.wavelength);
    H = model.H_small;
    if strcmpi(residual_mode, "prefit") && isfield(Window, 'prefit_residual') && ...
            size(Window.prefit_residual, 2) >= idx && all(isfinite(Window.prefit_residual(:, idx)))
        innov = Window.prefit_residual(:, idx);
    else
        innov = Window.meas(:, idx) - model.z_pred;
    end
    delta = x(block_index(idx, 1:6));
    if strcmpi(residual_mode, "postfit")
        residual = innov - H * delta;
    else
        residual = innov;
    end
    sigma = sqrt(max(real(diag(Window.meas_cov(:, :, idx))), realmin));
    u = abs(residual(:)) ./ sigma(:);
    switch lower(loss_name)
        case "tukey"
            w = zeros(2, 1);
            inside = u < robust_c;
            w(inside) = (1 - (u(inside) / robust_c) .^ 2) .^ 2;
            w(~inside) = 0.02;
        case "geman"
            w = 1 ./ (1 + (u / robust_c) .^ 2) .^ 2;
        otherwise
            w = 1 ./ (1 + (u / robust_c) .^ 2);
    end
    weights(:, idx) = w(:);
end
end

function x = solve_damped_ls(A, b, state_dim)
lambda = 1e-8;
lhs = A' * A + lambda * eye(state_dim);
rhs = A' * b;
x = lhs \ rhs;
if any(~isfinite(x))
    x = pinv(lhs) * rhs;
end
end

function idx = block_index(frame_idx, local_idx)
idx = 6 * (frame_idx - 1) + local_idx;
end

function [ba_pos_coeff, ba_vel_coeff] = get_bias_motion_coeff(Window, interval_idx)
next_idx = interval_idx + 1;
if isfield(Window, 'ba_pos_coeff') && size(Window.ba_pos_coeff, 3) >= next_idx && ...
        any(isfinite(Window.ba_pos_coeff(:, :, next_idx)), 'all')
    ba_pos_coeff = Window.ba_pos_coeff(:, :, next_idx);
else
    dt = max(Window.time(next_idx) - Window.time(interval_idx), eps);
    ba_pos_coeff = 0.5 * dt^2 * Window.R(:, :, interval_idx);
end
if isfield(Window, 'ba_vel_coeff') && size(Window.ba_vel_coeff, 3) >= next_idx && ...
        any(isfinite(Window.ba_vel_coeff(:, :, next_idx)), 'all')
    ba_vel_coeff = Window.ba_vel_coeff(:, :, next_idx);
else
    dt = max(Window.time(next_idx) - Window.time(interval_idx), eps);
    ba_vel_coeff = dt * Window.R(:, :, interval_idx);
end
end

function value = get_cfg_value(Cfg, field_name, default_value)
if isstruct(Cfg) && isfield(Cfg, field_name)
    value = Cfg.(field_name);
else
    value = default_value;
end
end

function v = limit_norm(v, max_norm)
if ~isfinite(max_norm) || max_norm <= 0
    return;
end
n = norm(v);
if n > max_norm
    v = v * (max_norm / max(n, realmin));
end
end

function Correction = empty_correction()
Correction = struct();
Correction.active = false;
Correction.dp = zeros(3, 1);
Correction.dv = zeros(3, 1);
Correction.dba = zeros(3, 1);
Correction.dbg = zeros(3, 1);
Correction.raw_dp = zeros(3, 1);
Correction.raw_dv = zeros(3, 1);
Correction.raw_dba = zeros(3, 1);
Correction.feedback_scale = 0;
end

function Diag = empty_diag(M)
Diag = struct();
Diag.window_length = M;
Diag.iter_count = 0;
Diag.cost = NaN;
Diag.switch_weights = nan(2, max(M, 1));
Diag.last_switch = nan(2, 1);
Diag.mean_switch = NaN;
Diag.range_switch = NaN;
Diag.doppler_switch = NaN;
Diag.feedback_scale = NaN;
Diag.meas_row_map = zeros(0, 2);
Diag.row_sigma = zeros(0, 1);
end
