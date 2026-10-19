% 1. Cargar y preparar la imagen
nombre_archivo = 'cielo1.png';
img = imread(nombre_archivo);
figure(1); imshow(img); title('1. Imagen Original');

% Convertir a double y reestructurar a N x 3 (RGB)
img_double = im2double(img);
[filas, columnas, canales] = size(img_double);
X = reshape(img_double, filas * columnas, canales);

% ==========================================
% K-MEDIAS (Aprendizaje No Supervisado)
% ==========================================
k = 3; 
[idx_kmeans, centros] = kmeans(X, k);

% Imagen segmentada
img_kmeans = reshape(idx_kmeans, filas, columnas);
figure(2); imagesc(img_kmeans); colormap(lines(3)); colorbar;
title('2. Segmentación K-Medias (No supervisado)');

% ==========================================
% KNN (Aprendizaje Supervisado)
% ==========================================
% Muestras de entrenamiento [R G B]
X_train = [
    1.0, 1.0, 0.2;  % Amarillo (Sol)
    0.0, 0.6, 1.0;  % Azul (Cielo)
    0.1, 0.6, 0.3   % Verde (Suelo)
];
Y_train = {'Sol', 'Cielo', 'Suelo'};

modelo_knn = fitcknn(X_train, Y_train, 'NumNeighbors', 1);
predicciones_knn = predict(modelo_knn, X);

% Convertir etiquetas a números para la imagen
img_knn_num = zeros(size(predicciones_knn));
img_knn_num(strcmp(predicciones_knn, 'Sol')) = 1;
img_knn_num(strcmp(predicciones_knn, 'Cielo')) = 2;
img_knn_num(strcmp(predicciones_knn, 'Suelo')) = 3;

img_knn = reshape(img_knn_num, filas, columnas);
figure(3); imagesc(img_knn); colormap(lines(3)); colorbar;
title('3. Clasificación KNN (Supervisado)');

% Nuevos píxeles para testear
nuevos_pixeles = [
    0.9, 0.9, 0.5;  % Casi amarillo
    0.1, 0.2, 0.8;  % Azul oscuro
    0.3, 0.8, 0.4   % Verde claro
];
etiquetas_nuevas = predict(modelo_knn, nuevos_pixeles);

% ==========================================
% VISUALIZACIÓN 3D (ESPACIO RGB)
% ==========================================
% Submuestreo para agilizar la renderización 3D
salto = 50; 
X_plot = X(1:salto:end, :);
idx_kmeans_plot = idx_kmeans(1:salto:end);
idx_knn_plot = img_knn_num(1:salto:end);

mapa_colores = lines(3);

% --- Gráfica 3D: K-Medias ---
figure(4);
scatter3(X_plot(:,1), X_plot(:,2), X_plot(:,3), 15, mapa_colores(idx_kmeans_plot,:), 'filled');
hold on;
% Dibujar los centroides calculados por K-Medias
scatter3(centros(:,1), centros(:,2), centros(:,3), 300, 'kx', 'LineWidth', 4);
title('4. Espacio RGB: Clústeres K-Medias');
xlabel('Rojo (R)'); ylabel('Verde (G)'); zlabel('Azul (B)');
legend('Píxeles', 'Centroides calculados', 'Location', 'best');
grid on; hold off;

% --- Gráfica 3D: KNN ---
figure(5);
scatter3(X_plot(:,1), X_plot(:,2), X_plot(:,3), 15, mapa_colores(idx_knn_plot,:), 'filled');
hold on;
% Dibujar puntos de entrenamiento (Círculos negros con borde blanco)
scatter3(X_train(:,1), X_train(:,2), X_train(:,3), 150, 'ko', 'filled', 'MarkerEdgeColor', 'w', 'LineWidth', 1.5);
% Dibujar nuevos píxeles a clasificar (Estrellas amarillas con borde negro)
scatter3(nuevos_pixeles(:,1), nuevos_pixeles(:,2), nuevos_pixeles(:,3), 250, 'hp', 'filled', 'MarkerFaceColor', 'y', 'MarkerEdgeColor', 'k', 'LineWidth', 1.5);
title('5. Espacio RGB: Fronteras KNN');
xlabel('Rojo (R)'); ylabel('Verde (G)'); zlabel('Azul (B)');
legend('Píxeles clasificados', 'Datos de Entrenamiento (Semillas)', 'Nuevos Píxeles (Test)', 'Location', 'best');
grid on; hold off;
