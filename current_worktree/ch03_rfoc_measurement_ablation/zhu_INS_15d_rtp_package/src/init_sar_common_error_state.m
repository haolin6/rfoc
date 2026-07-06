function State = init_sar_common_error_state(Cfg, meas_dim, state_dim)
% INIT_SAR_COMMON_ERROR_STATE Initialise Schmidt common-error covariance.

if nargin < 2 || isempty(meas_dim)
    meas_dim = 2;
end
if nargin < 3 || isempty(state_dim)
    state_dim = 15;
end

common_dim = get_cfg_value(Cfg, 'common_dim', meas_dim);
sigma_c0 = get_vector_cfg(Cfg, 'sigma_c0', ones(common_dim, 1), common_dim);

State = struct();
State.c_mean = zeros(common_dim, 1);
State.c = State.c_mean;
State.Pcc = diag(max(sigma_c0(:), 0) .^ 2);
State.Pxc = zeros(state_dim, common_dim);
State.update_count = 0;
State.rho_last = NaN;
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
