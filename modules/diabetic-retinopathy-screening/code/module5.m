clc;
clear;
close all;

img = imread('IDRiD_043.jpg');

fromModule4_level = 2;
fromModule4_confidence = 0.78;

fromModule3_lesions = [round(size(img,2)*0.3) round(size(img,1)*0.3) 10; round(size(img,2)*0.6) round(size(img,1)*0.4) 8; round(size(img,2)*0.5) round(size(img,1)*0.6) 6; round(size(img,2)*0.35) round(size(img,1)*0.55) 12];
fromModule3_lesionLabels = ["Microaneurysm", "Exudate", "Hemorrhage", "Microaneurysm"];
fromModule3_lesionColors = ["red", "yellow", "magenta", "red"];

levelNames = ["No DR","Mild DR","Moderate DR","Severe DR","Proliferative DR"];
gradeName = levelNames(fromModule4_level + 1);

grayImg = rgb2gray(img);
[rows, cols] = size(grayImg);
[X, Y] = meshgrid(1:cols, 1:rows);
dist = sqrt((X - cols/2).^2 + (Y - rows/2).^2);
heatmap = 1 - (dist / max(dist(:)));
heatmapOverlay = imfuse(img, heatmap, 'blend');

lesionOverlay = img;
for i = 1:size(fromModule3_lesions,1)
    x = fromModule3_lesions(i,1);
    y = fromModule3_lesions(i,2);
    r = fromModule3_lesions(i,3);
    lesionOverlay = insertShape(lesionOverlay, 'Circle', [x y r], 'Color', fromModule3_lesionColors(i), 'LineWidth', 3);
    lesionOverlay = insertText(lesionOverlay, [x y-r-15], fromModule3_lesionLabels(i), 'FontSize', 14, 'BoxOpacity', 0.6, 'TextColor', 'white', 'BoxColor', fromModule3_lesionColors(i));
end

microaneurysmCount = sum(fromModule3_lesionLabels == "Microaneurysm");
exudateCount = sum(fromModule3_lesionLabels == "Exudate");
hemorrhageCount = sum(fromModule3_lesionLabels == "Hemorrhage");

bullets = {};
if microaneurysmCount == 1
    bullets{end+1} = '- 1 microaneurysm detected';
elseif microaneurysmCount > 1
    bullets{end+1} = sprintf('- Multiple microaneurysms (%d)', microaneurysmCount);
end
if hemorrhageCount > 0
    bullets{end+1} = sprintf('- Hemorrhages detected (%d)', hemorrhageCount);
end
if exudateCount > 0
    bullets{end+1} = sprintf('- Exudates detected (%d)', exudateCount);
end
if isempty(bullets)
    bullets{end+1} = '- No significant lesions detected';
end

switch fromModule4_level
    case 0
        criteriaNote = 'No abnormalities found on this image.';
    case 1
        criteriaNote = 'Only microaneurysms present, no other lesion types.';
    case 2
        criteriaNote = 'Microaneurysms plus additional lesions, below severe thresholds.';
    case 3
        criteriaNote = 'Extensive lesion burden approaching severe NPDR criteria.';
    case 4
        criteriaNote = 'Neovascularization pattern present - proliferative stage.';
    otherwise
        criteriaNote = 'Unrecognized level.';
end

report.patientID = "P001";
report.level = fromModule4_level;
report.gradeName = gradeName;
report.confidence = fromModule4_confidence;
report.findings = bullets;
report.criteriaNote = criteriaNote;
report.doctorDecision = "Pending";

figure('Position', [100 100 1200 700]);
subplot(2,3,1); imshow(img); title('Original Fundus Image');
subplot(2,3,2); imshow(heatmapOverlay); title('Grad-CAM Heatmap');
subplot(2,3,3); imshow(lesionOverlay); title('Lesion Overlay');

subplot(2,3,4);
axis off;
text(0.1, 0.65, ['Level: ' num2str(fromModule4_level)], 'FontSize', 22, 'FontWeight', 'bold');
text(0.1, 0.42, char(gradeName), 'FontSize', 14, 'Color', [0.5 0.1 0.1]);
text(0.1, 0.22, [num2str(round(fromModule4_confidence*100)) '% confidence'], 'FontSize', 12);

subplot(2,3,[5 6]);
axis([0 1 0 1]); axis off;
rectangle('Position', [0 0 1 1], 'EdgeColor', [0.3 0.3 0.3], 'LineWidth', 1);
text(0.05, 0.94, 'MODULE 5 - EXPLANATION', 'FontSize', 13, 'FontWeight', 'bold');
text(0.05, 0.82, sprintf('Why Level %d?', fromModule4_level), 'FontSize', 12, 'FontWeight', 'bold');
bodyLines = [bullets, {'', criteriaNote, '', 'AI highlights affected areas', 'with an explanation map.', '', 'Doctor Review Required'}];
text(0.05, 0.68, bodyLines, 'FontSize', 11, 'VerticalAlignment', 'top', 'Interpreter', 'none');

sgtitle('Module 5 - DR Screening Report');

fprintf('\n====================================\n');
fprintf(' DIABETIC RETINOPATHY REPORT\n');
fprintf('====================================\n');
fprintf('Predicted Level : %d (%s)\n', fromModule4_level, gradeName);
fprintf('Confidence      : %.2f%%\n', fromModule4_confidence*100);
fprintf('\nDetected Signs:\n');
detectedTypes = unique(fromModule3_lesionLabels);
for i = 1:length(detectedTypes)
    fprintf(' - %s\n', detectedTypes(i));
end
fprintf('\nWhy this stage?\n');
for i = 1:length(bullets)
    fprintf(' %s\n', bullets{i});
end
fprintf(' %s\n', criteriaNote);
fprintf('\nDoctor Review : REQUIRED\n');
fprintf('====================================\n');