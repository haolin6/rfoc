function J_info = calculate_fisher(p_k, v_k, landmark, landmark_std, sigma_R, sigma_fd, lambda)
% 计算匹配区的Fisher信息增益

r_est = landmark - p_k;
R_dist_est = norm(r_est);
u_R_est = r_est / R_dist_est;
v_r_est = v_k' * u_R_est;

% 计算H矩阵
H_R_p = -u_R_est'; 
H_fd_p = (2 / (lambda * R_dist_est)) * (v_r_est * u_R_est' - v_k');
H_fd_v = (2 / lambda) * u_R_est';
H = [H_R_p, zeros(1,3); H_fd_p, H_fd_v];

% 计算等效R矩阵
J_lm = [u_R_est'; -H_fd_p];
R = diag([sigma_R^2, sigma_fd^2]) + (landmark_std^2) * (J_lm * J_lm');

% 计算量测信息项
measurement_info = H' / R * H;

% 当前时刻的Fisher信息矩阵
J_info = measurement_info;
