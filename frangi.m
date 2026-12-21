imagePath = 'your_image.jpg';
inputImage = imread(imagePath);

if size(inputImage, 3) == 3
    grayImage = rgb2gray(inputImage);
else
    grayImage = inputImage;
end

enhancedImage = adapthisteq(grayImage, 'ClipLimit', 0.02, 'Distribution', 'rayleigh');

se = strel('disk', 12);
topHatImage = imtophat(imcomplement(enhancedImage), se);

vesselness = fibermetric(topHatImage, [2 4 6 8], 'ObjectPolarity', 'bright', 'StructureSensitivity', 0.5);

thresholdValue = graythresh(vesselness);
isolatedVessels = imbinarize(vesselness, thresholdValue * 0.8);

figure;
subplot(2, 2, 1), imshow(grayImage), title('Original Grayscale');
subplot(2, 2, 2), imshow(enhancedImage), title('CLAHE');
subplot(2, 2, 3), imshow(topHatImage), title('Top-Hat');
subplot(2, 2, 4), imshow(isolatedVessels), title('Isolated Vessels');
