
function gpsReference = interpolateFlightData(flightData, gpsTime)
%INTERPOLATEFLIGHTDATA Interpolate flight reference states at GPS times.
%
% Inputs:
%   flightData - Flight Dynamics data structure.
%   gpsTime    - GPS measurement timestamps.
%
% Output:
%   gpsReference - Structure containing interpolated:
%       Time
%       PositionNED
%       VelocityNED

    % Validate input structure
    requiredFields = {'Time', 'Position', 'Velocity'};

    if ~isstruct(flightData) || ~isscalar(flightData)
        error('interpolateFlightData:InvalidInput', ...
            'flightData must be a scalar structure.');
    end

    for i = 1:numel(requiredFields)
        if ~isfield(flightData, requiredFields{i})
            error('interpolateFlightData:MissingField', ...
                'Missing field: %s', requiredFields{i});
        end
    end

    % Convert timestamps to column vectors
    flightTime = flightData.Time(:);
    gpsTime = gpsTime(:);

    % Validate timestamps
    if isempty(flightTime) || isempty(gpsTime) || ...
            any(~isfinite(flightTime)) || ...
            any(~isfinite(gpsTime)) || ...
            any(diff(flightTime) <= 0) || ...
            any(diff(gpsTime) <= 0)

        error('interpolateFlightData:InvalidTime', ...
            'Timestamps must be finite and strictly increasing.');
    end

    % Validate position and velocity dimensions
    numFlightSamples = numel(flightTime);

    if ~isequal(size(flightData.Position), [numFlightSamples, 3])
        error('interpolateFlightData:InvalidPosition', ...
            'Position must have size N x 3.');
    end

    if ~isequal(size(flightData.Velocity), [numFlightSamples, 3])
        error('interpolateFlightData:InvalidVelocity', ...
            'Velocity must have size N x 3.');
    end

    if any(~isfinite(flightData.Position(:))) || ...
            any(~isfinite(flightData.Velocity(:)))
        error('interpolateFlightData:NonFiniteData', ...
            'Position and Velocity must contain finite values.');
    end

    % Prevent extrapolation outside flight duration
    if gpsTime(1) < flightTime(1) || ...
            gpsTime(end) > flightTime(end)

        error('interpolateFlightData:OutOfRange', ...
            'GPS timestamps must be within flight duration.');
    end

    % Interpolate reference states
    gpsReference = struct();

    gpsReference.Time = gpsTime;

    gpsReference.PositionNED = interp1( ...
        flightTime, flightData.Position, gpsTime, 'linear');

    gpsReference.VelocityNED = interp1( ...
        flightTime, flightData.Velocity, gpsTime, 'linear');

    fprintf('Flight data interpolation completed.\n');
    fprintf('Number of GPS samples: %d\n', numel(gpsTime));

end
