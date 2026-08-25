function exudateMask = detectHardExudates(roiImage)

% ==========================================
% MODULE 3 - HARD EXUDATE DETECTION
% ==========================================

%% 1. Store original size

originalSize = size(roiImage);

%% 2. Resize for faster processing

scale = 1200 / max(originalSize(1:2));

if scale < 1
    smallImage = imresize(roiImage, scale);
else
    smallImage = roiImage;
end

%% 3. Convert image to double

img = im2double(smallImage);

%% 4. Handle RGB OR grayscale image

if ndims(img) == 3 && size(img,3) == 3

    R = img(:,:,1);
    G = img(:,:,2);
    B = img(:,:,3);

    grayImage = im2gray(img);

else

    % ROI is already grayscale
    R = img;
    G = img;
    B = img;

    grayImage = img;

end

%% 5. Create retinal mask

retinaMask = grayImage > 0.03;

retinaMask = imfill(retinaMask,'holes');

retinaMask = bwareafilt(retinaMask,1);

%% 6. Brightness response

brightChannel = max(R,G);
brightChannel = max(brightChannel,B);

brightChannel = mat2gray(brightChannel);

brightChannel(~retinaMask) = 0;

%% 7. Yellow/bright response

yellowResponse = ((R + G) / 2) - B;

yellowResponse = mat2gray(yellowResponse);

yellowResponse(~retinaMask) = 0;

%% 8. Local contrast enhancement

enhancedGreen = adapthisteq( ...
    G, ...
    'ClipLimit',0.01, ...
    'NumTiles',[8 8]);

%% 9. Remove illumination variation

background = imopen( ...
    enhancedGreen, ...
    strel('disk',15));

localBright = ...
    enhancedGreen - background;

localBright = mat2gray(localBright);

localBright(~retinaMask) = 0;

%% 10. Combine bright responses

response = ...
    0.50 * brightChannel + ...
    0.30 * yellowResponse + ...
    0.20 * localBright;

response = mat2gray(response);

response(~retinaMask) = 0;

%% 11. Calculate threshold

retinalPixels = response(retinaMask);

if isempty(retinalPixels)

    exudateMask = ...
        false(originalSize(1),originalSize(2));

    return;

end

threshold = prctile( ...
    retinalPixels, ...
    92);

candidateMask = ...
    response >= threshold;

candidateMask(~retinaMask) = 0;

%% 12. Morphological cleaning

candidateMask = imclose( ...
    candidateMask, ...
    strel('disk',2));

candidateMask = imopen( ...
    candidateMask, ...
    strel('disk',1));

%% 13. Remove tiny objects

candidateMask = bwareaopen( ...
    candidateMask, ...
    15);

%% 14. Connected components

CC = bwconncomp(candidateMask);

stats = regionprops( ...
    CC, ...
    'Area', ...
    'Eccentricity', ...
    'Solidity', ...
    'Extent');

%% 15. Create final mask

finalMask = false(size(candidateMask));

for i = 1:CC.NumObjects

    area = stats(i).Area;

    eccentricity = stats(i).Eccentricity;

    solidity = stats(i).Solidity;

    extent = stats(i).Extent;

    if area >= 15 && ...
       area <= 15000 && ...
       eccentricity < 0.995 && ...
       solidity > 0.15 && ...
       extent > 0.08

        finalMask( ...
            CC.PixelIdxList{i}) = true;

    end

end

%% 16. Remove optic-disc-like bright regions

brightThreshold = prctile( ...
    brightChannel(retinaMask), ...
    99.5);

veryBright = ...
    brightChannel >= brightThreshold;

veryBright = ...
    veryBright & retinaMask;

discCC = bwconncomp(veryBright);

discStats = regionprops( ...
    discCC, ...
    'Area');

discMask = false(size(finalMask));

for i = 1:discCC.NumObjects

    if discStats(i).Area > 500

        discMask( ...
            discCC.PixelIdxList{i}) = true;

    end

end

discMask = imdilate( ...
    discMask, ...
    strel('disk',10));

finalMask = ...
    finalMask & ~discMask;

%% 17. Apply retinal mask

finalMask = ...
    finalMask & retinaMask;

%% 18. Final cleaning

finalMask = bwareaopen( ...
    finalMask, ...
    20);

%% 19. Resize to original image size

exudateMask = imresize( ...
    finalMask, ...
    originalSize(1:2), ...
    'nearest');

exudateMask = logical(exudateMask);

%% 20. Display result

figure( ...
    'Name','Hard Exudate Detection', ...
    'NumberTitle','off');

imshow(roiImage);

hold on;

[B,~] = bwboundaries( ...
    exudateMask, ...
    'noholes');

for k = 1:length(B)

    boundary = B{k};

    plot( ...
        boundary(:,2), ...
        boundary(:,1), ...
        'r', ...
        'LineWidth',1.2);

end

title('Detected Hard Exudate Candidates');

hold off;

drawnow;

end