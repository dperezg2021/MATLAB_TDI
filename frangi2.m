imagePath = 'your_image.jpg';
inputImage = imread(imagePath);

if size(inputImage, 3) == 3
    grayImage = rgb2gray(inputImage);
else
    grayImage = inputImage;
end

enhancedImage = adapthisteq(grayImage, 'ClipLimit', 0.02, 'Distribution', 'rayleigh');

se = strel('disk', 15);
topHatImage = imtophat(imcomplement(enhancedImage), se);

adjustedLetters = imadjust(topHatImage);

isolatedLetters = imbinarize(adjustedLetters, 'adaptive', 'ForegroundPolarity', 'bright', 'Sensitivity', 0.45);

figure;
subplot(2, 2, 1), imshow(grayImage), title('Original Grayscale');
subplot(2, 2, 2), imshow(enhancedImage), title('CLAHE');
subplot(2, 2, 3), imshow(adjustedLetters), title('Top-Hat Letters Grayscale');
subplot(2, 2, 4), imshow(isolatedLetters), title('Binarized Letters');
