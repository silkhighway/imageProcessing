function [plateImg, plateBox, edgesClosed] = step3_detection(imgOriginal, imgPreprocessed)
% STEP3_DETECTION Détecte les contours, localise et extrait la région de la plaque.

[origH, origW] = size(imgPreprocessed);

% 1. Normaliser la taille pour que les filtres fonctionnent sur toutes les résolutions
targetW = 800;
scale = targetW / origW;
imgResized = imresize(imgPreprocessed, scale);
[imgH, imgW] = size(imgResized);

% 2. Détection des contours verticaux (Sobel)
edges = edge(imgResized, 'Sobel', 'vertical');

% 3. Fermeture morphologiq