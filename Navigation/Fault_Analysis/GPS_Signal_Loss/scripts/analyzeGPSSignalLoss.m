
function report = analyzeGPSSignalLoss(healthyGPS, faultyGPS)
%ANALYZEGPSSIGNALLOSS Analyze the effect of GPS signal loss.
%
% Inputs:
%   healthyGPS - Original healthy GPS measurements.
%   faultyGPS  - GPS measurements after fault injection.
%
% Output:
%   report - Structure containing fault analysis results.

    % Check required fields
    requiredFields = {'time', 'position', 'velocity', 'valid'};

    if ~isstruct(healthyGPS) || ~isscalar(healthyGPS) || ...
            ~isstruct(faultyGPS) || ~isscalar(faultyGPS)

        error('analyzeGPSSignalLoss:InvalidInput', ...
            'Inputs must be scalar structures.');
    end

    for i = 1:numel(requiredFields)
        if ~isfield(healthyGPS, requiredFields{i}) || ...
                ~isfield(faultyGPS, requiredFields{i})

            error('analyzeGPSSignalLoss:MissingField', ...
                'Missing required GPS field.');
        end
    end

    % Check that both datasets have matching timestamps
    if ~isequal(healthyGPS.time, faultyGPS.time)
        error('analyzeGPSSignalLoss:TimeMismatch', ...
            'Healthy and faulty GPS timestamps must match.');
    end

    gpsTime = faultyGPS.time(:);
    totalSamples = numel(gpsTime);

    % Identify lost GPS samples
    lossMask = ~faultyGPS.valid(:);
    lostSamples = sum(lossMask);

    % Calculate loss percentage
    lossPercentage = (lostSamples / totalSamples) * 100;

    % Initialize report
    report = struct();

    report.totalSamples = totalSamples;
    report.lostSamples = lostSamples;
    report.availableSamples = totalSamples - lostSamples;
    report.lossPercentage = lossPercentage;

    % Analyze fault interval
    if lostSamples > 0

        lostTimes = gpsTime(lossMask);

        report.firstLostSampleTime = lostTimes(1);
        report.lastLostSampleTime = lostTimes(end);

        report.configuredStartTime = faultyGPS.fault.startTime;
        report.configuredEndTime = faultyGPS.fault.endTime;
        report.configuredDuration = faultyGPS.fault.duration;

        report.sampleTimeSpan = ...
            lostTimes(end) - lostTimes(1);

    else
        report.firstLostSampleTime = NaN;
        report.lastLostSampleTime = NaN;
        report.configuredStartTime = NaN;
        report.configuredEndTime = NaN;
        report.configuredDuration = 0;
        report.sampleTimeSpan = 0;
    end

    % Check measurement consistency
    report.healthyDataUnchanged = ...
        all(healthyGPS.valid(:)) && ...
        all(isfinite(healthyGPS.position(:))) && ...
        all(isfinite(healthyGPS.velocity(:)));

    report.faultyDataConsistent = ...
        all(~faultyGPS.valid(lossMask)) && ...
        all(isnan(faultyGPS.position(lossMask, :)), 'all') && ...
        all(isnan(faultyGPS.velocity(lossMask, :)), 'all') && ...
        all(isfinite(faultyGPS.position(~lossMask, :)), 'all') && ...
        all(isfinite(faultyGPS.velocity(~lossMask, :)), 'all');

    % Display analysis report
    fprintf('\n========== GPS SIGNAL LOSS ANALYSIS ==========\n');

    fprintf('Total GPS samples: %d\n', report.totalSamples);
    fprintf('Lost GPS samples: %d\n', report.lostSamples);
    fprintf('Available GPS samples: %d\n', report.availableSamples);
    fprintf('Loss percentage: %.2f %%\n', report.lossPercentage);

    if lostSamples > 0
        fprintf('\nConfigured fault interval: %.2f - %.2f seconds\n', ...
            report.configuredStartTime, report.configuredEndTime);

        fprintf('First lost sample: %.2f seconds\n', ...
            report.firstLostSampleTime);

        fprintf('Last lost sample: %.2f seconds\n', ...
            report.lastLostSampleTime);

        fprintf('Sample-time span: %.2f seconds\n', ...
            report.sampleTimeSpan);
    end

    fprintf('\nHealthy data unchanged: %d\n', ...
        report.healthyDataUnchanged);

    fprintf('Faulty data consistent: %d\n', ...
        report.faultyDataConsistent);

    fprintf('==============================================\n');

end
