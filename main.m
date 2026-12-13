% main.m
% Projet : Détection et Reconnaissance Automatique de Plaques d'Immatriculation
% Étapes 1 à 6 : Acquisition, Prétraitement, Détection, Segmentation, OCR et Analyse

clc; clear; close all;

% Définition des 3 images de test et de leurs conditions de prise de vue
testCases = {
    'images/voiture1.jpg', 'Vue arrière - Éclairage normal';
    'images/voiture2.jpg', 'Vue avant - Ombre / contraste moyen';
    'images/voiture3.jpg', 'Vue arrière/avant - Éclairage fort / angle'
    };

numImages = size(testCases, 1);

% Création d'une figure globale récapitulative
figure('Name', 'Pipeline Complet ANPR (Étapes 1 à 6)', 'NumberTitle', 'off');

fprintf('=========================================================================\n');
fprintf('                    RÉSULTATS ET ANALYSE DES TESTS (ÉTAPE 6)             \n');
fprintf('=========================================================================\n');
fprintf('%-10s | %-32s | %-15s | %-10s\n', 'Image', 'Condition', 'Plaque Lue', 'Confiance');
fprintf('-------------------------------------------------------------------------\n');

for i = 1:numImages
    imgPath   = testCases{i, 1};
    condition = testCases{i, 2};

    % --- ÉTAPE 1 : Acquisition ---
    imgOrig = step1_acquisition(imgPath);

    % --- ÉTAPE 2 : Prétraitement ---
    imgPrep = step2_preprocessing(imgOrig);

    % --- ÉTAPE 3 : Détection et extraction ---
    [plateImg, plateBox, ~] = step3_detection(imgOrig, imgPrep);

    % --- ÉTAPE 4 : Segmentation ---
    [plateBinary, charBoxes, charImages] = step4_segmentation(plateImg);

    % --- ÉTAPE 5 : Reconnaissance (OCR) ---
    [plateText, confidence] = step5_recognition(plateBinary, charImages);

    % --- Affichage graphique des résultats ---
    % Colonne 1 : Détection sur l'image originale
    subplot(numImages, 3, 3*i - 2);
    imshow(imgOrig);
    hold on;
    if ~isempty(plateBox)
        rectangle('Position', plateBox, 'EdgeColor', 'r', 'LineWidth', 2);
    end
    hold off;
    title(sprintf('Voiture %d : Localisation', i));

    % Colonne 2 : Plaque binarisée et caractères segmentés
    subplot(numImages, 3, 3*i - 1);
    if ~isempty(plateBinary)
        imshow(plateBinary);
        hold on;
        for c = 1:size(charBoxes, 1)
            rectangle('Position', charBoxes(c, :), 'EdgeColor', 'g', 'LineWidth', 1.2);
        end
        hold off;
        title(sprintf('Segmentation (%d car.)', size(charBoxes, 1)));
    else
        title('Échec segmentation');
    end

    % Colonne 3 : Plaque extraite + Résultat OCR
    subplot(numImages, 3, 3*i);
    if ~isempty(plateImg)
        imshow(plateImg);
        title(sprintf('OCR : %s (%.1f%%)', plateText, confidence), 'Color', [0 0.5 0]);
    else
        title('Plaque non extraite');
    end

    % --- Journalisation dans la console (Étape 6) ---
    fprintf('Voiture %-2d | %-32s | %-15s | %6.1f %%\n', ...
        i, condition, plateText, confidence);
end

fprintf('=========================================================================\n');