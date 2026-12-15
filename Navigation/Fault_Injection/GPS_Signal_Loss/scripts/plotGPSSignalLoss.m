
function plotGPSSignalLoss(healthyGPS, faultyGPS)
%PLOTGPSSIGNALLOSS Visualize healthy and faulty GPS position.
%
% Inputs:
%   healthyGPS - Original healthy GPS measurements.
%   faultyGPS  - GPS measurements after signal-loss injection.

    % Validate required fields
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

    if ~isequal(healthyGPS.time, faultyGPS.time) || ...
            ~isequal(size(healthyGPS.position), size(faultyGPS.position))

        error('plotGPSSignalLoss:DataMismatch', ...
            'Healthy and faulty GPS data must have matching dimensions.');
    end

    gpsTime = healthyGPS.time(:);

    if size(healthyGPS.position, 2) ~= 3 || ...
            numel(gpsTime) ~= size(healthyGPS.position, 1)

        error('plotGPSSignalLoss:InvalidDimensions', ...
            'GPS position must have size N x 3.');
    end

    % Identify lost GPS samples
    lossMask = ~faultyGPS.valid(:);

    % Create figure
    figure('Name', 'GPS Signal Loss Analysis', ...
        'NumberTitle', 'off');

    % Plot first position component
    plot(gpsTime, healthyGPS.position(:, 1), ...
        'b-', 'LineWidth', 1.5);

    hold on;

    plot(gpsTime, faultyGPS.position(:, 1), ...
        'r--', 'LineWidth', 1.5);

    % Mark GPS signal-loss interval
    if any(lossMask)
        xline(faultyGPS.fault.startTime, ...
            'k--', 'Fault Start', 'LineWidth', 1.2);

        xline(faultyGPS.fault.endTime, ...
            'k--', 'Fault End', 'LineWidth', 1.2);
    end

    % Figure formatting
    xlabel('Time (seconds)');
    ylabel('Position Component 1 (m)');

    title('Healthy vs Faulty GPS Position');

    legend('Healthy GPS', 'Faulty GPS', ...
        'Location', 'best');

    grid on;
    hold off;

end
