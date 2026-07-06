function Nominal = propagate_imu_only_nominal_pv(Scene)
% PROPAGATE_IMU_ONLY_NOMINAL_PV Propagate the nominal INS p/v without SAR updates.

N = Scene.N;
dt_imu = Scene.config.sim.dt_imu;
gravity = Scene.config.sim.gravity;

nom_p = Scene.init.nom_p;
nom_v = Scene.init.nom_v;
nom_q = Scene.init.nom_q;
nom_ba = Scene.init.nom_ba;
nom_bg = Scene.init.nom_bg;

pos_hist = zeros(3, N);
vel_hist = zeros(3, N);
pos_hist(:, 1) = nom_p;
vel_hist(:, 1) = nom_v;

for k = 2:N
    imu_acc_m = Scene.imu_stream.acc_meas(:, k - 1);
    imu_gyr_m = Scene.imu_stream.gyr_meas(:, k - 1);

    f_b_hat = imu_acc_m - nom_ba;
    omega_b_hat = imu_gyr_m - nom_bg;

    Omega = quat_omega(omega_b_hat);
    nom_q_new = (eye(4) + 0.5 * Omega * dt_imu) * nom_q;
    nom_q_new = nom_q_new / norm(nom_q_new);
    nom_R_new = quat2rotm(nom_q_new);
    f_n_hat = nom_R_new * f_b_hat;

    nom_v = nom_v + (f_n_hat + gravity) * dt_imu;
    nom_p = nom_p + vel_hist(:, k - 1) * dt_imu + 0.5 * (f_n_hat + gravity) * dt_imu^2;
    nom_q = nom_q_new;

    pos_hist(:, k) = nom_p;
    vel_hist(:, k) = nom_v;
end

Nominal = struct();
Nominal.p = pos_hist;
Nominal.v = vel_hist;
end
