
function report = validateFlightData(flightData)
%VALIDATEFLIGHTDATA Validate the structure and quality of flight data.
%
% Input:
%   flightData - Structure returned by loadFlightData().
%
% Output:
%   report - Validation report containing:
%       IsValid
%       Errors
%       Warnings
%       NumSamples
%       Duration
%       MeanSampleInterval
%       SampleRate

    % Initialize report
    report = struct();
    report.IsValid = false;
    report.Errors = {};
    report.Warnings = {};
    report.NumSamples = 0;
    report.Duration = NaN;
    report.MeanSampleInterval = NaN;
    report.SampleRate = NaN;

    % Check input type
    if ~isstruct(flightData) || ~isscalar(flightData)
        report.Errors{end+1} = ...
            'Input must be a scalar structure.';

        printReport(report);
        return;
    end

    % Required fields and expected dimensions
    requiredFields = {
        'Time'
        'Position'
        'Velocity'
        'EulerAngles'
        'AngularRates'
        'Acceleration'
    };

    expectedColumns = [1, 3, 3, 3, 3, 3];

    % Check required fields
    for i = 1:numel(requiredFields)

        fieldName = requiredFields{i};

        if ~isfield(flightData, fieldName)
            report.Errors{end+1} = ...
                ['Missing required field: ', fieldName];
        end

    end

    % Stop if required fields are missing
    if ~isempty(report.Errors)
        printReport(report);
        return;
    end

    % Validate Time
    time = flightData.Time;

    if ~isnumeric(time) || ~isreal(time) || ...
            ~isvector(time) || isempty(time)

        report.Errors{end+1} = ...
            'Time must be a non-empty numeric vector.';

        printReport(report);
        return;
    end

    time = time(:);
    numSamples = numel(time);

    report.NumSamples = numSamples;

    % Validate each data field
    for i = 1:numel(requiredFields)

        fieldName = requiredFields{i};
        data = flightData.(fieldName);

        if ~isnumeric(data) || ~isreal(data)

            report.Errors{end+1} = ...
                [fieldName, ' must contain real numeric data.'];

            continue;
        end

        expectedSize = [numSamples, expectedColumns(i)];

        if ~isequal(size(data), expectedSize)

            report.Errors{end+1} = ...
                sprintf('%s must have size %d x %d.', ...
                fieldName, expectedSize(1), expectedSize(2));

            continue;
        end

        if any(~isfinite(data(:)))

            report.Errors{end+1} = ...
                [fieldName, ' contains NaN or Inf values.'];

        end

    end

    % Validate time ordering and calculate timing statistics
    if all(isfinite(time))

        if numSamples >= 2

            dt = diff(time);

            if any(dt <= 0)

                report.Errors{end+1} = ...
                    'Time must be strictly increasing.';

            else

                report.Duration = time(end) - time(1);
                report.MeanSampleInterval = mean(dt);
                report.SampleRate = 1 / report.MeanSampleInterval;

                if any(abs(dt - report.MeanSampleInterval) > ...
                        1e-6 * max(1, report.MeanSampleInterval))

                    report.Warnings{end+1} = ...
                        'Time intervals are not uniform.';

                end

            end

        else

            report.Warnings{end+1} = ...
                'Only one sample is available.';

        end

    end

    % Check metadata availability
    if ~isfield(flightData, 'Metadata')

        report.Warnings{end+1} = ...
            'Metadata field is not available.';

    end

    % Final validation result
    report.IsValid = isempty(report.Errors);

    % Display report
    printReport(report);

end


function printReport(report)

    fprintf('\n========== Flight Data Validation ==========\n');

    if report.IsValid
        fprintf('Status: VALID\n');
    else
        fprintf('Status: INVALID\n');
    end

    fprintf('Number of samples: %d\n', report.NumSamples);

    if isfinite(report.Duration)
        fprintf('Duration: %.4f seconds\n', report.Duration);
        fprintf('Mean sample interval: %.6f seconds\n', ...
            report.MeanSampleInterval);
        fprintf('Average sample rate: %.2f Hz\n', ...
            report.SampleRate);
    end

    for i = 1:numel(report.Errors)
        fprintf('ERROR: %s\n', report.Errors{i});
    end

    for i = 1:numel(report.Warnings)
        fprintf('WARNING: %s\n', report.Warnings{i});
    end

    fprintf('============================================\n\n');

end
