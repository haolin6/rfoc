function Results = run_src_qscale_oracle9r_diagnostic(mc_runs)
% RUN_SRC_QSCALE_ORACLE9R_DIAGNOSTIC Test whether filter Q is too small for oracle 9R.

if nargin < 1 || isempty(mc_runs)
    mc_runs = 10;
end

setup_src_filter_suite_paths();
script_dir = fileparts(mfilename('fullpath'));
repo_root = fileparts(script_dir);
addpath(repo_root);

QCases = build_q_cases();
AlgDefs = build_algorithm_defs();
num_q = numel(QCases);
num_alg = numel(AlgDefs);

scene_opts = struct();
scene_opts.use_loaded_map = true;
scene_opts.num_load = 50;
scene_opts.measurement_scenario = 'outlier_only';
scene_opts.outlier_model = 'variance_burst';
scene_opts.outlier_sigma_scale = 3.0;
scene_opts.outlier_mean_shift = [0; 0];

reference_scene = build_src_scene_15d(1, scene_opts);
scene_opts.loaded_landmarks = reference_scene.landmark_map.centers;
scene_opts.loaded_landmark_selection = reference_scene.landmark_map.selection;
reference_scene = build_src_scene_15d(1, scene_opts);

N = reference_scene.N;
phase_masks = reference_scene.measurement.phase_masks_full;
sar_phase_masks = reference_scene.measurement.phase_masks_update;
time_vector = reference_scene.time_vector;
Acc = repmat(init_accumulator(N), num_q, num_alg);

fprintf('SRC Q-scale oracle 9R diagnostic: %d Q cases x %d algorithms x %d MC runs.\n', ...
    num_q, num_alg, mc_runs);

for q_idx = 1:num_q
    fprintf('\nQ case %d/%d: %s\n', q_idx, num_q, QCases(q_idx).label);
    for run_idx = 1:mc_runs
        SceneBase = build_src_scene_15d(run_idx, scene_opts);
        SceneBase.config.noise.Q_noise = apply_q_case(SceneBase.config.noise.Q_noise, QCases(q_idx));
        LandmarkHistory = precompute_fixed_landmark_history(SceneBase);

        for alg_idx = 1:num_alg
            Alg = AlgDefs(alg_idx);
            Scene = SceneBase;
            if Alg.oracle_skip_window
                Scene = apply_oracle_skip_window(Scene);
            end
            FilterCfg = build_src_filter_cfg_15d(Alg.filter_def, LandmarkHistory.full);
            try
                [Estimates, Diag] = run_zhu_ins_filter_rocrckf(Scene, FilterCfg);
                Acc(q_idx, alg_idx) = collect_run(Acc(q_idx, alg_idx), ...
                    SceneBase, Estimates, Diag, run_idx);
            catch ME
                Acc(q_idx, alg_idx).failed_runs = Acc(q_idx, alg_idx).failed_runs + 1;
                if numel(Acc(q_idx, alg_idx).failure_messages) < 5
                    Acc(q_idx, alg_idx).failure_messages{end + 1} = ...
                        sprintf('run %d: %s', run_idx, ME.message); %#ok<AGROW>
                end
                fprintf('  %s failed on run %d: %s\n', Alg.label, run_idx, ME.message);
            end
        end
        if mod(run_idx, 5) == 0 || run_idx == mc_runs
            fprintf('  completed %d/%d runs\n', run_idx, mc_runs);
        end
    end
end

Metrics = finalize_metrics(Acc, QCases, AlgDefs, mc_runs, phase_masks, sar_phase_masks);
Decision = build_decision(Metrics, QCases, AlgDefs);

Results = struct();
Results.created_at = datestr(now, 'yyyy-mm-dd HH:MM:SS');
Results.mc_runs = mc_runs;
Results.q_cases = QCases;
Results.algorithms = AlgDefs;
Results.metrics = Metrics;
Results.decision = Decision;
Results.time_vector = time_vector;
Results.phase_masks_full = phase_masks;
Results.sar_phase_masks = sar_phase_masks;
Results.scene_summary = struct( ...
    'measurement_scenario', scene_opts.measurement_scenario, ...
    'outlier_model', scene_opts.outlier_model, ...
    'outlier_sigma_scale', scene_opts.outlier_sigma_scale, ...
    'outlier_mean_shift', scene_opts.outlier_mean_shift, ...
    'loaded_matching_areas', size(reference_scene.landmark_map.centers, 2), ...
    'match_area_selection', reference_scene.landmark_map.selection);

mat_file = fullfile(script_dir, 'src_qscale_oracle9r_diagnostic_results.mat');
global_png = fullfile(script_dir, 'src_qscale_oracle9r_global.png');
all_png = fullfile(script_dir, 'src_qscale_oracle9r_allcases.png');
md_file = fullfile(script_dir, 'src_qscale_oracle9r_summary.md');

save(mat_file, 'Results');
plot_global_q_sweep(Results, global_png);
plot_all_q_cases(Results, all_png);
write_summary(md_file, Results, global_png, all_png, mat_file);
Entry = archive_experiment(md_file, global_png, all_png, mat_file, Results);
Results.archive_entry = Entry;
save(mat_file, 'Results');

fprintf('\nSaved: %s\n', mat_file);
fprintf('Saved: %s\n', global_png);
fprintf('Saved: %s\n', all_png);
fprintf('Saved: %s\n', md_file);
if ~isempty(Entry)
    fprintf('Archived: %s\n', Entry.entry_dir);
end
end

function QCases = build_q_cases()
global_scales = [0.01, 0.1, 1, 3, 10, 30, 100, 300, 1000];
QCases = repmat(make_q_case('', '', ones(1, 12), 'global', NaN), 1, 0);
for i = 1:numel(global_scales)
    s = global_scales(i);
    QCases(end + 1) = make_q_case( ...
        sprintf('global_%s', scale_key(s)), ...
        sprintf('global Q x%.4g', s), ...
        s * ones(1, 12), 'global', s); %#ok<AGROW>
end

blocks = { ...
    'gyro_white', 'gyro white Q', 1:3; ...
    'acc_white', 'accelerometer white Q', 4:6; ...
    'gyro_bias_rw', 'gyro bias random-walk Q', 7:9; ...
    'acc_bias_rw', 'accelerometer bias random-walk Q', 10:12};
block_scales = [10, 100, 1000];
for b = 1:size(blocks, 1)
    for s = block_scales
        v = ones(1, 12);
        v(blocks{b, 3}) = s;
        QCases(end + 1) = make_q_case( ...
            sprintf('%s_%s', blocks{b, 1}, scale_key(s)), ...
            sprintf('%s x%.4g', blocks{b, 2}, s), ...
            v, char(blocks{b, 1}), s); %#ok<AGROW>
    end
end

pairs = { ...
    'imu_white', 'gyro+accelerometer white Q', 1:6; ...
    'bias_rw', 'gyro+accelerometer bias RW Q', 7:12};
for p = 1:size(pairs, 1)
    for s = [100, 1000]
        v = ones(1, 12);
        v(pairs{p, 3}) = s;
        QCases(end + 1) = make_q_case( ...
            sprintf('%s_%s', pairs{p, 1}, scale_key(s)), ...
            sprintf('%s x%.4g', pairs{p, 2}, s), ...
            v, char(pairs{p, 1}), s); %#ok<AGROW>
    end
end
end

function key = scale_key(scale_value)
key = strrep(sprintf('%.4g', scale_value), '.', 'p');
end

function QCase = make_q_case(key, label, q_scale_vec, family, nominal_scale)
QCase = struct();
QCase.key = key;
QCase.label = label;
QCase.q_scale_vec = q_scale_vec(:)';
QCase.family = family;
QCase.nominal_scale = nominal_scale;
end

function AlgDefs = build_algorithm_defs()
Candidates = get_candidate_filter_registry_15d();
ckf = Candidates(strcmp({Candidates.id}, 'ckf_15d'));
if isempty(ckf)
    error('run_src_qscale_oracle9r_diagnostic:MissingCKF', 'Cannot find ckf_15d.');
end

known = ckf;
known.id = 'ckf_known3sigmaR_15d';
known.display_name = 'CKF-known3sigmaR-15D';
known.execution_key = 'ckf_known3sigmaR';
known.port_note = 'Oracle known 3-sigma window: inflate radar measurement covariance by sigma^2=9.';
known.overrides.ckf.use_known_sigma_scale = true;

skip = ckf;
skip.id = 'ckf_oracle_skip_window_15d';
skip.display_name = 'CKF-oracleSkipWindow-15D';
skip.execution_key = 'ckf_oracle_skip_window';
skip.port_note = 'Oracle known outlier window: skip SAR updates in outlier frames.';

AlgDefs = [ ...
    make_alg_def(ckf, 'CKF-15D', false), ...
    make_alg_def(known, 'CKF-known3sigmaR-15D', false), ...
    make_alg_def(skip, 'CKF-oracleSkipWindow-15D', true)];
end

function Alg = make_alg_def(filter_def, label, oracle_skip_window)
Alg = struct();
Alg.id = filter_def.id;
Alg.label = label;
Alg.display_name = filter_def.display_name;
Alg.filter_def = filter_def;
Alg.oracle_skip_window = oracle_skip_window;
end

function Q = apply_q_case(Q, QCase)
scale_vec = QCase.q_scale_vec(:);
if numel(scale_vec) ~= size(Q, 1)
    error('run_src_qscale_oracle9r_diagnostic:InvalidQCase', ...
        'Q scale vector length must be %d.', size(Q, 1));
end
Q = diag(diag(Q) .* scale_vec);
end

function Scene = apply_oracle_skip_window(Scene)
if ~isfield(Scene.measurement, 'outlier_mask_update') || isempty(Scene.measurement.outlier_mask_update)
    return;
end
skip_idx = Scene.sar_frame_indices(logical(Scene.measurement.outlier_mask_update));
Scene.sar_frame_mask(skip_idx) = false;
if isfield(Scene.measurement, 'outage_mask_update')
    Scene.measurement.outage_mask_update(logical(Scene.measurement.outlier_mask_update)) = true;
end
if isfield(Scene.measurement, 'outage_mask_full')
    Scene.measurement.outage_mask_full(skip_idx) = true;
end
end

function Acc = init_accumulator(N)
Acc = struct();
Acc.valid_runs = 0;
Acc.failed_runs = 0;
Acc.failure_messages = cell(0, 1);
Acc.sse_pos_curve = zeros(1, N);
Acc.sse_vel_curve = zeros(1, N);
Acc.sse_pos_update = [];
Acc.sse_vel_update = [];
Acc.prior_pos_err = [];
Acc.prior_vel_err = [];
Acc.post_pos_err = [];
Acc.post_vel_err = [];
Acc.k_pos_norm = [];
Acc.k_vel_norm = [];
Acc.update_pos_norm = [];
Acc.update_vel_norm = [];
Acc.pred_pos_trace = [];
Acc.pred_vel_trace = [];
Acc.r_range_scale = [];
Acc.r_doppler_scale = [];
Acc.innovation_norm = [];
end

function Acc = collect_run(Acc, Scene, Estimates, Diag, run_idx) %#ok<INUSD>
sar_idx = Scene.sar_frame_indices;
num_sar = numel(sar_idx);
if isempty(Acc.sse_pos_update)
    Acc.sse_pos_update = zeros(num_sar, 1);
    Acc.sse_vel_update = zeros(num_sar, 1);
    Acc.prior_pos_err = nan(num_sar, 0);
    Acc.prior_vel_err = nan(num_sar, 0);
    Acc.post_pos_err = nan(num_sar, 0);
    Acc.post_vel_err = nan(num_sar, 0);
    Acc.k_pos_norm = nan(num_sar, 0);
    Acc.k_vel_norm = nan(num_sar, 0);
    Acc.update_pos_norm = nan(num_sar, 0);
    Acc.update_vel_norm = nan(num_sar, 0);
    Acc.pred_pos_trace = nan(num_sar, 0);
    Acc.pred_vel_trace = nan(num_sar, 0);
    Acc.r_range_scale = nan(num_sar, 0);
    Acc.r_doppler_scale = nan(num_sar, 0);
    Acc.innovation_norm = nan(num_sar, 0);
end

pos_err = Estimates.pos - Scene.truth.p;
vel_err = Estimates.vel - Scene.truth.v;
pos_norm_sq = sum(pos_err.^2, 1);
vel_norm_sq = sum(vel_err.^2, 1);
Acc.valid_runs = Acc.valid_runs + 1;
Acc.sse_pos_curve = Acc.sse_pos_curve + pos_norm_sq;
Acc.sse_vel_curve = Acc.sse_vel_curve + vel_norm_sq;
Acc.sse_pos_update = Acc.sse_pos_update + pos_norm_sq(sar_idx).';
Acc.sse_vel_update = Acc.sse_vel_update + vel_norm_sq(sar_idx).';

col = Acc.valid_runs;
Acc.prior_pos_err(:, col) = row_norm(Diag.prior_pos_history(:, sar_idx) - Scene.truth.p(:, sar_idx)).';
Acc.prior_vel_err(:, col) = row_norm(Diag.prior_vel_history(:, sar_idx) - Scene.truth.v(:, sar_idx)).';
Acc.post_pos_err(:, col) = sqrt(pos_norm_sq(sar_idx)).';
Acc.post_vel_err(:, col) = sqrt(vel_norm_sq(sar_idx)).';

K = Diag.K_history(:, :, sar_idx);
innov = Diag.innovation_history(:, sar_idx);
for i = 1:numel(sar_idx)
    Ki = K(:, :, i);
    vi = innov(:, i);
    if any(isfinite(Ki(:))) && all(isfinite(vi))
        dx = Ki * vi;
        Acc.k_pos_norm(i, col) = norm(Ki(1:3, :), 'fro');
        Acc.k_vel_norm(i, col) = norm(Ki(4:6, :), 'fro');
        Acc.update_pos_norm(i, col) = norm(dx(1:3));
        Acc.update_vel_norm(i, col) = norm(dx(4:6));
    end
end

Acc.pred_pos_trace(:, col) = squeeze_trace(Diag.P_pred_pos_history(:, :, sar_idx));
Acc.pred_vel_trace(:, col) = squeeze_trace(Diag.P_pred_vel_history(:, :, sar_idx));
Acc.innovation_norm(:, col) = row_norm(innov).';

base_diag = diag(Scene.measurement.nominal_cov);
R = Diag.R_radar_eq_history(:, :, sar_idx);
for i = 1:numel(sar_idx)
    Ri = R(:, :, i);
    if all(isfinite(diag(Ri)))
        Acc.r_range_scale(i, col) = Ri(1, 1) / max(base_diag(1), realmin);
        Acc.r_doppler_scale(i, col) = Ri(2, 2) / max(base_diag(2), realmin);
    end
end
end

function v = row_norm(X)
v = sqrt(sum(X.^2, 1));
v(~all(isfinite(X), 1)) = NaN;
end

function tr = squeeze_trace(P)
tr = nan(size(P, 3), 1);
for i = 1:size(P, 3)
    Pi = P(:, :, i);
    if all(isfinite(Pi(:)))
        tr(i) = trace(Pi);
    end
end
end

function Metrics = finalize_metrics(Acc, QCases, AlgDefs, mc_runs, phase_masks, sar_phase_masks)
num_q = size(Acc, 1);
num_alg = size(Acc, 2);
Metrics = repmat(init_metric(), num_q, num_alg);
for q_idx = 1:num_q
    for alg_idx = 1:num_alg
        A = Acc(q_idx, alg_idx);
        M = init_metric();
        M.q_key = QCases(q_idx).key;
        M.q_label = QCases(q_idx).label;
        M.q_family = QCases(q_idx).family;
        M.q_nominal_scale = QCases(q_idx).nominal_scale;
        M.alg_id = AlgDefs(alg_idx).id;
        M.alg_label = AlgDefs(alg_idx).label;
        M.valid_runs = A.valid_runs;
        M.failed_runs = A.failed_runs;
        M.failure_messages = A.failure_messages;
        if A.valid_runs == 0
            Metrics(q_idx, alg_idx) = M;
            continue;
        end
        M.whole_pos_rmse = sqrt(sum(A.sse_pos_curve) / (A.valid_runs * numel(A.sse_pos_curve)));
        M.whole_vel_rmse = sqrt(sum(A.sse_vel_curve) / (A.valid_runs * numel(A.sse_vel_curve)));
        M.final_pos_rmse = sqrt(A.sse_pos_curve(end) / A.valid_runs);
        M.final_vel_rmse = sqrt(A.sse_vel_curve(end) / A.valid_runs);
        M.phase.clean = phase_update_metric(A, sar_phase_masks.clean);
        M.phase.outlier = phase_update_metric(A, sar_phase_masks.outlier);
        M.phase.recovery = phase_update_metric(A, sar_phase_masks.recovery);
        M.phase_full.clean_pos_rmse = phase_curve_rmse(A.sse_pos_curve, A.valid_runs, phase_masks.clean);
        M.phase_full.outlier_pos_rmse = phase_curve_rmse(A.sse_pos_curve, A.valid_runs, phase_masks.outlier);
        M.phase_full.recovery_pos_rmse = phase_curve_rmse(A.sse_pos_curve, A.valid_runs, phase_masks.recovery);
        Metrics(q_idx, alg_idx) = M;
    end
end
end

function M = init_metric()
M = struct();
M.q_key = '';
M.q_label = '';
M.q_family = '';
M.q_nominal_scale = NaN;
M.alg_id = '';
M.alg_label = '';
M.valid_runs = 0;
M.failed_runs = 0;
M.failure_messages = {};
M.whole_pos_rmse = NaN;
M.whole_vel_rmse = NaN;
M.final_pos_rmse = NaN;
M.final_vel_rmse = NaN;
M.phase = struct('clean', empty_phase(), 'outlier', empty_phase(), 'recovery', empty_phase());
M.phase_full = struct('clean_pos_rmse', NaN, 'outlier_pos_rmse', NaN, 'recovery_pos_rmse', NaN);
end

function P = empty_phase()
P = struct();
P.pos_rmse = NaN;
P.vel_rmse = NaN;
P.prior_pos_err = NaN;
P.post_pos_err = NaN;
P.post_minus_prior_pos = NaN;
P.k_pos_norm = NaN;
P.k_vel_norm = NaN;
P.update_pos_norm = NaN;
P.update_vel_norm = NaN;
P.pred_pos_trace = NaN;
P.pred_vel_trace = NaN;
P.range_scale = NaN;
P.doppler_scale = NaN;
P.innovation_norm = NaN;
end

function P = phase_update_metric(A, mask)
mask = logical(mask(:));
P = empty_phase();
if ~any(mask) || A.valid_runs == 0 || isempty(A.sse_pos_update)
    return;
end
P.pos_rmse = sqrt(sum(A.sse_pos_update(mask)) / (A.valid_runs * nnz(mask)));
P.vel_rmse = sqrt(sum(A.sse_vel_update(mask)) / (A.valid_runs * nnz(mask)));
P.prior_pos_err = mean(reshape(A.prior_pos_err(mask, :), [], 1), 'omitnan');
P.post_pos_err = mean(reshape(A.post_pos_err(mask, :), [], 1), 'omitnan');
P.post_minus_prior_pos = P.post_pos_err - P.prior_pos_err;
P.k_pos_norm = mean(reshape(A.k_pos_norm(mask, :), [], 1), 'omitnan');
P.k_vel_norm = mean(reshape(A.k_vel_norm(mask, :), [], 1), 'omitnan');
P.update_pos_norm = mean(reshape(A.update_pos_norm(mask, :), [], 1), 'omitnan');
P.update_vel_norm = mean(reshape(A.update_vel_norm(mask, :), [], 1), 'omitnan');
P.pred_pos_trace = mean(reshape(A.pred_pos_trace(mask, :), [], 1), 'omitnan');
P.pred_vel_trace = mean(reshape(A.pred_vel_trace(mask, :), [], 1), 'omitnan');
P.range_scale = mean(reshape(A.r_range_scale(mask, :), [], 1), 'omitnan');
P.doppler_scale = mean(reshape(A.r_doppler_scale(mask, :), [], 1), 'omitnan');
P.innovation_norm = mean(reshape(A.innovation_norm(mask, :), [], 1), 'omitnan');
end

function value = phase_curve_rmse(sse_curve, valid_runs, mask)
mask = logical(mask(:)');
if valid_runs <= 0 || ~any(mask)
    value = NaN;
else
    value = sqrt(sum(sse_curve(mask)) / (valid_runs * nnz(mask)));
end
end

function Decision = build_decision(Metrics, QCases, AlgDefs)
alg_ids = {AlgDefs.id};
idx_ckf = find(strcmp(alg_ids, 'ckf_15d'), 1);
idx_known = find(strcmp(alg_ids, 'ckf_known3sigmaR_15d'), 1);
idx_skip = find(strcmp(alg_ids, 'ckf_oracle_skip_window_15d'), 1);
global_mask = strcmp({QCases.family}, 'global');

known_delta = nan(1, numel(QCases));
skip_delta = nan(1, numel(QCases));
k_gain_ratio = nan(1, numel(QCases));
for q_idx = 1:numel(QCases)
    ckf = Metrics(q_idx, idx_ckf);
    known = Metrics(q_idx, idx_known);
    skip = Metrics(q_idx, idx_skip);
    known_delta(q_idx) = known.phase.outlier.pos_rmse - ckf.phase.outlier.pos_rmse;
    skip_delta(q_idx) = skip.phase.outlier.pos_rmse - ckf.phase.outlier.pos_rmse;
    k_gain_ratio(q_idx) = known.phase.outlier.k_pos_norm / max(ckf.phase.outlier.k_pos_norm, realmin);
end

Decision = struct();
Decision.known_minus_ckf_outlier_pos = known_delta;
Decision.skip_minus_ckf_outlier_pos = skip_delta;
Decision.known_kpos_ratio_vs_ckf = k_gain_ratio;
Decision.global_best_known_delta = min(known_delta(global_mask));
Decision.global_best_skip_delta = min(skip_delta(global_mask));
Decision.any_global_known_beats_ckf = any(known_delta(global_mask) < -1e-6);
Decision.any_global_skip_beats_ckf = any(skip_delta(global_mask) < -1e-6);
Decision.best_known_case = QCases(find(known_delta == min(known_delta), 1)).key;
Decision.best_skip_case = QCases(find(skip_delta == min(skip_delta), 1)).key;
Decision.interpretation = make_interpretation(Decision);
end

function text = make_interpretation(Decision)
if Decision.any_global_known_beats_ckf
    text = '支持 Q 过小假设：全局 Q 放大后，已知窗口 9R 在 outlier position 上出现优于 CKF 的区间。';
elseif Decision.any_global_skip_beats_ckf
    text = '部分支持测量降权方向：全局 Q 放大后跳过粗差窗优于 CKF，但 9R 本身未稳定优于 CKF。';
else
    text = '不支持 Q 过小是主因：全局 Q 扫描下，已知窗口 9R 和跳过窗口都没有在 outlier position 上稳定优于 CKF。';
end
end

function plot_global_q_sweep(Results, png_file)
Metrics = Results.metrics;
QCases = Results.q_cases;
AlgDefs = Results.algorithms;
global_idx = find(strcmp({QCases.family}, 'global'));
x = [QCases(global_idx).nominal_scale];
alg_labels = {AlgDefs.label};
colors = lines(numel(AlgDefs));

fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 1100, 720]);
tl = tiledlayout(fig, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
title(tl, sprintf('SRC Q scale vs oracle 9R (%d MC runs)', Results.mc_runs), ...
    'Interpreter', 'none');

nexttile(tl, 1);
hold on;
for a = 1:numel(AlgDefs)
    y = arrayfun(@(q) Metrics(q, a).phase.outlier.pos_rmse, global_idx);
    semilogx(x, y, '-o', 'LineWidth', 1.5, 'Color', colors(a, :), 'DisplayName', alg_labels{a});
end
grid on;
xlabel('global Q scale');
ylabel('outlier position RMSE / m');
legend('Location', 'best', 'Interpreter', 'none');

nexttile(tl, 2);
hold on;
idx_ckf = find(strcmp({AlgDefs.id}, 'ckf_15d'), 1);
for a = 1:numel(AlgDefs)
    if a == idx_ckf
        continue;
    end
    y = arrayfun(@(q) Metrics(q, a).phase.outlier.pos_rmse - ...
        Metrics(q, idx_ckf).phase.outlier.pos_rmse, global_idx);
    semilogx(x, y, '-o', 'LineWidth', 1.5, 'Color', colors(a, :), 'DisplayName', alg_labels{a});
end
yline(0, 'k--');
grid on;
xlabel('global Q scale');
ylabel('outlier position delta vs CKF / m');
legend('Location', 'best', 'Interpreter', 'none');

nexttile(tl, 3);
hold on;
for a = 1:numel(AlgDefs)
    y = arrayfun(@(q) Metrics(q, a).phase.outlier.k_pos_norm, global_idx);
    semilogx(x, y, '-o', 'LineWidth', 1.5, 'Color', colors(a, :), 'DisplayName', alg_labels{a});
end
grid on;
xlabel('global Q scale');
ylabel('mean ||K_pos||_F in outlier');

nexttile(tl, 4);
hold on;
for a = 1:numel(AlgDefs)
    y = arrayfun(@(q) Metrics(q, a).phase.outlier.update_pos_norm, global_idx);
    semilogx(x, y, '-o', 'LineWidth', 1.5, 'Color', colors(a, :), 'DisplayName', alg_labels{a});
end
grid on;
xlabel('global Q scale');
ylabel('mean ||dx_pos|| in outlier / m');

saveas(fig, png_file);
close(fig);
end

function plot_all_q_cases(Results, png_file)
Metrics = Results.metrics;
QCases = Results.q_cases;
AlgDefs = Results.algorithms;
idx_ckf = find(strcmp({AlgDefs.id}, 'ckf_15d'), 1);
idx_known = find(strcmp({AlgDefs.id}, 'ckf_known3sigmaR_15d'), 1);
idx_skip = find(strcmp({AlgDefs.id}, 'ckf_oracle_skip_window_15d'), 1);
labels = {QCases.label};
x = 1:numel(QCases);
known_delta = arrayfun(@(i) Metrics(i, idx_known).phase.outlier.pos_rmse - ...
    Metrics(i, idx_ckf).phase.outlier.pos_rmse, x);
skip_delta = arrayfun(@(i) Metrics(i, idx_skip).phase.outlier.pos_rmse - ...
    Metrics(i, idx_ckf).phase.outlier.pos_rmse, x);
known_k = arrayfun(@(i) Metrics(i, idx_known).phase.outlier.k_pos_norm, x);
ckf_k = arrayfun(@(i) Metrics(i, idx_ckf).phase.outlier.k_pos_norm, x);

fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 1300, 760]);
tl = tiledlayout(fig, 2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
title(tl, 'All Q block cases: oracle 9R response', 'Interpreter', 'none');

nexttile(tl, 1);
bar([known_delta(:), skip_delta(:)], 'grouped');
yline(0, 'k--');
grid on;
ylabel('outlier position delta vs CKF / m');
legend({'known 9R - CKF', 'skip window - CKF'}, 'Location', 'best', 'Interpreter', 'none');
set(gca, 'XTick', x, 'XTickLabel', labels, 'XTickLabelRotation', 45);

nexttile(tl, 2);
bar([ckf_k(:), known_k(:)], 'grouped');
grid on;
ylabel('mean ||K_pos||_F in outlier');
legend({'CKF', 'known 9R'}, 'Location', 'best', 'Interpreter', 'none');
set(gca, 'XTick', x, 'XTickLabel', labels, 'XTickLabelRotation', 45);

saveas(fig, png_file);
close(fig);
end

function write_summary(md_file, Results, global_png, all_png, mat_file)
fid = fopen(md_file, 'w');
if fid < 0
    error('run_src_qscale_oracle9r_diagnostic:OpenFailed', 'Cannot write %s', md_file);
end
cleanup = onCleanup(@() fclose(fid));

fprintf(fid, '# SRC Q尺度与已知窗口9R诊断\n\n');
fprintf(fid, '- 生成时间：%s\n', Results.created_at);
fprintf(fid, '- MC次数：%d\n', Results.mc_runs);
fprintf(fid, '- 场景：`measurement_scenario=outlier_only`，`outlier_model=variance_burst`，`outlier_sigma_scale=3.0`，`outlier_mean_shift=[0;0]`。\n');
fprintf(fid, '- Q设置：全局Q尺度扫描 + 四个输入噪声块单独放大 + 白噪声/零偏随机游走成组放大。\n');
fprintf(fid, '- 对比：`CKF-15D`、`CKF-known3sigmaR-15D`、`CKF-oracleSkipWindow-15D`。\n');
fprintf(fid, '- 判据：若Q放大后known3sigmaR或skip-window相对CKF在outlier窗口显著变好，同时K/更新量变大，才支持“原Q太小导致测量不被相信”。\n');
fprintf(fid, '- MAT数据：`%s`\n\n', file_name_only(mat_file));
fprintf(fid, '![global Q sweep](%s)\n\n', file_name_only(global_png));
fprintf(fid, '![all Q cases](%s)\n\n', file_name_only(all_png));

fprintf(fid, '## 结论\n\n');
fprintf(fid, '- %s\n', Results.decision.interpretation);
fprintf(fid, '- 全局Q扫描中，known3sigmaR相对CKF的最佳outlier位置RMSE差值为 `%.6g m`。\n', ...
    Results.decision.global_best_known_delta);
fprintf(fid, '- 全局Q扫描中，oracle skip-window相对CKF的最佳outlier位置RMSE差值为 `%.6g m`。\n', ...
    Results.decision.global_best_skip_delta);
fprintf(fid, '- known3sigmaR最佳Q案例：`%s`；skip-window最佳Q案例：`%s`。\n\n', ...
    Results.decision.best_known_case, Results.decision.best_skip_case);

fprintf(fid, '## 全局Q扫描表\n\n');
write_metric_table(fid, Results, 'global');

fprintf(fid, '\n## 分块Q放大表\n\n');
write_metric_table(fid, Results, 'block');
end

function write_metric_table(fid, Results, mode)
QCases = Results.q_cases;
Metrics = Results.metrics;
AlgDefs = Results.algorithms;
idx_ckf = find(strcmp({AlgDefs.id}, 'ckf_15d'), 1);
idx_known = find(strcmp({AlgDefs.id}, 'ckf_known3sigmaR_15d'), 1);
idx_skip = find(strcmp({AlgDefs.id}, 'ckf_oracle_skip_window_15d'), 1);
if strcmp(mode, 'global')
    q_indices = find(strcmp({QCases.family}, 'global'));
else
    q_indices = find(~strcmp({QCases.family}, 'global'));
end
fprintf(fid, '| Q case | CKF outlier pos | known9R outlier pos | known9R-CKF | skip outlier pos | skip-CKF | CKF Kpos | known9R Kpos | known9R range scale | known9R doppler scale |\n');
fprintf(fid, '|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|\n');
for q_idx = q_indices
    ckf = Metrics(q_idx, idx_ckf);
    known = Metrics(q_idx, idx_known);
    skip = Metrics(q_idx, idx_skip);
    fprintf(fid, '| %s | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g |\n', ...
        QCases(q_idx).label, ...
        ckf.phase.outlier.pos_rmse, ...
        known.phase.outlier.pos_rmse, ...
        known.phase.outlier.pos_rmse - ckf.phase.outlier.pos_rmse, ...
        skip.phase.outlier.pos_rmse, ...
        skip.phase.outlier.pos_rmse - ckf.phase.outlier.pos_rmse, ...
        ckf.phase.outlier.k_pos_norm, ...
        known.phase.outlier.k_pos_norm, ...
        known.phase.outlier.range_scale, ...
        known.phase.outlier.doppler_scale);
end
end

function name = file_name_only(path_value)
[~, base, ext] = fileparts(path_value);
name = [base, ext];
end

function Entry = archive_experiment(md_file, global_png, all_png, mat_file, Results)
Entry = [];
if isempty(which('utils.record_experiment_entry'))
    warning('run_src_qscale_oracle9r_diagnostic:NoArchiveHelper', ...
        'Cannot find utils.record_experiment_entry; skip experiment archive.');
    return;
end
note_lines = { ...
    '实验目的：检验SRC三sigma方差突增场景下，CKF-known3sigmaR无收益是否由滤波器Q过小、过度相信惯导导致。', ...
    '改动内容：只改变滤波器使用的Q_noise；真实SRC IMU输入保持确定性固定bias，不同步增大真实噪声。', ...
    sprintf('结果结论：%s', Results.decision.interpretation), ...
    sprintf('全局Q扫描known9R最佳相对CKF差值为%.6g m，skip-window最佳相对CKF差值为%.6g m。', ...
        Results.decision.global_best_known_delta, Results.decision.global_best_skip_delta), ...
    '推理链影响：若known9R/skip-window在Q放大后仍不优于CKF，则三sigma窗口量测仍含净约束，简单放大R不是主失效原因。', ...
    '下一步：若要继续，应重点看Doppler通道约束和状态误差型innovation，而不是继续单纯增大Q或R。'};
Entry = utils.record_experiment_entry( ...
    'SRC Q尺度与已知窗口9R诊断', ...
    'SRC/run_src_qscale_oracle9r_diagnostic.m', ...
    note_lines, ...
    {md_file, global_png, all_png, mat_file});
end
