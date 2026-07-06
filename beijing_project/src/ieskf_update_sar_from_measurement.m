function [X_update, P_update, UpdateDiag] = ieskf_update_sar_from_measurement( ...
    P_pred, best_idx, landmarks, landmark_std, sigma_R, sigma_fd, lambda, ...
    Z_meas, nom_p_prior, nom_v_prior)
% IESKF_UPDATE_SAR_FROM_MEASUREMENT 15D iterated SAR update with shared Z.

max_iters = 10;
tol = 1e-3;
delta_x = zeros(15, 1);
op_p = nom_p_prior;
op_v = nom_v_prior;

for iter = 1:max_iters
    r_pred = landmarks(:, best_idx) - op_p;
    R_pred = max(norm(r_pred), 1e-8);
    u_R_pred = r_pred / R_pred;
    v_r_pred = op_v' * u_R_pred;
    Z_pred = [R_pred; (2 / lambda) * v_r_pred];

    H_R_p = -u_R_pred';
    H_fd_p = (2 / (lambda * R_pred)) * (v_r_pred * u_R_pred' - op_v');
    H_fd_v = (2 / lambda) * u_R_pred';
    H = zeros(2, 15);
    H(1, 1:3) = H_R_p;
    H(2, 1:3) = H_fd_p;
    H(2, 4:6) = H_fd_v;

    J_lm = [u_R_pred'; -H_fd_p];
    R_eq = (diag([sigma_R^2, sigma_fd^2]) + (landmark_std^2) * (J_lm * J_lm')) * 3.0;
    S = H * P_pred * H' + R_eq;
    K = P_pred * H' / S;
    innovation = Z_meas - Z_pred;
    delta_x_new = K * (innovation + H * delta_x);
    if norm(delta_x_new - delta_x) < tol
        delta_x = delta_x_new;
        break;
    end
    delta_x = delta_x_new;
    op_p = nom_p_prior + delta_x(1:3);
    op_v = nom_v_prior + delta_x(4:6);
end

X_update = delta_x;
P_update = (eye(15) - K * H) * P_pred;
P_update = 0.5 * (P_update + P_update');

UpdateDiag = struct();
UpdateDiag.iter_count = iter;
UpdateDiag.innovation = innovation;
UpdateDiag.R_radar_eq = R_eq;
UpdateDiag.R_geom = R_eq - diag([sigma_R^2, sigma_fd^2]);
UpdateDiag.lambda_bar = 1;
end
