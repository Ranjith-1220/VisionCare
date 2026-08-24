clc;
clear;
close all;

% ============================================================
% VISIONCARE - MODULE 1
% FUNDUS IMAGE QUALITY CHECK
% ============================================================

fprintf('\n');
fprintf('====================================================\n');
fprintf('          VISIONCARE - MODULE 1\n');
fprintf('          FUNDUS IMAGE QUALITY CHECK\n');
fprintf('====================================================\n');

% ------------------------------------------------------------
% STEP 1: SELECT FUNDUS IMAGE
% ------------------------------------------------------------

[file, path] = uigetfile( ...
    {'*.jpg;*.jpeg;*.png', 'Fundus Images'}, ...
    'Select a Fundus Image');

if isequal(file, 0)
    fprintf('\nNo image selected.\n');
    return;
end

% Read image
img = imread(fullfile(path, file));

fprintf('\nImage selected: %s\n', file);

% ------------------------------------------------------------
% STEP 2: DISPLAY ORIGINAL IMAGE
% ------------------------------------------------------------

figure('Name','Module 1 - Original Fundus Image');

imshow(img);
title('Original Fundus Image');

% ------------------------------------------------------------
% STEP 3: CHECK IMAGE QUALITY
% ------------------------------------------------------------

[blurScore, blurStatus] = checkBlur(img);

[fovScore, fovStatus] = checkFieldOfView(img);

[illuminationScore, illuminationStatus] = ...
    checkIllumination(img);

% ------------------------------------------------------------
% STEP 4: DISPLAY QUALITY RESULTS
% ------------------------------------------------------------

fprintf('\n');
fprintf('================ QUALITY RESULTS ================\n');

fprintf('Blur Score          : %.2f\n', blurScore);
fprintf('Blur Status         : %s\n', blurStatus);

fprintf('Field of View Score : %.2f\n', fovScore);
fprintf('Field of View       : %s\n', fovStatus);

fprintf('Illumination Score  : %.2f\n', illuminationScore);
fprintf('Illumination        : %s\n', illuminationStatus);

% ------------------------------------------------------------
% STEP 5: INITIAL QUALITY DECISION
% ------------------------------------------------------------

[decision, reason] = qualityDecision( ...
    blurScore, ...
    fovScore, ...
    illuminationScore, ...
    blurStatus, ...
    fovStatus, ...
    illuminationStatus);

fprintf('\n');
fprintf('====================================================\n');
fprintf('              FINAL QUALITY DECISION\n');
fprintf('====================================================\n');

fprintf('Overall Status : %s\n', decision);
fprintf('Reason         : %s\n', reason);

% ============================================================
% CASE 1: GOOD IMAGE
% ============================================================

if strcmp(decision, 'GOOD')

    fprintf('\n');
    fprintf('====================================================\n');
    fprintf('             IMAGE QUALITY PASSED\n');
    fprintf('====================================================\n');

    fprintf('Image is clear and suitable for analysis.\n');
    fprintf('Image is ready for Module 2.\n');

    finalImage = img;

% ============================================================
% CASE 2: BORDERLINE IMAGE → ENHANCE
% ============================================================

elseif strcmp(decision, 'ENHANCE')

    fprintf('\n');
    fprintf('====================================================\n');
    fprintf('             IMAGE NEEDS ENHANCEMENT\n');
    fprintf('====================================================\n');

    fprintf('Reason: %s\n', reason);
    fprintf('Applying image enhancement...\n');

    % --------------------------------------------------------
    % USE enhanceImage.m
    % --------------------------------------------------------

    enhancedImg = enhanceImage(img);

    % --------------------------------------------------------
    % DISPLAY ENHANCED IMAGE
    % --------------------------------------------------------

    figure('Name','Module 1 - Enhanced Fundus Image');

    imshow(enhancedImg);
    title('Enhanced Fundus Image');

    % --------------------------------------------------------
    % CHECK QUALITY AGAIN
    % --------------------------------------------------------

    [blurScore2, blurStatus2] = checkBlur(enhancedImg);

    [fovScore2, fovStatus2] = checkFieldOfView(enhancedImg);

    [illuminationScore2, illuminationStatus2] = ...
        checkIllumination(enhancedImg);

    % --------------------------------------------------------
    % DISPLAY AFTER ENHANCEMENT
    % --------------------------------------------------------

    fprintf('\n');
    fprintf('=============== AFTER ENHANCEMENT ===============\n');

    fprintf('Blur Score          : %.2f\n', blurScore2);
    fprintf('Blur Status         : %s\n', blurStatus2);

    fprintf('Field of View Score : %.2f\n', fovScore2);
    fprintf('Field of View       : %s\n', fovStatus2);

    fprintf('Illumination Score  : %.2f\n', illuminationScore2);
    fprintf('Illumination        : %s\n', illuminationStatus2);

    % --------------------------------------------------------
    % FINAL DECISION AFTER ENHANCEMENT
    % --------------------------------------------------------

    if blurScore2 >= 80 && ...
       fovScore2 >= 60 && ...
       illuminationScore2 >= 55

        fprintf('\n');
        fprintf('====================================================\n');
        fprintf('       FINAL DECISION AFTER ENHANCEMENT: GOOD\n');
        fprintf('====================================================\n');

        fprintf('Image quality passed after enhancement.\n');
        fprintf('Image is ready for Module 2.\n');

        finalImage = enhancedImg;

    else

        fprintf('\n');
        fprintf('====================================================\n');
        fprintf('       FINAL DECISION AFTER ENHANCEMENT: REJECT\n');
        fprintf('====================================================\n');

        fprintf('Image still fails quality requirements.\n');

        % Give specific reason
        if blurScore2 < 80

            fprintf('Reason: Image is still not sufficiently sharp.\n');

        elseif fovScore2 < 60

            fprintf('Reason: Field of view is insufficient.\n');

        elseif illuminationScore2 < 55

            fprintf('Reason: Illumination is still insufficient.\n');

        end

        fprintf('Please recapture the fundus image.\n');

        return;

    end

% ============================================================
% CASE 3: REJECT IMAGE
% ============================================================

else

    fprintf('\n');
    fprintf('====================================================\n');
    fprintf('                 IMAGE REJECTED\n');
    fprintf('====================================================\n');

    fprintf('Reason: %s\n', reason);
    fprintf('Please recapture the fundus image.\n');

    return;

end

% ============================================================
% MODULE 1 OUTPUT
% ============================================================

fprintf('\n');
fprintf('====================================================\n');
fprintf('              MODULE 1 COMPLETED\n');
fprintf('====================================================\n');

fprintf('Output image is ready for Module 2.\n');

% Store final output
module1_output = finalImage;

fprintf('\n');
fprintf('Variable created: module1_output\n');
fprintf('This image will be the input for Module 2.\n');

% ------------------------------------------------------------
% DISPLAY FINAL OUTPUT
% ------------------------------------------------------------

figure('Name','Module 1 - Final Output');

imshow(module1_output);
title('Module 1 Output - Ready for Module 2');

fprintf('\n');
fprintf('>>> MODULE 1 SUCCESS <<<\n');