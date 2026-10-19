% 1. Cargar y preparar la imagen
nombre_archivo = 'cielo1.png';
img = imread(nombre_archivo);
figure; imshow(img); title('Imagen Original');

% Convertir la imagen a double (valores de 0 a 1) para cálculos matemáticos
img_double = im2double(img);
[filas, columnas, canales] = size(img_double);

% Reestructurar la imagen en una matriz de N x 3 
% (N = total de píxeles, 3 = canales RGB)
X = reshape(img_double, filas * columnas, canales);

% ==========================================
% K-MEDIAS (Aprendizaje No Supervisado)
% El algoritmo encuentra los 3 grupos por sí solo basándose en la similitud RGB.
% ==========================================
fprintf('Ejecutando K-Medias...\n');
k = 3; % Sabemos que hay 3 colores principales (sol, cielo, suelo)
[idx_kmeans, centros] = kmeans(X, k);

% Reconstruir y mostrar la imagen segmentada
img_kmeans = reshape(idx_kmeans, filas, columnas);
figure; imagesc(img_kmeans); colormap(lines(3)); colorbar;
title('Segmentación con K-Medias (No supervisado)');

% ==========================================
% KNN (Aprendizaje Supervisado)
% Necesitamos "entrenar" al algoritmo dándole ejemplos de cada clase.
% ==========================================
fprintf('Ejecutando KNN...\n');

% Muestras de entrenamiento (Valores RGB aproximados extraídos de la imagen)
% [R G B]
X_train = [
    1.0, 1.0, 0.2;  % Píxel amarillo (Sol)
    0.0, 0.6, 1.0;  % Píxel azul (Cielo)
    0.1, 0.6, 0.3   % Píxel verde (Suelo)
];
Y_train = {'Sol', 'Cielo', 'Suelo'}; % Etiquetas

% Entrenar el modelo KNN (K=1, busca el vecino más cercano)
modelo_knn = fitcknn(X_train, Y_train, 'NumNeighbors', 1);

% Clasificar todos los píxeles de la imagen original usando el modelo entrenado
predicciones_knn = predict(modelo_knn, X);

% Convertir las etiquetas de texto a números para poder visualizarlas como imagen
img_knn_num = zeros(size(predicciones_knn));
img_knn_num(strcmp(predicciones_knn, 'Sol')) = 1;
img_knn_num(strcmp(predicciones_knn, 'Cielo')) = 2;
img_knn_num(strcmp(predicciones_knn, 'Suelo')) = 3;

% Reconstruir y mostrar la imagen clasificada
img_knn = reshape(img_knn_num, filas, columnas);
figure; imagesc(img_knn); colormap(lines(3)); colorbar;
title('Clasificación con KNN (Supervisado)');

% ==========================================
% CLASIFICAR NUEVOS PÍXELES CON KNN
% ==========================================
fprintf('Clasificando nuevos píxeles...\n');

% Imagina que tomamos 3 píxeles nuevos (ej. un amarillo pálido, un azul oscuro y un verde claro)
nuevos_pixeles = [
    0.9, 0.9, 0.5;  % Casi amarillo
    0.1, 0.2, 0.8;  % Azul oscuro
    0.3, 0.8, 0.4   % Verde claro
];

% Clasificamos estos nuevos píxeles
etiquetas_nuevas = predict(modelo_knn, nuevos_pixeles);

% Mostrar resultados en consola
disp('Resultados para los nuevos píxeles:');
for i = 1:size(nuevos_pixeles, 1)
    fprintf('Píxel RGB [%.1f, %.1f, %.1f] -> Clasificado como: %s\n', ...
        nuevos_pixeles(i,1), nuevos_pixeles(i,2), nuevos_pixeles(i,3), etiquetas_nuevas{i});
end
