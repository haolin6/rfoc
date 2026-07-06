function [valid_landmarks, new_landmarks] = first_select(landmarks, true_p_sar, true_v_sar, max_range, look_angle, beam_width)
% 初筛先寻找每帧可见的匹配区，并排除少于三帧可见的匹配区
num_landmarks = size(landmarks, 2);
num_p = size(true_p_sar, 2);
num_measures = zeros(1, num_landmarks);     % 被观测到的次数
%% 寻找可被观测到3次以上的匹配区
for t = 1:num_p
    true_p = true_p_sar(:, t);
    true_v = true_v_sar(:, t);

    rel_pos_true = landmarks - true_p; 
    dist_true = sqrt(sum(rel_pos_true.^2, 1));
    u_true_v2 = true_v(1:2) / norm(true_v(1:2));
    cross_dis = rel_pos_true(1:2, :) - u_true_v2 * dot(repmat(u_true_v2, 1, num_landmarks), rel_pos_true(1:2, :));    % 横向距离判断
    cross_dis = sqrt(sum(cross_dis.^2, 1));
    valid_range_mask = (dist_true <= max_range) & (cross_dis > 7500); 
    
    v_mag_true = norm(true_v);
    u_v_true = (v_mag_true < 1e-3) * [1; 0; 0] + (v_mag_true >= 1e-3) * true_v / v_mag_true;
    u_R_true = rel_pos_true ./ dist_true;
    cos_angles = max(min(u_v_true' * u_R_true, 1), -1); 
    angles = acos(cos_angles); 
    
    valid_angle_mask = abs(angles - look_angle) <= (beam_width / 2);
    valid_indices = find(valid_range_mask & valid_angle_mask);
    num_measures(valid_indices) = num_measures(valid_indices) + 1;
end
new_landmarks = landmarks(:, num_measures >= 3);
%% 得到每帧可观测的匹配区索引
valid_landmarks = cell(1, num_p);
num_landmarks = size(new_landmarks, 2);

for t = 1:num_p
    true_p = true_p_sar(:, t);
    true_v = true_v_sar(:, t);

    rel_pos_true = new_landmarks - true_p; 
    dist_true = sqrt(sum(rel_pos_true.^2, 1));
    u_true_v2 = true_v(1:2) / norm(true_v(1:2));
    cross_dis = rel_pos_true(1:2, :) - u_true_v2 * dot(repmat(u_true_v2, 1, num_landmarks), rel_pos_true(1:2, :));    % 横向距离判断
    cross_dis = sqrt(sum(cross_dis.^2, 1));
    valid_range_mask = (dist_true <= max_range) & (cross_dis > 7500); 
    
    v_mag_true = norm(true_v);
    u_v_true = (v_mag_true < 1e-3) * [1; 0; 0] + (v_mag_true >= 1e-3) * true_v / v_mag_true;
    u_R_true = rel_pos_true ./ dist_true;
    cos_angles = max(min(u_v_true' * u_R_true, 1), -1); 
    angles = acos(cos_angles); 
    
    valid_angle_mask = abs(angles - look_angle) <= (beam_width / 2);
    valid_indices = find(valid_range_mask & valid_angle_mask);
    valid_landmarks{t} = valid_indices;
end
