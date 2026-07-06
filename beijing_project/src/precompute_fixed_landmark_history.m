function History = precompute_fixed_landmark_history(Scene)
% PRECOMPUTE_FIXED_LANDMARK_HISTORY Build a deterministic SAR landmark schedule.

if isfield(Scene, 'measurement') && isfield(Scene.measurement, 'wrong_match') && ...
        isfield(Scene.measurement.wrong_match, 'assumed_idx_full')
    Plan = Scene.measurement.wrong_match;
    History = struct();
    History.full = Plan.assumed_idx_full;
    History.update = Plan.assumed_idx_update;
    return;
end

N = Scene.N;
history_full = zeros(1, N);
P_template = Scene.init.P0;

for update_idx = 1:numel(Scene.sar_frame_indices)
    k = Scene.sar_frame_indices(update_idx);
    best_idx = select_optimal_landmark_sar( ...
        Scene.truth.p(:, k), Scene.truth.v(:, k), ...
        Scene.truth.p(:, k), Scene.truth.v(:, k), ...
        P_template, Scene.landmark_map.centers, Scene.landmark_map.landmark_std, ...
        Scene.measurement.sigma_R, Scene.measurement.sigma_fd, ...
        Scene.measurement.lambda, Scene.measurement.radar_max_range, ...
        Scene.measurement.radar_look_angle, Scene.measurement.radar_beam_width);
    history_full(k) = best_idx;
end

History = struct();
History.full = history_full;
History.update = history_full(Scene.sar_frame_indices);
end
