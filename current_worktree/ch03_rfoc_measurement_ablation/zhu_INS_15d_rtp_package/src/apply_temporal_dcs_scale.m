function [ScaleOrCov, State, Diag] = apply_temporal_dcs_scale(innovation, SNom, Arg3, Arg4, Arg5)
% APPLY_TEMPORAL_DCS_SCALE Temporal dynamic covariance scaling for SAR CKF.
%
% Supported call patterns:
%   [scale, state, diag] = apply_temporal_dcs_scale(nu, S, state, cfg)
%   [Rscaled, state, diag] = apply_temporal_dcs_scale(nu, S, R0, state, cfg)

return_covariance = nargin >= 5;
if return_covariance
    R0 = Arg3;
    State = Arg4;
    Cfg = Arg5;
else
    R0 = [];
    State = Arg3;
    Cfg = Arg4;
end
if nargin < 3 || isempty(State)
    State = struct();
end
if isempty(Cfg)
    Cfg = struct();
end

phi = get_cfg_value(Cfg, {'Phi', 'phi'}, 5.99);
alpha_close = min(max(get_cfg_value(Cfg, {'alpha', 'smoothing_alpha'}, 0.80), 0), 1);
alpha_reopen = min(max(get_cfg_value(Cfg, {'reopen_alpha'}, 0.25), 0), 1);
s_min = min(max(get_cfg_value(Cfg, {'s_min', 'min_switch'}, 0.10), 1e-3), 1);
active_threshold = min(max(get_cfg_value(Cfg, {'active_threshold'}, 0.98), s_min), 1);
low_s_threshold = min(max(get_cfg_value(Cfg, {'low_s_threshold'}, 0.80), s_min), 1);
max_scale = max(get_cfg_value(Cfg, {'max_scale'}, 1 / max(s_min^2, realmin)), 1.0);

innovation = innovation(:);
SNom = stabilize_cov_local(SNom);
d2 = real(innovation' * (SNom \ innovation));
s_raw = min(1.0, 2 * phi / max(phi + d2, realmin));

s_prev = get_state_value(State, {'s', 'switch'}, 1.0);
if s_raw < s_prev
    blend = alpha_close;
else
    blend = alpha_reopen;
end
s = blend * s_prev + (1 - blend) * s_raw;
s = min(max(s, s_min), 1.0);
scale_ratio = min(1.0 / max(s^2, realmin), max_scale);

low_run = get_state_value(State, {'low_s_run_count'}, 0);
if s < low_s_threshold
    low_run = low_run + 1;
else
    low_run = 0;
end

State.s = s;
State.s_raw = s_raw;
State.switch = s;
State.raw_switch = s_raw;
State.scale_ratio = scale_ratio;
State.low_s_run_count = low_run;

Diag = struct();
Diag.s = s;
Diag.s_raw = s_raw;
Diag.d2 = d2;
Diag.scale_ratio = scale_ratio;
Diag.switch_active = double(s < active_threshold);
Diag.low_s_run_count = low_run;
Diag.residual_cost = min(d2, phi);
Diag.switch_prior_cost = (s - s_prev)^2;
Diag.information_ratio = 1 / scale_ratio;

if return_covariance
    ScaleOrCov = stabilize_cov_local(R0 * scale_ratio);
else
    ScaleOrCov = scale_ratio;
end
end

function value = get_cfg_value(Cfg, field_names, default_value)
if ischar(field_names) || isstring(field_names)
    field_names = {char(field_names)};
end
value = default_value;
for idx = 1:numel(field_names)
    field_name = field_names{idx};
    if isstruct(Cfg) && isfield(Cfg, field_name) && ~isempty(Cfg.(field_name)) && ...
            all(isfinite(Cfg.(field_name)))
        value = Cfg.(field_name);
        return;
    end
end
end

function value = get_state_value(State, field_names, default_value)
if ischar(field_names) || isstring(field_names)
    field_names = {char(field_names)};
end
value = default_value;
for idx = 1:numel(field_names)
    field_name = field_names{idx};
    if isstruct(State) && isfield(State, field_name) && ~isempty(State.(field_name)) && ...
            all(isfinite(State.(field_name)))
        value = State.(field_name);
        return;
    end
end
end

function Cov = stabilize_cov_local(Cov)
Cov = (Cov + Cov') / 2;
[V, D] = eig(Cov);
d = max(real(diag(D)), 1e-12);
Cov = real(V * diag(d) * V');
Cov = (Cov + Cov') / 2;
end
