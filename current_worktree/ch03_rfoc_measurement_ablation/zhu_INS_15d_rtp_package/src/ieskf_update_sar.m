% =========================================================================
% 文件名: ieskf_update_sar.m
% 功能: 基线 IESKF 量测更新步（量测由外部场景生成后传入）
% =========================================================================
function [X_update, P_update, Diag] = ieskf_update_sar( ...
    P_pred, best_idx, landmarks, landmark_std, sigma_R, sigma_fd, ...
    wavelength, Z_meas, nom_p_prior, nom_v_prior, FilterCfg)

max_iters = 10;
tol = 1e-3;
nominal_scale = 3.0;
state_update_mask = ones(15, 1);
if nargin >= 11 && isstruct(FilterCfg)
    if isfield(FilterCfg, 'max_iters') && isfinite(FilterCfg.max_iters)
        max_iters = max(1, round(FilterCfg.max_iters));
    end
    if isfield(FilterCfg, 'tol') && isfinite(FilterCfg.tol)
        tol = max(FilterCfg.tol, 1e-9);
    end
    if isfield(FilterCfg, 'vb') && isstruct(FilterCfg.vb) && ...
            isfield(FilterCfg.vb, 'nominal_scale') && isfinite(FilterCfg.vb.nominal_scale)
        nominal_scale = FilterCfg.vb.nominal_scale;
    end
    if isfield(FilterCfg, 'state_update_mask') && ~isempty(FilterCfg.state_update_mask)
        state_update_mask = FilterCfg.state_update_mask(:);
    end
end
if numel(state_update_mask) ~= 15
    error('state_update_mask 长度必须为 15。');
end
state_update_mask = double(state_update_mask ~= 0);
gain_row_scale = diag(state_update_mask);

delta_x = zeros(15, 1);
op_p = nom_p_prior;
op_v = nom_v_prior;
iter_count = 0;

for iter = 1:max_iters
    iter_count = iter;
    model = compute_sar_measurement_model(landmarks(:, best_idx), op_p, op_v, wavelength);
    R_geom = nominal_scale * (landmark_std^2) * (model.J_lm * model.J_lm');
    R_radar_eq = nominal_scale * diag([sigma_R^2, sigma_fd^2]);
    R_used = R_geom + R_radar_eq;

    S = model.H * P_pred * model.H' + R_used;
    K = gain_row_scale * (P_pred * model.H' / S);
    delta_x_new = K * (Z_meas - model.z_pred + model.H * delta_x);

    if norm(delta_x_new - delta_x) < tol
        delta_x = delta_x_new;
        op_p = nom_p_prior + delta_x(1:3);
        op_v = nom_v_prior + delta_x(4:6);
        break;
    end

    delta_x = delta_x_new;
    op_p = nom_p_prior + delta_x(1:3);
    op_v = nom_v_prior + delta_x(4:6);
end

model_final = compute_sar_measurement_model(landmarks(:, best_idx), op_p, op_v, wavelength);
R_geom_final = nominal_scale * (landmark_std^2) * (model_final.J_lm * model_final.J_lm');
R_radar_eq_final = nominal_scale * diag([sigma_R^2, sigma_fd^2]);
R_used_final = R_geom_final + R_radar_eq_final;
S_final = model_final.H * P_pred * model_final.H' + R_used_final;
K_final = gain_row_scale * (P_pred * model_final.H' / S_final);
P_update = joseph_update(P_pred, K_final, model_final.H, R_used_final);
X_update = delta_x;

Diag = struct();
Diag.R_radar_eq = R_radar_eq_final;
Diag.R_geom = R_geom_final;
Diag.R_used = R_used_final;
Diag.lambda_bar = 1.0;
Diag.iter_count = iter_count;
Diag.innovation = Z_meas - model_final.z_pred;
Diag.P_post = P_update;

end

function P_post = joseph_update(P_pred, K, H, R)
I = eye(size(P_pred));
P_post = (I - K * H) * P_pred * (I - K * H)' + K * R * K';
P_post = (P_post + P_post') / 2;
end
