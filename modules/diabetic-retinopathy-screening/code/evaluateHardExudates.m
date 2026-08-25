function results = evaluateHardExudates(predictedMask, groundTruthPath)

% ==========================================
% HARD EXUDATE EVALUATION
% ==========================================

%% STEP 1 - READ GROUND TRUTH

groundTruth = imread(groundTruthPath);


%% STEP 2 - CONVERT GROUND TRUTH TO BINARY

if ndims(groundTruth) == 3

    groundTruth = im2gray(groundTruth);

end

groundTruth = groundTruth > 0;


%% STEP 3 - CONVERT PREDICTION TO LOGICAL

predictedMask = logical(predictedMask);


%% STEP 4 - MATCH IMAGE SIZE

if ~isequal(size(predictedMask), size(groundTruth))

    groundTruth = imresize( ...
        groundTruth, ...
        size(predictedMask), ...
        'nearest');

    groundTruth = logical(groundTruth);

end


%% STEP 5 - REMOVE EMPTY BORDER / INVALID VALUES

groundTruth = logical(groundTruth);

predictedMask = logical(predictedMask);


%% STEP 6 - COUNT CONNECTED COMPONENTS

predictedCC = bwconncomp(predictedMask);

groundTruthCC = bwconncomp(groundTruth);


predictedCount = ...
    predictedCC.NumObjects;


groundTruthCount = ...
    groundTruthCC.NumObjects;


%% STEP 7 - LESION-LEVEL MATCHING

truePositive = 0;

matchedGroundTruth = false( ...
    groundTruthCC.NumObjects, 1);


for i = 1:predictedCC.NumObjects

    predictedRegion = false( ...
        size(predictedMask));

    predictedRegion( ...
        predictedCC.PixelIdxList{i}) = true;


    bestMatch = 0;


    for j = 1:groundTruthCC.NumObjects

        if matchedGroundTruth(j)

            continue;

        end


        groundTruthRegion = false( ...
            size(groundTruth));

        groundTruthRegion( ...
            groundTruthCC.PixelIdxList{j}) = true;


        overlap = ...
            predictedRegion & groundTruthRegion;


        if any(overlap(:))

            bestMatch = j;

            break;

        end

    end


    if bestMatch > 0

        truePositive = ...
            truePositive + 1;

        matchedGroundTruth(bestMatch) = true;

    end

end


%% STEP 8 - FALSE POSITIVES

falsePositive = ...
    predictedCount - truePositive;


%% STEP 9 - FALSE NEGATIVES

falseNegative = ...
    groundTruthCount - truePositive;


%% STEP 10 - PRECISION

if predictedCount > 0

    precision = ...
        truePositive / predictedCount;

else

    precision = 0;

end


%% STEP 11 - RECALL

if groundTruthCount > 0

    recall = ...
        truePositive / groundTruthCount;

else

    recall = 0;

end


%% STEP 12 - F1 SCORE

if precision + recall > 0

    f1Score = ...
        2 * precision * recall / ...
        (precision + recall);

else

    f1Score = 0;

end


%% STEP 13 - PIXEL OVERLAP

TP = ...
    sum((predictedMask & groundTruth), 'all');

FP = ...
    sum((predictedMask & ~groundTruth), 'all');

FN = ...
    sum((~predictedMask & groundTruth), 'all');


%% STEP 14 - DICE SCORE

if (2 * TP + FP + FN) > 0

    diceScore = ...
        (2 * TP) / ...
        (2 * TP + FP + FN);

else

    diceScore = 0;

end


%% STEP 15 - IoU

if (TP + FP + FN) > 0

    iouScore = ...
        TP / ...
        (TP + FP + FN);

else

    iouScore = 0;

end


%% STEP 16 - CREATE COMPARISON IMAGE

comparison = zeros( ...
    size(predictedMask), ...
    'uint8');


% Ground truth only

comparison( ...
    groundTruth & ~predictedMask) = 1;


% Prediction only

comparison( ...
    predictedMask & ~groundTruth) = 2;


% Correct overlap

comparison( ...
    predictedMask & groundTruth) = 3;


%% STEP 17 - STORE ALL RESULTS

results.predictedCount = ...
    predictedCount;


results.groundTruthCount = ...
    groundTruthCount;


results.truePositive = ...
    truePositive;


results.falsePositive = ...
    falsePositive;


results.falseNegative = ...
    falseNegative;


results.precision = ...
    precision;


results.recall = ...
    recall;


results.f1Score = ...
    f1Score;


results.diceScore = ...
    diceScore;


results.iouScore = ...
    iouScore;


results.groundTruth = ...
    groundTruth;


results.comparison = ...
    comparison;


end