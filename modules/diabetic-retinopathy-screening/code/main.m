clc;
clear;
close all;

%% =========================================
% MODULE 3 - DIABETIC RETINOPATHY
% LESION DETECTION
% ==========================================

disp('========================================');

disp('     MODULE 3 - LESION DETECTION');
disp('========================================');


%% =========================================
% STEP 1 - SELECT FUNDUS IMAGE
% ==========================================

[file, path] = uigetfile( ...
    {'*.jpg;*.jpeg;*.png', 'Fundus Images'}, ...
    'Select Fundus Image');

if isequal(file, 0)

    disp('No image selected.');
    return;

end


%% =========================================
% STEP 2 - READ FUNDUS IMAGE
% ==========================================

imagePath = fullfile(path, file);

img = imread(imagePath);

disp('Image loaded successfully.');

fprintf('Image height : %d pixels\n', size(img,1));
fprintf('Image width  : %d pixels\n', size(img,2));


if ndims(img) == 3

    disp('Image type   : RGB color image');

else

    disp('Image type   : Grayscale image');

end


%% =========================================
% STEP 3 - PREPROCESSING
% ==========================================

disp(' ');
disp('Starting preprocessing...');

[greenChannel, enhancedImage] = ...
    preprocessImage(img);

disp('Preprocessing completed successfully.');


%% =========================================
% STEP 4 - RETINAL ROI EXTRACTION
% ==========================================

disp(' ');

disp('Extracting retinal region...');

[roiMask, roiImage] = ...
    extractROI(enhancedImage);

disp('Retinal ROI extraction completed successfully.');


%% =========================================
% STEP 5 - MICROANEURYSM DETECTION
% ==========================================

disp(' ');

disp('Detecting microaneurysm candidates...');

[microMask, vesselMask, candidateMask] = ...
    detectMicroaneurysms(roiImage);

disp('Microaneurysm detection completed successfully.');


%% =========================================
% STEP 6 - COUNT MICROANEURYSMS
% ==========================================

microCount = countLesions(microMask);

fprintf('\n');

fprintf('Microaneurysm candidates detected: %d\n', ...
    microCount);


%% =========================================
% STEP 7 - HEMORRHAGE DETECTION
% ==========================================

disp(' ');

disp('Detecting hemorrhage candidates...');

hemorrhageMask = ...
    detectHemorrhages(roiImage);

disp('Hemorrhage detection completed successfully.');


%% =========================================
% STEP 8 - COUNT HEMORRHAGES
% ==========================================

hemorrhageCount = ...
    countHemorrhages(hemorrhageMask);

fprintf('\n');

fprintf('Hemorrhage candidates detected: %d\n', ...
    hemorrhageCount);


%% =========================================
% STEP 9 - HARD EXUDATE DETECTION
% ==========================================

disp(' ');

disp('Detecting hard exudate candidates...');

exudateMask = ...
    detectHardExudates(roiImage);

disp('Hard exudate detection completed successfully.');


%% =========================================
% STEP 10 - COUNT HARD EXUDATES
% ==========================================

exudateCount = ...
    countLesions(exudateMask);

fprintf('\n');

fprintf('Hard exudate candidates detected: %d\n', ...
    exudateCount);


%% =========================================
% FIGURE 1 - PREPROCESSING
% ==========================================

figure('Name','Preprocessing Results');

subplot(2,2,1);

imshow(img);

title('Original Fundus Image');


subplot(2,2,2);

imshow(greenChannel);

title('Green Channel');


subplot(2,2,3);

imshow(enhancedImage);

title('Enhanced Image');


subplot(2,2,4);

imshow(roiImage);

title('Retinal ROI');


%% =========================================
% FIGURE 2 - BLOOD VESSEL DETECTION
% ==========================================

figure('Name','Blood Vessel Detection');

subplot(1,2,1);

imshow(roiImage);

title('Retinal ROI');


subplot(1,2,2);

imshow(vesselMask);

title('Detected Blood Vessels');


%% =========================================
% FIGURE 3 - MICROANEURYSM DETECTION
% ==========================================

figure('Name','Microaneurysm Detection');

subplot(1,2,1);

imshow(candidateMask);

title('Dark Lesion Candidates');


subplot(1,2,2);

imshow(microMask);

title('Filtered Microaneurysms');


%% =========================================
% FIGURE 4 - MICROANEURYSM LOCALIZATION
% ==========================================

figure('Name','Microaneurysm Localization');

imshow(roiImage);

hold on;

[yMA, xMA] = find(microMask);

plot(xMA, yMA, ...
    'r.', ...
    'MarkerSize', 10);

title('Detected Microaneurysm Candidates');

hold off;


%% =========================================
% FIGURE 5 - HEMORRHAGE DETECTION
% ==========================================

figure('Name','Hemorrhage Detection');

subplot(1,2,1);

imshow(roiImage);

title('Retinal ROI');


subplot(1,2,2);

imshow(hemorrhageMask);

title('Detected Hemorrhages');


%% =========================================
% FIGURE 6 - HEMORRHAGE LOCALIZATION
% ==========================================

figure('Name','Hemorrhage Localization');

imshow(roiImage);

hold on;

[yHE, xHE] = find(hemorrhageMask);

plot(xHE, yHE, ...
    'r.', ...
    'MarkerSize', 8);

title('Detected Hemorrhage Candidates');

hold off;


%% =========================================
% FIGURE 7 - HARD EXUDATE DETECTION
% ==========================================

figure('Name','Hard Exudate Detection');

subplot(1,2,1);

imshow(roiImage);

title('Retinal ROI');


subplot(1,2,2);

imshow(exudateMask);

title('Detected Hard Exudates');


%% =========================================
% FIGURE 8 - HARD EXUDATE LOCALIZATION
% ==========================================

figure('Name','Hard Exudate Localization');

imshow(roiImage);

hold on;

[yEX, xEX] = find(exudateMask);

plot(xEX, yEX, ...
    'r.', ...
    'MarkerSize', 8);

title('Detected Hard Exudate Candidates');

hold off;


%% =========================================
% STEP 11 - MICROANEURYSM GROUND TRUTH
% ==========================================

disp(' ');

disp('Select the IDRiD Microaneurysm Ground Truth.');

[maFile, maPath] = uigetfile( ...
    {'*.tif;*.tiff', 'Ground Truth Mask'}, ...
    'Select Microaneurysm Ground Truth');


if isequal(maFile, 0)

    disp('Microaneurysm ground truth not selected.');

else

    microGroundTruthPath = ...
        fullfile(maPath, maFile);


    %% =====================================
    % MICROANEURYSM EVALUATION
    % ======================================

    disp(' ');

    disp('Evaluating microaneurysm detection...');

    maResults = ...
        evaluateMicroaneurysms( ...
        microMask, ...
        microGroundTruthPath);

    disp('Microaneurysm evaluation completed successfully.');


    %% DISPLAY MICROANEURYSM RESULTS

    disp(' ');

    disp('========================================');

    disp('     MICROANEURYSM EVALUATION');

    disp('========================================');


    fprintf('Ground Truth         : %s\n', ...
        maFile);


    fprintf('\n');


    fprintf('Detected Candidates  : %d\n', ...
        maResults.predictedCount);


    fprintf('Ground Truth Lesions : %d\n', ...
        maResults.groundTruthCount);


    fprintf('\n');


    fprintf('True Positives       : %d\n', ...
        maResults.truePositive);


    fprintf('False Positives      : %d\n', ...
        maResults.falsePositive);


    fprintf('False Negatives      : %d\n', ...
        maResults.falseNegative);


    fprintf('\n');


    fprintf('Precision            : %.2f %%\n', ...
        maResults.precision * 100);


    fprintf('Recall               : %.2f %%\n', ...
        maResults.recall * 100);


    fprintf('F1 Score             : %.2f %%\n', ...
        maResults.f1Score * 100);


    fprintf('Dice Score           : %.2f %%\n', ...
        maResults.diceScore * 100);


    fprintf('IoU                  : %.2f %%\n', ...
        maResults.iouScore * 100);


    disp('========================================');


    %% MICROANEURYSM COMPARISON

    figure('Name','Microaneurysm Ground Truth Comparison');


    subplot(1,3,1);

    imshow(microMask);

    title('Our Prediction');


    subplot(1,3,2);

    imshow(maResults.groundTruth);

    title('IDRiD Ground Truth');


    subplot(1,3,3);

    imshow(maResults.comparison);

    title('Prediction vs Ground Truth');

end


%% =========================================
% STEP 12 - HEMORRHAGE GROUND TRUTH
% ==========================================

disp(' ');

disp('Select the IDRiD Hemorrhage Ground Truth.');

[heFile, hePath] = uigetfile( ...
    {'*.tif;*.tiff', 'Ground Truth Mask'}, ...
    'Select Hemorrhage Ground Truth');


if isequal(heFile, 0)

    disp('Hemorrhage ground truth not selected.');

else

    hemorrhageGroundTruthPath = ...
        fullfile(hePath, heFile);


    %% =====================================
    % HEMORRHAGE EVALUATION
    % ======================================

    disp(' ');

    disp('Evaluating hemorrhage detection...');

    heResults = ...
        evaluateHemorrhages( ...
        hemorrhageMask, ...
        hemorrhageGroundTruthPath);

    disp('Hemorrhage evaluation completed successfully.');


    %% DISPLAY HEMORRHAGE RESULTS

    disp(' ');

    disp('========================================');

    disp('       HEMORRHAGE EVALUATION');

    disp('========================================');


    fprintf('Ground Truth         : %s\n', ...
        heFile);


    fprintf('\n');


    fprintf('Detected Candidates  : %d\n', ...
        heResults.predictedCount);


    fprintf('Ground Truth Lesions : %d\n', ...
        heResults.groundTruthCount);


    fprintf('\n');


    fprintf('True Positives       : %d\n', ...
        heResults.truePositive);


    fprintf('False Positives      : %d\n', ...
        heResults.falsePositive);


    fprintf('False Negatives      : %d\n', ...
        heResults.falseNegative);


    fprintf('\n');


    fprintf('Precision            : %.2f %%\n', ...
        heResults.precision * 100);


    fprintf('Recall               : %.2f %%\n', ...
        heResults.recall * 100);


    fprintf('F1 Score             : %.2f %%\n', ...
        heResults.f1Score * 100);


    fprintf('Dice Score           : %.2f %%\n', ...
        heResults.diceScore * 100);


    fprintf('IoU                  : %.2f %%\n', ...
        heResults.iouScore * 100);


    disp('========================================');


    %% HEMORRHAGE COMPARISON

    figure('Name','Hemorrhage Ground Truth Comparison');


    subplot(1,3,1);

    imshow(hemorrhageMask);

    title('Our Prediction');


    subplot(1,3,2);

    imshow(heResults.groundTruth);

    title('IDRiD Ground Truth');


    subplot(1,3,3);

    imshow(heResults.comparison);

    title('Prediction vs Ground Truth');

end


%% =========================================
% STEP 13 - HARD EXUDATE GROUND TRUTH
% ==========================================

disp(' ');

disp('Select the IDRiD Hard Exudate Ground Truth.');

[exFile, exPath] = uigetfile( ...
    {'*.tif;*.tiff', 'Ground Truth Mask'}, ...
    'Select Hard Exudate Ground Truth');


if isequal(exFile, 0)

    disp('Hard exudate ground truth not selected.');

else

    exudateGroundTruthPath = ...
        fullfile(exPath, exFile);


    %% =====================================
    % HARD EXUDATE EVALUATION
    % ======================================

    disp(' ');

    disp('Evaluating hard exudate detection...');

    exResults = ...
        evaluateHardExudates( ...
        exudateMask, ...
        exudateGroundTruthPath);

    disp('Hard exudate evaluation completed successfully.');


    %% DISPLAY HARD EXUDATE RESULTS

    disp(' ');

    disp('========================================');

    disp('     HARD EXUDATE EVALUATION');

    disp('========================================');


    fprintf('Ground Truth         : %s\n', ...
        exFile);


    fprintf('\n');


    fprintf('Detected Candidates  : %d\n', ...
        exResults.predictedCount);


    fprintf('Ground Truth Lesions : %d\n', ...
        exResults.groundTruthCount);


    fprintf('\n');


    fprintf('True Positives       : %d\n', ...
        exResults.truePositive);


    fprintf('False Positives      : %d\n', ...
        exResults.falsePositive);


    fprintf('False Negatives      : %d\n', ...
        exResults.falseNegative);


    fprintf('\n');


    fprintf('Precision            : %.2f %%\n', ...
        exResults.precision * 100);


    fprintf('Recall               : %.2f %%\n', ...
        exResults.recall * 100);


    fprintf('F1 Score             : %.2f %%\n', ...
        exResults.f1Score * 100);


    fprintf('Dice Score           : %.2f %%\n', ...
        exResults.diceScore * 100);


    fprintf('IoU                  : %.2f %%\n', ...
        exResults.iouScore * 100);


    disp('========================================');


    %% HARD EXUDATE COMPARISON

    figure('Name','Hard Exudate Ground Truth Comparison');


    subplot(1,3,1);

    imshow(exudateMask);

    title('Our Prediction');


    subplot(1,3,2);

    imshow(exResults.groundTruth);

    title('IDRiD Ground Truth');


    subplot(1,3,3);

    imshow(exResults.comparison);

    title('Prediction vs Ground Truth');

end


%% =========================================
% FINAL MODULE 3 RESULT
% ==========================================

disp(' ');

disp('========================================');

disp('           MODULE 3 RESULT');

disp('========================================');


fprintf('Image                   : %s\n', ...
    file);


fprintf('Image size              : %d x %d\n', ...
    size(img,1), ...
    size(img,2));


fprintf('Microaneurysm candidates: %d\n', ...
    microCount);


fprintf('Hemorrhage candidates   : %d\n', ...
    hemorrhageCount);


fprintf('Hard Exudate candidates : %d\n', ...
    exudateCount);


disp(' ');


disp('Soft Exudate            : Not implemented');

disp('Neovascularization      : Not implemented');


disp('========================================');

disp('Module 3 processing completed.');