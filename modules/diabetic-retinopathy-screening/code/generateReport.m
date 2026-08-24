function generateReport(retinalImage, lesionMask, grade, riskScore)
% generateReport
% Generates an explainable diabetic retinopathy screening result

%% Create figure

figure('Name','Explainable DR Screening Result');

%% Display original retinal image

imshow(retinalImage);
hold on;

%% Create lesion overlay

redOverlay = cat(3, ones(size(lesionMask)), ...
    zeros(size(lesionMask)), ...
    zeros(size(lesionMask)));

h = imshow(redOverlay);

set(h, 'AlphaData', 0.35 * lesionMask);

%% Title

title(sprintf('DR Grade: %s | Risk Score: %.2f/100', ...
    grade, riskScore));

hold off;

%% Print screening recommendation

fprintf('\n====================================\n');
fprintf('   EXPLAINABLE DR SCREENING RESULT\n');
fprintf('====================================\n');

fprintf('DR Grade   : %s\n', grade);
fprintf('Risk Score : %.2f / 100\n', riskScore);

if grade == "No DR"
    fprintf('Recommendation: Low risk - routine screening.\n');

elseif grade == "Mild DR"
    fprintf('Recommendation: Possible mild DR - follow-up screening recommended.\n');

elseif grade == "Moderate DR"
    fprintf('Recommendation: Moderate risk - ophthalmic evaluation recommended.\n');

else
    fprintf('Recommendation: High risk - prompt ophthalmic evaluation recommended.\n');
end

fprintf('====================================\n');

end