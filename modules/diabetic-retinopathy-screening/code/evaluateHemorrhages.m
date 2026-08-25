function results = evaluateHemorrhages( ...
    predictedMask, groundTruthPath)

% ==========================================
% HEMORRHAGE EVALUATION
% ==========================================

%% READ GROUND TRUTH

groundTruth = imread(groundTruthPath);

if ndims(groundTruth) == 3
    groundTruth = groundTruth(:,:,1);
end

groundTruth = groundTruth > 0;


%% MATCH IMAGE SIZE

if ~isequal(size(predictedMask), size(groundTruth))

    groundTruth = imresize( ...
        groundTruth, ...
        [size(predictedMask,1), ...
         size(predictedMask,2)], ...
        'nearest');

end

predictedMask = logical(predictedMask);
groundTruth = logical(groundTruth);


%% REMOVE VERY SMALL REGIONS

groundTruth = bwareaopen( ...
    groundTruth, 5);


%% FIND PREDICTED COMPONENTS

predCC = bwconncomp(predictedMask);

predStats = regionprops( ...
    predCC, ...
    'Centroid');


%% FIND GROUND TRUTH COMPONENTS

gtCC = bwconncomp(groundTruth);

gtStats = regionprops( ...
    gtCC, ...
    'Centroid');


predictedCount = length(predStats);

groundTruthCount = length(gtStats);


%% MATCHING TOLERANCE

% Hemorrhages are larger than microaneurysms,
% so allow a larger spatial tolerance.

tolerance = 30;


%% MATCH LESIONS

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

        if matchedGroundTruth(j)
            continue;
        end


        groundTruthPoint = ...
            gtStats(j).Centroid;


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


    if bestDistance <= tolerance

        truePositive = ...
            truePositive + 1;

        matchedGroundTruth(bestIndex) = true;

    else

        falsePositive = ...
            falsePositive + 1;

    end

end


%% FALSE NEGATIVES

falseNegative = ...
    groundTruthCount - truePositive;


%% METRICS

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


%% COMPARISON IMAGE

h = size(predictedMask,1);
w = size(predictedMask,2);

comparison = zeros(h,w,3);

% Ground truth = green
comparison(:,:,2) = ...
    double(groundTruth);

% Prediction = red
comparison(:,:,1) = ...
    double(predictedMask);


%% STORE RESULTS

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