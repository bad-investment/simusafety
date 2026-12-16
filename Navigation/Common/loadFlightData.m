
function flightData = loadFlightData()
%LOADFLIGHTDATA Load reference flight dynamics data.
%
% Output:
%   flightData - Structure containing FlightTrueStates.
%
% The data file is located relative to the Navigation folder.

    % Locate the current script directory
    currentFolder = fileparts(mfilename('fullpath'));

    % Locate the Navigation directory
    navigationFolder = fileparts(currentFolder);

    % Build the data file path
    dataFile = fullfile(navigationFolder, ...
        'Data', 'Flight_Dynamics', ...
        'Flight_Dynamics_Delivery.mat');

    % Check that the file exists
    if ~isfile(dataFile)
        error('loadFlightData:FileNotFound', ...
            'Flight Dynamics data file was not found: %s', dataFile);
    end

    % Load the required variable
    loadedData = load(dataFile, 'FlightTrueStates');

    % Check that the expected variable exists
    if ~isfield(loadedData, 'FlightTrueStates')
        error('loadFlightData:MissingVariable', ...
            'FlightTrueStates was not found in the MAT-file.');
    end

    % Return the flight data structure
    flightData = loadedData.FlightTrueStates;

    % Confirm successful loading
    fprintf('Flight Dynamics data loaded successfully.\n');
    fprintf('Number of samples: %d\n', ...
        size(flightData.Time, 1));

end
