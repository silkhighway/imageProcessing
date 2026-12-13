function [plateText, confidence] = step5_recognition(plateBinary, charImages)
% STEP5_RECOGNITION Reconnaît les caractères par corrélation de modèles (Template Matching).

if isempty(plateBinary) || isempty(charImages)
    plateText = 'NON DETECTEE';
    confidence = 0;
    return;
end

% 1. Création des modèles de référence (0-9 et A-Z) de taille 42x24 pixels
[templates, charsList] = createCharTemplates();

numChars = length(charImages);
recognized = repmat(' ', 1, numChars);
scores = zeros(1, numChars);

% 2. Comparaison de chaque caractère segmenté avec tous les modèles
for c = 1:numChars
    rawChar = logical(charImages{c});
    [origH, origW] = size(rawChar);
    aspectRatio = origH / max(1, origW);

    % Étirement direct à 42x24 (comme la v1 qui donnait 19/21)
    charImg = imresize(rawChar, [42, 24]);

    bestCorr = -1;
    bestChar = '?';

    for t = 1:length(charsList)
        candChar = charsList(t);

        % Si le caractère est très étroit (h/w > 3.2), c'est forcément un '1' ou un 'I'
        if aspectRatio > 3.2 && candChar ~= '1' && candChar ~= 'I'
            continue;
        end

        r = corr2(double(charImg), double(templates{t}));
        if r > bestCorr
            bestCorr = r;
            bestChar = candChar;
        end
    end

    recognized(c) = bestChar;
    scores(c) = max(0, bestCorr * 100);
end

plateText = recognized;
confidence = mean(scores);
end


function [templates, charsList] = createCharTemplates()
% CREATECHARTEMPLATES Génère des images binaires 42x24 pour chaque chiffre et lettre.

charsList = ['0':'9', 'A':'Z'];
templates = cell(1, length(charsList));

fig = figure('Visible', 'off', 'Color', 'k', 'Position', [100 100 80 100]);
ax = axes('Parent', fig, 'Position', [0 0 1 1], 'Color', 'k');
axis(ax, 'off');
xlim(ax, [0 1]);
ylim(ax, [0 1]);

for i = 1:length(charsList)
    cla(ax);
    text(ax, 0.5, 0.5, charsList(i), ...
        'Color', 'w', ...
        'FontName', 'Arial', ...
        'FontWeight', 'bold', ...
        'FontSize', 42, ...
        'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'middle');
    drawnow;

    frame = getframe(ax);
    gray = rgb2gray(frame.cdata);
    bw = gray > 128;

    [rows, cols] = find(bw);
    if ~isempty(rows)
        cropped = bw(min(rows):max(rows), min(cols):max(cols));
        templates{i} = imresize(cropped, [42, 24]);
    else
        templates{i} = false(42, 24);
    end
end

close(fig);
end