function [fovScore, status] = checkFieldOfView(img)

% Convert to grayscale
if size(img,3) == 3
    grayImg = rgb2gray(img);
else
    grayImg = img;
end

grayImg = im2double(grayImg);

% Detect fundus region
mask = grayImg > 0.08;

% Remove small objects
mask = bwareaopen(mask, 500);

% Find connected components
CC = bwconncomp(mask);

if CC.NumObjects == 0
    fovScore = 0;
    status = 'FAIL';
    return;
end

areas = cellfun(@numel, CC.PixelIdxList);
[largestArea, index] = max(areas);

% Coverage
totalArea = numel(mask);
coverage = largestArea / totalArea;

% Bounding box
stats = regionprops(CC, 'BoundingBox');
box = stats(index).BoundingBox;

width = box(3);
height = box(4);

% Center
centerX = box(1) + width/2;
centerY = box(2) + height/2;

imageWidth = size(img,2);
imageHeight = size(img,1);

% Distance from image center
centerDistance = sqrt( ...
    ((centerX - imageWidth/2) / imageWidth)^2 + ...
    ((centerY - imageHeight/2) / imageHeight)^2 );

% Coverage score
coverageScore = min(coverage / 0.45, 1) * 100;

% Center score
centerScore = max(0, 1 - centerDistance * 3) * 100;

% Final score
fovScore = 0.7 * coverageScore + 0.3 * centerScore;

% Decision
if fovScore >= 60
    status = 'PASS';
elseif fovScore >= 40
    status = 'BORDERLINE';
else
    status = 'FAIL';
end

end