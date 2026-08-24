function saveResult(imageName, grade, riskScore)
% saveResult
% Saves the DR screening result to a CSV file

%% Define results folder

codeFolder = fileparts(mfilename('fullpath'));
projectFolder = fileparts(codeFolder);

resultsFolder = fullfile(projectFolder, 'results');

%% Create results folder if it does not exist

if ~isfolder(resultsFolder)
    mkdir(resultsFolder);
end

%% Create result table

resultTable = table( ...
    string(imageName), ...
    string(grade), ...
    riskScore, ...
    'VariableNames', {'ImageName', 'DRGrade', 'RiskScore'});

%% Define CSV file

csvFile = fullfile(resultsFolder, 'screening_results.csv');

%% Save result

if isfile(csvFile)
    writetable(resultTable, csvFile, 'WriteMode', 'append');
else
    writetable(resultTable, csvFile);
end

fprintf('\nScreening result saved successfully.\n');
fprintf('Results file: %s\n', csvFile);

end