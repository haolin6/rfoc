function load_landmarks = greedy_rec(P_ini, landmarks, num_load, valid_indices, true_p_list, true_v_list, landmark_std, sigma_R, sigma_fd, lambda, F, Q)
% 贪心策略，用递推法求fisher信息
beta = 0;
rc = 3000;
M = size(landmarks, 2);
K = size(true_p_list, 2);
num_list = size(true_p_list, 3);        % 场景数，cover偏离标称位置的情况
y = zeros(1, M);                        % 选择向量
w = ones(1, num_list);                  % 不同场景的权向量
J_all = cell(K, M, num_list);           % 预计算fisher信息
for traj = 1:num_list
    for k = 1:K
        p_k = true_p_list(:, k, traj);
        v_k = true_v_list(:, k, traj);
        valid_k = valid_indices{k};
        m_k = size(valid_k, 2);
        for i = 1:m_k
            J_all{k, valid_k(i), traj} = calculate_fisher(p_k, v_k, landmarks(:, valid_k(i)), landmark_std, sigma_R, sigma_fd, lambda);
        end
    end
end
for ld = 1:num_load
    best_i = 0;
    min_score = Inf;
    for i = 1:M
        if y(i)
            continue;
        end
        y_tmp = y;
        y_tmp(i) = 1;
        % 距离惩罚项，防止扎堆选取（暂时不用）
        if ld == 1
            Ld = 0;
        else
            S = landmarks(:, y>0);
            dist = S - landmarks(:, i);
            d2 = sum(dist.^2);
            Ld = beta*sum(exp(-d2/(2*rc^2)));
        end
        pos_err = 0;
        for traj = 1:num_list
            P = P_ini;
            for k = 1:K
                P = F*P*F' + Q;             % 协方差传播
                % 寻找当前选择向量下的可见匹配区
                valid_k = valid_indices{k};
                valid_ki = y_tmp(valid_k) == 1;
                valid_k = valid_k(valid_ki);
                m_k = size(valid_k, 2);
                best_ki = 0;
                best_gain = 0;
                for m = 1:m_k
                    % 寻找当前增益最大的匹配区
                    ki = valid_k(m);
                    J = J_all{k, ki, traj};
                    gain = det(eye(6) + P*J);
                    if gain > best_gain
                        best_ki = ki;
                        best_gain = gain;
                        best_J = J;
                    end
                end
                if best_ki == 0
                    continue
                end
                P = inv(inv(P) + best_J);
            end
            pos_err = pos_err + trace(P(1:3, 1:3)) * w(traj);     % 取位置协方差的迹作为评价指标
        end
        pos_err = pos_err / num_list;
        score = pos_err + Ld;
        if score < min_score
            best_i = i;
            min_score = score;
        end
    end
    y(best_i) = 1;
end
load_landmarks = landmarks(:, y==1);