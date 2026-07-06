function load_landmarks = greedy(landmarks, cost, num_load)
% 贪心策略
K = size(cost, 1);
M = size(cost, 2);
w_k = ones(K, 1);       % 时间权重
y = zeros(1, M);        % 选择向量
max_k = zeros(K, 1);    % 当前每帧最大增益
for i = 1:num_load
    best_m = 0;
    best_gain = 0;
    % 贪心选择
    for m = 1:M
        gain = 0;
        for k = 1:K
            gain = gain + max(cost(k, m)*w_k(k) - max_k(k), 0);
        end
        if gain - best_gain > 1e-4
            best_gain = gain;
            best_m = m;
        end
    end
    if best_m == 0
        break;
    end
    y(best_m) = 1;
    % 更新最大增益
    for k = 1:K
        max_k(k) = max(max_k(k), cost(k, best_m)*w_k(k));
    end
end
% 返回匹配区
load_landmarks = landmarks(:, y>0);