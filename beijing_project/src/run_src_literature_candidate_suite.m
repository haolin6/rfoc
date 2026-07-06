function ResultsSet = run_src_literature_candidate_suite(mc_runs)
% RUN_SRC_LITERATURE_CANDIDATE_SUITE Evaluate literature-derived SRC filters.

if nargin < 1 || isempty(mc_runs)
    mc_runs = 20;
end

setup_src_filter_suite_paths();
script_dir = fileparts(mfilename('fullpath'));
Registry = get_literature_candidate_registry();
Scenarios = scenario_defs();
ResultsSet = repmat(struct('id', '', 'description', '', 'results', []), 1, numel(Scenarios));

for s = 1:numel(Scenarios)
    Scenario = Scenarios(s);
    opts = struct();
    opts.registry = Registry;
    opts.filter_ids = {Registry.id};
    opts.omit_filter_ids = {};
    opts.output_suffix = ['literature_candidates_', Scenario.id];
    opts.num_load = 50;
    opts.measurement_scenario = Scenario.measurement_scenario;
    opts.outlier_model = Scenario.outlier_model;
    opts.outlier_sigma_scale = Scenario.outlier_sigma_scale;
    opts.outlier_mean_shift = Scenario.outlier_mean_shift;

    fprintf('\n=== SRC literature candidate scenario %d/%d: %s ===\n', ...
        s, numel(Scenarios), Scenario.id);
    ResultsSet(s).id = Scenario.id;
    ResultsSet(s).description = Scenario.description;
    ResultsSet(s).results = plot_src_retained_filter_rmse(mc_runs, opts);
end

mat_file = fullfile(script_dir, 'src_literature_candidate_suite_results.mat');
md_file = fullfile(script_dir, 'src_literature_candidate_suite_summary.md');
save(mat_file, 'ResultsSet');
write_suite_summary(md_file, ResultsSet);
fprintf('Saved: %s\n', mat_file);
fprintf('Saved: %s\n', md_file);
end

function Registry = get_literature_candidate_registry()
Candidates = get_candidate_filter_registry_15d();
ids = { ...
    'ckf_15d', ...
    'huber_ckf_15d', ...
    'studentt_ckf_15d', ...
    'md_scale_ckf_15d', ...
    'beta_bernoulli_ckf_15d', ...
    'mcc_ckf_15d', ...
    'mcc_rfoc_ckf_15d', ...
    'vrf_switch_ckf_15d', ...
    'rocrckf_credgate_15d'};
Registry = repmat(Candidates(1), 0, 1);
for i = 1:numel(ids)
    idx = find(strcmp({Candidates.id}, ids{i}), 1);
    if isempty(idx)
        error('run_src_literature_candidate_suite:MissingFilter', ...
            'Candidate filter id not found: %s', ids{i});
    end
    Registry(end + 1) = Candidates(idx); %#ok<AGROW>
end
end

function Scenarios = scenario_defs()
Scenarios = repmat(make_scenario('', '', '', '', 1, [0; 0]), 1, 8);
Scenarios(1) = make_scenario('clean', 'clean reference', ...
    'clean', 'variance_burst', 1.0, [0; 0]);
Scenarios(2) = make_scenario('variance_sigma3', ...
    'zero-mean variance burst, sigma x3', ...
    'outlier_only', 'variance_burst', 3.0, [0; 0]);
Scenarios(3) = make_scenario('mean_shift_range_r30', ...
    'range-only mean shift, +30 m', ...
    'outlier_only', 'mean_shift', 1.0, [30; 0]);
Scenarios(4) = make_scenario('mean_shift_doppler_d200', ...
    'doppler-only mean shift, +200 in doppler channel', ...
    'outlier_only', 'mean_shift', 1.0, [0; 200]);
Scenarios(5) = make_scenario('mean_shift_r30_d200', ...
    'range and doppler mean shift, +30 m and +200 doppler-channel value', ...
    'outlier_only', 'mean_shift', 1.0, [30; 200]);
Scenarios(6) = make_scenario('mean_shift_range_r50', ...
    'range-only mean shift, +50 m', ...
    'outlier_only', 'mean_shift', 1.0, [50; 0]);
Scenarios(7) = make_scenario('mean_shift_doppler_d333', ...
    'doppler-only mean shift, +333 in doppler channel', ...
    'outlier_only', 'mean_shift', 1.0, [0; 333]);
Scenarios(8) = make_scenario('mean_shift_r50_d333', ...
    'range and doppler mean shift, +50 m and +333 Hz-equivalent channel value', ...
    'outlier_only', 'mean_shift', 1.0, [50; 333]);
end

function Scenario = make_scenario(id, description, measurement_scenario, ...
    outlier_model, outlier_sigma_scale, outlier_mean_shift)
Scenario = struct();
Scenario.id = id;
Scenario.description = description;
Scenario.measurement_scenario = measurement_scenario;
Scenario.outlier_model = outlier_model;
Scenario.outlier_sigma_scale = outlier_sigma_scale;
Scenario.outlier_mean_shift = outlier_mean_shift(:);
end

function write_suite_summary(md_file, ResultsSet)
fid = fopen(md_file, 'w');
if fid < 0
    error('Cannot write %s', md_file);
end
cleanup = onCleanup(@() fclose(fid));

fprintf(fid, '# SRC Literature Candidate CKF Suite\n\n');
fprintf(fid, '- Created: %s\n', datestr(now, 'yyyy-mm-dd HH:MM:SS'));
fprintf(fid, '- Scenario: `src/main.m` geometry, 50 offline `greedy_rec` matching areas.\n');
fprintf(fid, '- Baseline: `CKF-15D`.\n');
fprintf(fid, '- Acceptance focus: outlier/recovery position RMSE vs CKF; velocity is a side constraint.\n\n');

fprintf(fid, '## CKF Position RMSE Improvements\n\n');
fprintf(fid, '| Scenario | Phase | Filter | CKF pos | Filter pos | Improvement |\n');
fprintf(fid, '|---|---|---|---:|---:|---:|\n');
for s = 1:numel(ResultsSet)
    R = ResultsSet(s).results;
    ckf = R.metrics(strcmp({R.metrics.id}, 'ckf_15d'));
    if strcmp(ResultsSet(s).id, 'clean')
        phase = 'whole';
        ckf_pos = ckf.whole_pos_rmse;
    else
        phase = 'outlier';
        ckf_pos = ckf.outlier_pos_rmse;
    end
    for i = 1:numel(R.metrics)
        M = R.metrics(i);
        if strcmp(M.id, 'ckf_15d')
            continue;
        end
        if strcmp(phase, 'whole')
            filter_pos = M.whole_pos_rmse;
        else
            filter_pos = M.outlier_pos_rmse;
        end
        fprintf(fid, '| %s | %s | %s | %.6g | %.6g | %.6g |\n', ...
            ResultsSet(s).id, phase, M.display_name, ckf_pos, filter_pos, ...
            ckf_pos - filter_pos);
    end
end

fprintf(fid, '\n## Scenario Tables\n\n');
for s = 1:numel(ResultsSet)
    R = ResultsSet(s).results;
    ms = R.measurement_summary;
    fprintf(fid, '### %s\n\n', ResultsSet(s).id);
    fprintf(fid, '- %s\n', ResultsSet(s).description);
    fprintf(fid, '- Measurement: `%s`, outlier model: `%s`, sigma scale: %.6g, mean shift: `[%.6g; %.6g]`.\n\n', ...
        ms.measurement_scenario, ms.outlier_model, ms.outlier_sigma_scale, ...
        ms.outlier_mean_shift(1), ms.outlier_mean_shift(2));
    fprintf(fid, '| Filter | whole pos | whole vel | outlier pos | outlier vel | recovery pos | recovery vel | final pos | final vel |\n');
    fprintf(fid, '|---|---:|---:|---:|---:|---:|---:|---:|---:|\n');
    for i = 1:numel(R.metrics)
        M = R.metrics(i);
        fprintf(fid, '| %s | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g | %.6g |\n', ...
            M.display_name, M.whole_pos_rmse, M.whole_vel_rmse, ...
            M.outlier_pos_rmse, M.outlier_vel_rmse, ...
            M.recovery_pos_rmse, M.recovery_vel_rmse, ...
            M.final_pos_rmse, M.final_vel_rmse);
    end
    fprintf(fid, '\n');
end
end
