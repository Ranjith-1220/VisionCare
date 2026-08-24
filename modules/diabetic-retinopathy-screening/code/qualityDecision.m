function [decision, reason] = qualityDecision( ...
    blurScore, fovScore, illuminationScore, ...
    blurStatus, fovStatus, illuminationStatus)

% ============================================
% MODULE 1 - FINAL QUALITY DECISION
% ============================================

% VERY BAD BLUR
if strcmp(blurStatus, 'FAIL') || blurScore < 25
    decision = 'REJECT';
    reason = 'Image is too blurry. Please recapture the fundus image.';
    return;
end

% VERY POOR FIELD OF VIEW
if strcmp(fovStatus, 'FAIL') || fovScore < 40
    decision = 'REJECT';
    reason = 'Insufficient field of view. Retina is not fully visible.';
    return;
end

% VERY POOR ILLUMINATION
if illuminationScore < 40
    decision = 'REJECT';
    reason = 'Image is too dark or unevenly illuminated.';
    return;
end

% GOOD IMAGE
if blurScore >= 80 && ...
        fovScore >= 60 && ...
        illuminationScore >= 55

    decision = 'GOOD';
    reason = 'Image is clear, well illuminated and has sufficient field of view.';
    return;
end

% BORDERLINE IMAGE
decision = 'ENHANCE';

if illuminationScore < 60
    reason = 'Illumination is slightly poor. Enhancement will be attempted.';
elseif blurScore < 80
    reason = 'Image sharpness is borderline. Enhancement will be attempted.';
elseif fovScore < 60
    reason = 'Field of view is borderline. Enhancement will be attempted.';
else
    reason = 'Image quality is borderline. Enhancement will be attempted.';
end

end