% =========================================================================
% 文件名: select_optimal_landmark_sar.m
% =========================================================================
function best_idx = select_optimal_landmark_sar(nom_p, nom_v, true_p, true_v, P_pred, landmarks, landmark_std, sigma_R, sigma_fd, lambda, max_range, look_angle, beam_width)
    best_trace = inf; best_idx = 0; 
    num_landmarks = size(landmarks, 2);
    rel_pos_true = landmarks - true_p; 
    dist_true = sqrt(sum(rel_pos_true.^2, 1));
    u_true_v2 = true_v(1:2) / norm(true_v(1:2));
    cross_dis = rel_pos_true(1:2, :) - u_true_v2 * dot(repmat(u_true_v2, 1, num_landmarks), rel_pos_true(1:2, :));    % 横向距离判断
    cross_dis = sqrt(sum(cross_dis.^2, 1));
    valid_range_mask = (dist_true <= max_range) & (cross_dis > 7500); 
    
    v_mag_true = norm(true_v);
    u_v_true = if_(v_mag_true < 1e-3, [1; 0; 0], true_v / v_mag_true);
    u_R_true = rel_pos_true ./ dist_true;
    cos_angles = max(min(u_v_true' * u_R_true, 1), -1); 
    angles = acos(cos_angles); 
    
    valid_angle_mask = abs(angles - look_angle) <= (beam_width / 2);
    valid_indices = find(valid_range_mask & valid_angle_mask);
    if isempty(valid_indices), return; end
    
    P_small = P_pred(1:6, 1:6); 
    for idx = 1:length(valid_indices)
        i = valid_indices(idx);
        r_est = landmarks(:, i) - nom_p; R_dist_est = norm(r_est);
        u_R_est = r_est / R_dist_est; v_r_est = nom_v' * u_R_est;       
        
        H_R_p = -u_R_est'; 
        H_fd_p = (2 / (lambda * R_dist_est)) * (v_r_est * u_R_est' - nom_v');
        H_fd_v = (2 / lambda) * u_R_est';
        H_small = [H_R_p, zeros(1,3); H_fd_p, H_fd_v];
        
        J_lm = [u_R_est'; -H_fd_p];
        R_eq = diag([sigma_R^2, sigma_fd^2]) + (landmark_std^2) * (J_lm * J_lm');
        S_i = H_small * P_small * H_small' + R_eq;
        K_small = P_small * H_small' / S_i;
        P_update_expected = P_small - K_small * H_small * P_small;
        
        score = trace(P_update_expected);
        if score < best_trace, best_trace = score; best_idx = i; end
    end
end

% 三元运算符简化
function out = if_(condition, true_val, false_val)
    if condition, out = true_val; else, out = false_val; end
end