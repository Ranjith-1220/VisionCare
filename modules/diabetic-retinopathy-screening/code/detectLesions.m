function lesionMask = detectLesions(processedImage)
% detectLesions
% Simple prototype for detecting possible retinal lesions

%% Convert image to grayscale

grayImage = rgb2gray(processedImage);

%% Enhance contrast

enhancedImage = adapthisteq(grayImage);

%% Detect dark regions
% Dark regions can represent possible microaneurysms or hemorrhages

darkMask = enhancedImage < 70;

%% Remove small noise

darkMask = bwareaopen(darkMask, 5);

%% Detect bright regions
% Bright regions can represent possible exudates

brightMask = enhancedImage > 190;

%% Remove small noise

brightMask = bwareaopen(brightMask, 5);

%% Combine possible lesions

lesionMask = darkMask | brightMask;

%% Display detected lesions

figure('Name','Lesion Detection');

imshow(lesionMask);

title('Detected Possible Retinal Lesions');

end