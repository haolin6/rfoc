function Model = compute_sar_measurement_model(landmark_pos, op_p, op_v, wavelength, measurement_model)
% COMPUTE_SAR_MEASUREMENT_MODEL Shared SAR prediction and Jacobian model.
if nargin < 5 || isempty(measurement_model)
    measurement_model = 'range_doppler';
end
measurement_model = lower(char(string(measurement_model)));

r_pred = landmark_pos - op_p;
R_pred = max(norm(r_pred), 1e-8);
u_R_pred = r_pred / R_pred;

H_R_p = -u_R_pred';
switch measurement_model
    case 'range_doppler'
        v_r_pred = op_v' * u_R_pred;
        fd_pred = (2 / wavelength) * v_r_pred;

        H_fd_p = (2 / (wavelength * R_pred)) * (v_r_pred * u_R_pred' - op_v');
        H_fd_v = (2 / wavelength) * u_R_pred';

        H = zeros(2, 15);
        H(1, 1:3) = H_R_p;
        H(2, 1:3) = H_fd_p;
        H(2, 4:6) = H_fd_v;

        z_pred = [R_pred; fd_pred];
        H_small = [H_R_p, zeros(1, 3); H_fd_p, H_fd_v];
        J_lm = [u_R_pred'; -H_fd_p];
        theta_pred = NaN;
        phi_pred = NaN;
    case {'rtp', 'range_angle', 'range_az_el'}
        x = r_pred(1);
        y = r_pred(2);
        z = r_pred(3);
        rho_xy2 = max(x^2 + y^2, 1e-12);
        rho_xy = sqrt(rho_xy2);
        rho2 = max(R_pred^2, 1e-12);
        theta_pred = atan2(y, x);
        phi_pred = atan2(z, rho_xy);

        dtheta_dr = [-y / rho_xy2, x / rho_xy2, 0];
        dphi_dr = [-x * z / (rho2 * rho_xy), ...
            -y * z / (rho2 * rho_xy), rho_xy / rho2];

        H_theta_p = -dtheta_dr;
        H_phi_p = -dphi_dr;

        H = zeros(3, 15);
        H(1, 1:3) = H_R_p;
        H(2, 1:3) = H_theta_p;
        H(3, 1:3) = H_phi_p;

        z_pred = [R_pred; theta_pred; phi_pred];
        H_small = [H_R_p, zeros(1, 3); ...
            H_theta_p, zeros(1, 3); ...
            H_phi_p, zeros(1, 3)];
        J_lm = [u_R_pred'; dtheta_dr; dphi_dr];
        v_r_pred = op_v' * u_R_pred;
        fd_pred = NaN;
    otherwise
        error('compute_sar_measurement_model:UnknownModel', ...
            'Unknown SAR measurement model: %s', measurement_model);
end

Model = struct();
Model.r_pred = r_pred;
Model.range = R_pred;
Model.unit_range = u_R_pred;
Model.radial_velocity = v_r_pred;
Model.doppler = fd_pred;
Model.theta = theta_pred;
Model.phi = phi_pred;
Model.measurement_model = measurement_model;
Model.z_pred = z_pred;
Model.H = H;
Model.H_small = H_small;
Model.J_lm = J_lm;
