function [Estimates, Diag] = run_src_component_fusion_filter(Scene, FixedLandmarkHistory)
% RUN_SRC_COMPONENT_FUSION_FILTER Fuse complementary p/v outputs without oracle windows.

if nargin < 2
    FixedLandmarkHistory = [];
end

setup_src_filter_suite_paths();
Registry = get_src_filter_registry_15d();

HuberDef = find_filter_def(Registry, 'huber_ckf_15d');
RfocDef = find_filter_def(Registry, 'rckf_rfoc_15d');

HuberCfg = build_src_filter_cfg_15d(HuberDef, FixedLandmarkHistory);
RfocCfg = build_src_filter_cfg_15d(RfocDef, FixedLandmarkHistory);

[PosEst, PosDiag] = run_zhu_ins_filter_rocrckf(Scene, HuberCfg);
[VelEst, VelDiag] = run_zhu_ins_filter_rocrckf(Scene, RfocCfg);

Estimates = PosEst;
Estimates.vel = VelEst.vel;
if isfield(Estimates, 'X_history') && isfield(VelEst, 'X_history') && ...
        size(Estimates.X_history, 1) >= 6 && size(VelEst.X_history, 1) >= 6
    Estimates.X_history(4:6, :) = VelEst.X_history(4:6, :);
end

Diag = struct();
Diag.position_filter = 'huber_ckf_15d';
Diag.velocity_filter = 'rckf_rfoc_15d';
Diag.position_diag = PosDiag;
Diag.velocity_diag = VelDiag;
end

function Def = find_filter_def(Registry, id)
idx = find(strcmp({Registry.id}, id), 1);
if isempty(idx)
    error('run_src_component_fusion_filter:MissingFilter', ...
        'Required filter id not found: %s', id);
end
Def = Registry(idx);
end
