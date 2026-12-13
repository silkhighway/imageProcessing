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

% 3. Fermeture morphologique pour fusionner les caractères en un rectangle
se = strel('rectangle', [6, 28]);
edgesClosed = imclose(edges, se);

% 4. Remplissage et nettoyage des petits bruits
edgesFilled = imfill(edgesClosed, 'holes');
edgesClean = bwareaopen(edgesFilled, 300);

% 5. Analyse géométrique des candidats
stats = regionprops(edgesClean, 'BoundingBox', 'Area', 'Extent');

bestBox = [];
bestScore = 0;

for k = 1:length(stats)
    box = stats(k).BoundingBox; % [x, y, largeur, hauteur]
    w = box(3);
    h = box(4);
    aspectRatio = w / h;

    % Filtres assouplis pour plaques proches, lointaines ou légèrement inclinées
    if aspectRatio >= 1.8 && aspectRatio <= 7.0 && ...
            w >= imgW * 0.05 && w <= imgW * 0.70 && ...
            h >= 12 && h <= imgH * 0.25 && ...
            stats(k).Extent > 0.30

        % On privilégie les régions situées dans la moitié inférieure/centrale (hors ciel/toit)
        centerY = box(2) + h/2;
        if centerY > imgH * 0.20
            score = stats(k).Area * stats(k).Extent;
            if score > bestScore
                bestScore = score;
                bestBox = box;
            end
        end
    end
end

% 6. Remise à l'échelle originale et découpage (Crop)
if ~isempty(bestBox)
    boxOrig = bestBox / scale;
    padX = round(boxOrig(3) * 0.05);
    padY = round(boxOrig(4) * 0.12);

    x1 = max(1, round(boxOrig(1)) - padX);
    y1 = max(1, round(boxOrig(2)) - padY);
    x2 = min(origW, round(boxOrig(1) + boxOrig(3)) + padX);
    y2 = min(origH, round(boxOrig(2) + boxOrig(4)) + padY);

    plateBox = [x1, y1, x2 - x1, y2 - y1];
    plateImg = imcrop(imgOriginal, plateBox);
else
    plateBox = [];
    plateImg = [];
    warning('Aucune plaque détectée automatiquement sur cette image.');
end