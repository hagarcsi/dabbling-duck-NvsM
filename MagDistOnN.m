% MagDistOnN  –  distance between the accelerometer and the magnet (SURFACE)
%
% Surface version of MagDistUnN (diving). Part 1 of the video <->
% accelerometer sync:
%   For every digitized trial, computes the distance r(t) between the
%   accelerometer and the magnet centre, and the expected magnetometer
%   signal shape.
%
% Surface digitization (pt1..pt8):
%   Pt1 cols  1: 3 = Neck base
%   Pt2 cols  4: 6 = Tail base
%   Pt8 cols 22:24 = point on the duck DIRECTLY BELOW the accelerometer
%                    (the logger is on the back and not seen in the video).
%                    accelerometer = Pt8 + logUp (vertical). logUp changes
%                    only the distance r, not WHEN the logger passes the
%                    magnet (the 90 deg crossing).
%   (the logger point is called "Pt9" below, as in the diving code)
%   No Pt10/Pt11 on the surface (useDev = false).
%
% Magnet file (surface):
%   The magnets are ABOVE the water and not seen in the videos. Only the
%   black tape at the top of the frame is seen; it marks the MIDDLE of
%   the near magnet. pt1, pt2 = the two edges of the tape; their midpoint
%   = middle of the magnet along the wall. The magnet's height / distance
%   from the tape is not known: magOff moves the model magnet. It changes
%   the expected peak SHAPE, but hardly its TIME.
%   Error budget (swim ~0.5 m/s): 1 cm along the path (tape not exactly at
%   the magnet middle, or Pt8 not exactly below the logger) = ~20 ms;
%   magnet face 1 deg off lab X = ~4 ms.
%
% Extending Pt9 outside the frames where it was digitized:
%   The accelerometer is on the body, so its offset from the neck / tail
%   base is roughly constant over a short time. For each trial
%   separately, the 3D offset (Pt9 - ref) is averaged over the nOff
%   frames where both are digitized and that are CLOSEST to the gap
%   (first frames for the gap before Pt9, last frames for the gap after).
%   The offset is a 3D vector, so swim direction is already in it.
%   Neck is used first (closer to the accelerometer = smaller error),
%   tail base only where the neck is missing.
%
%   src (per frame): 0 = no data, 1 = Pt9 (or Pt10/Pt11 midpoint, see
%                    fromDev) digitized (or short gap filled),
%                    2 = estimated from neck, 3 = estimated from tail base
%
% Magnet:
%   A plate standing perpendicular to the floor (W x H x T), magnetized
%   through its thickness: axis = horizontal, normal to the broad face.
%   Broad face parallel to the wall (lab X). Its centre = tape midpoint
%   + magOff. r and s are measured from that centre (magC).
%
% Expected signal (all |B| up to a constant):
%   invr3 = 1/r^3                       (distance only, from magC)
%   Bdip  = point dipole at the magnet's volume centre
%   Bgrid = the whole plate as nW x nH x nT small dipoles, summed.
%           Best model at 10-30 cm, where the magnet is not a "point":
%           the top of the magnet (closer to the duck) weighs more.
%   (assumes Z = vertical)
%
% Anchor point – the "90 deg crossing":
%   s(t) = position along the swim path relative to the magnet
%          (projection of magnet->accelerometer on the path direction).
%   s = 0 when the vector to the magnet is at 90 deg to the path.
%   s is ~linear in time, so the crossing frame is found by a linear fit
%   of nFit frames, inside the data or EXTRAPOLATED outside it (can be a
%   negative frame, or after the last frame).
%   Tested by truncating 5 trials 0-20 frames after the true crossing
%   (pathMode 'X', nFit 35): mean error 1.1, max 2.6 frames.
%
% NOTE: coordinates are NOT flipped by swim direction (flg) here.
%       The magnet is in the raw camera frame, so the duck must stay in
%       the same frame.

function [MagOnN] = MagDistOnN()

close all

FR = 250;           % filming rate, fps
maxGap = 5;         % fill NaN gaps up to this many frames (linear)
smoothWin = 7;      % gaussian smoothing window, frames (~28 ms) ; 0 = off
nOff = 7;           % frames (nearest the gap) used for the neck/tail offset
                    % small = the extension joins Pt9 without a jump.
                    % (15 gave jumps of up to 4 cm at the seam, because
                    %  the offset slowly changes as the body moves)
maxSeam = 3;        % warn if the jump at a seam > maxSeam x normal step
useRefs = true;     % extend Pt9 using neck / tail base
useDev  = false;    % surface: no Pt10 / Pt11
logCols = 22:24;    % Pt8 = point directly below the accelerometer
logUp   = 0;        % m, accelerometer height above Pt8 (unknown; 0 = at Pt8)
devCols = {28:30, 31:33};   % Pt10, Pt11 columns in the xyzpts file
edgeFrames = 3;     % min this close to the start/end of the data = suspicious
nFit = 35;          % frames for the linear fit of s(t) (90 deg crossing)
                    % (tested: 15 -> mean err 2.9 / max 7.2 frames,
                    %          35 -> mean err 1.1 / max 2.6 frames)
pathMode = 'wall';  % direction for the 90 deg crossing:
                    %  'wall'   = along the magnet's face (parallel to the
                    %             wall) -> crossing = when the accelerometer
                    %             passes the magnet's centre line, normal to
                    %             its face. Follows the magnet even if the
                    %             wall is tilted vs the lab X axis
                    %  'X'      = lab X axis -> crossing = when the
                    %             accelerometer passes the magnet's X.
                    %             Same definition for all trials
                    %  'global' = main direction of the whole trajectory
                    %  'local'  = direction of motion near the crossing
                    %  (the crossing frame is sensitive to this choice,
                    %   ~1 frame per degree at r = 0.2 m)
dirWin = 30;        % frames nearest the crossing ('local' mode only)
maxExtrap = 40;     % warn if the crossing is extrapolated further than this
doPlot = true;

% magnet size (m) and grid for the field model
magW = 0.100;       % width (measured; digitized corners give 9.3 cm)
                    % [] = use the distance between the digitized corners
magH = 0.145;       % height (measured)
magT = 0.025;       % thickness (measured)
nGrid = [10 10 3];  % dipoles along width, height, thickness

% direction of the magnet's broad face (horizontal), used for its axis:
%   'corners' = from the 2 digitized corners. NOTE: only ~10 cm apart and
%               Y (depth from the cameras) is the noisiest axis (~3x X),
%               so the angle can be off by 10-25 deg
%   'wall'    = parallel to wallDir (the magnet was placed parallel to the
%               pool wall). Best: digitize 2 points FAR apart (>50 cm)
%               along a straight edge parallel to the wall, and put
%               their difference here
magFaceMode = 'wall';
wallFile = '';      % surface: no wall line digitized -> wallDir is used
wallCols = 7:12;
frontCols = [];     % surface: no front corner
wallDir = [1 0 0];  % magnet face parallel to lab X (the tape is only ~3 cm
                    % wide, too short to give a direction)
magOff  = [0 0 0];  % m, near magnet centre minus tape midpoint, X/Y only
                    % (X: the tape marks the magnet middle -> 0)
% TWO magnets facing each other across the lane, fitted by FitMagnetOnN
% (polarity +1 = same direction, as in the experiment: mean shape match
% 0.987 vs 0.87 with one magnet; gaps 0.6-0.9 m score
% about the same):
magZ    = 0.35;     % m, magnet centre height (lab Z; water ~0.05)
farGap  = 0.80;     % m, near -> far magnet along +Y (0 = near magnet only)
farPol  = 1;        % far magnet moment vs the near one: SAME direction (experiment)

folder    = 'C:\Users\hagar\OneDrive\Desktop\for Phd!\נטה אדומת ראש\שחייה על פני המים\נתוני תאוצה';   % duck digitizations (with Pt8)
magFolder = folder;          % tape digitization (magnetpts*), next to the duck digitizations
outFolder = 'C:\Users\hagar\OneDrive\Desktop\for Phd!\question3\surface';   % ONLY codes + results here
magFile   = 'magnetptsxyzpts.csv';

FN = {'duck1round1s1xyzpts.csv'
'duck1round3s1xyzpts.csv'
'duck1round3s2xyzpts.csv'
'duck1round3s3xyzpts.csv'
'duck1round3s4xyzpts.csv'
'duck4round1s1xyzpts.csv'
'duck4round1s2xyzpts.csv'
'duck4round1s3xyzpts.csv'
'duck4round1s4xyzpts.csv'
'duck4round1s5xyzpts.csv'
'duck4round2s1xyzpts.csv'
'duck5round1s1xyzpts.csv'
'duck5round1s3xyzpts.csv'
'duck5round1s4xyzpts.csv'
'duck5round1s5xyzpts.csv'};

refCols  = {1:3, 4:6};          % surface: neck = Pt1, tail base = Pt2
refName  = {'neck', 'tail'};

%% ---- Magnet centre ----
M = readmatrix(fullfile(magFolder, magFile));
M = M(:, 1:6);                                % pt1, pt2 = magnet corners
M = mean(M(all(~isnan(M), 2), :), 1);         % average all digitized rows
magC = (M(1:3) + M(4:6)) ./ 2;                % midpoint of the two corners
fprintf('Tape midpoint: [%.4f %.4f %.4f], tape width %.3f m\n', ...
        magC, norm(M(4:6) - M(1:3)));
magC = magC + magOff;                         % near magnet centre (model)
magC(3) = magZ;                               % height: fitted, not seen

% magnet frame: eW along the width (edge), eZ up, magAx = normal to face
eW = M(4:6) - M(1:3);
if isempty(magW), magW = norm(eW); end
fprintf('Magnet face from corners: %.1f deg from X (in XY)\n', atan2d(eW(2), eW(1)));
if strcmp(magFaceMode, 'wall')
    if ~isempty(wallFile)
        Wp = readmatrix(fullfile(magFolder, wallFile));
        Wp = Wp(:, wallCols);
        Wp = Wp(all(~isnan(Wp), 2), :);              % rows with both points
        dirs = Wp(:, 4:6) - Wp(:, 1:3);
        angs = atan2d(dirs(:,2), dirs(:,1));
        Wp = mean(Wp, 1);                            % average if several
        wallDir = Wp(4:6) - Wp(1:3);
        fprintf('Wall line: %d rows, angle spread between rows %.1f deg (std)\n', ...
            numel(angs), std(angs));
        fprintf('Wall line: %.1f cm long, %.1f deg from X (in XY)%s\n', ...
            100*norm(wallDir), atan2d(wallDir(2), wallDir(1)), ...
            repmat('  <-- short, angle less accurate', 1, double(norm(wallDir) < 0.3)));
    end
    if dot(wallDir, eW) < 0, wallDir = -wallDir; end
    eW = wallDir;
    eW(3) = 0;                                % face edge is horizontal
end
eW = eW ./ norm(eW);
eZ = [0 0 1] - dot([0 0 1], eW) .* eW;       % vertical, made exactly
eZ = eZ ./ norm(eZ);                          % perpendicular to the edge
magAx = cross(eW, eZ);
magAx = magAx ./ norm(magAx);
fprintf('Magnet axis (assumed): [%.3f %.3f %.3f]\n', magAx);

% magnet volume: from the top-back edge down by H, and from the back face
% toward the front by T. The front side comes from the front corner
% (frontCols); without it the thickness is centred on the back edge.
Mall = readmatrix(fullfile(magFolder, magFile));
tOff = -0.5;                                  % thickness fraction offset
if ~isempty(frontCols) && size(Mall, 2) >= frontCols(end)
    Fp = Mall(:, frontCols);
    Fp = Fp(all(~isnan(Fp), 2), :);
    if ~isempty(Fp)
        Fp = mean(Fp, 1);
        [dBack, kB] = min([norm(Fp - M(1:3)), norm(Fp - M(4:6))]);
        backC = M(3*kB-2 : 3*kB);
        frontSign = sign(dot(Fp - backC, magAx));
        magAx = frontSign .* magAx;           % axis now points to the front
        tOff = 0;                             % volume = back face -> front
        fprintf(['Front corner check: %.1f cm from the nearest back corner ' ...
                 '(magnet thickness %.1f cm)\n'], 100*dBack, 100*magT);
    end
end
magCentre = magC;                             % surface: volume centred on magC
[gw, gh, gt] = ndgrid(((1:nGrid(1)) - 0.5) ./ nGrid(1) - 0.5, ...
                      ((1:nGrid(2)) - 0.5) ./ nGrid(2) - 0.5, ...
                      ((1:nGrid(3)) - 0.5) ./ nGrid(3) + tOff);
magSrc = magC + magW .* gw(:) .* eW + magH .* gh(:) .* eZ + ...
         magT .* gt(:) .* magAx;              % [nSrc x 3] dipole positions
magMom = repmat(magAx, size(magSrc, 1), 1);   % moment of each dipole
if farGap > 0                                 % far magnet, across the lane
    magSrc = [magSrc; magSrc + farGap .* [0 1 0]];
    magMom = [magMom; farPol .* magMom];
    fprintf('Far magnet %.2f m along +Y, polarity %+d\n', farGap, farPol);
end
fprintf('Magnet %.1f x %.1f x %.1f cm, volume centre [%.4f %.4f %.4f]\n', ...
        100*[magW magH magT], magCentre);

%% ---- Loop over trials ----
problems = cell(0, 2);          % {file, reason} – skipped trials
MagOnN = struct('file', {});
for i = 1:numel(FN)
    f = fullfile(folder, FN{i});
    if ~isfile(f)
        problems(end+1, :) = {FN{i}, 'file not found'}; %#ok<AGROW>
        fprintf('%-24s SKIPPED: file not found\n', FN{i});
        continue
    end
    try
        A = readmatrix(f);
    catch err
        problems(end+1, :) = {FN{i}, ['could not read: ' err.message]}; %#ok<AGROW>
        fprintf('%-24s SKIPPED: could not read\n', FN{i});
        continue
    end
    if size(A, 2) < logCols(end)
        problems(end+1, :) = {FN{i}, sprintf('only %d columns (need %d, logger point = %d:%d)', size(A, 2), logCols(end), logCols(1), logCols(end))}; %#ok<AGROW>
        fprintf('%-24s SKIPPED: only %d columns\n', FN{i}, size(A, 2));
        continue
    end
    if ~any(all(~isnan(A(:, logCols)), 2))
        problems(end+1, :) = {FN{i}, 'logger point not digitized'}; %#ok<AGROW>
        fprintf('%-24s SKIPPED: Pt9 not digitized\n', FN{i});
        continue
    end
    nF = size(A, 1);
    frame = (1:nF)';
    t = (frame - 1) ./ FR;                    % s, frame 1 = 0

    % --- Pt9 as digitized (gaps filled, smoothed) ---
    Praw = A(:, logCols) + [0 0 logUp];   % accelerometer = Pt8 + logUp
    [P9, a9, b9] = cleanPoint(Praw, maxGap, smoothWin);

    % --- Pt10 + Pt11 on the logger: midpoint replaces Pt9 where both exist ---
    fromDev = false(nF, 1);
    devInfo = struct('nFrames', 0, 'offset', [NaN NaN NaN], 'nOverlap', 0, ...
                     'distMean_mm', NaN, 'distSD_mm', NaN, 'seamMax_mm', NaN, ...
                     'nOnlyPt10', 0, 'nOnlyPt11', 0);
    if useDev && size(A, 2) >= devCols{2}(end)
        D10 = cleanPoint(A(:, devCols{1}), maxGap, smoothWin);
        D11 = cleanPoint(A(:, devCols{2}), maxGap, smoothWin);
        both = ~isnan(D10(:,1)) & ~isnan(D11(:,1));
        if nnz(both) >= 3
            Pd = (D10 + D11) ./ 2;
            % precision: raw distance between the 2 points (rigid logger)
            dRaw = vecnorm(A(:, devCols{1}) - A(:, devCols{2}), 2, 2);
            devInfo.distMean_mm = 1000 * mean(dRaw, 'omitnan');
            devInfo.distSD_mm   = 1000 * std(dRaw, 'omitnan');
            ov = both & ~isnan(P9(:,1));
            if nnz(ov) >= 3
                dOff = mean(P9(ov,:) - Pd(ov,:), 1);
            else
                dOff = [0 0 0];
                fprintf('%-24s NOTE: Pt10/Pt11 do not overlap Pt9 - midpoint used without offset\n', FN{i});
            end
            P9old = P9;
            P9(both,:) = Pd(both,:) + dOff;
            fromDev = both;
            % only ONE of the two visible: that point + its mean offset to the
            % (Pt9-aligned) midpoint, measured on the frames that have both
            nOne = [0 0];
            Dq = {D10, D11};
            for q = 1:2
                only = ~isnan(Dq{q}(:,1)) & ~both;
                if any(only)
                    qOff = mean(Pd(both,:) + dOff - Dq{q}(both,:), 1);
                    P9(only,:) = Dq{q}(only,:) + qOff;
                    fromDev = fromDev | only;
                    nOne(q) = nnz(only);
                end
            end
            devInfo.nOnlyPt10 = nOne(1);
            devInfo.nOnlyPt11 = nOne(2);
            % jump where the logger points meet the old Pt9 (should be ~noise)
            k  = find(fromDev(1:end-1) ~= fromDev(2:end) & ...
                      ~isnan(P9old(1:end-1,1)) & ~isnan(P9old(2:end,1)));   % seam between k and k+1
            jm = vecnorm(P9(k+1,:) - P9(k,:), 2, 2);
            devInfo.nFrames = nnz(both);
            devInfo.offset = dOff;
            devInfo.nOverlap = nnz(ov);
            if ~isempty(jm), devInfo.seamMax_mm = 1000 * max(jm); end
            a9 = find(~isnan(P9(:,1)), 1, 'first');
            b9 = find(~isnan(P9(:,1)), 1, 'last');
            stepOld = 1000 * median(vecnorm(diff(P9old), 2, 2), 'omitnan');   % normal step per frame
            if any(nOne)
                fprintf('%-24s single accelerometer point used on %d frames (only Pt10) + %d (only Pt11)\n', FN{i}, nOne(1), nOne(2));
            end
            fprintf(['%-24s Pt10/Pt11 midpoint on %d frames | Pt10-Pt11 = %.1f +- %.1f mm (SD = digitizing precision) | ' ...
                     'offset to Pt9 %.1f mm | max jump at seam %.1f mm (normal step %.1f mm)\n'], ...
                FN{i}, devInfo.nFrames, devInfo.distMean_mm, devInfo.distSD_mm, 1000*norm(dOff), devInfo.seamMax_mm, stepOld);
        end
    end
    P = P9;
    src = zeros(nF, 1);
    src(~isnan(P(:,1))) = 1;

    % --- extend with neck / tail base ---
    offInfo = struct('ref', {}, 'side', {}, 'offset', {}, 'err', {}, ...
                     'nUsed', {}, 'frames', {});
    if useRefs && ~isempty(a9)
        for q = 1:numel(refCols)
            R = cleanPoint(A(:, refCols{q}), maxGap, smoothWin);
            both = find(~isnan(R(:,1)) & ~isnan(P9(:,1)));
            if numel(both) < 3, continue, end

            for side = {'before', 'after'}
                if strcmp(side{1}, 'before')
                    use  = both(1 : min(nOff, numel(both)));
                    gapF = (1 : a9-1)';
                else
                    use  = both(max(1, end-nOff+1) : end);
                    gapF = (b9+1 : nF)';
                end
                off = P9(use,:) - R(use,:);
                mOff = mean(off, 1);
                err = sqrt(sum((off - mOff).^2, 2));   % fit error, m

                % fill only frames still empty and where the ref exists
                fill = gapF(src(gapF) == 0 & ~isnan(R(gapF,1)));
                P(fill,:) = R(fill,:) + mOff;
                src(fill) = 1 + q;

                if ~isempty(fill)
                    offInfo(end+1) = struct('ref', refName{q}, ...
                        'side', side{1}, 'offset', mOff, ...
                        'err', [mean(err) max(err)], ...
                        'nUsed', numel(use), 'frames', fill([1 end])'); %#ok<AGROW>
                end
            end
        end
    end

    % --- jump where the extension meets the real Pt9 (should be ~1 step) ---
    seamJ = [NaN NaN];
    if a9 > 1 && ~isnan(P(a9-1, 1))
        seamJ(1) = norm(P(a9,:) - P(a9-1,:));
    end
    if b9 < nF && ~isnan(P(b9+1, 1))
        seamJ(2) = norm(P(b9+1,:) - P(b9,:));
    end
    st = sqrt(sum(diff(P9(a9:b9,:)).^2, 2));
    stepMed = median(st(~isnan(st)));

    % --- distance and expected signal ---
    D = P - magC;
    r = sqrt(sum(D.^2, 2));
    invr3 = 1 ./ r.^3;
    Bdip  = vecnorm(dipoleField(P, magCentre, magAx), 2, 2);
    Bgrid = vecnorm(dipoleField(P, magSrc, magMom), 2, 2);   % both magnets
    [~, iG] = max(Bgrid);

    valid = find(src > 0);
    f1 = valid(1);  f2 = valid(end);
    [rMin, iMin] = min(r);
    atEdge = (iMin - f1 < edgeFrames) || (f2 - iMin < edgeFrames);
    [~, iB] = max(Bdip);

    % --- 90 deg crossing: s(t) along the swim path ---
    % path direction: first from the whole trajectory, then refined from
    % the dirWin frames nearest the crossing (the LOCAL direction of motion
    % is what defines "perpendicular" at the closest approach)
    switch pathMode
        case 'wall',  u = eW .* sign(eW(1) + (eW(1) == 0)); nIter = 1;  % points to +X
        case 'X',     u = [1 0 0];             nIter = 1;
        case 'global',u = pathDir(D(valid, :)); nIter = 1;
        case 'local', u = pathDir(D(valid, :)); nIter = 3;
    end
    for iter = 1:nIter
        s = D * u';                            % m, along the path
        sv = s(valid);
        k = find(sign(sv(1:end-1)) ~= sign(sv(2:end)), 1);
        if ~isempty(k)                         % crossing inside the data
            c0 = max(1, min(k - floor(nFit/2), numel(valid) - nFit + 1));
            use = valid(c0 : min(c0 + nFit - 1, numel(valid)));
            crossMode = 'data';
        elseif abs(sv(1)) <= abs(sv(end))      % magnet is before the data
            use = valid(1 : min(nFit, numel(valid)));
            crossMode = 'extrap-before';
        else                                   % magnet is after the data
            use = valid(max(1, end-nFit+1) : end);
            crossMode = 'extrap-after';
        end
        pf = polyfit(frame(use), s(use), 1);
        fCross = -pf(2) / pf(1);               % fractional frame (can be < 1)
        if strcmp(pathMode, 'local')           % refine from nearby frames
            [~, ord] = sort(abs(frame(valid) - fCross));
            near = valid(sort(ord(1 : min(dirWin, numel(ord)))));
            u = pathDir(D(near, :));
        end
    end
    % --- comparison: crossing with BOTH fixed directions, every time ---
    uWall = eW .* sign(eW(1) + (eW(1) == 0));
    fCrossWall = crossFrame(D, frame, valid, uWall, nFit);
    fCrossX    = crossFrame(D, frame, valid, [1 0 0], nFit);

    extrapBy = max([0, f1 - fCross, fCross - f2]);
    % distance from the magnet at the crossing (data or extrapolated)
    Pc = interp1(frame(use), P(use,:), fCross, 'linear', 'extrap');
    rCross = norm(Pc - magC);

    % --- store ---
    MagOnN(i).file    = FN{i};
    MagOnN(i).frame   = frame;
    MagOnN(i).t       = t;
    MagOnN(i).P       = P;          % accelerometer position (incl. estimated)
    MagOnN(i).Praw    = Praw;       % Pt9 as digitized
    MagOnN(i).src     = src;        % 0 none,1 Pt9,2 neck,3 tail
    MagOnN(i).fromDev = fromDev;    % true = frame uses the Pt10/Pt11 midpoint (src is 1 there)
    MagOnN(i).devInfo = devInfo;    % Pt10/Pt11 use + precision (mm)
    MagOnN(i).offInfo = offInfo;    % offsets used + fit error (m)
    MagOnN(i).seamJump = seamJ;     % jump at [start end] seam, m (NaN = none)
    MagOnN(i).stepMed  = stepMed;   % typical Pt9 step per frame, m
    MagOnN(i).D       = D;          % vector magnet -> accelerometer
    MagOnN(i).r       = r;          % distance, m
    MagOnN(i).invr3   = invr3;      % expected signal shape, 1/m^3
    MagOnN(i).Bdip    = Bdip;       % point dipole at volume centre (a.u.)
    MagOnN(i).fBdip   = iB;         % frame of max Bdip
    MagOnN(i).Bgrid   = Bgrid;      % whole-plate model (a.u.)  <- main
    MagOnN(i).fBgrid  = iG;         % frame of max Bgrid
    MagOnN(i).s       = s;          % position along the path vs magnet, m
    MagOnN(i).pathDir = u;          % path direction used for s
    MagOnN(i).fCross  = fCross;     % 90 deg crossing frame (fractional)
    MagOnN(i).tCross  = (fCross - 1) / FR;  % s, same time base as t
    MagOnN(i).crossMode = crossMode;% 'data' / 'extrap-before' / 'extrap-after'
    MagOnN(i).extrapBy = extrapBy;  % frames outside the data (0 = inside)
    MagOnN(i).fCrossWall = fCrossWall;  % crossing along the magnet face
    MagOnN(i).fCrossX    = fCrossX;     % crossing along lab X
    MagOnN(i).rCross  = rCross;     % distance at the crossing, m
    MagOnN(i).speed   = abs(pf(1)) * FR;    % m/s along the path
    MagOnN(i).valid   = [f1 f2];    % first/last frame with any estimate
    MagOnN(i).validPt9 = [a9 b9];   % first/last frame with real Pt9
    MagOnN(i).rMin    = rMin;
    MagOnN(i).fMin    = iMin;       % frame of closest approach
    MagOnN(i).tMin    = t(iMin);
    MagOnN(i).srcMin  = src(iMin);  % was the min on real Pt9 (1) or estimated?
    MagOnN(i).atEdge  = atEdge;     % true = closest point not inside the data

    % --- report ---
    flag = '';
    if atEdge, flag = '  <-- min at edge, peak may be cut'; end
    if src(iMin) > 1, flag = [flag '  (min from ' refName{src(iMin)-1} ')']; end
    fprintf('%-24s Pt9 %3d-%3d, all %3d-%3d | r_min = %.3f m at frame %3d%s\n', ...
            FN{i}, a9, b9, f1, f2, rMin, iMin, flag);
    xflag = '';
    if extrapBy > maxExtrap, xflag = '  <-- far extrapolation, check!'; end
    fprintf('    90deg crossing at frame %6.1f (%s, %4.1f frames outside data) | r = %.3f m%s\n', ...
            fCross, crossMode, extrapBy, rCross, xflag);
    fprintf('    max: Bdip at %3d | Bgrid at %3d\n', iB, iG);
    fprintf('    crossing minus Bgrid peak:  wall %+5.1f frames | X %+5.1f frames\n', ...
            fCrossWall - iG, fCrossX - iG);
    seamTxt = {'before Pt9 starts', 'after Pt9 ends'};
    for k = 1:2
        if seamJ(k) > maxSeam * stepMed
            fprintf('    <-- jump of %.1f cm at the seam (normal step %.1f cm): check the extension %s\n', ...
                100*seamJ(k), 100*stepMed, seamTxt{k});
        end
    end
    for k = 1:numel(offInfo)
        fprintf('    %-4s %-6s frames %3d-%3d | offset err mean %.1f / max %.1f cm\n', ...
            offInfo(k).ref, offInfo(k).side, offInfo(k).frames, ...
            100*offInfo(k).err);
    end
end

MagOnN(arrayfun(@(s) isempty(s.file), MagOnN)) = [];   % drop skipped files

%% ---- Summary: which crossing definition sits closer to the Bgrid peak ----
if ~isempty(MagOnN)
    dW = [MagOnN.fCrossWall] - [MagOnN.fBgrid];
    dX = [MagOnN.fCrossX]    - [MagOnN.fBgrid];
    fprintf('\nCrossing minus Bgrid peak, all %d trials (frames):\n', numel(MagOnN));
    fprintf('   wall : mean %+5.1f | mean |diff| %4.1f | max |diff| %4.1f\n', ...
            mean(dW), mean(abs(dW)), max(abs(dW)));
    fprintf('   X    : mean %+5.1f | mean |diff| %4.1f | max |diff| %4.1f\n', ...
            mean(dX), mean(abs(dX)), max(abs(dX)));
    fprintf('   (smaller |diff| = that definition follows the magnetic peak better)\n');
end

%% ---- Report skipped files (screen + text file to fix later) ----
probFile = fullfile(outFolder, 'MagDistOnN_problems.txt');
if isempty(problems)
    fprintf('\nAll %d files processed.\n', numel(FN));
    if isfile(probFile), delete(probFile); end      % no stale list
else
    fprintf('\n%d of %d files SKIPPED (list saved to %s):\n', ...
            size(problems, 1), numel(FN), probFile);
    fid = fopen(probFile, 'w', 'n', 'UTF-8');
    fprintf(fid, 'MagDistOnN – skipped files, %s\n', datestr(now));
    fprintf(fid, 'Folder: %s\n\n', folder);
    for k = 1:size(problems, 1)
        fprintf('   %-24s %s\n', problems{k, :});
        fprintf(fid, '%-24s %s\n', problems{k, :});
    end
    fclose(fid);
end

%% ---- Plots: r(t) and 1/r^3, colored by source ----
if doPlot
    cols = [0 0 0; 0.85 0.45 0; 0 0.45 0.75];   % Pt9, neck, tail
    for i = 1:numel(MagOnN)
        S = MagOnN(i);
        % A: distance | B: expected signal | C: position along X
        %   line color = where the accelerometer position came from
        %   (black = Pt9 digitized, orange = from neck, blue = from tail)
        %   gray dotted lines = first/last frame of real Pt9
        %   magenta dashed line = 90 deg crossing (passing the magnet's X)
        figure('Name', S.file, 'Color', 'w');
        xl = [min(S.valid(1), floor(S.fCross)) - 5, ...
              max(S.valid(2), ceil(S.fCross)) + 5];
        for p = 1:3
            subplot(3,1,p); hold on
            switch p
                case 1, y = S.r;
                case 2, y = S.invr3 ./ max(S.invr3);
                case 3, y = S.s;
            end
            hs = gobjects(1, 3);
            for q = 1:3
                yq = y; yq(S.src ~= q) = NaN;
                hs(q) = plot(S.frame, yq, '-', 'Color', cols(q,:), 'LineWidth', 1.6);
            end
            xline(S.validPt9, ':', 'Color', [0.5 0.5 0.5]);
            xline(S.fCross, 'm--', 'LineWidth', 1.2);
            xlim(xl); box on
            switch p
                case 1
                    plot(S.fMin, S.r(S.fMin), 'ro', 'MarkerFaceColor', 'r');
                    ylabel('r (m)');
                    title({strrep(S.file, '_', '\_'), ...
                        'A. Distance accelerometer - magnet  (red dot = minimum)'});
                    legend(hs, {'Pt9 digitized', 'from neck', 'from tail'}, ...
                        'Location', 'best');
                case 2
                    h1 = plot(S.frame, S.Bdip ./ max(S.Bdip), ':', ...
                        'Color', [0.3 0.3 0.3], 'LineWidth', 1.4);
                    h2 = plot(S.frame, S.Bgrid ./ max(S.Bgrid), '-', ...
                        'Color', [0.6 0.6 0.6], 'LineWidth', 1.2);
                    ylabel('normalized (max = 1)');
                    title('B. Expected magnetometer signal');
                    legend([hs(1) h1 h2], {'1/r^3 (color = source)', ...
                        'B point dipole', 'B whole plate'}, 'Location', 'best');
                case 3
                    yline(0, 'k:');
                    plot(S.fCross, 0, 'mo', 'MarkerFaceColor', 'm');
                    ylabel('s (m)'); xlabel(sprintf('frame (%d fps)', FR));
                    title(sprintf('C. Position along the path vs magnet (pathMode ''%s'', 0 = passing the magnet)', pathMode));
            end
        end
    end
end

save(fullfile(outFolder, 'MagDistOnN_results.mat'), 'MagOnN', 'magC', ...
     'magAx', 'magCentre', 'magSrc', 'problems');
end

%% ---- helper: field of equal dipoles (moment along ax), summed ----
% P   : [nF x 3] field points,  src : [nS x 3] dipole positions
% B   : [nF x 3], arbitrary units (only the shape matters)
% ax  : [1 x 3] same moment for all, or [nS x 3] one per dipole
function B = dipoleField(P, src, ax)
B = zeros(size(P));
if size(ax, 1) == 1, ax = repmat(ax, size(src, 1), 1); end
for k = 1:size(src, 1)
    d = P - src(k,:);
    r = sqrt(sum(d.^2, 2));
    md = (d * ax(k,:)') ./ r;                  % m . d_hat
    B = B + (3 .* md .* d ./ r - ax(k,:)) ./ r.^3;
end
B = B ./ size(src, 1);
end

%% ---- helper: 90 deg crossing frame for a fixed direction u ----
% same method as in the main loop: s = position along u, linear fit of
% nFit frames around (or nearest to) s = 0
function fCross = crossFrame(D, frame, valid, u, nFit)
s = D * u';
sv = s(valid);
k = find(sign(sv(1:end-1)) ~= sign(sv(2:end)), 1);
if ~isempty(k)
    c0 = max(1, min(k - floor(nFit/2), numel(valid) - nFit + 1));
    use = valid(c0 : min(c0 + nFit - 1, numel(valid)));
elseif abs(sv(1)) <= abs(sv(end))
    use = valid(1 : min(nFit, numel(valid)));
else
    use = valid(max(1, end-nFit+1) : end);
end
pf = polyfit(frame(use), s(use), 1);
fCross = -pf(2) / pf(1);
end

%% ---- helper: main direction of a set of points (PCA), pointing to +X ----
function u = pathDir(X)
[~, ~, V] = svd(X - mean(X, 1), 'econ');
u = V(:, 1)';
if u(1) < 0, u = -u; end
end

%% ---- helper: fill short gaps + smooth, inside the digitized range ----
function [Pc, a, b] = cleanPoint(P, maxGap, win)
Pc = P;
ok = ~isnan(P(:,1));
a = find(ok, 1, 'first');
b = find(ok, 1, 'last');
if isempty(a), return, end
Pc(a:b,:) = fillmissing(P(a:b,:), 'linear', 'MaxGap', maxGap);
if win > 0
    gap = isnan(Pc(:,1));                        % long gaps stay NaN
    Pc(a:b,:) = smoothdata(Pc(a:b,:), 'gaussian', win, 'omitnan');
    Pc(gap,:) = NaN;
end
end