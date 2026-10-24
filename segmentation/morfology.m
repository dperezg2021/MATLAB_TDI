% 1. Cargar la imagen
img = imread('cielo1.png');

% 2. Segmentación inicial por color para aislar el objeto amarillo (Sol)
% El sol destaca por tener altos valores en el canal Rojo y Verde, y bajo en Azul.
R = img(:,:,1);
G = img(:,:,2);
B = img(:,:,3);

% Umbralización: capturar píxeles amarillos (Rojo y Verde altos, Azul bajo)
mask_color = (R > 200) & (G > 200) & (B < 100);

% 3. Procesamiento con Morfología Matemática
% Crear un elemento estructurante de forma discoid
se = strel('disk', 5);

% Apertura morfológica (Erosión seguida de Dilatación) para eliminar ruido fino
mask_open = imopen(mask_color, se);

% Cierre morfológico (Dilatación seguida de Erosión) para rellenar posibles huecos
mask_segmented = imclose(mask_open, se);

% Rellenar cualquier agujero interno remanente en la región
mask_segmented = imfill(mask_segmented, 'holes');

% 4. Aplicar la máscara sobre la imagen original para extraer el sol
sol_segmentado = img;
sol_segmentado(repmat(~mask_segmented, [1 1 3])) = 0;

% 5. Visualización de los resultados
figure('Name', 'Segmentación Morfológica del Sol', 'NumberTitle', 'off');

subplot(2, 2, 1);
imshow(img);
title('Imagen Original');

subplot(2, 2, 2);
imshow(mask_color);
title('1. Máscara por Color');

subplot(2, 2, 3);
imshow(mask_segmented);
title('2. Máscara tras Morfología (Apertura/Cierre)');

subplot(2, 2, 4);
imshow(sol_segmentado);
title('3. Sol Segmentado');