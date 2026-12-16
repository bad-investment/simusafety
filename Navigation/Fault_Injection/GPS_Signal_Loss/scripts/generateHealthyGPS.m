
function gps = generateHealthyGPS(gpsReference, sigmaPosition, sigmaVelocity)
%GENERATEHEALTHYGPS Generate healthy GPS measurements with Gaussian noise.
%
% Inputs:
%   gpsReference  - Reference data from interpolateFlightData().
%   sigmaPosition - Position noise standard deviation (m).
%   sigmaVelocity - Velocity noise standard deviation (m/s).
%
%   Each noise parameter can be a scalar or a 1x3 vector.
%
% Output:
%   gps - Structure containing healthy GPS measurements.

    % Check required fields
    requiredFields = {'Time', 'PositionNED', 'VelocityNED'};

    if ~isstruct(gpsReference) || ~isscalar(gpsReference)
        error('generateHealthyGPS:InvalidInput', ...
            'gpsReference must be a scalar structure.');
    end

    for i = 1:numel(requiredFields)
        if ~isfield(gpsReference, requiredFields{i})
            error('generateHealthyGPS:MissingField', ...
                'Missing field: %s', requiredFields{i});
        end
    end

    % Extract reference data
    gpsTime = gpsReference.Time(:);
    truePosition = gpsReference.PositionNED;
    trueVelocity = gpsReference.VelocityNED;

    % Validate dimensions
    numSamples = numel(gpsTime);

    if ~isequal(size(truePosition), [numSamples, 3]) || ...
            ~isequal(size(trueVelocity), [numSamples, 3])

        error('generateHealthyGPS:InvalidDimensions', ...
            'Position and Velocity must have size N x 3.');
    end

    % Validate reference values
    if isempty(gpsTime) || any(~isfinite(gpsTime)) || ...
            any(diff(gpsTime) <= 0) || ...
            any(~isfinite(truePosition(:))) || ...
            any(~isfinite(trueVelocity(:)))

        error('generateHealthyGPS:InvalidReference', ...
            'Reference data must contain finite valid values.');
    end

    % Validate noise parameters
    if ~isnumeric(sigmaPosition) || ~isreal(sigmaPosition) || ...
            ~isvector(sigmaPosition) || ...
            ~any(numel(sigmaPosition) == [1, 3]) || ...
            any(~isfinite(sigmaPosition)) || any(sigmaPosition < 0)

        error('generateHealthyGPS:InvalidPositionNoise', ...
            'sigmaPosition must be a non-negative scalar or 1x3 vector.');
    end

    if ~isnumeric(sigmaVelocity) || ~isreal(sigmaVelocity) || ...
            ~isvector(sigmaVelocity) || ...
            ~any(numel(sigmaVelocity) == [1, 3]) || ...
            any(~isfinite(sigmaVelocity)) || any(sigmaVelocity < 0)

        error('generateHealthyGPS:InvalidVelocityNoise', ...
            'sigmaVelocity must be a non-negative scalar or 1x3 vector.');
    end

    % Convert noise parameters to row vectors
    sigmaPosition = reshape(sigmaPosition, 1, []);
    sigmaVelocity = reshape(sigmaVelocity, 1, []);

    if numel(sigmaPosition) == 1
        sigmaPosition = repmat(sigmaPosition, 1, 3);
    end

    if numel(sigmaVelocity) == 1
        sigmaVelocity = repmat(sigmaVelocity, 1, 3);
    end

    % Generate independent Gaussian measurement noise
    positionNoise = randn(size(truePosition)) .* sigmaPosition;
    velocityNoise = randn(size(trueVelocity)) .* sigmaVelocity;

    % Create healthy GPS measurements
    gps = struct();

    gps.time = gpsTime;
    gps.position = truePosition + positionNoise;
    gps.velocity = trueVelocity + velocityNoise;
    gps.valid = true(numSamples, 1);

    gps.sigmaPosition = sigmaPosition;
    gps.sigmaVelocity = sigmaVelocity;

    % Display information
    fprintf('Healthy GPS measurements generated successfully.\n');
    fprintf('Number of GPS samples: %d\n', numSamples);
    fprintf('Position noise (m): [%g %g %g]\n', sigmaPosition);
    fprintf('Velocity noise (m/s): [%g %g %g]\n', sigmaVelocity);

end
