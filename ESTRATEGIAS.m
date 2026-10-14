% 1. Cargar la imagen generica
img_rgb = imread('prueba.jpg');

% -------------------------------------------------------------------------
% ESTRATEGIA A: ESTIRAMIENTO DE DECORRELACIÓN (Ideal para pigmentos tenues)
% -------------------------------------------------------------------------
% decorrstretch exagera las diferencias de color ocultas. Es la técnica 
% estándar en epigrafía para revelar trazos desvanecidos.
img_decorr = decorrstretch(img_rgb, 'Tol', 0.01);
figure; imshow(img_decorr); title('Decorrelation Stretch (PCA)');

% -------------------------------------------------------------------------
% ESTRATEGIA B: ESPACIO LAB Y ECUALIZACIÓN ADAPTATIVA (CLAHE)
% -------------------------------------------------------------------------
% Convertir a espacio de color LAB
img_lab = rgb2lab(img_rgb);

% Extraer canales: L (Luminancia), A (Rojo-Verde), B (Amarillo-Azul)
L = img_lab(:,:,1); 
A = img_lab(:,:,2);
B = img_lab(:,:,3);

% Aplicar CLAHE (Ecualización adaptativa) al canal de luminancia.
% MATLAB requiere que L esté en rango [0,1] para adapthisteq (L viene de 0 a 100)
L_norm = L / 100;
L_clahe = adapthisteq(L_norm, 'NumTiles', [8 8], 'ClipLimit', 0.01);
img_lab_clahe = img_lab;
img_lab_clahe(:,:,1) = L_clahe * 100; % Devolver al rango original

% Reconstruir RGB para visualización del contraste mejorado
img_clahe_rgb = lab2rgb(img_lab_clahe);
figure; imshow(img_clahe_rgb); title('CLAHE en Canal L');

% -------------------------------------------------------------------------
% ESTRATEGIA C: FILTRADO BILATERAL Y UMBRALIZACIÓN (Segmentación final)
% -------------------------------------------------------------------------
% Seleccionamos el canal que mejor contraste ofrezca. Puede ser la luminancia
% mejorada (L_clahe), o uno de los canales de color (A o B) si el trazo es cromático.
% Asumiremos que trabajamos sobre la luminancia mejorada:
canal_base = L_clahe; 

% Aplicar Filtro Bilateral para suavizar la textura de la pared sin borrar los bordes de las letras
% DegreeOfSmoothing (varianza espacial) y SpatialSigma controlan la fuerza.
img_bilateral = imbilatfilt(canal_base, 0.5, 3);
figure; imshow(img_bilateral); title('Filtro Bilateral');

% Umbralización Adaptativa
% Como el texto suele ser más oscuro que la pared, usamos ForegroundPolarity = 'dark'
% Sensitivity: Un valor cercano a 0 es más estricto, cerca de 1 binariza más ruido.
mascara_binaria = imbinarize(img_bilateral, 'adaptive', ...
    'ForegroundPolarity', 'dark', 'Sensitivity', 0.45);

% -------------------------------------------------------------------------
% PASOS FINALES ("Y demás"): MORFOLOGÍA Y BORDES
% -------------------------------------------------------------------------
% Eliminar ruido pequeño (artefactos de la textura de la pared)
% Elimina áreas blancas conectadas menores a 50 píxeles
mascara_limpia = bwareaopen(mascara_binaria, 50); 

% Operación de Cierre (Closing) para rellenar huecos dentro de los trazos de las letras
elemento_estructurante = strel('disk', 2);
mascara_cerrada = imclose(mascara_limpia, elemento_estructurante);
figure; imshow(mascara_cerrada); title('Mascara Binaria Limpia');

% Detección de bordes de las letras (Algoritmo de Canny)
bordes_letras = edge(mascara_cerrada, 'canny');
figure; imshow(bordes_letras); title('Bordes de los Trazos (Canny)');

% Superponer contornos sobre la imagen original para comprobar precisión
img_final = imoverlay(img_rgb, bordes_letras, [1 0 0]); % Contornos en rojo
figure; imshow(img_final); title('Segmentación Superpuesta');
