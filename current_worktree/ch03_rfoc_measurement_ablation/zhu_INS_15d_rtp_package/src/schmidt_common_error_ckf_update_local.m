function [XPost, PxxPost, CommonPost, Diag, Out] = schmidt_common_error_ckf_update_local( ...
    Pxx, ZMeas, ZPred, PzzPrior, Pxz, RGeom, R0, CommonState, H, G)
% SCHMIDT_COMMON_ERROR_CKF_UPDATE_LOCAL CKF update with 2D SAR consider state.
%
% c is a Schmidt/consider parameter: it contributes to S and Pxc, but its
% mean/covariance are not measurement-updated here.

if nargin < 10 || isempty(G)
    G = compute_sar_common_error_map();
end

if isfield(CommonState, 'c')
    c_mean = CommonState.c;
elseif isfield(CommonState, 'c_mean')
    c_mean = CommonState.c_mean;
else
    c_mean = zeros(size(G, 2), 1);
end
innovation = ZMeas(:) - ZPred(:) - G * c_mean(:);
Pxc = CommonState.Pxc;
Pcc = CommonState.Pcc;
Pxc = sanitize_cross_cov_local(Pxc, Pxx, Pcc);

commonCov = G * Pcc * G';
crossCov = H * Pxc * G' + G * Pxc' * H';
S = PzzPrior + RGeom + R0 + commonCov + crossCov;
S = stabilize_meas_cov_local(S);

Kx = (Pxz + Pxc * G') / S;
XPost = Kx * innovation;
PxxPost = project_spd_local(Pxx - Kx * S * Kx');

CommonPost = CommonState;
CommonPost.Pxc = Pxc - Kx * (H * Pxc + G * Pcc)';
CommonPost.Pxc = sanitize_cross_cov_local(CommonPost.Pxc, PxxPost, Pcc);
CommonPost.Pcc = Pcc;
CommonPost.c_mean = c_mean(:);
CommonPost.c = CommonPost.c_mean;
CommonPost.update_count = CommonState.update_count + 1;

whiteInnov = whiten_innovation_local(S, innovation);

Diag = struct();
Diag.common_contrib_ratio = trace(commonCov) / max(trace(S), realmin);
Diag.common_total_contrib_ratio = trace(commonCov + crossCov) / max(trace(S), realmin);
Diag.Pxc_norm = norm(CommonPost.Pxc, 'fro');
Diag.Pcc_trace = trace(CommonPost.Pcc);
Diag.schmidt_nis = innovation' * (S \ innovation);
Diag.whitened_innovation = whiteInnov;
Diag.innovation = innovation;
Diag.S = S;
Diag.common_cov = commonCov;
Diag.common_cross_cov = crossCov;

Out = struct();
Out.K = Kx;
Out.R_radar_eq = R0;
Out.R_used = RGeom + R0 + commonCov + crossCov;
Out.P_post = PxxPost;
Out.x_post = XPost;
Out.mix_scale = 1.0;
Out.iter_count = 1;
Out.y_inlier = 1.0;
Out.lambda_outlier = 1.0;
Out.trace_b = trace(commonCov);
Out.trace_pzz_post = trace(PzzPrior);
Out.trace_s = trace(S);
Out.maha = Diag.schmidt_nis;
Out.radar_scale_ratio = 1.0;
Out.standardized_innovation = whiteInnov;
Out.common_diag = Diag;
end

function y = whiten_innovation_local(S, innovation)
[L, p] = chol(S, 'lower');
if p == 0
    y = L \ innovation;
else
    [V, D] = eig((S + S') / 2);
    d = max(real(diag(D)), 1e-12);
    y = real(diag(1 ./ sqrt(d)) * V') * innovation;
end
end

function S = stabilize_meas_cov_local(S)
if any(~isfinite(S), 'all')
    diag_floor = ones(size(S, 1), 1);
    S = diag(diag_floor);
end
S = (S + S') / 2;
[V, D] = eig(S);
d = max(real(diag(D)), 1e-12);
S = V * diag(d) * V';
S = (S + S') / 2;
end

function P = project_spd_local(P)
P = (P + P') / 2;
[V, D] = eig(P);
d = max(real(diag(D)), 1e-12);
P = V * diag(d) * V';
P = (P + P') / 2;
end

function Pxc = sanitize_cross_cov_local(Pxc, Pxx, Pcc)
if isempty(Pxc) || any(~isfinite(Pxc), 'all')
    Pxc = zeros(size(Pxx, 1), size(Pcc, 1));
    return;
end
limit = 0.50 * sqrt(max(trace(Pxx), realmin) * max(trace(Pcc), realmin));
curr = norm(Pxc, 'fro');
if isfinite(curr) && curr > limit && limit > 0
    Pxc = Pxc * (limit / curr);
elseif ~isfinite(curr)
    Pxc = zeros(size(Pxx, 1), size(Pcc, 1));
end
end
