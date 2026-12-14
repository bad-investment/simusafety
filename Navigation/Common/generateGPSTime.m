
function gpsTime = generateGPSTime(flightData, gpsRate)
%GENERATEG PSTIME Generate GPS measurement timestamps.
%
% Inputs:
%   flightData - Structure containing Flight Dynamics data.
%   gpsRate    - GPS sampling frequency in Hz.
%
% Output:
%   gpsTime    - GPS measurement timestamps.

    % Validate GPS rate
    if ~isnumeric(gpsRate) || ~isscalar(gpsRate) || ...
            ~isfinite(gpsRate) || gpsRate <= 0

        error('generateGPSTime:InvalidRate', ...
            'GPS rate must be a positive finite scalar.');

    end

    % Get flight time
    if ~isstruct(flightData) || ~isfield(flightData, 'Time') || ...
            isempty(flightData.Time)

        error('generateGPSTime:InvalidData', ...
            'Flight data must contain a non-empty Time field.');

    end

    time = flightData.Time(:);

    % Validate timestamps
    if ~isnumeric(time) || ~isreal(time) || ...
            any(~isfinite(time)) || any(diff(time) <= 0)

        error('generateGPSTime:InvalidTime', ...
            'Flight timestamps must be finite and strictly increasing.');

    end

    % Define GPS sampling interval
    gpsInterval = 1 / gpsRate;

    % Generate GPS timestamps
    gpsTime = (time(1):gpsInterval:time(end))';

    % Display information
    fprintf('GPS timestamps generated successfully.\n');
    fprintf('GPS rate: %.2f Hz\n', gpsRate);
    fprintf('GPS interval: %.4f seconds\n', gpsInterval);
    fprintf('Number of GPS samples: %d\n', numel(gpsTime));

end
