function [roiMask, roiImage] = extractROI(enhancedImage)

% ==========================================
% RETINAL REGION EXTRACTION
% ==========================================

% Threshold dark background
roiMask = enhancedImage > 0.05;

% Fill holes
roiMask = imfill(roiMask,'holes');

% Remove small regions
roiMask = bwareaopen(roiMask,5000);

% Keep largest region
roiMask = bwareafilt(roiMask,1);

% Smooth boundary
roiMask = imclose( ...
    roiMask, ...
    strel('disk',10));

% Apply mask
roiImage = enhancedImage;

roiImage(~roiMask) = 0;

end