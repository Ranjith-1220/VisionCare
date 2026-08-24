function [grade, riskScore] = gradeDR(lesionMask)
% gradeDR
% Prototype diabetic retinopathy severity grading

%% Calculate percentage of detected lesion pixels

lesionPixels = nnz(lesionMask);
totalPixels = numel(lesionMask);

lesionPercentage = (lesionPixels / totalPixels) * 100;

%% Calculate prototype risk score

riskScore = min(100, lesionPercentage * 10);

%% Assign severity grade

if riskScore < 10
    grade = "No DR";
elseif riskScore < 30
    grade = "Mild DR";
elseif riskScore < 60
    grade = "Moderate DR";
else
    grade = "Severe DR";
end

%% Display result

fprintf('\n--- Diabetic Retinopathy Screening Result ---\n');
fprintf('Lesion percentage: %.2f%%\n', lesionPercentage);
fprintf('Risk score: %.2f / 100\n', riskScore);
fprintf('Severity: %s\n', grade);

end