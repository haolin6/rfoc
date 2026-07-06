
% =========================================================================
% 文件名: main.m
% 功能: 100次蒙特卡洛仿真 - 真实世界 15维 ESKF (高频100Hz IMU + 低频SAR量测)
% 核心逻辑: 修正了新息符号与姿态闭环更新，实现了多速率传感器融合
% 坐标系: ENU (东北天) 右手坐标系。X=东, Y=北, Z=天(高度为正)
% =========================================================================
clear; clc; close all;

%% ========================================================================
% 1. 系统与轨迹物理参数初始化
% ========================================================================
num_runs = 10;                 
dt_imu = 0.01;                  % 【修改】IMU 高频采样步长 (100Hz)
dt_sar = 0.6;                   % 【修改】SAR 雷达低频匹配周期 (~1.67Hz)
update_ratio = round(dt_sar / dt_imu); % 频率倍率 (60)

t_total = 36;                   
time_vector = 0:dt_imu:t_total; % 全局时间轴基于高频 IMU 分辨率
N = length(time_vector);        
target_pos = [20000; 37500; 0]; 
gravity = [0; 0; -9.81];        
sigma = 30 * pi / 180;          

% --- 速度与时间双段运动学解算 ---
v_start = 3500;
v_dive = 1128;
t_dive = 8.64;                  
a1 = (v_dive - v_start) / t_dive; 
t_phase2 = t_total - t_dive;    
dive_path_len = 25000;          
v_end = (2 * dive_path_len / t_phase2) - v_dive; 
a2 = (v_end - v_dive) / t_phase2; 

S1 = (v_start + v_dive) / 2 * t_dive; 
S2 = S1 + dive_path_len;              

% --- 后向推导平滑俯仰过渡轨迹 ---
h0 = 15000;                   
dive_angle = -45 * pi / 180;  
angle_mag = abs(dive_angle);
num_R = dive_path_len * sin(angle_mag) - h0;
den_R = angle_mag * sin(angle_mag) - (1 - cos(angle_mag));
R_v = num_R / den_R;          
L_arc = R_v * angle_mag;      
S_arc_end = S1 + L_arc;       
L_straight = dive_path_len - L_arc; 
Z_P2 = L_straight * sin(angle_mag); 
X_straight = L_straight * cos(angle_mag);
X_arc = R_v * sin(angle_mag);
X_level = S1;
X_P2 = -X_straight;           
X_C = X_P2 - X_arc;           
X_P0 = X_C - X_level;         

% % --- 封装至轨迹参数结构体 ---
traj.S1 = S1;                 %平飞结束点（下压起点）里程
traj.S_arc_end = S_arc_end;   %圆弧结束点（直俯起点）里程
traj.S2 = S2;                 %目标撞击点总里程
traj.t_dive = t_dive;         %动力学切换时间节点(8.64s）。前 8.64 秒执行剧烈减速，之后执行平缓减速。
traj.a1 = a1;                 %第一阶段加速度。强减速阶段的切向加速度（负值）。
traj.a2 = a2;                 %第二阶段加速度。缓减速阶段的切向加速度（微小的负值）。
traj.v_start = v_start;       %起飞初速
traj.v_dive = v_dive;         %在 8.64s 时刻飞机拥有的绝对速度（1128 m/s）。
traj.h0 = h0;                 %巡航绝对高度。起飞和平飞时维持的 15000m 高度（Z 坐标）。
traj.R_v = R_v;               %平滑下俯圆弧半径。为了让飞机从平飞丝滑过渡到 45 度俯冲，专门解算出的相切圆弧半径（约 10.2km）。
traj.dive_angle = dive_angle; %最终俯冲角。即 -45 度的俯仰角（转化为弧度）
traj.X_P0 = X_P0;             %起飞点局部 X 坐标。理论上最完美的起飞点在 2D 平面上的横坐标（负数，距离目标最远）。
traj.X_C = X_C;               %圆弧起点与圆心局部 X 坐标。在这个横坐标处，飞机开始沿着下方的圆心画弧线下俯。
traj.X_P2 = X_P2;             %直线俯冲起点局部 X 坐标。在这个横坐标处，飞机完成下俯，沿着直线冲向原点。
traj.Z_P2 = Z_P2;             %直线俯冲起点绝对高度。切入 45 度直线俯冲瞬间，飞机所处的高度。
traj.sigma = sigma;           %全局航向角
traj.target_pos = target_pos; %目标点三维绝对坐标

%% ========================================================================
% 2. 预计算真实物理轨迹 (基于高频 100Hz)
% ========================================================================
true_p_all = zeros(3, N); true_v_all = zeros(3, N); f_n_all = zeros(3, N);
true_R_all = zeros(3, 3, N); true_omega_all = zeros(3, N); true_q_all = zeros(4, N);
for k = 1:N
    t = time_vector(k);
    [p, v, f, R, q_true, omega] = generate_trajectory(t, traj, gravity);
    true_p_all(:, k) = p;          true_v_all(:, k) = v; 
    f_n_all(:, k) = f;             true_R_all(:, :, k) = R; 
    true_omega_all(:, k) = omega;  true_q_all(:, k) = q_true;
end

% 重构 IMU 数据
for k = 1:N-1
    R_curr = true_R_all(:,:,k);
    R_next = true_R_all(:,:,k+1);
    delta_R = R_curr' * R_next; 
    theta = acos(max(min((trace(delta_R) - 1) / 2, 1), -1)); 
    
    if theta > 1e-8 
        skew_u = (delta_R - delta_R') / (2 * sin(theta));
        omega_vec = [skew_u(3,2); skew_u(1,3); skew_u(2,1)];
        true_omega_all(:, k) = omega_vec * (theta / dt_imu);
    else
        true_omega_all(:, k) = zeros(3,1);
    end
    v_curr = true_v_all(:, k);
    v_next = true_v_all(:, k+1);
    f_n_all(:, k) = (v_next - v_curr) / dt_imu - gravity;
end

%% ========================================================================
% 3. 匹配区生成与 SAR 传感器硬件参数 (规则网格化)
% ========================================================================
num_landmarks = 2000; 
grid_size = 1500; % 每个匹配区的大小 1.5km x 1.5km (1500米)

% 构建 50 x 40 = 2000 的规则网格
nx = 40; 
ny = 50;

% 生成以 0 为中心的网格坐标 (单位: 米)
[X_idx, Y_idx] = meshgrid(1:nx, 1:ny);
x_coords = (X_idx(:)' - nx/2 - 0.5) * grid_size;
y_coords = (Y_idx(:)' - ny/2 - 0.5) * grid_size;

% 将网格平移到目标点周围。
% 由于飞机是从西南方向（45度）往东北方向的目标点飞，
% 我们将网格中心沿着飞机来的方向提前平移 (X和Y各减去 15km)，以便完美覆盖整条航线
% grid_center = target_pos - [15000; 15000; 0]; 

% 生成真正的基准地图特征点 (2000个点，每个代表一个 1.5km x 1.5km 匹配区的中心)
landmarks = repmat(target_pos, 1, num_landmarks) + ...
            [ x_coords; ...
              y_coords; ...
              zeros(1, num_landmarks) ]; 

% load("s_load.mat");
% landmarks = s_load';

% --- 传感器与基准图误差模型 ---
% 匹配区特征点本身的绝对位置基准误差 (标准差 8m)
% 注：这个误差会在 eskf_update_sar.m 中被注入到物理量测中，并等效到 R_eq 协方差里
landmark_std = 8;        

sar_range_std = 3;       % SAR雷达斜距测量高斯白噪声标准差 (3m)
sar_doppler_std = 20;    % SAR雷达多普勒频率白噪声标准差 (20Hz)
lambda = 0.03;           % 雷达工作波长 (m)
radar_max_range = 40000;          % 最大探测斜距 40km
radar_look_angle = 45 * pi / 180; % 雷达安装下视角 (15度)
radar_beam_width = 30 * pi / 180; % 雷达有效波束宽度 (±15度)

%% 搭载匹配区
num_load = 50;          % 搭载50个
true_p_sar = true_p_all(:, 1+update_ratio:update_ratio:end);  % 每次采样时雷达的位置
true_v_sar = true_v_all(:, 1+update_ratio:update_ratio:end);  % 每次采样时雷达的速度
% 初筛先寻找每帧可见的匹配区，并排除少于三帧可见的匹配区（减小优化规模）
[valid_indices, new_landmarks] = first_select(landmarks, true_p_sar, true_v_sar, radar_max_range, radar_look_angle, radar_beam_width);
% 给匹配区增加污染
% clean_indices = clean_select(landmarks, true_p_sar, true_v_sar, radar_max_range, radar_look_angle, radar_beam_width);

cost = calculate_cost(new_landmarks, true_p_sar, true_v_sar, valid_indices, landmark_std, sar_range_std, sar_doppler_std, lambda);
% %% 用整数线性规划来确定搭载哪些匹配区
% K = size(true_p_sar, 2);
% M = size(new_landmarks, 2);
% % 约束1:每帧选择一个匹配区
% A_eq = zeros(K, K*M+M); b_eq = ones(K, 1);
% for k = 1:K
%     valid_k = valid_indices{k};
%     num_valid = size(valid_k, 2);
%     for i = 1:num_valid
%         vi = valid_k(i);
%         A_eq(k, (k-1)*M+vi) = 1;
%     end
% end
% % 约束2:搭载的匹配区不超过50个
% A_load = [zeros(1, K*M), ones(1, M)]; b_load = 50;
% % 约束3:只能用已选匹配区
% A_cover = zeros(M, K*M+M); b_cover = zeros(M, 1);
% for m = 1:M
%     A_cover(m, m:M:(K-1)*M+m) = 1;
%     A_cover(m, K*M+m) = -60;
% end
% % 约束4:用上下界排除不可见匹配区
% lb = zeros(K*M+M, 1);
% ub = [zeros(K*M, 1); ones(M, 1)];
% for k = 1:K
%     valid_k = valid_indices{k};
%     num_valid = size(valid_k, 2);
%     ub((k-1)*M + valid_k) = 1;
% end
% % 用优化求解器求解
% f = -[reshape(cost', [], 1); zeros(M, 1)];
% A = [A_load; A_cover];
% b = [b_load; b_cover];
% intcon = 1:K*M+M;
% xy = intlinprog(f, intcon, A, b, A_eq, b_eq, lb, ub);
% xy = reshape(xy, M, K+1)';
% select_matrix = round(xy(1:K, :));
% select_y = round(xy(K+1, :));
% load_landmarks = new_landmarks(:, select_y > 0);

%% ========== 离线协方差递推法
P_ini = diag([1154, 1154, 1154, 1.5, 1.5, 1.5]);
F_imu = [zeros(3,3), eye(3); zeros(3,3), zeros(3,3)] * dt_imu + eye(6); % 简化的惯导误差状态转移矩阵
load_landmarks1 = greedy(new_landmarks, cost, num_load);
load_landmarks2 = greedy_rec(P_ini, new_landmarks, num_load, valid_indices, true_p_sar, true_v_sar, ...
                            landmark_std, sar_range_std, sar_doppler_std, lambda, F_imu, zeros(6,6));
old_landmarks = landmarks;
landmarks = load_landmarks2;

%% ========================================================================
% 4. 数据记录矩阵预分配与系统噪声定义
% ========================================================================
mc_err_p = zeros(3, N, num_runs); 
mc_cov_p = zeros(3, N, num_runs); 
last_run_landmarks_idx = zeros(1, N); 

imu_err_p = zeros(3, N, num_runs);  % 检查IMU误差

Q_noise = diag([(0.01*pi/180/sqrt(3600))*ones(1,3), (20e-6*9.81)*ones(1,3), ...             
                (0.01*pi/180/3600)*ones(1,3), (10e-6*9.81)*ones(1,3)].^2);

%% ========================================================================
% 5. 蒙特卡洛主循环 
% ========================================================================
fprintf('开始执行 %d 次蒙特卡洛 ESKF 闭环仿真...\n', num_runs);
rng(1);
tic; 
for run = 1:num_runs
    % 真实的硬件零偏
    true_ba = [0.05; -0.02; 0.03]; 
    true_bg = [0.001; -0.002; 0.0015];
%     true_ba = [0; 0; 0];
%     true_bg = [0; 0; 0];
    
    % 名义状态初始化
    nom_p = true_p_all(:, 1) + rand(3,1)*1154; 
    nom_v = true_v_all(:, 1) + rand(3,1)*1.5;  
%     nom_p = true_p_all(:, 1); 
%     nom_v = true_v_all(:, 1);  
    
    init_att_err = randn(3,1) * (1 * pi / 180);
    nom_R = expm(skew_matrix(init_att_err)) * true_R_all(:,:,1);
%     nom_R = true_R_all(:,:,1);
    nom_q = rotm2quat(nom_R)'; 
    
    nom_ba = zeros(3,1); 
    nom_bg = zeros(3,1);
    
    X = zeros(15, 1); 
    P = diag([1500*ones(1,3), 1.5*ones(1,3), (1*pi/180)*ones(1,3), ...
              (0.1*pi/180/3600)*ones(1,3), (1e-3)*ones(1,3)].^2);         
              
    mc_err_p(:, 1, run) = nom_p - true_p_all(:, 1);
    mc_cov_p(:, 1, run) = sqrt(diag(P(1:3, 1:3)));
          
    for k = 2:N
        % --- A. IMU 推演 (100Hz) ---
%         true_ba = true_ba + randn(3,1) * sqrt(Q_noise(10,10) * dt_imu);
%         true_bg = true_bg + randn(3,1) * sqrt(Q_noise(7,7) * dt_imu);
        
        f_b_true = true_R_all(:,:,k-1)' * f_n_all(:, k-1);
        omega_b_true = true_omega_all(:, k-1);
        
%         imu_acc_m = f_b_true + true_ba + randn(3,1) * sqrt(Q_noise(4,4) / dt_imu);
%         imu_gyr_m = omega_b_true + true_bg + randn(3,1) * sqrt(Q_noise(1,1) / dt_imu);
        imu_acc_m = f_b_true + true_ba;
        imu_gyr_m = omega_b_true + true_bg;
        
        % --- B. 名义状态高频积分 ---
        f_b_hat = imu_acc_m - nom_ba;
        omega_b_hat = imu_gyr_m - nom_bg;

        % 先用当前姿态解算比力
        f_n_hat = nom_R * f_b_hat; 

        % 再更新速度和位置
        nom_v_new = nom_v + (f_n_hat + gravity) * dt_imu;
        nom_p_new = nom_p + nom_v * dt_imu + 0.5 * (f_n_hat + gravity) * dt_imu^2;

        % 最后更新姿态
        Omega = quat_omega(omega_b_hat); 
        nom_q_new = (eye(4) + 0.5 * Omega * dt_imu) * nom_q;
        nom_q_new = nom_q_new / norm(nom_q_new); 
        nom_R_new = quat2rotm(nom_q_new);
        
        nom_p = nom_p_new; nom_v = nom_v_new;
        nom_q = nom_q_new; nom_R = nom_R_new;
        
        % --- C. ESKF 预测步 (100Hz) ---
        [X_pred, P_pred] = eskf_predict(X, P, f_n_hat, nom_R, omega_b_hat, dt_imu, Q_noise);
        
        % --- D & E. SAR 匹配与更新 (低频 ~1.67Hz) ---
        % 只有当 k-1 是 update_ratio 的整数倍时，才执行 SAR 观测
        if mod(k-1, update_ratio) == 0
            best_idx = select_optimal_landmark_sar(nom_p, nom_v, true_p_all(:, k), true_v_all(:, k), ...
                                                   P_pred, landmarks, landmark_std, sar_range_std, ...
                                                   sar_doppler_std, lambda, radar_max_range, ...
                                                   radar_look_angle, radar_beam_width);
            if run == num_runs
                last_run_landmarks_idx(k) = best_idx; 
            end
            
            if best_idx > 0
                [X_update, P] = ieskf_update_sar(X_pred, P_pred, best_idx, landmarks, landmark_std, ...
                                               sar_range_std, sar_doppler_std, lambda, ...
                                               true_p_all(:, k), true_v_all(:, k), nom_p, nom_v);
                
                % 修正闭环反馈 (使用加法更新，并剔除了重复的姿态校准)
                nom_p = nom_p + X_update(1:3); 
                nom_v = nom_v + X_update(4:6); 
                
                % 修正姿态：仅保留干净的李群左乘纠偏 (注意是 +X_update)
                nom_R = expm(skew_matrix(X_update(7:9))) * nom_R; 
                nom_q = rotm2quat(nom_R)'; 
                nom_q = nom_q / norm(nom_q); % 归一化保险
                
                % 修正传感器零偏
                nom_bg = nom_bg + X_update(10:12);
                nom_ba = nom_ba + X_update(13:15);
                
                X = zeros(15, 1); % 误差吸收进名义状态后清零
            else
                fprintf(' %d mote %d 步雷达视野没扫到点，跳过更新\n', run, k);
                % 雷达视野没扫到点，跳过更新
                X = X_pred; 
                P = P_pred;
            end
        else
            % 还没到雷达刷新时间，仅保持高频预测
            X = X_pred; 
            P = P_pred;
        end
        
        mc_err_p(:, k, run) = nom_p - true_p_all(:, k);
        mc_cov_p(:, k, run) = sqrt(diag(P(1:3, 1:3)));
    end
    
    if mod(run, 10) == 0, fprintf('已完成 %d / %d 次...\n', run, num_runs); end
end
toc;
fprintf('仿真完成！\n');

%% 6. 可视化绘图
% --- 绘制图1: 3D 轨迹 ---
figure('Name', '图1：最后一次仿真的三维轨迹与特征点物理选取', 'Color', 'w', 'Position', [100, 100, 900, 700]);
hold on; grid on; view(3);
scatter3(landmarks(1,:), landmarks(2,:), landmarks(3,:), 5, [0.8 0.8 0.8], 'filled');
plot3(true_p_all(1,:), true_p_all(2,:), true_p_all(3,:), 'b-', 'LineWidth', 2);
est_p_last_run = true_p_all + mc_err_p(:, :, num_runs);
plot3(est_p_last_run(1,:), est_p_last_run(2,:), est_p_last_run(3,:), 'r--', 'LineWidth', 1.5);
valid_idx = last_run_landmarks_idx(last_run_landmarks_idx > 0);
if ~isempty(valid_idx)
    selected_pts = landmarks(:, unique(valid_idx));
    scatter3(selected_pts(1,:), selected_pts(2,:), selected_pts(3,:), 50, 'g', 'filled', 'MarkerEdgeColor', 'k');
end
title(sprintf('第 %d 次仿真的轨迹时序', num_runs));
xlabel('East / m'); ylabel('North / m'); zlabel('Up / m');
legend('候选匹配区', '真实轨迹', 'ESKF轨迹', '选定的匹配点');

% --- 绘制图2: RMSE 与 3-Sigma 收敛统计 ---
rmse_mc = sqrt(mean(mc_err_p.^2, 3));
mean_3sigma = 3 * mean(mc_cov_p, 3);
figure('Name', '图2：RMSE 统计', 'Color', 'w', 'Position', [100, 50, 800, 900]);
axis_labels = {'X (East)', 'Y (North)', 'Z (Up)'};
for i = 1:3
    subplot(3, 1, i); hold on; grid on;
    h_rmse = plot(time_vector, rmse_mc(i, :), 'b-', 'LineWidth', 2);
    h_sigma = plot(time_vector, mean_3sigma(i, :), 'r--', 'LineWidth', 1.5);
    ylabel(sprintf('%s RMSE/m', axis_labels{i}));
    if i == 1, title(sprintf('%d 次蒙特卡洛仿真 (100Hz IMU, 1.67Hz SAR)', num_runs)); end
    if i == 3, xlabel('Time (s)'); end
    
    % 将 Y 轴的显示范围固定在 0 到 50
    ylim([0, 50]); 
    
    xlim([0, t_total]); 
    legend([h_rmse, h_sigma], {'RMSE', '3\sigma Boundary'});
end
