function Results = run_src_rocrckf_credgate_selection_eval(mc_runs)
% RUN_SRC_ROCRCKF_CREDGATE_SELECTION_EVAL Rerun the compact SRC comparison.

if nargin < 1 || isempty(mc_runs)
    mc_runs = 20;
end

opts = struct();
opts.filter_ids = { ...
    'ckf_15d', ...
    'huber_ckf_15d', ...
    'rckf_rfoc_15d', ...
    'rocrckf_credgate_15d'};
opts.omit_filter_ids = {};
opts.output_suffix = 'rocrckf_credgate_select';
opts.num_load = 50;

Results = plot_src_retained_filter_rmse(mc_runs, opts);
end
