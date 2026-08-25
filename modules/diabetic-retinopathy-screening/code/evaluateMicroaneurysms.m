function results = evaluateMicroaneurysms(predictedMask, groundTruthPath)

    % ==========================================
    % MICROANEURYSM EVALUATION
    % Lesion-level evaluation
    % ==========================================

    %% STEP 1: READ GROUND TRUTH

    groundTruth = imread(groundTruthPath);

    % Convert RGB/TIF to single channel if necessary
    if ndims(groundTruth) == 3
        groundTruth = groundTruth(:,:,1);
    end

    % Convert to binary
    groundTruth = groundTruth > 0;


    %% STEP 2: MATCH IMAGE SIZE

    if ~isequal(size(predictedMask), size(groundTruth))

        groundTruth = imresize( ...
            groundTruth, ...
            [size(predictedMask,1), ...
             size(predictedMask,2)], ...
            'nearest');

    end

    predictedMask = logical(predictedMask);
    groundTruth = logical(groundTruth);


    %% STEP 3: REMOVE VERY SMALL GROUND-TRUTH OBJECTS

    groundTruth = bwareaopen(groundTruth, 2);


    %% STEP 4: FIND PREDICTED LESIONS

    predCC = bwconncomp(predictedMask);

    predStats = regionprops( ...
        predCC, ...
        'Centroid');


    %% STEP 5: FIND GROUND-TRUTH LESIONS

    gtCC = bwconncomp(groundTruth);

    gtStats = regionprops( ...
        gtCC, ...
        'Centroid');


    predictedCount = length(predStats);

    groundTruthCount = length(gtStats);


    %% STEP 6: MATCHING DISTANCE

    % Maximum distance allowed between
    % predicted lesion and ground-truth lesion

    tolerance = 15;


    %% STEP 7: MATCH PREDICTIONS TO GROUND TRUTH

    matchedGroundTruth = ...
        false(groundTruthCount,1);

    truePositive = 0;

    falsePositive = 0;


    for i = 1:predictedCount

        predictedPoint = ...
            predStats(i).Centroid;

        bestDistance = inf;

        bestIndex = 0;


        for j = 1:groundTruthCount

            % Skip already matched lesion

            if matchedGroundTruth(j)
                continue;
            end


            groundTruthPoint = ...
                gtStats(j).Centroid;


            % Euclidean distance

            distance = sqrt( ...
                (predictedPoint(1) - ...
                 groundTruthPoint(1))^2 + ...
                ...
                (predictedPoint(2) - ...
                 groundTruthPoint(2))^2);


            if distance < bestDistance

                bestDistance = distance;

                bestIndex = j;

            end

        end


        % Determine TP or FP

        if bestDistance <= tolerance

            truePositive = ...
                truePositive + 1;

            matchedGroundTruth(bestIndex) = true;

        else

            falsePositive = ...
                falsePositive + 1;

        end

    end


    %% STEP 8: FALSE NEGATIVES

    falseNegative = ...
        groundTruthCount - truePositive;


    %% STEP 9: METRICS

    precision = ...
        truePositive / ...
        (truePositive + falsePositive + eps);


    recall = ...
        truePositive / ...
        (truePositive + falseNegative + eps);


    f1Score = ...
        2 * precision * recall / ...
        (precision + recall + eps);


    diceScore = ...
        2 * truePositive / ...
        (2 * truePositive + ...
         falsePositive + ...
         falseNegative + eps);


    iouScore = ...
        truePositive / ...
        (truePositive + ...
         falsePositive + ...
         falseNegative + eps);


    %% STEP 10: CREATE RGB COMPARISON IMAGE

    imageHeight = size(predictedMask,1);

    imageWidth = size(predictedMask,2);

    comparison = zeros( ...
        imageHeight, ...
        imageWidth, ...
        3);


    % Ground truth = GREEN

    comparison(:,:,2) = ...
        double(groundTruth);


    % Prediction = RED

    comparison(:,:,1) = ...
        double(predictedMask);


    %% STEP 11: STORE RESULTS

    results.groundTruth = groundTruth;

    results.groundTruthCount = ...
        groundTruthCount;

    results.predictedCount = ...
        predictedCount;

    results.truePositive = ...
        truePositive;

    results.falsePositive = ...
        falsePositive;

    results.falseNegative = ...
        falseNegative;

    results.precision = precision;

    results.recall = recall;

    results.f1Score = f1Score;

    results.diceScore = diceScore;

    results.iouScore = iouScore;

    results.comparison = comparison;

end