function [microMask,vesselMask,candidateMask] = ...
    detectMicroaneurysms(roiImage)

    % ==========================================
    % MICROANEURYSM DETECTION
    % ==========================================

    img = im2double(roiImage);


    %% STEP 1 - RETINAL MASK

    retinaMask = img > 0;


    %% STEP 2 - BLOOD VESSEL DETECTION

    % Blood vessels are dark elongated structures.
    vesselResponse = imbothat( ...
        img, ...
        strel('disk',5));

    vesselResponse = mat2gray(vesselResponse);

    % Vessel threshold
    vesselThreshold = graythresh( ...
        vesselResponse);

    vesselMask = vesselResponse > ...
        vesselThreshold * 1.15;

    % Remove very small noise
    vesselMask = bwareaopen( ...
        vesselMask,8);

    % Slightly enlarge vessel regions
    vesselMask = imdilate( ...
        vesselMask, ...
        strel('disk',2));


    %% STEP 3 - LOCAL BACKGROUND

    background = imgaussfilt(img,15);

    darkResponse = ...
        background - img;

    darkResponse = mat2gray( ...
        darkResponse);


    %% STEP 4 - REMOVE OUTSIDE RETINA

    darkResponse(~retinaMask) = 0;


    %% STEP 5 - REMOVE BLOOD VESSELS

    darkResponse(vesselMask) = 0;


    %% STEP 6 - CANDIDATE THRESHOLD

    threshold = graythresh( ...
        darkResponse);

    % More selective threshold
    threshold = threshold * 1.25;

    candidateMask = ...
        darkResponse > threshold;


    %% STEP 7 - REMOVE SMALL NOISE

    candidateMask = bwareaopen( ...
        candidateMask,5);


    %% STEP 8 - SIZE FILTERING

    candidateMask = bwareafilt( ...
        candidateMask,[5 80]);


    %% STEP 9 - SHAPE FILTERING

    components = bwconncomp( ...
        candidateMask);

    stats = regionprops( ...
        components, ...
        'Area', ...
        'Eccentricity', ...
        'Solidity', ...
        'Perimeter');

    microMask = false(size(candidateMask));


    for i = 1:length(stats)

        area = stats(i).Area;

        eccentricity = ...
            stats(i).Eccentricity;

        solidity = ...
            stats(i).Solidity;

        perimeter = ...
            stats(i).Perimeter;


        % Circularity
        if perimeter > 0

            circularity = ...
                (4*pi*area) / ...
                (perimeter^2);

        else

            circularity = 0;

        end


        % Microaneurysm candidate rules

        if area >= 5 && ...
           area <= 80 && ...
           eccentricity < 0.85 && ...
           solidity > 0.45 && ...
           circularity > 0.30

            microMask( ...
                components.PixelIdxList{i}) = true;

        end

    end


    %% STEP 10 - FINAL RETINAL MASK

    microMask = ...
        microMask & retinaMask;


    %% STEP 11 - FINAL VESSEL REMOVAL

    microMask(vesselMask) = false;

end