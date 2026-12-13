% test_step4.m
clc; clear; close all;

images = {'images/voiture1.jpg', 'images/voiture2.jpg', 'images/voiture3.jpg'};

figure('Name', 'Étape 4 : Binarisation et Segmentation des Caractères');

for i = 1:length(images)
    imgOrig = step1_acquisition(images{i});
    imgPrep = step2_preprocessing(imgOrig);
    [plateImg, ~, ~] = step3_detection(imgOrig, imgPrep);
    [plateBinary, charBoxes, ~] = step4_segmentation(plateImg);

    % Colonne 1 : Plaque extraite en couleur
    subplot(3, 2, 2*i - 1);
    if ~isempty(plateImg)
        imshow(plateImg);
        title(sprintf('Voiture %d - Plaque extraite', i));
    else
        title(sprintf('Voiture %d - Plaque non détectée', i));
    end

    % Colonne 2 : Plaque binarisée + boîtes vertes sur chaque caractère
    subplot(3, 2, 2*i);
    if ~isempty(plateBinary)
        imshow(plateBinary);
        hold on;
        for c = 1:size(charBoxes, 1)
            rectangle('Position', charBoxes(c, :), 'EdgeColor', 'g', 'LineWidth', 1.5);
        end
        hold off;
        title(sprintf('Voiture %d - %d caractères segmentés', i, size(charBoxes, 1)));
    else
        title('Segmentation impossible');
    end
end