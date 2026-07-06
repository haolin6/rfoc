function Model = compute_gnss_measurement_model(op_p, op_v)
% COMPUTE_GNSS_MEASUREMENT_MODEL 6D GNSS position/velocity measurement model.

H = zeros(6, 15);
H(1:3, 1:3) = eye(3);
H(4:6, 4:6) = eye(3);

Model = struct();
Model.z_pred = [op_p; op_v];
Model.H = H;
Model.R_geom = zeros(6, 6);
end

