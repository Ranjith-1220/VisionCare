%% Diabetic Retinopathy Screening Prototype
% File: main.m
% Purpose: Load retinal image and perform preprocessing

clc;
clear;
close all;

%% 1. Define project paths

% Get the folder where main.m is located
codeFolder = fileparts(mfilename('fullpath'));

% Go one level up to the project folder
projectFolder = fileparts(codeFolder);

% Define image folder
dataFolder = fullfile(projectFolder, 'data', 'IDRiD', 'Images');

%% 2. Check whether image folder exists

if ~isfolder(dataFolder)
    error('Image folder not found: %s', dataFolder);
end

%% 3. Find retinal images

imageFiles = [
    dir(fullfile(dataFolder, '*.jpg'));
    dir(fullfile(dataFolder, '*.JPG'));
    dir(fullfile(dataFolder, '*.jpeg'));
    dir(fullfile(dataFolder, '*.JPEG'));
    dir(fullfile(dataFolder, '*.png'));
    dir(fullfile(dataFolder, '*.PNG'))
    ];

if isempty(imageFiles)
    error('No retinal images found in: %s', dataFolder);
end

%% 4. Select the first retinal image

imagePath = fullfile(dataFolder, imageFiles(1).name);

fprintf('Image selected: %s\n', imageFiles(1).name);

%% 5. Load the retinal image

retinalImage = imread(imagePath);

fprintf('Original image loaded successfully.\n');
fprintf('Original image size: %d x %d\n', ...
    size(retinalImage,1), size(retinalImage,2));

%% 6. Display original image

figure('Name','Original Retinal Image');

imshow(retinalImage);

title('Original Retinal Image');

%% 7. Preprocess the retinal image

processedImage = preprocessImage(retinalImage);

fprintf('Processed image size: %d x %d\n', ...
    size(processedImage,1), size(processedImage,2));

%% 8. Display preprocessed image

figure('Name','Preprocessed Retinal Image');

imshow(processedImage);

title('Preprocessed Retinal Image');

fprintf('\nSecond step completed successfully.\n');

%% 9. Detect possible retinal lesions

lesionMask = detectLesions(processedImage);

fprintf('Third step completed successfully.\n');

%% 10. Grade diabetic retinopathy severity

[grade, riskScore] = gradeDR(lesionMask);

fprintf('\nFourth step completed successfully.\n');

%% 11. Generate explainable screening result

generateReport(retinalImage, lesionMask, grade, riskScore);

fprintf('Fifth step completed successfully.\n');

%% 12. Save screening result

saveResult(imageFiles(1).name, grade, riskScore);

fprintf('Sixth step completed successfully.\n');

%% 13. Display complete screening dashboard

screeningDashboard( ...
    retinalImage, ...
    processedImage, ...
    lesionMask, ...
    grade, ...
    riskScore);

fprintf('Screening dashboard generated successfully.\n');