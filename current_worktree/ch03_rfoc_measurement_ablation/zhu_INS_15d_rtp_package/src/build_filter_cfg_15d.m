function FilterCfg = build_filter_cfg_15d(BaseConfig, FilterDef, FixedLandmarkHistory)
% BUILD_FILTER_CFG_15D Create a filter config from one registry entry.

FilterCfg = BaseConfig.filter;
FilterCfg.filter_mode = FilterDef.filter_mode;
if nargin >= 3 && ~isempty(FixedLandmarkHistory)
    FilterCfg.fixed_landmark_history = FixedLandmarkHistory;
end
if isfield(FilterDef, 'overrides') && isstruct(FilterDef.overrides) && ...
        ~isempty(fieldnames(FilterDef.overrides))
    FilterCfg = merge_struct_recursive(FilterCfg, FilterDef.overrides);
end
end

function Out = merge_struct_recursive(Out, Patch)
names = fieldnames(Patch);
for i = 1:numel(names)
    name = names{i};
    if isfield(Out, name) && isstruct(Out.(name)) && isstruct(Patch.(name))
        Out.(name) = merge_struct_recursive(Out.(name), Patch.(name));
    else
        Out.(name) = Patch.(name);
    end
end
end
