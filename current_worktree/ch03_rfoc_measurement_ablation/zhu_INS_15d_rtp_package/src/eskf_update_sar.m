function [X_update, P_update] = eskf_update_sar(X_pred, P_pred, best_idx, landmarks, landmark_std, sigma_R, sigma_fd, lambda, true_p, true_v, nom_p, nom_v)
    
    % --- 1. 生成真实的传感器测量 (Z_meas) ---
    actual_lm_pos = landmarks(:, best_idx) + randn(3,1)*landmark_std; 
    
    r_true = actual_lm_pos - true_p;
    R_true = norm(r_true);
    u_R_true = r_true / R_true;
    fd_true = (2 / lambda) * (true_v' * u_R_true); 
    
    meas_R = R_true + randn() * sigma_R;
    meas_fd = fd_true + randn() * sigma_fd;
    Z_meas = [meas_R; meas_fd];
    
    % --- 2. 惯导推测的理论量测 (Z_pred) ---
    r_pred = landmarks(:, best_idx) - nom_p;
    R_pred = norm(r_pred);
    u_R_pred = r_pred / R_pred;
    v_r_pred = nom_v' * u_R_pred;
    
    fd_pred = (2 / lambda) * v_r_pred;
    Z_pred = [R_pred; fd_pred];
    
    % 【核心修正】：标准的卡尔曼新息应为 测量值 - 预测值
    innovation = Z_meas - Z_pred;
    
    % --- 3. 构建全维度量测矩阵 H (2x15) ---
    H_R_p = -u_R_pred';
    H_fd_p = (2 / (lambda * R_pred)) * (v_r_pred * u_R_pred' - nom_v');
    H_fd_v = (2 / lambda) * u_R_pred';
    
    H = zeros(2, 15);
    H(1, 1:3) = H_R_p;     
    H(2, 1:3) = H_fd_p;    
    H(2, 4:6) = H_fd_v;    
    
    J_lm = [u_R_pred'; -H_fd_p];
    R_eq = diag([sigma_R^2, sigma_fd^2]) + (landmark_std^2) * (J_lm * J_lm');
    
    % --- 4. 卡尔曼增益与后验更新 ---
    S = H * P_pred * H' + R_eq;
    K = P_pred * H' / S;            
    
    % 全维度误差状态的更新 (这里算出来的是 真值与名义值之差 delta x)
    X_update = X_pred + K * innovation;  
    
    I = eye(15);
    P_update = (I - K*H)*P_pred*(I - K*H)' + K*R_eq*K';
end