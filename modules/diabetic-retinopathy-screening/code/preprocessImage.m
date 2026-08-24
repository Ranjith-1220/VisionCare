function processedImage = preprocessImage(inputImage)
% PREPROCESSIMAGE
% Preprocesses a retinal fundus image for DR screening.

% Convert image to double
inputImage = im2double(inputImage);

% Resize image
inputImage = imresize(inputImage, [512 512]);

% Improve contrast
labImage = rgb2lab(inputImage);

L = labImage(:,:,1);
L = adapthisteq(L / 100) * 100;

labImage(:,:,1) = L;

processedImage = lab2rgb(labImage);

% Keep values in valid range
processedImage = im2uint8(processedImage);
end