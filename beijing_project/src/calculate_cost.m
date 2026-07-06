function cost = calculate_cost(landmarks, true_p_sar, true_v_sar, valid_indices, landmark_std, sigma_R, sigma_fd, lambda)
% 计算代价矩阵
num_landmarks = size(landmarks, 2);
num_p = size(true_p_sar, 2);
cost = zeros(num_p, num_landmarks);

for k = 1:num_p
    valid_k = valid_indices{k};
    num_valid = size(valid_k, 2);
    for i = 1:num_valid
        p_k = true_p_sar(:, k);
        v_k = true_v_sar(:, k);
        cost(k, valid_k(i)) = trace(calculate_fisher(p_k, v_k, landmarks(:, valid_k(i)), landmark_std, sigma_R, sigma_fd, lambda));
    end
end