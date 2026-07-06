function Results = run_src_trueq_oracle9r_diagnostic(mc_runs)
% RUN_SRC_TRUEQ_ORACLE9R_DIAGNOSTIC Test whether the generated IMU truth is too clean.

if nargin < 1 || isempty(mc_runs)
    mc_runs = 10;
end

setup_src_filter_suite_paths();
script_dir = fileparts(mfilename('fullpath'));
repo_root = fileparts(script_dir);
addpath(repo_root);

TrueQCases = build_true_q_cases();
AlgDefs = build_algorithm_defs();
num_q = numel(TrueQCases);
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

fprintf('SRC true-Q oracle 9R diagnostic: %d true-Q cases x %d algorithms x %d MC runs.\n', ...
    num_q, num_alg, mc_runs);

for q_idx = 1:num_q
    fprintf('\nTrue-Q case %d/%d: %s\n', q_idx, num_q, TrueQCases(q_idx).label);
    for run_idx = 1:mc_runs
        SceneNoisy = build_src_scene_15d(run_idx, scene_opts);
        nominal_Q = SceneNoisy.config.noise.Q_noise;
        true_Q = apply_q_case(nominal_Q, TrueQCases(q_idx));
        SceneNoisy = inject_true_imu_noise(SceneNoisy, true_Q, q_idx, run_idx);
        LandmarkHistory = precompute_fixed_landmark_history(SceneNoisy);

        for alg_idx = 1:num_alg
            Alg = AlgDefs(alg_idx);
            Scene = SceneNoisy;
            if strcmp(Alg.filter_q_mode, 'matched')
                Scene.config.noise.Q_noise = true_Q;
            else
                Scene.config.noise.Q_noise = nominal_Q;
            end
            if Alg.oracle_skip_window
                Scene = apply_oracle_skip_window(Scene);
            end
            FilterCfg = build_src_filter_cfg_15d(Alg.filter_def, LandmarkHistory.full);
            try
                [Estimates, Diag] = run_zhu_ins_filter_rocrckf(Scene, FilterCfg);
                Acc(q_idx, alg_idx) = collect_run(Acc(q_idx, alg_idx), ...
                    SceneNoisy, Estimates, Diag);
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

Metrics = finalize_metrics(Acc, TrueQCases, AlgDefs, mc_runs, phase_masks, sar_phase_masks);
Decision = build_decision(Metrics, TrueQCases, AlgDefs);

Results = struct();
Results.created_at = char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss'));
Results.mc_runs = mc_runs;
Results.true_q_cases = TrueQCases;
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

mat_file = fullfile(script_dir, 'src_trueq_oracle9r_diagnostic_results.mat');
global_png = fullfile(script_dir, 'src_trueq_oracle9r_global.png');
all_png = fullfile(script_dir, 'src_trueq_oracle9r_allcases.png');
md_file = fullfile(script_dir, 'src_trueq_oracle9r_summary.md');

save(mat_file, 'Results');
plot_global_trueq_sweep(Results, global_png);
plot_all_trueq_cases(Results, all_png);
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

function TrueQCases = build_true_q_cases()
global_scales = [0, 0.01, 0.1, 1, 3, 10, 30, 100, 300, 1000];
TrueQCases = repmat(make_q_case('', '', ones(1, 12), 'global', NaN), 1, 0);
for i = 1:numel(global_scales)
    s = global_scales(i);
    TrueQCases(end + 1) = make_q_case( ...
        sprintf('global_%s', scale_key(s)), ...
        sprintf('true global Q x%.4g', s), ...
        s * ones(1, 12), 'global', s); %#ok<AGROW>
end

blocks = { ...
    'gyro_white', 'true gyro white Q', 1:3; ...
    'acc_white', 'true accelerometer white Q', 4:6; ...
    'gyro_bias_rw', 'true gyro bias random-walk Q', 7:9; ...
    'acc_bias_rw', 'true accelerometer bias random-walk Q', 10:12};
block_scales = [10, 100, 1000];
for b = 1:size(blocks, 1)
    for s = block_scales
        v = zeros(1, 12);
        v(blocks{b, 3}) = s;
        TrueQCases(end + 1) = make_q_case( ...
            sprintf('%s_%s', blocks{b, 1}, scale_key(s)), ...
            sprintf('%s x%.4g', blocks{b, 2}, s), ...
            v, char(blocks{b, 1}), s); %#ok<AGROW>
    end
end

pairs = { ...
    'imu_white', 'true gyro+accelerometer white Q', 1:6; ...
    'bias_rw', 'true gyro+accelerometer bias RW Q', 7:12};
for p = 1:size(pairs, 1)
    for s = [100, 1000]
        v = zeros(1, 12);
        v(pairs{p, 3}) = s;
        TrueQCases(end + 1) = make_q_case( ...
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

function Q = apply_q_case(Q, QCase)
scale_vec = QCase.q_scale_vec(:);
if numel(scale_vec) ~= size(Q, 1)
    error('run_src_trueq_oracle9r_diagnostic:InvalidQCase', ...
        'Q scale vector length must be %d.', size(Q, 1));
end
Q = diag(diag(Q) .* scale_vec);
end

function Scene = inject_true_imu_noise(Scene, true_Q, q_idx, run_idx)
rng(260000 + 1000 * q_idx + run_idx, 'twister');
N = Scene.N;
dt = Scene.config.sim.dt_imu;
ba = Scene.config.noise.true_ba0(:);
bg = Scene.config.noise.true_bg0(:);
acc_meas = zeros(3, N - 1);
gyr_meas = zeros(3, N - 1);
ba_hist = zeros(3, N - 1);
bg_hist = zeros(3, N - 1);

gyro_white_std = sqrt(max(diag(true_Q(1:3, 1:3)) / dt, 0));
acc_white_std = sqrt(max(diag(true_Q(4:6, 4:6)) / dt, 0));
gyro_bias_step_std = sqrt(max(diag(true_Q(7:9, 7:9)) * dt, 0));
acc_bias_step_std = sqrt(max(diag(true_Q(10:12, 10:12)) * dt, 0));

for k = 1:N-1
    bg = bg + randn(3, 1) .* gyro_bias_step_std;
    ba = ba + randn(3, 1) .* acc_bias_step_std;
    f_b_true = Scene.truth.R(:, :, k)' * Scene.truth.f_n(:, k);
    omega_b_true = Scene.truth.omega(:, k);
    gyr_meas(:, k) = omega_b_true + bg + randn(3, 1) .* gyro_white_std;
    acc_meas(:, k) = f_b_true + ba + randn(3, 1) .* acc_white_std;
    ba_hist(:, k) = ba;
    bg_hist(:, k) = bg;
end

Scene.imu_stream.acc_meas = acc_meas;
Scene.imu_stream.gyr_meas = gyr_meas;
Scene.imu_stream.true_ba_hist = ba_hist;
Scene.imu_stream.true_bg_hist = bg_hist;
Scene.true_imu_q_noise = true_Q;
end

function AlgDefs = build_algorithm_defs()
Candidates = get_candidate_filter_registry_15d();
ckf = Candidates(strcmp({Candidates.id}, 'ckf_15d'));
if isempty(ckf)
    error('run_src_trueq_oracle9r_diagnostic:MissingCKF', 'Cannot find ckf_15d.');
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
    make_alg_def(ckf, 'CKF nominal-filterQ', false, 'nominal'), ...
    make_alg_def(known, 'known9R nominal-filterQ', false, 'nominal'), ...
    make_alg_def(skip, 'skipWindow nominal-filterQ', true, 'nominal'), ...
    make_alg_def(ckf, 'CKF matched-filterQ', false, 'matched'), ...
    make_alg_def(known, 'known9R matched-filterQ', false, 'matched'), ...
    make_alg_def(skip, 'skipWindow matched-filterQ', true, 'matched')];
end

function Alg = make_alg_def(filter_def, label, oracle_skip_window, filter_q_mode)
Alg = struct();
Alg.id = sprintf('%s_%s', filter_def.id, filter_q_mode);
Alg.base_id = filter_def.id;
Alg.label = label;
Alg.display_name = filter_def.display_name;
Alg.filter_def = filter_def;
Alg.oracle_skip_window = oracle_skip_window;
Alg.filter_q_mode = filter_q_mode;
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
Acc.post_pos_err = [];
Acc.k_pos_norm = [];
Acc.update_pos_norm = [];
end

function Acc = collect_run(Acc, Scene, Estimates, Diag)
sar_idx = Scene.sar_frame_indices;
num_sar = numel(sar_idx);
if isempty(Acc.sse_pos_update)
    Acc.sse_pos_update = zeros(num_sar, 1);
    Acc.sse_vel_update = zeros(num_sar, 1);
    Acc.prior_pos_err = nan(num_sar, 0);
    Acc.post_pos_err = nan(num_sar, 0);
    Acc.k_pos_norm = nan(num_sar, 0);
    Acc.update_pos_norm = nan(num_sar, 0);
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
Acc.post_pos_err(:, col) = sqrt(pos_norm_sq(sar_idx)).';

K = Diag.K_history(:, :, sar_idx);
innov = Diag.innovation_history(:, sar_idx);
for i = 1:numel(sar_idx)
    Ki = K(:, :, i);
    vi = innov(:, i);
    if any(isfinite(Ki(:))) && all(isfinite(vi))
        dx = Ki * vi;
        Acc.k_pos_norm(i, col) = norm(Ki(1:3, :), 'fro');
        Acc.update_pos_norm(i, col) = norm(dx(1:3));
    end
end
end

function v = row_norm(X)
v = sqrt(sum(X.^2, 1));
v(~all(isfinite(X), 1)) = NaN;
end

function Metrics = finalize_metrics(Acc, TrueQCases, AlgDefs, ~, phase_masks, sar_phase_masks)
num_q = size(Acc, 1);
num_alg = size(Acc, 2);
Metrics = repmat(init_metric(), num_q, num_alg);
for q_idx = 1:num_q
    for alg_idx = 1:num_alg
        A = Acc(q_idx, alg_idx);
        M = init_metric();
        M.true_q_key = TrueQCases(q_idx).key;
        M.true_q_label = TrueQCases(q_idx).label;
        M.true_q_family = TrueQCases(q_idx).family;
        M.true_q_nominal_scale = TrueQCases(q_idx).nominal_scale;
        M.alg_id = AlgDefs(alg_idx).id;
        M.alg_label = AlgDefs(alg_idx).label;
        M.filter_q_mode = AlgDefs(alg_idx).filter_q_mode;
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
M.true_q_key = '';
M.true_q_label = '';
M.true_q_family = '';
M.true_q_nominal_scale = NaN;
M.alg_id = '';
M.alg_label = '';
M.filter_q_mode = '';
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
P.update_pos_norm = NaN;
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
P.update_pos_norm = mean(reshape(A.update_pos_norm(mask, :), [], 1), 'omitnan');
end

function value = phase_curve_rmse(sse_curve, valid_runs, mask)
mask = logical(mask(:)');
if valid_runs <= 0 || ~any(mask)
    value = NaN;
else
    value = sqrt(sum(sse_curve(mask)) / (valid_runs * nnz(mask)));
end
end

function Decision = build_decision(Metrics, TrueQCases, AlgDefs)
idx_ckf_nom = find(strcmp({AlgDefs.label}, 'CKF nominal-filterQ'), 1);
idx_known_nom = find(strcmp({AlgDefs.label}, 'known9R nominal-filterQ'), 1);
idx_skip_nom = find(strcmp({AlgDefs.label}, 'skipWindow nominal-filterQ'), 1);
idx_ckf_mat = find(strcmp({AlgDefs.label}, 'CKF matched-filterQ'), 1);
idx_known_mat = find(strcmp({AlgDefs.label}, 'known9R matched-filterQ'), 1);
idx_skip_mat = find(strcmp({AlgDefs.label}, 'skipWindow matched-filterQ'), 1);
global_mask = strcmp({TrueQCases.family}, 'global');

known_nom_delta = nan(1, numel(TrueQCases));
skip_nom_delta = nan(1, numel(TrueQCases));
known_mat_delta = nan(1, numel(TrueQCases));
skip_mat_delta = nan(1, numel(TrueQCases));
for q_idx = 1:numel(TrueQCases)
    known_nom_delta(q_idx) = Metrics(q_idx, idx_known_nom).phase.outlier.pos_rmse - ...
        Metrics(q_idx, idx_ckf_nom).phase.outlier.pos_rmse;
    skip_nom_delta(q_idx) = Metrics(q_idx, idx_skip_nom).phase.outlier.pos_rmse - ...
        Metrics(q_idx, idx_ckf_nom).phase.outlier.pos_rmse;
    known_mat_delta(q_idx) = Metrics(q_idx, idx_known_mat).phase.outlier.pos_rmse - ...
        Metrics(q_idx, idx_ckf_mat).phase.outlier.pos_rmse;
    skip_mat_delta(q_idx) = Metrics(q_idx, idx_skip_mat).phase.outlier.pos_rmse - ...
        Metrics(q_idx, idx_ckf_mat).phase.outlier.pos_rmse;
end

Decision = struct();
Decision.known_nominal_minus_ckf_outlier_pos = known_nom_delta;
Decision.skip_nominal_minus_ckf_outlier_pos = skip_nom_delta;
Decision.known_matched_minus_ckf_outlier_pos = known_mat_delta;
Decision.skip_matched_minus_ckf_outlier_pos = skip_mat_delta;
Decision.global_best_known_nominal_delta = min(known_nom_delta(global_mask));
Decision.global_best_known_matched_delta = min(known_mat_delta(global_mask));
Decision.global_best_skip_nominal_delta = min(skip_nom_delta(global_mask));
Decision.global_best_skip_matched_delta = min(skip_mat_delta(global_mask));
Decision.any_global_known_nominal_beats_ckf = any(known_nom_delta(global_mask) < -1e-6);
Decision.any_global_known_matched_beats_ckf = any(known_mat_delta(global_mask) < -1e-6);
Decision.best_known_nominal_case = TrueQCases(find(known_nom_delta == min(known_nom_delta), 1)).key;
Decision.best_known_matched_case = TrueQCases(find(known_mat_delta == min(known_mat_delta), 1)).key;
Decision.interpretation = make_interpretation(Decision);
end

function text = make_interpretation(Decision)
if Decision.any_global_known_nominal_beats_ckf || Decision.any_global_known_matched_beats_ckf
    text = '支持真实惯导Q过小可能：当真实IMU噪声放大后，已知窗口9R在至少一个全局true-Q场景优于对应CKF。';
else
    text = '不支持真实惯导Q过小是主因：真实IMU噪声从确定性到全局Q x1000，已知窗口9R仍未在outlier position上优于对应CKF。';
end
end

function plot_global_trueq_sweep(Results, png_file)
Metrics = Results.metrics;
QCases = Results.true_q_cases;
AlgDefs = Results.algorithms;
global_idx = find(strcmp({QCases.family}, 'global'));
x = [QCases(global_idx).nominal_scale];
labels = {AlgDefs.label};
colors = lines(numel(AlgDefs));

fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 1200, 760]);
tl = tiledlayout(fig, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
title(tl, sprintf('SRC true IMU Q vs oracle 9R (%d MC runs)', Results.mc_runs), ...
    'Interpreter', 'none');

nexttile(tl, 1);
hold on;
for a = 1:numel(AlgDefs)
    y = arrayfun(@(q) Metrics(q, a).phase.outlier.pos_rmse, global_idx);
    semilogx(max(x, 1e-3), y, '-o', 'LineWidth', 1.5, 'Color', colors(a, :), 'DisplayName', labels{a});
end
grid on;
xlabel('true global Q scale (0 shown at 1e-3)');
ylabel('outlier position RMSE / m');
legend('Location', 'best', 'Interpreter', 'none');

nexttile(tl, 2);
hold on;
plot_delta(Metrics, global_idx, 1, 2, x, colors(2, :), 'known9R nominal - CKF nominal');
plot_delta(Metrics, global_idx, 4, 5, x, colors(5, :), 'known9R matched - CKF matched');
yline(0, 'k--');
grid on;
xlabel('true global Q scale');
ylabel('outlier position delta / m');
legend('Location', 'best', 'Interpreter', 'none');

nexttile(tl, 3);
hold on;
for a = [1, 2, 4, 5]
    y = arrayfun(@(q) Metrics(q, a).phase.outlier.k_pos_norm, global_idx);
    semilogx(max(x, 1e-3), y, '-o', 'LineWidth', 1.5, 'Color', colors(a, :), 'DisplayName', labels{a});
end
grid on;
xlabel('true global Q scale');
ylabel('mean ||K_pos||_F in outlier');

nexttile(tl, 4);
hold on;
for a = [1, 2, 4, 5]
    y = arrayfun(@(q) Metrics(q, a).phase.outlier.update_pos_norm, global_idx);
    semilogx(max(x, 1e-3), y, '-o', 'LineWidth', 1.5, 'Color', colors(a, :), 'DisplayName', labels{a});
end
grid on;
xlabel('true global Q scale');
ylabel('mean ||dx_pos|| in outlier / m');

saveas(fig, png_file);
close(fig);
end

function plot_delta(Metrics, q_indices, idx_ref, idx_alg, x, color, label)
y = arrayfun(@(q) Metrics(q, idx_alg).phase.outlier.pos_rmse - ...
    Metrics(q, idx_ref).phase.outlier.pos_rmse, q_indices);
semilogx(max(x, 1e-3), y, '-o', 'LineWidth', 1.5, 'Color', color, 'DisplayName', label);
end

function plot_all_trueq_cases(Results, png_file)
Metrics = Results.metrics;
QCases = Results.true_q_cases;
x = 1:numel(QCases);
labels = {QCases.label};
known_nom_delta = arrayfun(@(i) Metrics(i, 2).phase.outlier.pos_rmse - ...
    Metrics(i, 1).phase.outlier.pos_rmse, x);
known_mat_delta = arrayfun(@(i) Metrics(i, 5).phase.outlier.pos_rmse - ...
    Metrics(i, 4).phase.outlier.pos_rmse, x);
skip_nom_delta = arrayfun(@(i) Metrics(i, 3).phase.outlier.pos_rmse - ...
    Metrics(i, 1).phase.outlier.pos_rmse, x);
skip_mat_delta = arrayfun(@(i) Metrics(i, 6).phase.outlier.pos_rmse - ...
    Metrics(i, 4).phase.outlier.pos_rmse, x);

fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 1400, 820]);
tl = tiledlayout(fig, 2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
title(tl, 'All true IMU Q cases: oracle response', 'Interpreter', 'none');

nexttile(tl, 1);
bar([known_nom_delta(:), known_mat_delta(:)], 'grouped');
yline(0, 'k--');
grid on;
ylabel('known9R outlier position delta vs CKF / m');
legend({'nominal filterQ', 'matched filterQ'}, 'Location', 'best', 'Interpreter', 'none');
set(gca, 'XTick', x, 'XTickLabel', labels, 'XTickLabelRotation', 45);

nexttile(tl, 2);
bar([skip_nom_delta(:), skip_mat_delta(:)], 'grouped');
yline(0, 'k--');
grid on;
ylabel('skip-window outlier position delta vs CKF / m');
legend({'nominal filterQ', 'matched filterQ'}, 'Location', 'best', 'Interpreter', 'none');
set(gca, 'XTick', x, 'XTickLabel', labels, 'XTickLabelRotation', 45);

saveas(fig, png_file);
close(fig);
end

function write_summary(md_file, Results, global_png, all_png, mat_file)
fid = fopen(md_file, 'w');
if fid < 0
    error('run_src_trueq_oracle9r_diagnostic:OpenFailed', 'Cannot write %s', md_file);
end
cleanup = onCleanup(@() fclose(fid));

fprintf(fid, '# SRC 真实IMU Q与已知窗口9R诊断\n\n');
fprintf(fid, '- 生成时间：%s\n', Results.created_at);
fprintf(fid, '- MC次数：%d\n', Results.mc_runs);
fprintf(fid, '- 场景：`measurement_scenario=outlier_only`，`outlier_model=variance_burst`，`outlier_sigma_scale=3.0`，`outlier_mean_shift=[0;0]`。\n');
fprintf(fid, '- 真实IMU Q设置：在SRC确定性IMU基础上，按Q注入gyro/acc白噪声和gyro/acc bias随机游走；SAR量测真值和粗差窗口保持原SRC设置。\n');
fprintf(fid, '- 滤波器Q设置：每个真实Q case都比较名义filter-Q和matched filter-Q。\n');
fprintf(fid, '- 对比：`CKF`、`CKF-known3sigmaR`、`CKF-oracleSkipWindow`。\n');
fprintf(fid, '- MAT数据：`%s`\n\n', file_name_only(mat_file));
fprintf(fid, '![global true Q sweep](%s)\n\n', file_name_only(global_png));
fprintf(fid, '![all true Q cases](%s)\n\n', file_name_only(all_png));

fprintf(fid, '## 结论\n\n');
fprintf(fid, '- %s\n', Results.decision.interpretation);
fprintf(fid, '- 全局真实Q扫描中，名义filter-Q下known9R相对CKF的最佳outlier位置RMSE差值为 `%.6g m`。\n', ...
    Results.decision.global_best_known_nominal_delta);
fprintf(fid, '- 全局真实Q扫描中，matched filter-Q下known9R相对CKF的最佳outlier位置RMSE差值为 `%.6g m`。\n', ...
    Results.decision.global_best_known_matched_delta);
fprintf(fid, '- 全局真实Q扫描中，名义filter-Q下skip-window相对CKF的最佳outlier位置RMSE差值为 `%.6g m`。\n', ...
    Results.decision.global_best_skip_nominal_delta);
fprintf(fid, '- 全局真实Q扫描中，matched filter-Q下skip-window相对CKF的最佳outlier位置RMSE差值为 `%.6g m`。\n', ...
    Results.decision.global_best_skip_matched_delta);
fprintf(fid, '- known9R最佳案例：名义filter-Q为 `%s`，matched filter-Q为 `%s`。\n\n', ...
    Results.decision.best_known_nominal_case, Results.decision.best_known_matched_case);

fprintf(fid, '## 全局真实Q扫描表\n\n');
write_metric_table(fid, Results, 'global');

fprintf(fid, '\n## 分块真实Q注入表\n\n');
write_metric_table(fid, Results, 'block');
end

function write_metric_table(fid, Results, mode)
QCases = Results.true_q_cases;
Metrics = Results.metrics;
if strcmp(mode, 'global')
    q_indices = find(strcmp({QCases.family}, 'global'));
else
    q_indices = find(~strcmp({QCases.family}, 'global'));
end
fprintf(fid, '| True Q case | CKF nom | known nom | delta nom | skip nom delta | CKF matched | known matched | delta matched | skip matched delta | known nom Kpos | known matched Kpos |\n');
fprintf(fid, '|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|\n');
for q_idx = q_indices
    ckf_nom = Metrics(q_idx, 1);
    known_nom = Metrics(q_idx, 2);
    skip_nom = Metrics(q_idx, 3);
    ckf_mat = Metrics(q_idx, 4);
    known_mat = Metrics(q_idx, 5);
    skip_mat = Metrics(q_idx, 6);
    fprintf(fid, '| %s | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g |\n', ...
        QCases(q_idx).label, ...
        ckf_nom.phase.outlier.pos_rmse, known_nom.phase.outlier.pos_rmse, ...
        known_nom.phase.outlier.pos_rmse - ckf_nom.phase.outlier.pos_rmse, ...
        skip_nom.phase.outlier.pos_rmse - ckf_nom.phase.outlier.pos_rmse, ...
        ckf_mat.phase.outlier.pos_rmse, known_mat.phase.outlier.pos_rmse, ...
        known_mat.phase.outlier.pos_rmse - ckf_mat.phase.outlier.pos_rmse, ...
        skip_mat.phase.outlier.pos_rmse - ckf_mat.phase.outlier.pos_rmse, ...
        known_nom.phase.outlier.k_pos_norm, known_mat.phase.outlier.k_pos_norm);
end
end

function name = file_name_only(path_value)
[~, base, ext] = fileparts(path_value);
name = [base, ext];
end

function Entry = archive_experiment(md_file, global_png, all_png, mat_file, Results)
Entry = [];
if isempty(which('utils.record_experiment_entry'))
    warning('run_src_trueq_oracle9r_diagnostic:NoArchiveHelper', ...
        'Cannot find utils.record_experiment_entry; skip experiment archive.');
    return;
end
note_lines = { ...
    '实验目的：检验SRC三sigma方差突增场景下，CKF-known3sigmaR无收益是否因为真实惯导/IMU生成过程本身太干净。', ...
    '改动内容：在SRC确定性IMU基础上注入真实gyro/acc白噪声和gyro/acc bias随机游走，并同时比较名义filter-Q与matched filter-Q。', ...
    sprintf('结果结论：%s', Results.decision.interpretation), ...
    sprintf('全局真实Q扫描known9R最佳差值：名义filter-Q为%.6g m，matched filter-Q为%.6g m。', ...
        Results.decision.global_best_known_nominal_delta, Results.decision.global_best_known_matched_delta), ...
    '推理链影响：如果真实Q放大后known9R仍不优于CKF，则不能把三sigma oracle 9R无收益归因于SRC惯导数据过于干净。', ...
    '下一步：继续看Doppler通道约束和状态预测误差型innovation。'};
Entry = utils.record_experiment_entry( ...
    'SRC 真实IMU Q与已知窗口9R诊断', ...
    'SRC/run_src_trueq_oracle9r_diagnostic.m', ...
    note_lines, ...
    {md_file, global_png, all_png, mat_file});
end
