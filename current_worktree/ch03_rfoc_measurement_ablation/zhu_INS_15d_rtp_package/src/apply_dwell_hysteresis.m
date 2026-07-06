function State = apply_dwell_hysteresis(score, Params)
% APPLY_DWELL_HYSTERESIS Convert a scalar score stream into persistent states.

score = score(:)';
on_threshold = get_param(Params, 'on_threshold', 1.0);
off_threshold = get_param(Params, 'off_threshold', 0.5);
on_dwell = max(1, round(get_param(Params, 'on_dwell', 2)));
off_dwell = max(1, round(get_param(Params, 'off_dwell', 3)));
hold_updates = max(0, round(get_param(Params, 'hold_updates', 0)));

State = false(size(score));
active = false;
on_count = 0;
off_count = 0;
hold_left = 0;

for idx = 1:numel(score)
    value = score(idx);
    if ~isfinite(value)
        value = -Inf;
    end

    if active
        if value <= off_threshold
            off_count = off_count + 1;
        else
            off_count = 0;
        end

        if off_count >= off_dwell && hold_left <= 0
            active = false;
            off_count = 0;
        end

        if hold_left > 0
            hold_left = hold_left - 1;
        end
    else
        if value >= on_threshold
            on_count = on_count + 1;
        else
            on_count = 0;
        end

        if on_count >= on_dwell
            active = true;
            hold_left = hold_updates;
            on_count = 0;
        end
    end

    State(idx) = active;
end
end

function value = get_param(Params, name, default_value)
if isstruct(Params) && isfield(Params, name) && ~isempty(Params.(name))
    value = Params.(name);
else
    value = default_value;
end
end
