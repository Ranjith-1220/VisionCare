function [illuminationScore, status] = checkIllumination(img)

% Convert to grayscale
if size(img,3) == 3
    grayImg = rgb2gray(img);
else
    grayImg = img;
end

grayImg = im2double(grayImg);

% Average brightness
meanBrightness = mean(grayImg(:));

% Brightness variation
brightnessStd = std(grayImg(:));

% Ideal brightness
idealBrightness = 0.50;

% Brightness score
brightnessScore = 1 - ...
    abs(meanBrightness - idealBrightness) / idealBrightness;

brightnessScore = max(0, min(1, brightnessScore));

% Uniformity
uniformityScore = 1 - min(brightnessStd / 0.35, 1);

% Final score
illuminationScore = ...
    (0.7 * brightnessScore + ...
    0.3 * uniformityScore) * 100;

% Decision
if illuminationScore >= 60
    status = 'PASS';
elseif illuminationScore >= 40
    status = 'BORDERLINE';
else
    status = 'FAIL';
end

end