function [Alpha, RScaled, Diag] = apply_geometry_info_scaling(HOrModel, PPred, R0, Cfg)
% APPLY_GEOMETRY_INFO_SCALING Geometry-only SAR channel information scaling.

if nargin < 4 || isempty(Cfg)
    Cfg = struct();
end
if isstruct(HOrModel)
    H = HOrModel.H;
else
    H = HOrModel;
end

HPH = H * PPred * H';
pred_var = max(real(diag(HPH)), 0);
noise_var = max(real(diag(R0)), realmin);
pred_ratio = pred_var ./ noise_var;

alpha_min = min(max(get_cfg_value(Cfg, {'alpha_min', 'min_alpha'}, 0.25), 1e-3), 1);
alpha_max = min(max(get_cfg_value(Cfg, {'alpha_max'}, 1.0), alpha_min), 1.0);
target_ratio = max(get_cfg_value(Cfg, {'target_pred_ratio'}, 1.0), realmin);
weak_ratio = min(max(get_cfg_value(Cfg, {'weak_pred_ratio'}, 0.20), 0), target_ratio);
cond_ref = max(get_cfg_value(Cfg, {'cond_ref'}, 100.0), 1.0);
cond_power = max(get_cfg_value(Cfg, {'cond_power'}, 0.25), 0);

if target_ratio <= weak_ratio
    channel_alpha = ones(size(pred_ratio));
else
    channel_alpha = (pred_ratio - weak_ratio) ./ (target_ratio - weak_ratio);
end
channel_alpha = min(max(channel_alpha, alpha_min), alpha_max);

Hpv = H(:, 1:min(6, size(H, 2)));
Gram = Hpv * Hpv';
eig_gram = sort(max(real(eig((Gram + Gram') / 2)), 0), 'ascend');
if numel(eig_gram) < 2 || eig_gram(1) <= 0
    cond_H = Inf;
else
    cond_H = eig_gram(end) / eig_gram(1);
end
if isfinite(cond_H)
    cond_scale = min(1.0, (cond_ref / max(cond_H, cond_ref)) ^ cond_power);
else
    cond_scale = alpha_min;
end

Alpha = min(max(channel_alpha(:) * cond_scale, alpha_min), alpha_max);
RScaled = diag(noise_var(:) ./ max(Alpha(:), realmin));
RScaled = stabilize_cov_local(RScaled);

Hpos = H(:, 1:min(3, size(H, 2)));
Hvel = H(:, 4:min(6, size(H, 2)));
Diag = struct();
Diag.alpha = Alpha(:);
Diag.alpha_range = Alpha(1);
Diag.alpha_doppler = Alpha(min(2, numel(Alpha)));
Diag.info_ratio = pred_ratio(:);
Diag.predicted_channel_variance = pred_var(:);
Diag.cond_H = cond_H;
Diag.cond_scale = cond_scale;
Diag.lambda_pos_min = min(max(real(eig((Hpos * Hpos' + (Hpos * Hpos')') / 2)), 0));
if isempty(Hvel)
    Diag.lambda_vel_min = 0;
else
    Diag.lambda_vel_min = min(max(real(eig((Hvel * Hvel' + (Hvel * Hvel')') / 2)), 0));
end
Diag.geometry_degraded = double(any(Alpha < 0.99 * alpha_max));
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

function Cov = stabilize_cov_local(Cov)
Cov = (Cov + Cov') / 2;
[V, D] = eig(Cov);
d = max(real(diag(D)), 1e-12);
Cov = real(V * diag(d) * V');
Cov = (Cov + Cov') / 2;
end
