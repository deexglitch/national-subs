function make_skyplot(N, outFile)
    if nargin < 1, N = 1e5; end
    if nargin < 2, outFile = '/home/deploy/MATHWORKS/results/sky_contamination_1e5.png'; end

    addpath('/home/deploy/MATHWORKS');
    rng(2026);
    sats = generateSatellites(N);
    [~, reasonCodes, ~] = checkSkyContamination_parallel(sats);

    % Compute sky coordinates (az, el) for all satellites above horizon (el >= 0)
    [az, el, ~] = skyPosition(sats.AltitudeKm, sats.Inclination, sats.RAAN, sats.TrueAnomaly);
    above = el >= 0;

    % Night-sky dark canvas with wide margins so 270 deg never clips
    bgCol = [0.024 0.035 0.075];   % Deep Sutherland Karoo night sky
    axCol = [0.045 0.065 0.130];   % Subtle dark navy sky dome
    gridCol = [0.65 0.72 0.85];    % Crisp silver-gray grid lines

    fig = figure('Visible', 'off', 'Color', bgCol, 'Position', [100, 100, 1280, 980]);
    pax = polaraxes(fig);
    hold(pax, 'on');
    pax.Color = axCol;
    pax.ThetaZeroLocation = 'top';
    pax.ThetaDir = 'clockwise';
    pax.RLim = [0 90];
    pax.RTick = [0 20 40 55 75 90];
    pax.RTickLabel = {'90° (Zenith)', '70°', '50°', '35°', '15° (Min El)', '0° (Horizon)'};
    pax.ThetaColor = [0.90 0.93 0.98];
    pax.RColor = [0.82 0.86 0.94];
    pax.GridColor = gridCol;
    pax.GridAlpha = 0.28;
    pax.MinorGridColor = gridCol;
    pax.MinorGridAlpha = 0.14;
    pax.LineWidth = 0.9;
    pax.FontSize = 11;

    % Add faint background starfield for night-sky atmosphere
    rng(42);
    starTheta = 2 * pi * rand(350, 1);
    starR = 90 * sqrt(rand(350, 1));
    starSz = 2 + 6 * rand(350, 1);
    polarscatter(pax, starTheta, starR, starSz, [0.85 0.90 1.0], '.', ...
        'MarkerEdgeAlpha', 0.35, 'HandleVisibility', 'off');

    rAll = 90 - el;
    thetaAll = deg2rad(az);

    % Night-sky palette: luminous blues for screened satellites, neon green & bright red-gold inside FOV
    categories = {
        'BELOW_HORIZON',     [0.35 0.42 0.56], 6,  'o', 0.45, 'Below Horizon (el < 15°)';
        'DECAYED',           [0.55 0.45 0.78], 14, 'x', 0.80, 'Decayed (alt < 200 km)';
        'NO_COVERAGE',       [0.32 0.52 0.88], 10, '.', 0.65, 'No Coverage (inc < 20°)';
        'IN_SHADOW',         [0.24 0.44 0.78], 10, '.', 0.65, 'In Earth Shadow (alt < 500 km)';
        'OUTSIDE_FIELD',     [0.22 0.78 1.00], 12, 'o', 0.80, 'Outside Telescope FOV (Sunlit)';
        'TOO_FAINT',         [0.18 0.95 0.55], 46, 'o', 0.95, 'In FOV: Too Faint (score <= 0.5)';
        'RUINS_OBSERVATION', [1.00 0.25 0.28], 95, 'p', 1.00, 'In FOV: RUINS OBSERVATION (score > 0.5)'
    };

    for k = 1:size(categories, 1)
        code  = categories{k, 1};
        col   = categories{k, 2};
        sz    = categories{k, 3};
        mrk   = categories{k, 4};
        alpha = categories{k, 5};
        label = categories{k, 6};

        mask = above & strcmp(reasonCodes, code);
        if any(mask)
            polarscatter(pax, thetaAll(mask), rAll(mask), sz, col, mrk, 'filled', ...
                'MarkerFaceAlpha', alpha, 'MarkerEdgeAlpha', alpha, ...
                'DisplayName', sprintf('%s (%d)', label, sum(mask)));
        end
    end

    % Draw glowing gold SALT Telescope Field of View box: Az 240 +/- 15 deg, El 50 +/- 15 deg
    azBox = [linspace(225, 255, 50), repmat(255, 1, 50), linspace(255, 225, 50), repmat(225, 1, 50)];
    elBox = [repmat(35, 1, 50), linspace(35, 65, 50), repmat(65, 1, 50), linspace(65, 35, 50)];
    polarplot(pax, deg2rad(azBox), 90 - elBox, '-', 'Color', [1.0 0.84 0.25], 'LineWidth', 2.4, ...
        'DisplayName', 'SALT Telescope FOV (Az 240°±15°, El 50°±15°)');

    title(pax, sprintf('Satellite Sky Contamination Above SAAO Sutherland (N = %d, 22:00 SAST 1 Dec 2026)', N), ...
        'Color', [0.95 0.97 1.0], 'FontSize', 14, 'FontWeight', 'bold');

    lgd = legend(pax, 'Location', 'southoutside', 'NumColumns', 2, 'FontSize', 10);
    lgd.Color = [0.05 0.075 0.15];
    lgd.TextColor = [0.92 0.95 1.0];
    lgd.EdgeColor = [0.40 0.48 0.65];

    exportgraphics(fig, outFile, 'Resolution', 300, 'BackgroundColor', bgCol);
    close(fig);
    fprintf('Saved night-sky visualisation to %s\n', outFile);
end
