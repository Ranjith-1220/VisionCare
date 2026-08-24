function [sharpnessScore, status] = checkBlur(img)

% Convert to grayscale
if size(img,3) == 3
    grayImg = rgb2gray(img);
else
    grayImg = img;
end

grayImg = im2double(grayImg);

% Laplacian filter
laplacianKernel = [0 -1 0;
    -1 4 -1;
    0 -1 0];

laplacianImage = imfilter(grayImg, laplacianKernel, 'replicate');

% Calculate sharpness
sharpnessScore = var(laplacianImage(:));

% Scale score
sharpnessScore = sharpnessScore * 100000;

% Decision
if sharpnessScore >= 80
    status = 'PASS';
elseif sharpnessScore >= 25
    status = 'BORDERLINE';
else
    status = 'FAIL';
end

end