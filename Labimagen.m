% 1. Cargar la imagen de la cerámica/vasija
img_rgb = imread('prueba.jpg');

% 2. Convertir al espacio de color LAB
img_lab = rgb2lab(img_rgb);

% 3. Extraer el "Canal Activo": Canal A (Eje Verde-Rojo)
% La arcilla/cerámica rojiza devuelve valores de A muy altos (brillante).
% La tinta negra (neutra) devuelve valores de A más bajos (oscuro).
canal_A = img_lab(:,:,2);

% Normalizar el canal A al rango [0, 1] para facilitar la visualización y binarización
canal_A_norm = mat2gray(canal_A);

% 4. Suavizado selectivo de la textura del barro
% Aplicamos un filtro bilateral sobre el canal A para borrar la porosidad sin deformar las letras
canal_A_filtrado = imbilatfilt(canal_A_norm, 0.4, 3);

% 5. Umbralizado Adaptativo en el canal A
% Puesto que la tinta negra es 'oscura' en la representación del canal A:
sensibilidad = 0.45; % Subir si la tinta está muy desvanecida, bajar si hay mucho ruido
mascara_binaria = imbinarize(canal_A_filtrado, 'adaptive', ...
    'ForegroundPolarity', 'dark', ...
    'Sensitivity', sensibilidad);

% 6. Post-procesado Morfológico (Lado del texto)
% Eliminar artefactos pequeñitos aislados (menos de 30 píxeles conectados)
mascara_limpia = bwareaopen(mascara_binaria, 30);

% Operación de Cierre (Closing) para reconectar los trazos discontinuos de la tinta
se = strel('disk', 2);
mascara_final = imclose(mascara_limpia, se);

% 7. Visualización y Validación
figure('Name', 'Segmentación por Canal A en LAB', 'NumberTitle', 'off');

subplot(2, 2, 1);
imshow(img_rgb);
title('1. Imagen Original (RGB)');

subplot(2, 2, 2);
imshow(canal_A_norm);
title('2. Canal A Isolado (Barro = Blanco, Tinta = Oscuro)');

subplot(2, 2, 3);
imshow(mascara_final);
title('3. Máscara Binaria del Texto');

subplot(2, 2, 4);
% Superponer los contornos detectados en verde sobre la vasija original
contornos = edge(mascara_final, 'canny');
img_resultado = imoverlay(img_rgb, contornos, [0 1 0]); 
imshow(img_resultado);
title('4. Trazos Detectados sobre la Vasija');
