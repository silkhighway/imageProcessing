% test_steps_1_2.m
clc; clear; close all;

images = {'images/voiture1.jpg', 'images/voiture2.jpg', 'images/voiture3.jpg'};

figure('Name', 'Étapes 1 & 2 : Acquisition et Prétraitement');

for i = 1:length(images)
    % Étape 1
    imgOrig = step1_acquisition(images{i});

    % Étape 2
    imgPrep = step2_preprocessing(imgOrig);

    % Affichage côte à côte (Original à gauche, Prétraité à droite)
    subplot(3, 2, 2*i - 1);
    imshow(imgOrig);
    title(sprintf('Voiture %d - Originale', i));

    subplot(3, 2, 2*i);
    imshow(imgPrep);
    title(sprintf('Voiture %d - Prétraitée', i));
end