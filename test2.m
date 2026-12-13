% test_step3.m
clc; clear; close all;

images = {'images/voiture1.jpg', 'images/voiture2.jpg', 'images/voiture3.jpg'};

figure('Name', 'Étape 3 : Détection et Extraction de la Plaque');

for i = 1:length(images)
    imgOrig = step1_acquisition(images{i});
    imgPrep = step2_preprocessing(imgOrig);
    [plateImg, plateBox, edgesClosed] = step3_detection(imgOrig, imgPrep);

    % Colonne 1 : Image prétraitée + Morphologie
    subplot(3, 3, 3*i - 2);
    imshow(edgesClosed);
    title(sprintf('Voiture %d - Zones candidates', i));

    % Colonne 2 : Localisation sur l'image originale
    subplot(3, 3, 3*i - 1);
    imshow(imgOrig);
    hold on;
    if ~isempty(plateBox)
        rectangle('Position', plateBox, 'EdgeColor', 'r', 'LineWidth', 2);
    end
    hold off;
    title(sprintf('Voiture %d - Localisation', i));

    % Colonne 3 : Plaque extraite
    subplot(3, 3, 3*i);
    if ~isempty(plateImg)
        imshow(plateImg);
        title(sprintf('Voiture %d - Plaque extraite', i));
    else
        title('Non détectée');
    end
end