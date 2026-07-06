function FigureFiles = plot_filter_screening_15d(Results)
% PLOT_FILTER_SCREENING_15D Plot full-course position and velocity RMSE.

out_dir = Results.package_cfg.results_latest_dir;
selected = Results.selection.selected_exec_indices;
if isempty(selected)
    selected = first_finite_indices(Results);
end

FigureFiles = cell(1, numel(Results.scenarios));
for s = 1:numel(Results.scenarios)
    S = Results.scenarios(s);
    fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 1150, 720]);
    colors = lines(max(numel(selected), 1));

    ax1 = subplot(2, 1, 1);
    hold(ax1, 'on');
    for i = 1:numel(selected)
        idx = selected(i);
        plot(ax1, S.time_vector, S.exec_metrics(idx).rmse_pos_curve, ...
            'LineWidth', 1.7, 'Color', colors(i, :));
    end
    shade_outlier(ax1, S.time_vector, S.outlier_full_indices);
    ylabel(ax1, 'Position RMSE norm / m');
    title(ax1, sprintf('Scenario: %s - full-course position RMSE', S.name), 'Interpreter', 'none');
    grid(ax1, 'on');

    ax2 = subplot(2, 1, 2);
    hold(ax2, 'on');
    for i = 1:numel(selected)
        idx = selected(i);
        plot(ax2, S.time_vector, S.exec_metrics(idx).rmse_vel_curve, ...
            'LineWidth', 1.7, 'Color', colors(i, :));
    end
    shade_outlier(ax2, S.time_vector, S.outlier_full_indices);
    xlabel(ax2, 'Time / s');
    ylabel(ax2, 'Velocity RMSE norm / m/s');
    title(ax2, sprintf('Scenario: %s - full-course velocity RMSE', S.name), 'Interpreter', 'none');
    grid(ax2, 'on');

    labels = cell(1, numel(selected));
    for i = 1:numel(selected)
        labels{i} = S.exec_metrics(selected(i)).display_name;
    end
    legend(ax1, labels, 'Interpreter', 'none', 'Location', 'eastoutside');
    legend(ax2, labels, 'Interpreter', 'none', 'Location', 'eastoutside');

    file_name = sprintf('selected_rmse_%s.png', sanitize_filename(S.name));
    FigureFiles{s} = fullfile(out_dir, file_name);
    exportgraphics(fig, FigureFiles{s}, 'Resolution', 180);
    close(fig);
end
end

function idx = first_finite_indices(Results)
num_exec = numel(Results.exec_registry);
score = Results.selection.score;
idx = find(isfinite(score), min(6, num_exec), 'first');
if isempty(idx)
    idx = 1:min(6, num_exec);
end
end

function shade_outlier(ax, time_vector, outlier_idx)
if isempty(outlier_idx)
    return;
end
outlier_idx = outlier_idx(outlier_idx >= 1 & outlier_idx <= numel(time_vector));
if isempty(outlier_idx)
    return;
end
yl = ylim(ax);
runs = contiguous_time_runs(time_vector, outlier_idx);
for r = 1:size(runs, 1)
    t1 = runs(r, 1);
    t2 = runs(r, 2);
    patch(ax, [t1, t2, t2, t1], [yl(1), yl(1), yl(2), yl(2)], ...
        [0.76, 0.76, 0.76], 'FaceAlpha', 0.35, 'EdgeColor', 'none', ...
        'HandleVisibility', 'off');
end
children = get(ax, 'Children');
set(ax, 'Children', flipud(children));
ylim(ax, yl);
end

function runs = contiguous_time_runs(time_vector, idx)
idx = unique(idx(:)');
t = time_vector(idx);
if numel(t) == 1
    dt = median(diff(time_vector));
    runs = [t - 0.5 * dt, t + 0.5 * dt];
    return;
end
dt_update = median(diff(t));
breaks = [1, find(diff(t) > 1.5 * dt_update) + 1, numel(t) + 1];
runs = zeros(numel(breaks) - 1, 2);
for i = 1:numel(breaks) - 1
    a = breaks(i);
    b = breaks(i + 1) - 1;
    runs(i, :) = [t(a) - 0.5 * dt_update, t(b) + 0.5 * dt_update];
end
end

function s = sanitize_filename(s)
s = regexprep(char(s), '[^a-zA-Z0-9_-]', '_');
end
