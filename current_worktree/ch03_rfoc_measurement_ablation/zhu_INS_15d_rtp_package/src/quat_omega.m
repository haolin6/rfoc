% 依据四元数微分方程 q_dot = 0.5 * Omega(w) * q 推导得出
function Omega = quat_omega(w)
    Omega = [ 0,     -w(1),  -w(2),  -w(3);
              w(1),   0,      w(3),  -w(2);
              w(2),  -w(3),   0,      w(1);
              w(3),   w(2),  -w(1),   0   ];
end

