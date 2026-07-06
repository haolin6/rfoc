function [X_update, P_update, VBState, Diag] = ieskf_update_sar_vbst( ...
    P_pred, best_idx, landmarks, landmark_std, sigma_R, sigma_fd, wavelength, ...
    Z_meas, nom_p_prior, nom_v_prior, VBState, VBCfg)
% IESKF_UPDATE_SAR_VBST Joint IESKF + strict VB-StudentT measurement update.

n_meas = 2;
nominal_radar_cov = VBCfg.nominal_scale * diag([sigma_R^2, sigma_fd^2]);
channel_mode = 'full';
state_update_mask = ones(15, 1);
if isfield(VBCfg, 'channel_mode') && ~isempty(VBCfg.channel_mode)
    channel_mode = lower(string(VBCfg.channel_mode));
end
if isfield(VBCfg, 'state_update_mask') && ~isempty(VBCfg.state_update_mask)
    state_update_mask = VBCfg.state_update_mask(:);
end
if numel(state_update_mask) ~= 15
    error('VBCfg.state_update_mask 长度必须为 15。');
end
state_update_mask = double(state_update_mask ~= 0);
gain_row_scale = diag(state_update_mask);

if nargin < 11 || isempty(VBState)
    VBState = struct();
end
if ~isfield(VBState, 'u_r') || isempty(VBState.u_r)
    VBState.u_r = VBCfg.u0;
end
if ~isfield(VBState, 'U_r') || isempty(VBState.U_r)
    VBState.U_r = VBCfg.U0;
end

u_prior = VBCfg.rho_r * (VBState.u_r - n_meas - 1) + n_meas + 1;
U_prior = VBCfg.rho_r * VBState.U_r;
alpha_prior = VBCfg.a0;
beta_prior = VBCfg.b0;

delta_x = zeros(15, 1);
op_p = nom_p_prior;
op_v = nom_v_prior;
iter_count = 0;

for iter = 1:VBCfg.max_iters
    iter_count = iter;
    model = compute_sar_measurement_model(landmarks(:, best_idx), op_p, op_v, wavelength);
    R_geom = VBCfg.nominal_scale * (landmark_std^2) * (model.J_lm * model.J_lm');
    R_radar_eq = (beta_prior / alpha_prior) * (U_prior / max(u_prior, 1e-8));
    R_radar_eq = apply_channel_mode(R_radar_eq, nominal_radar_cov, channel_mode);
    R_radar_eq = sanitize_covariance(R_radar_eq, nominal_radar_cov);
    R_used = sanitize_covariance(R_geom + R_radar_eq, R_geom + nominal_radar_cov);

    innovation = Z_meas - model.z_pred;
    S = model.H * P_pred * model.H' + R_used;
    K = gain_row_scale * (P_pred * model.H' / S);
    delta_x_new = K * (innovation + model.H * delta_x);

    op_p_new = nom_p_prior + delta_x_new(1:3);
    op_v_new = nom_v_prior + delta_x_new(4:6);
    model_post = compute_sar_measurement_model(landmarks(:, best_idx), op_p_new, op_v_new, wavelength);
    R_geom_post = VBCfg.nominal_scale * (landmark_std^2) * (model_post.J_lm * model_post.J_lm');
    R_used_post = sanitize_covariance(R_geom_post + R_radar_eq, R_geom_post + nominal_radar_cov);
    P_post = joseph_update(P_pred, K, model.H, R_used);
    residual_post = Z_meas - model_post.z_pred;
    B_k = residual_post * residual_post' + model_post.H * P_post * model_post.H';
    B_k = sanitize_covariance(B_k, nominal_radar_cov);

    u_next = u_prior + 1;
    U_next = U_prior + (alpha_prior / beta_prior) * B_k;
    U_next = sanitize_covariance(U_next, nominal_radar_cov);
    alpha_next = alpha_prior + 0.5 * n_meas;
    beta_next = beta_prior + 0.5 * u_next * trace(B_k / U_next);
    beta_next = max(beta_next, 1e-8);

    if norm(delta_x_new - delta_x) < VBCfg.tol
        delta_x = delta_x_new;
        op_p = op_p_new;
        op_v = op_v_new;
        u_prior = u_next;
        U_prior = U_next;
        alpha_prior = alpha_next;
        beta_prior = beta_next;
        model = model_post;
        R_geom = R_geom_post;
        R_used = R_used_post;
        P_pred_post = P_post; %#ok<NASGU>
        break;
    end

    delta_x = delta_x_new;
    op_p = op_p_new;
    op_v = op_v_new;
    u_prior = u_next;
    U_prior = U_next;
    alpha_prior = alpha_next;
    beta_prior = beta_next;
end

model_final = compute_sar_measurement_model(landmarks(:, best_idx), op_p, op_v, wavelength);
R_geom_final = VBCfg.nominal_scale * (landmark_std^2) * (model_final.J_lm * model_final.J_lm');
R_radar_eq_final = (beta_prior / alpha_prior) * (U_prior / max(u_prior, 1e-8));
R_radar_eq_final = apply_channel_mode(R_radar_eq_final, nominal_radar_cov, channel_mode);
R_radar_eq_final = sanitize_covariance(R_radar_eq_final, nominal_radar_cov);
R_used_final = sanitize_covariance(R_geom_final + R_radar_eq_final, R_geom_final + nominal_radar_cov);
S_final = model_final.H * P_pred * model_final.H' + R_used_final;
K_final = gain_row_scale * (P_pred * model_final.H' / S_final);
P_update = joseph_update(P_pred, K_final, model_final.H, R_used_final);
X_update = delta_x;

VBState.u_r = u_prior;
VBState.U_r = U_prior;

Diag = struct();
Diag.R_radar_eq = R_radar_eq_final;
Diag.R_geom = R_geom_final;
Diag.R_used = R_used_final;
Diag.lambda_bar = alpha_prior / beta_prior;
Diag.iter_count = iter_count;
Diag.innovation = Z_meas - model_final.z_pred;
Diag.P_post = P_update;

end

function P_post = joseph_update(P_pred, K, H, R)
I = eye(size(P_pred));
P_post = (I - K * H) * P_pred * (I - K * H)' + K * R * K';
P_post = (P_post + P_post') / 2;
end

function Cov = sanitize_covariance(Cov, floor_cov)
Cov = (Cov + Cov') / 2;
Cov = local_project_spd(Cov, 1e-10);
floor_cov = local_project_spd((floor_cov + floor_cov') / 2, 1e-10);
diag_vals = max(diag(Cov), diag(floor_cov));
Cov(1:size(Cov, 1)+1:end) = diag_vals;
Cov = local_project_spd((Cov + Cov') / 2, 1e-10);
end

function A = local_project_spd(A, floor_value)
A = (A + A') / 2;
[V, D] = eig(A);
D = diag(max(real(diag(D)), floor_value));
A = V * D * V';
A = real((A + A') / 2);
end

function Cov = apply_channel_mode(Cov, nominal_cov, channel_mode)
switch char(channel_mode)
    case 'full'
        return;
    case 'range_only'
        Cov = diag([Cov(1, 1), nominal_cov(2, 2)]);
    case 'doppler_only'
        Cov = diag([nominal_cov(1, 1), Cov(2, 2)]);
    otherwise
        error('未知 VB 通道模式: %s', char(channel_mode));
end
end
