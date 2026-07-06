function State = predict_sar_common_error_state(State, Phi, dt, Cfg)
% PREDICT_SAR_COMMON_ERROR_STATE Propagate common-error consider covariance.

if isempty(State) || ~isstruct(State)
    return;
end
if nargin < 3 || isempty(dt)
    dt = get_cfg_value(State, 'dt', 0.6);
end
if nargin < 4 || isempty(Cfg)
    Cfg = struct();
end

common_dim = size(State.Pcc, 1);
dt_sar = get_cfg_value(Cfg, 'dt_sar', 0.6);
tau_updates = max(get_cfg_value(Cfg, 'tau_updates', 10), eps);
tau_sec = max(tau_updates * dt_sar, dt);
rho = exp(-max(dt, 0) / tau_sec);

sigma_ss = get_vector_cfg(Cfg, 'sigma_c_ss', sqrt(max(diag(State.Pcc), 0)), common_dim);
Pcc_ss = diag(max(sigma_ss(:), 0) .^ 2);

State.c_mean = rho * State.c_mean;
State.c = State.c_mean;
State.Pxc = Phi * State.Pxc * rho;
State.Pcc = rho^2 * State.Pcc + (1 - rho^2) * Pcc_ss;
State.Pcc = project_spd_local(State.Pcc, 1e-10);
State.rho_last = rho;
end

function value = get_cfg_value(Cfg, field_name, default_value)
if isstruct(Cfg) && isfield(Cfg, field_name) && ~isempty(Cfg.(field_name)) && ...
        all(isfinite(Cfg.(field_name)))
    value = Cfg.(field_name);
else
    value = default_value;
end
end

function value = get_vector_cfg(Cfg, field_name, default_value, n)
value = default_value(:);
if isstruct(Cfg) && isfield(Cfg, field_name) && ~isempty(Cfg.(field_name))
    candidate = Cfg.(field_name);
    if isscalar(candidate)
        value = repmat(candidate, n, 1);
    else
        value = candidate(:);
    end
end
if numel(value) ~= n
    value = repmat(value(1), n, 1);
end
value = value(:);
end

function P = project_spd_local(P, floor_value)
P = 0.5 * (P + P');
[V, D] = eig(P);
D = diag(max(real(diag(D)), floor_value));
P = real(V * D * V');
P = 0.5 * (P + P');
end
