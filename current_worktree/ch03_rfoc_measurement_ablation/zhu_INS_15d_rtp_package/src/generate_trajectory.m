% =========================================================================
% 文件名: generate_trajectory.m
% =========================================================================
function [true_p, true_v, f_n, R_true, q_true, omega_true] = generate_trajectory(t, traj, gravity)
    if t <= traj.t_dive
        v_mag = traj.v_start + traj.a1 * t;
        s = traj.v_start * t + 0.5 * traj.a1 * t^2;
        accel_mag = traj.a1;
    else
        dt2 = t - traj.t_dive;
        v_mag = traj.v_dive + traj.a2 * dt2;
        s = traj.S1 + traj.v_dive * dt2 + 0.5 * traj.a2 * dt2^2;
        accel_mag = traj.a2;
    end
    
    if s <= traj.S1
        x_loc = traj.X_P0 + s; z_loc = traj.h0; pitch = 0;
        v_loc = [v_mag; 0]; a_loc = [accel_mag; 0]; omega_y_loc = 0;
    elseif s <= traj.S_arc_end
        s_arc = s - traj.S1; pitch = -s_arc / traj.R_v; 
        x_loc = traj.X_C + traj.R_v * sin(abs(pitch));
        z_loc = (traj.h0 - traj.R_v) + traj.R_v * cos(abs(pitch));
        v_loc = [v_mag * cos(pitch); v_mag * sin(pitch)];
        a_tan = [accel_mag * cos(pitch); accel_mag * sin(pitch)];
        a_cen = [(v_mag^2 / traj.R_v) * sin(abs(pitch)); -(v_mag^2 / traj.R_v) * cos(abs(pitch))];
        a_loc = a_tan + a_cen;
        omega_y_loc = -v_mag / traj.R_v; 
    else
        s_dive = s - traj.S_arc_end; pitch = traj.dive_angle;
        x_loc = traj.X_P2 + s_dive * cos(pitch);
        z_loc = traj.Z_P2 + s_dive * sin(pitch);
        v_loc = [v_mag * cos(pitch); v_mag * sin(pitch)];
        a_loc = [accel_mag * cos(pitch); accel_mag * sin(pitch)];
        omega_y_loc = 0;
    end
    
    dir_xy = [cos(traj.sigma); sin(traj.sigma); 0]; 
    dir_z = [0; 0; 1];
    dir_y_loc = cross(dir_z, dir_xy);               
    
    true_p = traj.target_pos + x_loc * dir_xy + z_loc * dir_z;
    true_v = v_loc(1) * dir_xy + v_loc(2) * dir_z;
    accel_n = a_loc(1) * dir_xy + a_loc(2) * dir_z;
    f_n = accel_n - gravity; 
    omega_true = omega_y_loc * dir_y_loc;
    
    R_yaw = [cos(traj.sigma), -sin(traj.sigma), 0; sin(traj.sigma),  cos(traj.sigma), 0; 0, 0, 1];
    R_pitch = [cos(pitch),  0, sin(pitch); 0, 1, 0; -sin(pitch),  0, cos(pitch)];
    R_true = R_yaw * R_pitch; 
    q_true = rotm2quat(R_true)';
end