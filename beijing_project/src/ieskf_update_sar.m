% =========================================================================
% 文件名: eskf_update_sar.m
% 功能: IESKF (迭代误差状态卡尔曼滤波) 量测更新步
% 核心逻辑: 在单次观测内引入高斯-牛顿迭代，解决巨大初始误差带来的线性化陷阱
% =========================================================================
function [X_update, P_update] = ieskf_update_sar(X_pred, P_pred, best_idx, landmarks, landmark_std, sigma_R, sigma_fd, lambda, true_p, true_v, nom_p_prior, nom_v_prior)
    
    % --- 1. 生成真实的传感器测量 (Z_meas) ---
    % 真实测量在现实中只有一次，所以在迭代循环外部生成
    actual_lm_pos = landmarks(:, best_idx) + randn(3,1)*landmark_std; 
    
    r_true = actual_lm_pos - true_p;
    R_true = norm(r_true);
    u_R_true = r_true / R_true;
    fd_true = (2 / lambda) * (true_v' * u_R_true); 
    
    meas_R = R_true + randn() * sigma_R;
    meas_fd = fd_true + randn() * sigma_fd;
    Z_meas = [meas_R; meas_fd];
    
    % =====================================================================
    % --- IESKF 核心迭代过程 (Gauss-Newton Optimization) ---
    % =====================================================================
    max_iters = 10;      % 最大迭代次数
    tol = 1e-3;         % 收敛阈值 (当两次迭代的修正量小于 1mm 时退出)
    
    % delta_x 代表相对于“先验名义状态”的累积误差修正量
    delta_x = zeros(15, 1); 
    
    % 初始化操作点 (Operating Point) 为当前的先验名义状态
    op_p = nom_p_prior; 
    op_v = nom_v_prior;
    
    for iter = 1:max_iters
        % --- 2. 在【当前操作点】推测理论量测 (Z_pred) ---
        r_pred = landmarks(:, best_idx) - op_p;
        R_pred = norm(r_pred);
        u_R_pred = r_pred / R_pred;
        v_r_pred = op_v' * u_R_pred;
        
        fd_pred = (2 / lambda) * v_r_pred;
        Z_pred = [R_pred; fd_pred];
        
        % --- 3. 在【当前操作点】重新计算雅可比矩阵 H ---
        H_R_p = -u_R_pred';
        H_fd_p = (2 / (lambda * R_pred)) * (v_r_pred * u_R_pred' - op_v');
        H_fd_v = (2 / lambda) * u_R_pred';
        
        H = zeros(2, 15);
        H(1, 1:3) = H_R_p;     
        H(2, 1:3) = H_fd_p;    
        H(2, 4:6) = H_fd_v;    
        
        % 计算等效量测噪声 R_eq
        J_lm = [u_R_pred'; -H_fd_p];
        % 适度保留膨胀系数(比如 3.0)，有助于极光端情况下的数值稳定
        R_eq = (diag([sigma_R^2, sigma_fd^2]) + (landmark_std^2) * (J_lm * J_lm')) * 3.0;
        
        % --- 4. 计算卡尔曼增益 K ---
        % 注意：IESKF 的精髓在于，P_pred 永远使用循环外的先验不确定度，不参与迭代更新！
        S = H * P_pred * H' + R_eq;
        K = P_pred * H' / S;            
        
        % --- 5. IESKF 状态更新核心方程 ---
        % 公式：Δx_{i+1} = K * (z_meas - z_pred(x_op) + H * Δx_i)
        % 物理意义：利用最新的雅可比 H 和新息，计算出一个更好的总体累积修正量
        delta_x_new = K * (Z_meas - Z_pred + H * delta_x);  
        
        % --- 6. 检查收敛条件 ---
        if norm(delta_x_new - delta_x) < tol
            delta_x = delta_x_new;
            break; % 如果两次算出来的修正量几乎没变，说明已经找到了最优解，提前退出
        end
        
        delta_x = delta_x_new;
        
        % --- 7. 推进操作点 ---
        % 把新算出来的误差补偿到先验状态上，作为下一次迭代的基础
        op_p = nom_p_prior + delta_x(1:3);
        op_v = nom_v_prior + delta_x(4:6);
        % (注：SAR 雷达只观测 P 和 V，所以这里为节省算力不迭代姿态方程，姿态更新留在外部)
    end
    
    % =====================================================================
    % --- 迭代收敛，输出最终结果 ---
    % =====================================================================
    % 将最终收敛的完美误差增量输出给飞控主循环
    X_update = delta_x;  
    
    % 此时才允许收缩不确定度边界！
    % 使用最后一次迭代收敛时的雅可比 H 和卡尔曼增益 K 来更新协方差
    I = eye(15);
    P_update = (I - K * H) * P_pred; 
end