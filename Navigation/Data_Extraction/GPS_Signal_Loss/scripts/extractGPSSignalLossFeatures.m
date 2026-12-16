
function dataset = extractGPSSignalLossFeatures(healthyGPS, faultyGPS)
%EXTRACTGPSSIGNALLOSSFEATURES Extract GPS features and labels.
%
% Inputs:
%   healthyGPS - Original healthy GPS measurements.
%   faultyGPS  - GPS measurements after fault injection.
%
% Output:
%   dataset - MATLAB table containing GPS features and fault labels.
%
% The generated CSV file is saved in the dataset folder.

    % Validate input structures
    requiredFields = {'time', 'position', 'velocity', 'valid'};

    if ~isstruct(healthyGPS) || ~isscalar(healthyGPS) || ...
            ~isstruct(faultyGPS) || ~isscalar(faultyGPS)

        error('extractGPSSignalLossFeatures:InvalidInput', ...
            'Inputs must be scalar structures.');
    end

    for i = 1:numel(requiredFields)
        if ~isfield(healthyGPS, requiredFields{i}) || ...
                ~isfield(faultyGPS, requiredFields{i})

            error('extractGPSSignalLossFeatures:MissingField', ...
                'Missing required GPS field.');
        end
    end

    % Extract and validate timestamps
    gpsTime = faultyGPS.time(:);
    numSamples = numel(gpsTime);

    if isempty(gpsTime) || any(~isfinite(gpsTime)) || ...
            any(diff(gpsTime) <= 0) || ...
            ~isequal(healthyGPS.time(:), gpsTime)

        error('extractGPSSignalLossFeatures:InvalidTime', ...
            'GPS timestamps must be valid and identical.');
    end

    % Validate measurement dimensions
    if ~isequal(size(healthyGPS.position), [numSamples, 3]) || ...
            ~isequal(size(healthyGPS.velocity), [numSamples, 3]) || ...
            ~isequal(size(faultyGPS.position), [numSamples, 3]) || ...
            ~isequal(size(faultyGPS.velocity), [numSamples, 3]) || ...
            numel(faultyGPS.valid) ~= numSamples

        error('extractGPSSignalLossFeatures:InvalidDimensions', ...
            'GPS measurements must have matching N x 3 dimensions.');
    end

    % Validate healthy GPS data
    if ~islogical(healthyGPS.valid) || ...
            ~all(healthyGPS.valid(:)) || ...
            any(~isfinite(healthyGPS.position(:))) || ...
            any(~isfinite(healthyGPS.velocity(:)))

        error('extractGPSSignalLossFeatures:InvalidHealthyGPS', ...
            'Healthy GPS measurements are invalid.');
    end

    % Identify GPS availability
    gpsAvailable = faultyGPS.valid(:);

    if ~islogical(faultyGPS.valid)
        error('extractGPSSignalLossFeatures:InvalidValidity', ...
            'GPS validity must be logical.');
    end

    % Check that missing measurements are represented by NaN
    if any(~isnan(faultyGPS.position(~gpsAvailable, :)), 'all') || ...
            any(~isnan(faultyGPS.velocity(~gpsAvailable, :)), 'all') || ...
            any(~isfinite(faultyGPS.position(gpsAvailable, :)), 'all') || ...
            any(~isfinite(faultyGPS.velocity(gpsAvailable, :)), 'all')

        error('extractGPSSignalLossFeatures:InconsistentData', ...
            'GPS availability does not match measurement values.');
    end

    % Calculate time since last valid GPS measurement
    timeSinceLastValid = zeros(numSamples, 1);
    lastValidTime = NaN;

    for i = 1:numSamples

        if gpsAvailable(i)
            lastValidTime = gpsTime(i);
            timeSinceLastValid(i) = 0;
        else
            if isnan(lastValidTime)
                timeSinceLastValid(i) = NaN;
            else
                timeSinceLastValid(i) = ...
                    gpsTime(i) - lastValidTime;
            end
        end

    end

    % Generate fault labels
    % 0 = Healthy, 1 = GPS Signal Loss
    faultLabel = double(~gpsAvailable);

    % Create feature table
    dataset = table( ...
        gpsTime, ...
        faultyGPS.position(:, 1), ...
        faultyGPS.position(:, 2), ...
        faultyGPS.position(:, 3), ...
        faultyGPS.velocity(:, 1), ...
        faultyGPS.velocity(:, 2), ...
        faultyGPS.velocity(:, 3), ...
        gpsAvailable, ...
        timeSinceLastValid, ...
        faultLabel, ...
        'VariableNames', { ...
            'Time', ...
            'Position_1', 'Position_2', 'Position_3', ...
            'Velocity_1', 'Velocity_2', 'Velocity_3', ...
            'GPS_Available', ...
            'TimeSinceLastValid', ...
            'FaultLabel'});

    % Locate the GPS Signal Loss folder
    currentFolder = fileparts(mfilename('fullpath'));
    scenarioFolder = fileparts(currentFolder);

    % Create dataset output folder
    outputFolder = fullfile(scenarioFolder, 'dataset');

    if ~isfolder(outputFolder)
        mkdir(outputFolder);
    end

    % Save dataset as CSV
    outputFile = fullfile(outputFolder, ...
        'GPS_Signal_Loss_Dataset.csv');

    writetable(dataset, outputFile);

    % Display extraction summary
    fprintf('\nGPS Dataset extracted successfully.\n');
    fprintf('Total samples: %d\n', numSamples);
    fprintf('Healthy samples: %d\n', sum(faultLabel == 0));
    fprintf('Fault samples: %d\n', sum(faultLabel == 1));
    fprintf('Dataset columns: %d\n', width(dataset));
    fprintf('Dataset saved to:\n%s\n', outputFile);

end
