
function plotGPSSignalLoss(healthyGPS, faultyGPS)
%PLOTGPSSIGNALLOSS Visualize healthy and faulty GPS position.
%
% Inputs:
%   healthyGPS - Original healthy GPS measurements.
%   faultyGPS  - GPS measurements after signal-loss injection.

    % Validate input structures
    requiredFields = {'time', 'position', 'valid'};

    if ~isstruct(healthyGPS) || ~isscalar(healthyGPS) || ...
            ~isstruct(faultyGPS) || ~isscalar(faultyGPS)

        error('plotGPSSignalLoss:InvalidInput', ...
            'Inputs must be scalar structures.');
    end

    for i = 1:numel(requiredFields)
        if ~isfield(healthyGPS, requiredFields{i}) || ...
                ~isfield(faultyGPS, requiredFields{i})

            error('plotGPSSignalLoss:MissingField', ...
                'Missing required GPS field.');
        end
    end

    % Validate data dimensions and timestamps
    gpsTime = healthyGPS.time(:);
    numSamples = numel(gpsTime);

    if ~isequal(gpsTime, faultyGPS.time(:)) || ...
            ~isequal(size(healthyGPS.position), [numSamples, 3]) || ...
            ~isequal(size(faultyGPS.position), [numSamples, 3]) || ...
            numel(faultyGPS.valid) ~= numSamples

        error('plotGPSSignalLoss:InvalidDimensions', ...
            'GPS data must have matching timestamps and N x 3 positions.');
    end

    % Identify lost GPS samples
    lossMask = ~faultyGPS.valid(:);

    % Create figure
    figure('Name', 'GPS Signal Loss Analysis', ...
        'NumberTitle', 'off');

    % Create three vertically stacked plots
    tiledlayout(3, 1, 'TileSpacing', 'compact');

    for component = 1:3

        nexttile;

        % Plot healthy GPS
        plot(gpsTime, healthyGPS.position(:, component), ...
            'b-', 'LineWidth', 1.5);

        hold on;

        % Plot faulty GPS
        plot(gpsTime, faultyGPS.position(:, component), ...
            'r--', 'LineWidth', 1.5);

        % Mark fault interval
        if any(lossMask)
            xline(faultyGPS.fault.startTime, ...
                'k--', 'Fault Start', 'LineWidth', 1.2);

            xline(faultyGPS.fault.endTime, ...
                'k--', 'Fault End', 'LineWidth', 1.2);
        end

        % Format plot
        ylabel(sprintf('Component %d (m)', component));

        title(sprintf('GPS Position Component %d', component));

        grid on;

        if component == 1
            legend('Healthy GPS', 'Faulty GPS', ...
                'Location', 'best');
        end

        hold off;

    end

    xlabel('Time (seconds)');

    sgtitle('Healthy vs Faulty GPS Position');

end
