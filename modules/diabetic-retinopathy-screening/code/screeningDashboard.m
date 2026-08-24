function screeningDashboard(retinalImage, processedImage, lesionMask, grade, riskScore)
% screeningDashboard
% Displays the complete DR screening pipeline in one window

%% Create dashboard

figure('Name','AI Diabetic Retinopathy Screening Dashboard', ...
    'NumberTitle','off', ...
    'Position',[100 100 1200 700]);

%% Original image

subplot(2,2,1);
imshow(retinalImage);
title('1. Original Retinal Image');

%% Preprocessed image

subplot(2,2,2);
imshow(processedImage);
title('2. Preprocessed Image');

%% Lesion detection

subplot(2,2,3);
imshow(retinalImage);
hold on;

redOverlay = cat(3, ...
    ones(size(lesionMask)), ...
    zeros(size(lesionMask)), ...
    zeros(size(lesionMask)));

h = imshow(redOverlay);
set(h, 'AlphaData', 0.35 * lesionMask);

title('3. Detected Possible Lesions');
hold off;

%% Final result

subplot(2,2,4);

axis off;

text(0.05, 0.85, 'DIABETIC RETINOPATHY SCREENING', ...
    'FontSize', 16, 'FontWeight', 'bold');

text(0.05, 0.65, sprintf('DR Grade: %s', grade), ...
    'FontSize', 14);

text(0.05, 0.50, sprintf('Risk Score: %.2f / 100', riskScore), ...
    'FontSize', 14);

%% Recommendation

if grade == "No DR"

    recommendation = 'Low risk - Routine screening';

elseif grade == "Mild DR"

    recommendation = 'Possible mild DR - Follow-up recommended';

elseif grade == "Moderate DR"

    recommendation = 'Moderate risk - Ophthalmic evaluation recommended';

else

    recommendation = 'High risk - Prompt ophthalmic evaluation recommended';

end

text(0.05, 0.30, 'Recommendation:', ...
    'FontSize', 13, 'FontWeight', 'bold');

text(0.05, 0.20, recommendation, ...
    'FontSize', 11);

sgtitle('Explainable AI-Based Diabetic Retinopathy Screening', ...
    'FontSize', 18, 'FontWeight', 'bold');

end