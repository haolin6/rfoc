function [Estimates, Diag] = run_src_covariance_fusion_filter(Scene, FixedLandmarkHistory, fusion_mode)
% RUN_SRC_COVARIANCE_FUSION_FILTER Track-to-track fusion of SRC filters.

if nargin < 2
    FixedLandmarkHistory = [];
end
if nargin < 3 || isempty(fusion_mode)
    fusion_mode = 'ci_huber_rfoc_fusion';
end
fusion_mode = lower(char(string(fusion_mode)));

setup_src_filter_suite_paths();
Registry = get_src_filter_registry_15d();

CKFEst = [];
HuberEst = [];
RfocEst = [];
CKFDiag = [];
HuberDiag = [];
RfocDiag = [];

if strcmp(fusion_mode, 'fullci_ckf_rfoc')
    [CKFEst, CKFDiag] = run_local_filter(Registry, 'ckf_15d', Scene, FixedLandmarkHistory);
    [RfocEst, RfocDiag] = run_local_filter(Registry, 'rckf_rfoc_15d', Scene, FixedLandmarkHistory);
else
    [CKFEst, CKFDiag] = run_local_filter(Registry, 'ckf_15d', Scene, FixedLandmarkHistory);
    [HuberEst, HuberDiag] = run_local_filter(Registry, 'huber_ckf_15d', Scene, FixedLandmarkHistory);
    [RfocEst, RfocDiag] = run_local_filter(Registry, 'rckf_rfoc_15d', Scene, FixedLandmarkHistory);
end

switch fusion_mode
    case 'fullci_ckf_rfoc'
        [Estimates, FusionDiag] = fuse_estimates_full_ci(CKFEst, RfocEst);
    case 'ci_huber_rfoc_fusion'
        [Estimates, FusionDiag] = fuse_estimates_ci(HuberEst, RfocEst);
    case 'block_ci_huber_rfoc_fusion'
        [Estimates, FusionDiag] = fuse_estimates_block_ci(HuberEst, RfocEst);
    case 'posci_ckf_huber'
        [Estimates, FusionDiag] = fuse_position_ci(CKFEst, HuberEst, CKFEst);
    case 'posci_ckf_rfoc'
        [Estimates, FusionDiag] = fuse_position_ci(CKFEst, RfocEst, CKFEst);
    case 'posci_huber_rfoc_ckfvel'
        [Estimates, FusionDiag] = fuse_position_ci(HuberEst, RfocEst, CKFEst);
    case 'posci_huber_rfoc_rfocvel'
        [Estimates, FusionDiag] = fuse_position_ci(HuberEst, RfocEst, RfocEst);
    case 'federated_huber_rfoc_fusion'
        [Estimates, FusionDiag] = fuse_estimates_federated(HuberEst, RfocEst);
    otherwise
        error('run_src_covariance_fusion_filter:UnknownMode', ...
            'Unknown fusion mode: %s', fusion_mode);
end

Diag = struct();
Diag.fusion_mode = fusion_mode;
Diag.local_filter_ckf = 'ckf_15d';
Diag.local_filter_huber = 'huber_ckf_15d';
Diag.local_filter_rfoc = 'rckf_rfoc_15d';
Diag.fusion = FusionDiag;
Diag.ckf_diag = CKFDiag;
Diag.huber_diag = HuberDiag;
Diag.rfoc_diag = RfocDiag;
end

function [Estimates, Diag] = run_local_filter(Registry, filter_id, Scene, FixedLandmarkHistory)
Def = find_filter_def(Registry, filter_id);
Cfg = build_src_filter_cfg_15d(Def, FixedLandmarkHistory);
[Estimates, Diag] = run_zhu_ins_filter_rocrckf(Scene, Cfg);
end

function [Estimates, FusionDiag] = fuse_estimates_full_ci(CKFEst, RfocEst)
Estimates = CKFEst;
N = size(CKFEst.pos, 2);
omega_grid = 0:0.02:1;
omega_history = zeros(1, N);
trace_history = zeros(1, N);
state_history = zeros(15, N);

for k = 1:N
    x1 = estimate_to_state_vector(CKFEst, k);
    x2 = estimate_to_state_vector(RfocEst, k);
    P1 = local_project_spd(CKFEst.P_history(:, :, k), 1e-9);
    P2 = local_project_spd(RfocEst.P_history(:, :, k), 1e-9);
    [xfused, Pfused, omega] = ci_fuse_pair(x1, x2, P1, P2, omega_grid);

    Estimates = apply_state_vector_to_estimates(Estimates, xfused, k);
    Estimates.P_history(:, :, k) = local_project_spd(Pfused, 1e-9);
    if isfield(Estimates, 'pos_std')
        Estimates.pos_std(:, k) = sqrt(max(diag(Estimates.P_history(1:3, 1:3, k)), 0));
    end
    state_history(:, k) = xfused;
    omega_history(k) = omega;
    trace_history(k) = trace(Pfused);
end

Estimates.full_ci_state_history = state_history;
FusionDiag = struct();
FusionDiag.omega_history = omega_history;
FusionDiag.trace_history = trace_history;
FusionDiag.formula = '15D CI: P^{-1}=w P_CKF^{-1}+(1-w)P_RFOC^{-1}';
end

function [Estimates, FusionDiag] = fuse_position_ci(PosEst1, PosEst2, VelEst)
Estimates = VelEst;
N = size(PosEst1.pos, 2);
omega_grid = 0:0.02:1;
omega_history = zeros(1, N);
trace_history = zeros(1, N);

for k = 1:N
    [xpos, Ppos, omega] = ci_fuse_pair( ...
        PosEst1.pos(:, k), PosEst2.pos(:, k), ...
        PosEst1.P_history(1:3, 1:3, k), PosEst2.P_history(1:3, 1:3, k), omega_grid);
    Estimates.pos(:, k) = xpos;
    Estimates.P_history(1:3, 1:3, k) = local_project_spd(Ppos, 1e-9);
    Estimates.P_history(1:3, 4:6, k) = zeros(3, 3);
    Estimates.P_history(4:6, 1:3, k) = zeros(3, 3);
    omega_history(k) = omega;
    trace_history(k) = trace(Ppos);
end

FusionDiag = struct();
FusionDiag.omega_pos_history = omega_history;
FusionDiag.trace_pos_history = trace_history;
FusionDiag.formula = 'Position CI: P_p^{-1}=w P_{1,p}^{-1}+(1-w)P_{2,p}^{-1}';
end

function [Estimates, FusionDiag] = fuse_estimates_block_ci(HuberEst, RfocEst)
Estimates = HuberEst;
N = size(HuberEst.pos, 2);
omega_grid = 0:0.02:1;
omega_pos_history = zeros(1, N);
omega_vel_history = zeros(1, N);
trace_history = zeros(1, N);

for k = 1:N
    [xpos, Ppos, omega_pos] = ci_fuse_pair( ...
        HuberEst.pos(:, k), RfocEst.pos(:, k), ...
        HuberEst.P_history(1:3, 1:3, k), RfocEst.P_history(1:3, 1:3, k), omega_grid);
    [xvel, Pvel, omega_vel] = ci_fuse_pair( ...
        HuberEst.vel(:, k), RfocEst.vel(:, k), ...
        HuberEst.P_history(4:6, 4:6, k), RfocEst.P_history(4:6, 4:6, k), omega_grid);

    Estimates.pos(:, k) = xpos;
    Estimates.vel(:, k) = xvel;
    Estimates.P_history(1:3, 1:3, k) = local_project_spd(Ppos, 1e-9);
    Estimates.P_history(4:6, 4:6, k) = local_project_spd(Pvel, 1e-9);
    Estimates.P_history(1:3, 4:6, k) = zeros(3, 3);
    Estimates.P_history(4:6, 1:3, k) = zeros(3, 3);
    omega_pos_history(k) = omega_pos;
    omega_vel_history(k) = omega_vel;
    trace_history(k) = trace(Ppos) + trace(Pvel);
end

FusionDiag = struct();
FusionDiag.omega_pos_history = omega_pos_history;
FusionDiag.omega_vel_history = omega_vel_history;
FusionDiag.trace_history = trace_history;
FusionDiag.formula = 'Block CI: P_b^{-1}=w_b P_{1,b}^{-1}+(1-w_b)P_{2,b}^{-1}';
end

function [Estimates, FusionDiag] = fuse_estimates_ci(HuberEst, RfocEst)
Estimates = HuberEst;
N = size(HuberEst.pos, 2);
omega_grid = 0:0.02:1;
omega_history = zeros(1, N);
trace_history = zeros(1, N);

for k = 1:N
    x1 = [HuberEst.pos(:, k); HuberEst.vel(:, k)];
    x2 = [RfocEst.pos(:, k); RfocEst.vel(:, k)];
    P1 = local_project_spd(HuberEst.P_history(1:6, 1:6, k), 1e-9);
    P2 = local_project_spd(RfocEst.P_history(1:6, 1:6, k), 1e-9);
    I1 = local_inv_spd(P1);
    I2 = local_inv_spd(P2);

    best_trace = inf;
    best_x = x1;
    best_P = P1;
    best_omega = 1.0;
    for omega = omega_grid
        Ifused = local_project_spd(omega * I1 + (1 - omega) * I2, 1e-12);
        Pfused = local_inv_spd(Ifused);
        xfused = Pfused * (omega * I1 * x1 + (1 - omega) * I2 * x2);
        score = trace(Pfused);
        if score < best_trace
            best_trace = score;
            best_x = xfused;
            best_P = Pfused;
            best_omega = omega;
        end
    end

    Estimates.pos(:, k) = best_x(1:3);
    Estimates.vel(:, k) = best_x(4:6);
    Estimates.P_history(1:6, 1:6, k) = local_project_spd(best_P, 1e-9);
    omega_history(k) = best_omega;
    trace_history(k) = best_trace;
end

FusionDiag = struct();
FusionDiag.omega_history = omega_history;
FusionDiag.trace_history = trace_history;
FusionDiag.formula = 'P^{-1}=w P_1^{-1}+(1-w)P_2^{-1}';
end

function [xfused, Pfused, best_omega] = ci_fuse_pair(x1, x2, P1, P2, omega_grid)
P1 = local_project_spd(P1, 1e-9);
P2 = local_project_spd(P2, 1e-9);
I1 = local_inv_spd(P1);
I2 = local_inv_spd(P2);
best_trace = inf;
xfused = x1;
Pfused = P1;
best_omega = 1.0;
for omega = omega_grid
    Ifused = local_project_spd(omega * I1 + (1 - omega) * I2, 1e-12);
    Ptry = local_inv_spd(Ifused);
    xtry = Ptry * (omega * I1 * x1 + (1 - omega) * I2 * x2);
    score = trace(Ptry);
    if score < best_trace
        best_trace = score;
        xfused = xtry;
        Pfused = Ptry;
        best_omega = omega;
    end
end
end

function [Estimates, FusionDiag] = fuse_estimates_federated(HuberEst, RfocEst)
Estimates = HuberEst;
N = size(HuberEst.pos, 2);
trace_history = zeros(1, N);

for k = 1:N
    x1 = [HuberEst.pos(:, k); HuberEst.vel(:, k)];
    x2 = [RfocEst.pos(:, k); RfocEst.vel(:, k)];
    P1 = local_project_spd(HuberEst.P_history(1:6, 1:6, k), 1e-9);
    P2 = local_project_spd(RfocEst.P_history(1:6, 1:6, k), 1e-9);
    I1 = local_inv_spd(P1);
    I2 = local_inv_spd(P2);
    Ifused = local_project_spd(I1 + I2, 1e-12);
    Pfused = local_inv_spd(Ifused);
    xfused = Pfused * (I1 * x1 + I2 * x2);

    Estimates.pos(:, k) = xfused(1:3);
    Estimates.vel(:, k) = xfused(4:6);
    Estimates.P_history(1:6, 1:6, k) = local_project_spd(Pfused, 1e-9);
    trace_history(k) = trace(Pfused);
end

FusionDiag = struct();
FusionDiag.trace_history = trace_history;
FusionDiag.formula = 'P^{-1}=P_1^{-1}+P_2^{-1}';
end

function x = estimate_to_state_vector(Est, k)
x = zeros(15, 1);
x(1:3) = Est.pos(:, k);
x(4:6) = Est.vel(:, k);
if isfield(Est, 'R') && size(Est.R, 3) >= k
    x(7:9) = local_rotm_log(Est.R(:, :, k));
elseif isfield(Est, 'X_history') && size(Est.X_history, 1) >= 9
    x(7:9) = Est.X_history(7:9, k);
end
if isfield(Est, 'bg') && size(Est.bg, 2) >= k
    x(10:12) = Est.bg(:, k);
elseif isfield(Est, 'X_history') && size(Est.X_history, 1) >= 12
    x(10:12) = Est.X_history(10:12, k);
end
if isfield(Est, 'ba') && size(Est.ba, 2) >= k
    x(13:15) = Est.ba(:, k);
elseif isfield(Est, 'X_history') && size(Est.X_history, 1) >= 15
    x(13:15) = Est.X_history(13:15, k);
end
end

function Estimates = apply_state_vector_to_estimates(Estimates, x, k)
Estimates.pos(:, k) = x(1:3);
Estimates.vel(:, k) = x(4:6);
if isfield(Estimates, 'R') && size(Estimates.R, 3) >= k
    R = expm(local_skew(x(7:9)));
    Estimates.R(:, :, k) = R;
    if isfield(Estimates, 'q') && size(Estimates.q, 2) >= k
        q = rotm2quat(R)';
        Estimates.q(:, k) = q / norm(q);
    end
end
if isfield(Estimates, 'bg') && size(Estimates.bg, 2) >= k
    Estimates.bg(:, k) = x(10:12);
end
if isfield(Estimates, 'ba') && size(Estimates.ba, 2) >= k
    Estimates.ba(:, k) = x(13:15);
end
end

function phi = local_rotm_log(R)
R = local_project_rotation(R);
cos_theta = (trace(R) - 1) / 2;
cos_theta = min(1, max(-1, cos_theta));
theta = acos(cos_theta);
vee = [R(3, 2) - R(2, 3); R(1, 3) - R(3, 1); R(2, 1) - R(1, 2)];
if theta < 1e-8
    phi = 0.5 * vee;
else
    phi = theta / (2 * sin(theta)) * vee;
end
end

function R = local_project_rotation(R)
[U, ~, V] = svd(R);
R = U * diag([1, 1, det(U * V')]) * V';
end

function S = local_skew(v)
S = [0, -v(3), v(2); v(3), 0, -v(1); -v(2), v(1), 0];
end

function Def = find_filter_def(Registry, id)
idx = find(strcmp({Registry.id}, id), 1);
if isempty(idx)
    error('run_src_covariance_fusion_filter:MissingFilter', ...
        'Required filter id not found: %s', id);
end
Def = Registry(idx);
end

function Ainv = local_inv_spd(A)
A = local_project_spd(A, 1e-12);
R = chol(A, 'lower');
Ainv = R' \ (R \ eye(size(A)));
Ainv = 0.5 * (Ainv + Ainv');
end

function P = local_project_spd(P, floor_value)
if nargin < 2
    floor_value = 1e-10;
end
P = 0.5 * (P + P');
[V, D] = eig(P);
d = max(real(diag(D)), floor_value);
P = V * diag(d) * V';
P = 0.5 * (P + P');
end
