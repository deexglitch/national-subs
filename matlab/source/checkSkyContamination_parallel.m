% checkSkyContamination_parallel(sats)
% Vectorized and parallelized screening engine. Produces identical outputs
% (ruins, reasonCodes, score) to checkSkyContamination_serial.
function [ruins, reasonCodes, score] = checkSkyContamination_parallel(sats)
N = height(sats);

% Extract table columns once as contiguous double vectors
altAll  = sats.AltitudeKm;
incAll  = sats.Inclination;
raanAll = sats.RAAN;
nuAll   = sats.TrueAnomaly;
szAll   = sats.SizeM;

% Parameters - DO NOT MODIFY
minAltitude    = 200;   % km, lower orbits are re-entering
minInclination = 20;    % deg, lower orbits never reach Sutherland
minSunlitAlt   = 500;   % km, lower satellites are in Earth's shadow
minElevation   = 15;    % deg, telescope cannot point lower than this
pointAz = 240; pointEl = 50;   % deg, direction the telescope is pointing
fieldHalfWidth = 15;    % deg, field of view is pointing +/- this
scoreThreshold = 0.5;   % streak score above this ruins the image

% Determine worker count from active pool (falls back to 1 if no pool)
pool = gcp('nocreate');
if isempty(pool)
    nWorkers = 1;
else
    nWorkers = pool.NumWorkers;
end

% Partition work evenly into nWorkers contiguous chunks so each worker calls
% vectorized skyPosition() and streakScore() once on its slice.
nChunks = min(N, max(1, nWorkers * 2));
if nChunks == 0
    ruins = false(0, 1);
    reasonCodes = cell(0, 1);
    score = zeros(0, 1);
    return;
end

edges = round(linspace(0, N, nChunks + 1));
altChunks  = cell(nChunks, 1);
incChunks  = cell(nChunks, 1);
raanChunks = cell(nChunks, 1);
nuChunks   = cell(nChunks, 1);
szChunks   = cell(nChunks, 1);

for c = 1:nChunks
    idx = (edges(c)+1):edges(c+1);
    altChunks{c}  = altAll(idx);
    incChunks{c}  = incAll(idx);
    raanChunks{c} = raanAll(idx);
    nuChunks{c}   = nuAll(idx);
    szChunks{c}   = szAll(idx);
end

ruinsChunks = cell(nChunks, 1);
codeChunks  = cell(nChunks, 1);
scoreChunks = cell(nChunks, 1);

% Reason code numeric IDs:
% 1=DECAYED, 2=NO_COVERAGE, 3=IN_SHADOW, 4=BELOW_HORIZON,
% 5=OUTSIDE_FIELD, 6=TOO_FAINT, 7=RUINS_OBSERVATION
parfor c = 1:nChunks
    alt  = altChunks{c};
    inc  = incChunks{c};
    raan = raanChunks{c};
    nu   = nuChunks{c};
    sz   = szChunks{c};
    m    = numel(alt);

    cRuins = false(m, 1);
    cCode  = zeros(m, 1, 'uint8');
    cScore = zeros(m, 1);

    % Step 1: Fast pre-filters (strictly matching serial rule precedence)
    mDecayed    = alt < minAltitude;
    mNoCov      = ~mDecayed & (inc < minInclination);
    mInShadow   = ~mDecayed & ~mNoCov & (alt < minSunlitAlt);

    cCode(mDecayed)  = 1;
    cCode(mNoCov)    = 2;
    cCode(mInShadow) = 3;

    % Step 2: Vectorized skyPosition ONLY on surviving sunlit candidates
    needPos = ~(mDecayed | mNoCov | mInShadow);
    if any(needPos)
        [az, el, rangeKm] = skyPosition(alt(needPos), inc(needPos), raan(needPos), nu(needPos));

        belowHor = el < minElevation;
        outField = ~belowHor & ((abs(az - pointAz) > fieldHalfWidth) | (abs(el - pointEl) > fieldHalfWidth));
        inField  = ~(belowHor | outField);

        posIdx = find(needPos);
        cCode(posIdx(belowHor)) = 4;
        cCode(posIdx(outField)) = 5;

        % Step 3: Vectorized streakScore ONLY on satellites inside FOV
        if any(inField)
            inIdx = posIdx(inField);
            s = streakScore(sz(inIdx), rangeKm(inField), el(inField));
            cScore(inIdx) = s;

            isRuin = s > scoreThreshold;
            cRuins(inIdx(isRuin)) = true;
            cCode(inIdx(isRuin))  = 7;
            cCode(inIdx(~isRuin)) = 6;
        end
    end

    ruinsChunks{c} = cRuins;
    codeChunks{c}  = cCode;
    scoreChunks{c} = cScore;
end

ruins   = vertcat(ruinsChunks{:});
allCode = vertcat(codeChunks{:});
score   = vertcat(scoreChunks{:});

labels = {'DECAYED', 'NO_COVERAGE', 'IN_SHADOW', 'BELOW_HORIZON', ...
          'OUTSIDE_FIELD', 'TOO_FAINT', 'RUINS_OBSERVATION'};
reasonCodes = labels(allCode)';
end
