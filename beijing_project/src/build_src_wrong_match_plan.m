function Plan = build_src_wrong_match_plan(Scene, opts)
% BUILD_SRC_WRONG_MATCH_PLAN Generate assumed/actual landmark identities.
%
% The filter update uses assumed_idx. The measurement generator can use
% actual_idx to simulate a data-association error: z = h(x, landmark_b) + v
% while the filter still evaluates h(x, landmark_a).

if nargin < 2 || isempty(opts)
    opts = struct();
end

num_updates = numel(Scene.sar_frame_indices);
base_update = build_base_update_history(Scene);
assumed_update = base_update;
actual_update = base_update;
event_mask = false(1, num_updates);
wrong_mask = false(1, num_updates);
delay_phase = zeros(1, num_updates);
actual_neighbor_distance = nan(1, num_updates);

policy = lower(char(string(get_opt(opts, 'wrong_match_neighbor_policy', 'nearest_visible'))));
delay_updates = max(0, round(get_opt(opts, 'wrong_match_delay_updates', 2)));
neighbor_max_km = double(get_opt(opts, 'wrong_match_neighbor_max_km', 5));
neighbor_max_m = neighbor_max_km * 1000;

episode_ranges = get_opt(opts, 'wrong_match_episode_ranges', []);
if isempty(episode_ranges)
    episode_ranges = Scene.measurement.outlier_frame_ranges;
end
if isempty(episode_ranges)
    episode_ranges = build_default_episode_ranges(num_updates, 5, 8, [0.25, 0.50, 0.75]);
end
episode_ranges = sanitize_ranges(episode_ranges, num_updates);

episode_pairs = repmat(struct('start_update', 0, 'end_update', 0, ...
    'assumed_idx', 0, 'actual_idx', 0, 'neighbor_distance_m', nan), ...
    1, size(episode_ranges, 1));

for ep = 1:size(episode_ranges, 1)
    start_u = episode_ranges(ep, 1);
    end_u = episode_ranges(ep, 2);
    a_idx = first_positive(base_update(start_u:end_u));
    if a_idx <= 0
        continue;
    end

    b_idx = choose_actual_neighbor(Scene, start_u, a_idx, policy, neighbor_max_m);
    if b_idx <= 0
        b_idx = a_idx;
    end

    sw_start = min(end_u + 1, start_u + delay_updates);
    wrong_end = min(end_u, sw_start - 1);
    if wrong_end >= start_u
        assumed_update(start_u:wrong_end) = a_idx;
        actual_update(start_u:wrong_end) = b_idx;
        delay_phase(start_u:wrong_end) = 1;
    end
    if sw_start <= end_u
        assumed_update(sw_start:end_u) = b_idx;
        actual_update(sw_start:end_u) = b_idx;
        delay_phase(sw_start:end_u) = 2;
    end

    event_mask(start_u:end_u) = true;
    wrong_mask(start_u:end_u) = assumed_update(start_u:end_u) ~= actual_update(start_u:end_u);
    dist_m = norm(Scene.landmark_map.centers(:, b_idx) - Scene.landmark_map.centers(:, a_idx));
    actual_neighbor_distance(start_u:end_u) = dist_m;

    episode_pairs(ep).start_update = start_u;
    episode_pairs(ep).end_update = end_u;
    episode_pairs(ep).assumed_idx = a_idx;
    episode_pairs(ep).actual_idx = b_idx;
    episode_pairs(ep).neighbor_distance_m = dist_m;
end

assumed_full = zeros(1, Scene.N);
actual_full = zeros(1, Scene.N);
event_full = false(1, Scene.N);
wrong_full = false(1, Scene.N);
delay_phase_full = zeros(1, Scene.N);
sar_idx = Scene.sar_frame_indices;
assumed_full(sar_idx) = assumed_update;
actual_full(sar_idx) = actual_update;
event_full(sar_idx) = event_mask;
wrong_full(sar_idx) = wrong_mask;
delay_phase_full(sar_idx) = delay_phase;

Plan = struct();
Plan.enabled = true;
Plan.policy = policy;
Plan.delay_updates = delay_updates;
Plan.neighbor_max_km = neighbor_max_km;
Plan.episode_ranges = episode_ranges;
Plan.episode_pairs = episode_pairs;
Plan.base_idx_update = base_update;
Plan.assumed_idx_update = assumed_update;
Plan.actual_idx_update = actual_update;
Plan.event_mask_update = event_mask;
Plan.wrong_mask_update = wrong_mask;
Plan.delay_phase_update = delay_phase;
Plan.actual_neighbor_distance_m = actual_neighbor_distance;
Plan.assumed_idx_full = assumed_full;
Plan.actual_idx_full = actual_full;
Plan.event_mask_full = event_full;
Plan.wrong_mask_full = wrong_full;
Plan.delay_phase_full = delay_phase_full;
Plan.switch_update_offset = delay_updates + 1;
Plan.third_frame_switch_occurred = any(delay_phase == 2) && delay_updates == 2;
end

function base_update = build_base_update_history(Scene)
num_updates = numel(Scene.sar_frame_indices);
base_update = zeros(1, num_updates);
P_template = Scene.init.P0;
for u = 1:num_updates
    k = Scene.sar_frame_indices(u);
    base_update(u) = select_optimal_landmark_sar( ...
        Scene.truth.p(:, k), Scene.truth.v(:, k), ...
        Scene.truth.p(:, k), Scene.truth.v(:, k), ...
        P_template, Scene.landmark_map.centers, Scene.landmark_map.landmark_std, ...
        Scene.measurement.sigma_R, Scene.measurement.sigma_fd, ...
        Scene.measurement.lambda, Scene.measurement.radar_max_range, ...
        Scene.measurement.radar_look_angle, Scene.measurement.radar_beam_width);
end
end

function b_idx = choose_actual_neighbor(Scene, update_idx, a_idx, policy, neighbor_max_m)
k = Scene.sar_frame_indices(update_idx);
landmarks = Scene.landmark_map.centers;
true_p = Scene.truth.p(:, k);
true_v = Scene.truth.v(:, k);
visible_idx = visible_landmarks(landmarks, true_p, true_v, ...
    Scene.measurement.radar_max_range, Scene.measurement.radar_look_angle, ...
    Scene.measurement.radar_beam_width);
visible_idx = visible_idx(visible_idx ~= a_idx);
if isempty(visible_idx)
    b_idx = nearest_any_neighbor(landmarks, a_idx);
    return;
end

dist = sqrt(sum((landmarks(:, visible_idx) - landmarks(:, a_idx)).^2, 1));
near_mask = dist <= neighbor_max_m;
if any(near_mask)
    visible_idx = visible_idx(near_mask);
    dist = dist(near_mask);
end

switch policy
    case {'random_neighbor', 'random_visible'}
        pick = randi(numel(visible_idx));
        b_idx = visible_idx(pick);
    otherwise
        [~, pick] = min(dist);
        b_idx = visible_idx(pick);
end
end

function idx = nearest_any_neighbor(landmarks, a_idx)
dist = sqrt(sum((landmarks - landmarks(:, a_idx)).^2, 1));
dist(a_idx) = inf;
[~, idx] = min(dist);
if ~isfinite(dist(idx))
    idx = a_idx;
end
end

function valid_idx = visible_landmarks(landmarks, true_p, true_v, max_range, look_angle, beam_width)
num_landmarks = size(landmarks, 2);
rel_pos = landmarks - true_p;
dist = sqrt(sum(rel_pos.^2, 1));
v_xy_norm = norm(true_v(1:2));
if v_xy_norm < 1e-9
    u_true_v2 = [1; 0];
else
    u_true_v2 = true_v(1:2) / v_xy_norm;
end
cross_dis = rel_pos(1:2, :) - u_true_v2 * dot(repmat(u_true_v2, 1, num_landmarks), rel_pos(1:2, :));
cross_dis = sqrt(sum(cross_dis.^2, 1));
valid_range_mask = (dist <= max_range) & (cross_dis > 7500);

v_mag = norm(true_v);
if v_mag < 1e-9
    u_v = [1; 0; 0];
else
    u_v = true_v / v_mag;
end
u_R = rel_pos ./ max(dist, realmin);
cos_angles = max(min(u_v' * u_R, 1), -1);
angles = acos(cos_angles);
valid_angle_mask = abs(angles - look_angle) <= (beam_width / 2);
valid_idx = find(valid_range_mask & valid_angle_mask);
end

function ranges = build_default_episode_ranges(total_frames, duration, warmup_frames, center_fractions)
duration = max(1, min(total_frames, round(duration)));
warmup_frames = max(0, min(total_frames - 1, round(warmup_frames)));
center_frames = round(center_fractions(:)' * total_frames);
half_left = floor((duration - 1) / 2);
half_right = duration - 1 - half_left;
ranges = zeros(numel(center_frames), 2);
for i = 1:numel(center_frames)
    start_idx = center_frames(i) - half_left;
    end_idx = center_frames(i) + half_right;
    if i == 1
        start_idx = max(start_idx, warmup_frames + 1);
        end_idx = start_idx + duration - 1;
    end
    if i > 1
        start_idx = max(start_idx, ranges(i - 1, 2) + 1);
        end_idx = start_idx + duration - 1;
    end
    if end_idx > total_frames
        end_idx = total_frames;
        start_idx = max(1, end_idx - duration + 1);
    end
    ranges(i, :) = [start_idx, end_idx];
end
ranges = unique(ranges, 'rows', 'stable');
end

function ranges = sanitize_ranges(ranges, total_frames)
if isempty(ranges)
    ranges = zeros(0, 2);
    return;
end
ranges = round(double(ranges));
if size(ranges, 2) ~= 2
    error('build_src_wrong_match_plan:BadRanges', ...
        'wrong_match_episode_ranges must be an N-by-2 matrix.');
end
for i = 1:size(ranges, 1)
    ranges(i, 1) = max(1, min(total_frames, ranges(i, 1)));
    ranges(i, 2) = max(1, min(total_frames, ranges(i, 2)));
    if ranges(i, 2) < ranges(i, 1)
        ranges(i, :) = fliplr(ranges(i, :));
    end
end
ranges = unique(ranges, 'rows', 'stable');
end

function idx = first_positive(values)
idx = 0;
for i = 1:numel(values)
    if values(i) > 0
        idx = values(i);
        return;
    end
end
end

function value = get_opt(opts, name, default_value)
value = default_value;
if isstruct(opts) && isfield(opts, name) && ~isempty(opts.(name))
    value = opts.(name);
end
end
