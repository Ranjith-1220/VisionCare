function enhancedImg = enhanceImage(img)

% RGB image
if size(img,3) == 3

    labImg = rgb2lab(img);

    % L channel
    L = labImg(:,:,1);
    L = L / 100;

    % CLAHE
    L = adapthisteq(L, ...
        'ClipLimit', 0.02, ...
        'NumTiles', [8 8]);

    labImg(:,:,1) = L * 100;

    enhancedImg = lab2rgb(labImg);

else

    img = im2double(img);

    enhancedImg = adapthisteq(img, ...
        'ClipLimit', 0.02, ...
        'NumTiles', [8 8]);

end

% Convert to uint8
enhancedImg = im2uint8(enhancedImg);

end