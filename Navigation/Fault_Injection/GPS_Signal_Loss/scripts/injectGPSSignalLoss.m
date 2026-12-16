
function faultyGPS = injectGPSSignalLoss(healthyGPS, startTime, duration)
%INJECTGPSSIGNALLOSS Inject a GPS signal-loss fault.
%
% Inputs:
%   healthyGPS - Healthy GPS measurements.
%   startTime  - Fault start time (seconds).
%   duration   - Fault duration (seconds).
%
% Output:
%   faultyGPS  - GPS measurements after signal-loss injection.

    % Validate input structure
    requiredFields = {'time', 'position', 'velocity', 'valid'};

    if ~isstruct(healthyGPS) || ~isscalar(healthyGPS)
        error('injectGPSSignalLoss:InvalidInput', ...
            'healthyGPS must be a scalar structure.');
    end

    for i = 1:numel(requiredFields)
        if ~isfield(healthyGPS, requiredFields{i})
            error('injectGPSSignalLoss:MissingField', ...
                'Missing field: %s', requiredFields{i});
        end
    end

    % Validate fault parameters
    if ~isnumeric(startTime) || ~isreal(startTime) || ...
            ~isscalar(startTime) || ~isfinite(startTime)

        error('injectGPSSignalLoss:InvalidStartTime', ...
            'startTime must be a finite numeric scalar.');
    end

    if ~isnumeric(duration) || ~isreal(duration) || ...
            ~isscalar(duration) || ~isfinite(duration) || duration <= 0

        error('injectGPSSignalLoss:InvalidDuration', ...
            'duration must be a positive finite scalar.');
    end

    % Extract healthy GPS data
    gpsTime = healthyGPS.time(:);
    numSamples = numel(gpsTime);

    % Validate measurements
    if isempty(gpsTime) || any(~isfinite(gpsTime)) || ...
            any(diff(gpsTime) <= 0)

        error('injectGPSSignalLoss:InvalidTime', ...
            'GPS timestamps must be finite and increasing.');
    end

    if ~isequal(size(healthyGPS.position), [numSamples, 3]) || ...
            ~isequal(size(healthyGPS.velocity), [numSamples, 3]) || ...
            ~isequal(size(healthyGPS.valid), [numSamples, 1])

        error('injectGPSSignalLoss:InvalidDimensions', ...
            'GPS measurements have invalid dimensions.');
    end

    if ~islogical(healthyGPS.valid) || ~all(healthyGPS.valid) || ...
            any(~isfinite(healthyGPS.position(:))) || ...
            any(~isfinite(healthyGPS.velocity(:)))

        error('injectGPSSignalLoss:InvalidHealthyGPS', ...
            'Input must contain valid healthy GPS measurements.');
    end

    % Calculate fault end time
    endTime = startTime + duration;

    % Check fault interval against GPS time range
    if startTime < gpsTime(1) || endTime > gpsTime(end)
        error('injectGPSSignalLoss:OutOfRange', ...
            'Fault interval must be within GPS time range.');
    end

    % Create a copy of healthy GPS
    faultyGPS = healthyGPS;

    % Identify GPS samples affected by signal loss
    lossMask = gpsTime >= startTime & gpsTime < endTime;

    if ~any(lossMask)
        error('injectGPSSignalLoss:NoAffectedSamples', ...
            'Fault interval does not contain any GPS samples.');
    end

    % Inject signal-loss fault
    faultyGPS.position(lossMask, :) = NaN;
    faultyGPS.velocity(lossMask, :) = NaN;
    faultyGPS.valid(lossMask) = false;

    % Store fault information
    faultyGPS.lossMask = lossMask;
    faultyGPS.fault.startTime = startTime;
    faultyGPS.fault.endTime = endTime;
    faultyGPS.fault.duration = duration;

    % Display results
    fprintf('\nGPS Signal Loss injected successfully.\n');
    fprintf('Fault start time: %.2f seconds\n', startTime);
    fprintf('Fault end time: %.2f seconds\n', endTime);
    fprintf('Affected GPS samples: %d\n', sum(lossMask));
    fprintf('Total GPS samples: %d\n', numSamples);

end
