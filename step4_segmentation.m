function [plateBinary, charBoxes, charImages] = step4_segmentation(plateImg)
% STEP4_SEGMENTATION Binarise la plaque extraite et sépare chaque caractère.

if isempty(plateImg)
    plateBinary = [];
    charBoxes = [];
    charImages = {};
    return;
end

% 1. Conversion en niveaux de gris et redimensionnement (hauteur fixe = 120 px)
if size(plateImg, 3) == 3
    grayPlate = rgb2gray(plateImg);
else
    grayPlate = plateImg;
end
grayPlate = imresize(grayPlate, [120, NaN]);
[pH, pW] = size(grayPlate);

% 2. Binarisation adaptative (gère les ombres et reflets sur la plaque)
% On inverse (~) car les caractères sont sombres sur fond clair :
% ils deviennent blancs (1) sur fond noir (0) pour regionprops.
bw = ~imbinarize(grayPlate, 'adaptive', 'ForegroundPolarity', 'dark', 'Sensitivity', 0.45);

% 3. Nettoyage : supprimer le cadre collé aux bords et les petits bruits (vis, taches)
bwClean = imclearborder(bw);
bwClean = bwareaopen(bwClean, 60);
plateBinary = bwClean;

% 4. Détection des composantes connexes (caractères candidats)
stats = regionprops(bwClean, 'BoundingBox');

rawBoxes = [];
for k = 1:length(stats)
    box = stats(k).BoundingBox; % [x, y, largeur, hauteur]
    w = box(3);
    h = box(4);
    ratio = h / w; % Un caractère est généralement plus haut que large

    % Filtrage géométrique d'un caractère standard
    if h >= pH * 0.35 && h <= pH * 0.92 && ...
            w >= 5 && w <= pW * 0.25 && ...
            ratio >= 0.8 && ratio <= 6.0
        rawBoxes = [rawBoxes; box]; %#ok<AGROW>
    end
end

% 5. Tri des caractères de gauche à droite (selon la coordonnée X)
charBoxes = [];
charImages = {};
if ~isempty(rawBoxes)
    [~, order] = sort(rawBoxes(:, 1), 'ascend');
    charBoxes = rawBoxes(order, :);

    for c = 1:size(charBoxes, 1)
        charImages{c} = imcrop(plateBinary, charBoxes(c, :)); %#ok<AGROW>
    end
end