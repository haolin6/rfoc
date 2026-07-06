figure('Name', '图2：RMSE 统计', 'Color', 'w', 'Position', [100, 0, 800, 800]);
axis_labels = {'X (East)', 'Y (North)', 'Z (Up)'};
rmse1 = sqrt(mean(err1.^2, 3));
rmse2 = sqrt(mean(err2.^2, 3));
rmse3 = sqrt(mean(err3.^2, 3));
rmse4 = sqrt(mean(err4.^2, 3));
for i = 1:3
    subplot(3, 1, i); hold on; grid on;
    h_1 = plot(time_vector, rmse1(i, :), 'r', 'LineWidth', 1.5);
    h_2 = plot(time_vector, rmse2(i, :), 'g', 'LineWidth', 1.5);
    h_3 = plot(time_vector, rmse3(i, :), 'b', 'LineWidth', 1.5);
    h_4 = plot(time_vector, rmse4(i, :), 'm', 'LineWidth', 1.5);
    ylabel(sprintf('%s RMSE/m', axis_labels{i}));
    if i == 1, title(sprintf('%d 次蒙特卡洛仿真 (100Hz IMU, 1.67Hz SAR)', num_runs)); end
    if i == 3, xlabel('Time (s)'); end
    
    % 将 Y 轴的显示范围固定在 0 到 50
    ylim([0, 50]); 
    
    xlim([0, t_total]); 
    legend([h_1, h_2, h_3, h_4], {'全搭载', '标量ILP', '标量贪心', '贪心递推'}, 'Location', 'northwest');
end
