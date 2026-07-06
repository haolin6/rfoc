function [weights, scales, standardized_innovation] = compute_huber_measurement_scaling(innovation, S_nom, huber_cfg)
% COMPUTE_HUBER_MEASUREMENT_SCALING Per-channel Huber weights from standardized innovation.

innovation = innovation(:);
m = numel(innovation);
S_diag = max(real(diag(S_nom)), 1e-12);
standardized_innovation = innovation ./ sqrt(S_diag);

c_value = huber_cfg.c;
if isscalar(c_value)
    c_vec = repmat(max(c_value, 1e-6), m, 1);
else
    c_vec = c_value(:);
    if numel(c_vec) ~= m
        error('Huber threshold length must match measurement dimension.');
    end
    c_vec = max(c_vec, 1e-6);
end

abs_u = abs(standardized_innovation);
weights = ones(m, 1);
mask = abs_u > c_vec;
weights(mask) = c_vec(mask) ./ abs_u(mask);
weights = max(weights, huber_cfg.min_weight);

scales = min(1 ./ weights, huber_cfg.max_scale);
end
