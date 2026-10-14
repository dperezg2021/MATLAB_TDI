% 1. Cargar la imagen de la cerámica
img_rgb = imread('prueba.jpg');

% 2. Definir el vector de color de fondo exacto (RGB: 170, 140, 74)
color_fondo_rgb = uint8(reshape([170, 140, 74], [1, 1, 3]));

% 3. Convertir la imagen y el color de referencia al espacio CIELAB
img_lab = rgb2lab(img_rgb);
color_fondo_lab = rgb2lab(color_fondo_rgb);

% 4. Calcular la distancia cromática (Delta E) píxel a píxel respecto al fondo
dL = img_lab(:,:,1) - color_fondo_lab(1);
dA = img_lab(:,:,2) - color_fondo_lab(2);
dB = img_lab(:,:,3) - color_fondo_lab(3);

% Distancia euclídea en LAB (\Delta E_ab)
distancia_color = sqrt(dL.^2 + dA.^2 + dB.^2);

% Normalizar la mapa de distancia al rango [0, 1]
distancia_norm = mat2gray(distancia_color);

% 5. Filtrado Bilateral sobre el mapa de distancias
% Elimina las micro-variaciones de rugosidad de la cerámica sin perder nitidez en la letra
distancia_filtrada = imbilatfilt(distancia_norm, 0.4, 3);

% 6. Umbralización por distancia
% Los píxeles del fondo tienen distancia \approx 0.
% La tinta negra (muy alejada cromáticamente) tendrá una distancia alta.
umbral = 0.35; % Subir si detecta ruido del fondo, bajar si la tinta es muy pálida
mascara_tinta = distancia_filtrada > umbral;

% 7. Post-procesado Morfológico
mascara_limpia = bwareaopen(mascara_tinta, 30); % Eliminar artefactos de tierra o poros
se = strel('disk', 2);
mascara_final = imclose(mascara_limpia, se);    % Reconectar trazos discontinuos de la tinta

% 8. Visualización de Resultados
figure('Name', 'Segmentación por Distancia al Fondo RGB(170,140,74)', 'NumberTitle', 'off');

subplot(2, 2, 1);
imshow(img_rgb);
title('1. Imagen Original');

subplot(2, 2, 2);
imshow(distancia_norm);
title('2. Mapa de Distancia \Delta E (Negro = Fondo, Blanco = Tinta)');

subplot(2, 2, 3);
imshow(mascara_final);
title('3. Máscara de Tinta Extraída');

subplot(2, 2, 4);
contornos = edge(mascara_final, 'canny');
imshow(imoverlay(img_rgb, contornos, [1 0 0])); % Contornos en rojo
title('4. Trazos Detectados sobre la Vasija');
