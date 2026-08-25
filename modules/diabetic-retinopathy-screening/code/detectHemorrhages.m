function hemorrhageMask = detectHemorrhages(roiImage)

% ==========================================
% MODULE 3 - HEMORRHAGE DETECTION
% Optimized for IDRiD fundus images
% ==========================================

%% 1. Resize for faster processing

originalSize = size(roiImage);

scale = 1200 / max(originalSize(1:2));

if scale < 1
    smallImage = imresize(roiImage, scale);
else
    smallImage = roiImage;
end


%% 2. Extract GREEN CHANNEL

% The green channel usually provides strong contrast
% between retinal background and dark lesions.

if ndims(smallImage) == 3
    green = im2double(smallImage(:,:,2));
else
    green = im2double(smallImage);
end


%% 3. CREATE RETINAL MASK

retinaMask = green > 0.03;

retinaMask = imfill(retinaMask,'holes');

retinaMask = bwareafilt(retinaMask,1);


%% 4. CONTRAST ENHANCEMENT

greenEnhanced = adapthisteq( ...
    green, ...
    'ClipLimit',0.01, ...
    'NumTiles',[8 8]);


%% 5. REMOVE LARGE-SCALE ILLUMINATION

background = imopen( ...
    greenEnhanced, ...
    strel('disk',15));

corrected = greenEnhanced - background;

corrected = mat2gray(corrected);

corrected(~retinaMask) = 0;


%% 6. DARK LESION ENHANCEMENT

% Black-hat transformation highlights dark
% objects against a brighter background.

blackHat1 = imbothat( ...
    greenEnhanced, ...
    strel('disk',5));

blackHat2 = imbothat( ...
    greenEnhanced, ...
    strel('disk',9));

blackHat3 = imbothat( ...
    greenEnhanced, ...
    strel('disk',15));


blackHat = max( ...
    max(blackHat1,blackHat2), ...
    blackHat3);


blackHat = mat2gray(blackHat);

blackHat(~retinaMask) = 0;


%% 7. COMBINE FEATURES

response = ...
    0.7 * blackHat + ...
    0.3 * corrected;

response = mat2gray(response);

response(~retinaMask) = 0;


%% 8. USE PERCENTILE THRESHOLD

% Instead of graythresh(), use a percentile.
% This prevents the threshold from becoming
% too restrictive.

retinalPixels = response(retinaMask);

if isempty(retinalPixels)

    hemorrhageMask = ...
        false(originalSize(1),originalSize(2));

    return;

end


threshold = prctile( ...
    retinalPixels, ...
    97);


candidateMask = ...
    response >= threshold;


candidateMask(~retinaMask) = 0;


%% 9. MORPHOLOGICAL CLEANING

candidateMask = imclose( ...
    candidateMask, ...
    strel('disk',2));

candidateMask = imopen( ...
    candidateMask, ...
    strel('disk',1));


%% 10. REMOVE VERY SMALL NOISE

candidateMask = bwareaopen( ...
    candidateMask, ...
    10);


%% 11. CONNECTED COMPONENT ANALYSIS

CC = bwconncomp(candidateMask);

stats = regionprops( ...
    CC, ...
    'Area', ...
    'Eccentricity', ...
    'Solidity', ...
    'Extent');


%% 12. FILTER LESION CANDIDATES

finalMask = ...
    false(size(candidateMask));


for i = 1:CC.NumObjects

    area = stats(i).Area;

    eccentricity = ...
        stats(i).Eccentricity;

    solidity = ...
        stats(i).Solidity;

    extent = ...
        stats(i).Extent;


    % Candidate size range

    if area >= 10 && ...
       area <= 12000 && ...
       eccentricity < 0.995 && ...
       solidity > 0.10 && ...
       extent > 0.08

        finalMask( ...
            CC.PixelIdxList{i}) = true;

    end

end


%% 13. APPLY RETINAL MASK

finalMask = ...
    finalMask & retinaMask;


%% 14. RESIZE BACK TO ORIGINAL SIZE

hemorrhageMask = imresize( ...
    finalMask, ...
    originalSize(1:2), ...
    'nearest');


hemorrhageMask = logical( ...
    hemorrhageMask);


%% 15. FINAL CLEANING

hemorrhageMask = bwareaopen( ...
    hemorrhageMask, ...
    20);


%% 16. DISPLAY RESULT

figure( ...
    'Name','Hemorrhage Detection', ...
    'NumberTitle','off');

imshow(roiImage);

hold on;

[B,~] = bwboundaries( ...
    hemorrhageMask, ...
    'noholes');

for k = 1:length(B)

    boundary = B{k};

    plot( ...
        boundary(:,2), ...
        boundary(:,1), ...
        'r', ...
        'LineWidth',1.2);

end

title('Detected Hemorrhage Candidates');

hold off;

drawnow;


end