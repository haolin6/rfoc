function G = compute_sar_common_error_map(varargin)
% COMPUTE_SAR_COMMON_ERROR_MAP Map 2D common error to [range; doppler].
%
% The S1 model uses c = [common_range; common_doppler], so the default map
% is identity. The varargin signature keeps the helper pluggable if a later
% integration wants geometry- or landmark-dependent mapping.

if nargin >= 1 && isstruct(varargin{1}) && isfield(varargin{1}, 'G')
    G = varargin{1}.G;
else
    G = eye(2);
end

if ~isequal(size(G), [2, 2])
    error('compute_sar_common_error_map:Dim', 'G must be 2x2 for S1.');
end
end
