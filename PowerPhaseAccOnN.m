% PowerPhaseAccOnN  –  SURFACE: acceleration in the power phase, video vs
% logger, and an estimate of the magnet X from the acceleration itself.
%
% Surface version of PowerPhaseAccUnN (diving). Differences:
%   - logger acceleration straight from the logger csv (accX/Y/Z, g),
%     gravity removed by subtracting a 1 s moving mean (no calibration
%     windows are known for the surface files). The logger axis that is
%     "forward" (and its sign) is chosen from the data: the one whose
%     acceleration matches the video best over all trials.
%   - video: Pt8 (point below the logger), 10 Hz low-pass with the same
%     straight-line edge padding as the diving code, acceleration along
%     the mean tail -> neck direction (Pt2 -> Pt1).
%
% MAGNET X FROM THE ACCELERATION:
%   The magnetic sync (tauX, MagSyncOnN) puts the magnets at the tape X.
%   If they are really dx further along +X, the true offset is
%       tau_true = tauX - sign(vx) * dx / |v|
%   (later video crossing for a duck swimming toward +X). So for every
%   trial the lag that best aligns the video and logger ACCELERATION
%   (tauAcc, searched in tauX +- maxLagAcc) is compared with tauX:
%       tauAcc - tauX = b - dx * sign(vx) / |v|
%   A straight-line fit over the trials gives dx (slope) and b (a common
%   delay, e.g. logger filtering). Swims in both directions are needed.
%
% Power-phase frames: summary sheet "סיכום עבודה נטות.xlsx" (Sheet1) =
% frms in HemiduckOnN = orange in the lab notebook.

function [Cmp, Xfit] = PowerPhaseAccOnN()

close all

FR    = 250;        % video, fps
FRacc = 100;        % logger, Hz
g0    = 9.81;
folder    = 'C:\Users\hagar\OneDrive\Desktop\for Phd!\question3\surface';
accFolder = 'C:\Users\hagar\OneDrive\Desktop\for Phd!\נטה אדומת ראש\שחייה על פני המים\נתוני תאוצה';
accCols   = 4:6;    % accX, accY, accZ (g)

cutHz     = 5;      % low-pass (Hz), video position AND accelerometer.
                    % 10 Hz (diving) left the surface video acceleration
                    % dominated by digitizing noise (SD 4-10 m/s^2 vs ~1 in
                    % the accelerometer); the stroke is ~2.5 Hz, so 5 Hz keeps it
vidPts    = {'Preal'};  % video point(s), averaged per frame:
                    %  'Preal' = Pt8 ONLY where really digitized (no neck/tail
                    %  extension: its seams made false speed swings of 0.2-0.9 m/s)
                    %  'P' = Pt8 incl. extension, 1:3 = neck, 4:6 = tail base.
                    %  (Averaging points with different coverage made jumps.)
minFracPt8 = 0.9;   % power-phase windows with less real Pt8 are not compared
%  old: {'P', 1:3, 4:6}  logger point (Pt8,
                    % with its neck/tail extension), neck (Pt1), tail base (Pt2)
gravWin   = 1.0;    % s, moving mean subtracted from the logger = gravity
padFrames = 60;  padFit = 15;     % video edge fix (as in the diving code)
maxLagAcc = 0.15;   % s, search range of the acceleration lag around tauX
                    % (< half a stroke cycle ~0.4 s, so no cycle slip)
lagStep   = 0.002;  % s
minCorrAcc = 0.5;   % trials with a poorer acceleration match: not used for dx
useXfit   = true;   % correct tau with the fitted dx for the power phase
useDuckFit = true;  % dx from the per-duck model (repeats of a duck are not independent)
shiftMax  = 15;     % frames, sync sensitivity range (as diving)
accSource = 'calibrated';   % 'calibrated' (ResOnA) or 'raw' (csv)
calAxis   = 'world';        % 'world' = horizontal forward (AccWorld, pitch
                            % removed) | 'sensorForward' = ForwardRaw
useFitAxis = false; % true = forward = fitted sensor direction (raw only)
doPlot    = true;
doDiag    = true;   % size check + speed plot per trial (was DiagAccOnN):
                    % SD of the forward acceleration, video vs accelerometer,
                    % over the frames with real Pt8 (does not depend on the
                    % sync), and speed (video vs integrated accelerometer,
                    % each minus its mean) -> PNG in folder\diag

PP = {
'duck1round1s1xyzpts.csv'    79  126
'duck1round3s1xyzpts.csv'   120  158
'duck1round3s2xyzpts.csv'    49   95
'duck1round3s2xyzpts.csv'   151  196
'duck1round3s3xyzpts.csv'    43   91
'duck1round3s4xyzpts.csv'    58  106
'duck4round1s1xyzpts.csv'    50   93
'duck4round1s2xyzpts.csv'    81  114
'duck4round1s3xyzpts.csv'    75  114
'duck4round1s4xyzpts.csv'   117  153
'duck4round1s5xyzpts.csv'    70  106
'duck4round2s1xyzpts.csv'   152  193
'duck5round1s1xyzpts.csv'   148  194
'duck5round1s3xyzpts.csv'   112  158
'duck5round1s4xyzpts.csv'   138  181
'duck5round1s5xyzpts.csv'    96  140
};

load(fullfile(folder, 'MagDistOnN_results.mat'), 'MagOnN');
load(fullfile(folder, 'MagSyncOnN_results.mat'), 'Sync');
[bV, aV] = butter(4, cutHz / (FR/2));
[bA, aA] = butter(4, cutHz / (FRacc/2));

%% ---- accelerometer files: acceleration without gravity, read once ----
%   accSource 'calibrated': from analyze_peaks_and_calibration_OnN
%     (<file>_acce_results.mat, ResOnA.AccWorld = gravity tracked with the
%     gyro, columns [forward horizontal, lateral, up]) -> axis +X = forward
%   accSource 'raw': sensor axes, gravity = 1 s moving mean
L = struct('file', {}, 't', {}, 'a', {});
for f = unique({Sync.accFile})
    [~, nm] = fileparts(f{1});
    resF = fullfile(folder, [nm '_acce_results.mat']);
    if strcmp(accSource, 'calibrated') && isfile(resF)
        R = load(resF, 'ResOnA');  R = R.ResOnA;
        a = R.AccWorld;                                     % m/s^2
        if strcmp(calAxis, 'sensorForward'), a(:,1) = R.Acceleration(:,1); end
    else
        if strcmp(accSource, 'calibrated'), fprintf('NOTE: %s not found - raw used\n', resF); end
        A = readCols(fullfile(accFolder, f{1}), accCols);
        a = (A - movmean(A, round(gravWin * FRacc))) .* g0;   % m/s^2, no gravity
    end
    a = filtfilt(bA, aA, fillmissing(a, 'linear'));
    L(end+1) = struct('file', f{1}, 't', (0:size(a,1)-1)' ./ FRacc, 'a', a); %#ok<AGROW>
end

%% ---- video acceleration per trial ----
Tr = struct('file', {}, 'aVid', {}, 'vVid', {}, 'ok', {}, 't', {}, 'S', {}, 'L', {}, 'vx', {});
for S = Sync
    V = MagOnN(strcmp({MagOnN.file}, S.file));
    A = readmatrix(fullfile(accFolder, S.file));
    E = A(:, 1:3) - A(:, 4:6);                        % tail base -> neck
    Eu = E ./ vecnorm(E, 2, 2);
    Em = mean(Eu, 1, 'omitnan');  Em = Em ./ norm(Em);
    % forward speed / acceleration of every body point in vidPts, each
    % filtered on its own, then AVERAGED per frame (the body is ~rigid for
    % forward motion, so averaging cuts the digitizing noise)
    nF = size(V.P, 1);
    vAll = nan(nF, numel(vidPts));  aAll = vAll;  vxAll = vAll;
    for p = 1:numel(vidPts)
        if strcmp(vidPts{p}, 'P'), P = V.P;
        elseif strcmp(vidPts{p}, 'Preal'), P = V.P;  P(V.src ~= 1, :) = NaN;
        else, P = A(:, vidPts{p}); end
        [vv, aa, vx] = pointKin(P, bV, aV, FR, padFrames, padFit);
        vAll(:,p) = vv * Em';  aAll(:,p) = aa * Em';  vxAll(:,p) = vx;
    end
    okP = ~isnan(V.P(:,1));                           % frames with the logger point
    Tr(end+1) = struct('file', S.file, 'aVid', mean(aAll, 2, 'omitnan'), ...
        'vVid', mean(vAll, 2, 'omitnan'), ...
        'ok', okP & ~isnan(mean(aAll, 2, 'omitnan')), 't', V.t, 'S', S, ...
        'L', find(strcmp({L.file}, S.accFile)), ...
        'vx', median(vxAll(okP, 1), 'omitnan')); %#ok<AGROW>
end

%% ---- which logger axis is forward? best mean match over all trials ----
axName = {'+X', '-X', '+Y', '-Y', '+Z', '-Z'};
mc = zeros(1, 6);
for q = 1:6
    cq = arrayfun(@(T) accLag(T, L(T.L), q, maxLagAcc, lagStep), Tr);
    mc(q) = mean(cq);
end
[~, qBest] = max(mc);
if strcmp(accSource, 'calibrated'), qBest = 1; end   % calibrated: forward = +X, by construction
fprintf('Accelerometer forward axis: mean best correlation with the video per axis:\n');
for q = 1:6, fprintf('   %s %.2f', axName{q}, mc(q)); end
fprintf('\n   best single axis: %s\n', axName{qBest});
% forward = the sensor DIRECTION (any mix of X/Y/Z) that best reproduces the
% video forward acceleration, least squares over all trials at the
% magnetic sync. The logger sits fixed on the back, so one direction.
Ys = [];  As = [];
for T = Tr
    tv = T.t(T.ok);  av = T.aVid(T.ok);
    m = interp1(L(T.L).t, L(T.L).a, tv + T.S.tauX);
    u = all(~isnan(m), 2) & ~isnan(av);
    Ys = [Ys; av(u)];  As = [As; m(u, :)]; %#ok<AGROW>
end
wF = As \ Ys;
r2 = 1 - sum((Ys - As*wF).^2) / sum((Ys - mean(Ys)).^2);
fprintf('   fitted forward direction in the sensor: [%.2f %.2f %.2f] (gain %.2f), R^2 = %.2f\n', ...
    wF ./ norm(wF), norm(wF), r2);
if useFitAxis
    qBest = wF(:)' ./ norm(wF);
    axName{end+1} = 'fit';
    cq = arrayfun(@(T) accLag(T, L(T.L), qBest, maxLagAcc, lagStep), Tr);
    fprintf('   -> using the fitted direction (mean best correlation %.2f)\n', mean(cq));
else
    fprintf('   -> using %s\n', axName{qBest});
end

%% ---- acceleration lag per trial, and dx ----
nT = numel(Tr);
cA = nan(1, nT);  tauAcc = cA;
for i = 1:nT
    [cA(i), tauAcc(i)] = accLag(Tr(i), L(Tr(i).L), qBest, maxLagAcc, lagStep);
end
tauX = arrayfun(@(T) T.S.tauX, Tr);
spd  = arrayfun(@(T) MagOnN(strcmp({MagOnN.file}, T.file)).speed, Tr);
sx   = sign([Tr.vx]);
d    = tauAcc - tauX;                                  % s
use  = cA >= minCorrAcc & ~isnan(d);
xr   = sx ./ spd;                                      % s/m
Xfit = struct('dx', NaN, 'b', NaN, 'dxCI', [NaN NaN], 'n', nnz(use));
fprintf('\nAcceleration lag vs magnetic sync, per trial:\n');
for i = 1:nT
    fprintf('   %-24s swim %s %.2f m/s | acc match %.2f | tauAcc - tauX %+6.1f ms%s\n', ...
        Tr(i).file, axName{1 + (sx(i) < 0)}, spd(i), cA(i), 1000*d(i), ...
        repmat('   (not used)', 1, ~use(i)));
end
if nnz(use) >= 4 && numel(unique(sx(use))) == 2
    X = [ones(nnz(use),1), -xr(use)'];
    [bb, bint] = regress(d(use)', X);
    Xfit.b = bb(1);  Xfit.dx = bb(2);  Xfit.dxCI = bint(2,:);
    fprintf(['\nMAGNET X: dx = %+.1f cm from the tape (95%% CI %+.1f .. %+.1f cm), ' ...
             'common delay b = %+.1f ms, %d trials\n'], 100*Xfit.dx, 100*Xfit.dxCI, 1000*Xfit.b, nnz(use));
    for s = [1 -1]
        k = use & sx == s;
        fprintf('   swims toward %s: tauAcc - tauX = %+.1f +- %.1f ms (n=%d)\n', ...
            axName{1 + (s < 0)}, 1000*mean(d(k)), 1000*std(d(k)), nnz(k));
    end

    % --- PER-DUCK model: repeats of one duck are not independent ---
    %   tauAcc - tauX = c_duck - dx * sign(vx)/|v|
    %   c_duck = this duck's own delay: logger mounting, and where Pt8 sits
    %   along the body vs the logger (an offset e along the body moves the
    %   logger e/|v| earlier in BOTH swim directions, so it goes into
    %   c_duck, not into dx). dx (magnets) is shared by all ducks.
    %   CI from a cluster bootstrap: whole ducks resampled.
    duckNo = cellfun(@(f) str2double(regexp(f, 'duck(\d+)', 'tokens', 'once')), {Tr.file});
    [Xfit.dxDuck, Xfit.cDuck, Xfit.ducks] = duckFit(d(use), xr(use), duckNo(use));
    rng(1);  nB = 2000;  dxB = nan(nB, 1);  uD = unique(duckNo(use));
    dU = d(use);  xU = xr(use);  kU = duckNo(use);
    for bI = 1:nB                                   % resample ducks AND their trials
        pick = uD(randi(numel(uD), 1, numel(uD)));
        ii = [];  lab = [];
        for q = 1:numel(pick)
            m = find(kU == pick(q));  m = m(randi(numel(m), 1, numel(m)));
            ii = [ii, m];  lab = [lab, q * ones(1, numel(m))]; %#ok<AGROW>
        end
        if numel(unique(sign(xU(ii)))) < 2, continue, end
        dxB(bI) = duckFit(dU(ii), xU(ii), lab);
    end
    Xfit.dxDuckCI = prctile(dxB, [2.5 97.5]);
    fprintf('\nMAGNET X, per-duck model: dx = %+.1f cm (cluster-bootstrap 95%% CI %+.1f .. %+.1f cm)\n', ...
        100*Xfit.dxDuck, 100*Xfit.dxDuckCI);
    for q = 1:numel(Xfit.ducks)
        k = use & duckNo == Xfit.ducks(q);
        fprintf('   duck %d: own delay %+.1f ms (%d trials: %d toward +X, %d toward -X)\n', ...
            Xfit.ducks(q), 1000*Xfit.cDuck(q), nnz(k), nnz(k & sx > 0), nnz(k & sx < 0));
    end
    if useDuckFit, Xfit.dx = Xfit.dxDuck; end
else
    fprintf('\nNot enough good trials in both directions to fit dx.\n');
    useXfit = false;
end

%% ---- power phase: video vs logger ----
Cmp = struct([]);
shifts = -shiftMax : shiftMax;
for r = 1:size(PP, 1)
    i = find(strcmp({Tr.file}, PP{r,1}), 1);
    if isempty(i), fprintf('%-24s not in the sync results\n', PP{r,1}); continue, end
    T = Tr(i);  Lg = L(T.L);
    tau = T.S.tauX;
    if useXfit, tau = tau - sx(i) * Xfit.dx / spd(i); end
    f1 = PP{r,2};  f2 = PP{r,3};  w = (f1:f2)';
    aLog = accAxis(Lg.a, qBest);
    tLog = @(fr) (fr - 1) ./ FR + tau;
    aImuW = interp1(Lg.t, aLog, tLog(w));
    mShift = arrayfun(@(s) mean(interp1(Lg.t, aLog, tLog(w + s)), 'omitnan'), shifts);
    okw = ~isnan(T.vVid(w));
    aFit = NaN;
    if nnz(okw) > 3, pv = polyfit((w(okw) - f1) ./ FR, T.vVid(w(okw)), 1); aFit = pv(1); end
    C.file = T.file;  C.frameStart = f1;  C.frameEnd = f2;  C.T_s = (f2 - f1) / FR;
    C.tauX = T.S.tauX;  C.tauUsed = tau;  C.syncCorr = T.S.corr;  C.accCorr = cA(i);
    C.aVidMean = mean(T.aVid(w), 'omitnan');
    C.aImuMean = mean(aImuW, 'omitnan');
    C.aVidFit  = aFit;
    C.dvVid    = aFit * C.T_s;
    C.dvImu    = trapz(aImuW) / FR;
    C.imuShiftMin = min(mShift);  C.imuShiftMax = max(mShift);
    C.fracPt8  = mean(MagOnN(strcmp({MagOnN.file}, T.file)).src(w) == 1);
    if isempty(Cmp), Cmp = C; else, Cmp(end+1) = C; end %#ok<AGROW>
    fprintf('%-24s %3d-%3d | video %6.2f | accelerometer %6.2f m/s^2 (shift +-%d fr: %6.2f..%6.2f) | dv %5.2f / %5.2f m/s\n', ...
        T.file, f1, f2, C.aVidMean, C.aImuMean, shiftMax, C.imuShiftMin, C.imuShiftMax, C.dvVid, C.dvImu);
    if C.fracPt8 < minFracPt8
        fprintf('    <-- only %.0f%% of the window has real Pt8: not compared\n', 100*C.fracPt8);
    end
end
good = [Cmp.fracPt8] >= minFracPt8 & ~isnan([Cmp.aVidMean]);
x = [Cmp(good).aVidMean];  y = [Cmp(good).aImuMean];
c = corrcoef(x, y, 'Rows', 'complete');
pd = polyfit(x, y, 1);
fprintf('\nPower phase, %d of %d windows (>= %.0f%% real Pt8): video %.2f +- %.2f | accelerometer %.2f +- %.2f m/s^2\n', ...
    nnz(good), numel(Cmp), 100*minFracPt8, mean(x), std(x), mean(y), std(y));
fprintf('   r = %.2f, accelerometer = %.2f * video %+.2f\n', c(1,2), pd(1), pd(2));
xd = [Cmp(good).dvVid];  yd = [Cmp(good).dvImu];
cdv = corrcoef(xd, yd, 'Rows', 'complete');
fprintf('   speed change over the power phase: video %.3f +- %.3f | accelerometer %.3f +- %.3f m/s | r = %.2f\n', ...
    mean(xd), std(xd), mean(yd), std(yd), cdv(1,2));
fprintf('   sync sensitivity +-%d frames: accelerometer mean changes by %.2f m/s^2 on average\n', ...
    shiftMax, mean([Cmp.imuShiftMax] - [Cmp.imuShiftMin]));

%% ---- plots ----
if doPlot
    figure('Name', 'Magnet X from acceleration', 'Color', 'w'); hold on
    plot(xr(use), 1000*d(use), 'ko', 'MarkerFaceColor', 'k');
    plot(xr(~use), 1000*d(~use), 'o', 'Color', [0.6 0.6 0.6]);
    if ~isnan(Xfit.dx)
        xx = linspace(min(xr), max(xr), 10);
        plot(xx, 1000*(Xfit.b - Xfit.dx .* xx), 'r-');
    end
    text(xr, 1000*d, "  " + erase(string({Tr.file}), "xyzpts.csv"), 'FontSize', 7);
    xlabel('sign(v_x) / speed  (s/m)');  ylabel('\tau_{acc} - \tau_{magnet} (ms)');
    title(sprintf('slope = -dx: magnet %+.1f cm from the tape along X', 100*Xfit.dx)); box on

    figure('Name', 'Power phase: video vs accelerometer', 'Color', 'w'); hold on
    errorbar(x, y, y - [Cmp(good).imuShiftMin], [Cmp(good).imuShiftMax] - y, 'o', 'CapSize', 3);
    lim = [min([x y]), max([x y])];  lim = lim + [-0.1 0.1] .* max(diff(lim), 1);
    plot(lim, lim, 'k--');  axis square;  xlim(lim);  ylim(lim);  box on
    text(x, y, "  " + erase(string({Cmp(good).file}), "xyzpts.csv"), 'FontSize', 7);
    xlabel('video: mean forward acceleration in the power phase (m/s^2)');
    ylabel('accelerometer: mean forward acceleration in the power phase (m/s^2)');
    title(sprintf('power phase (bars = sync shifted \\pm%d frames), r = %.2f', shiftMax, c(1,2)));
end

%% ---- check: size of the signals + speed plots (same video/accelerometer data) ----
if doDiag
    dDir = fullfile(folder, 'diag');  if ~isfolder(dDir), mkdir(dDir); end
    D = struct('trial', {}, 'sdVideo', {}, 'sdAcc', {}, 'ratio', {}, 'vSwingVideo', {}, 'vSwingAcc', {});
    for i = 1:numel(Tr)
        T = Tr(i);  tv = T.t(T.ok);  av = T.aVid(T.ok);  vv = T.vVid(T.ok);
        if numel(tv) < 20, continue, end
        aA = interp1(L(T.L).t, accAxis(L(T.L).a, qBest), tv + T.S.tauX);
        vA = cumtrapz(tv, fillmissing(aA, 'nearest'));
        nm = erase(T.file, 'xyzpts.csv');
        D(end+1) = struct('trial', nm, 'sdVideo', std(av), 'sdAcc', std(aA, 'omitnan'), ...
            'ratio', std(av) / std(aA, 'omitnan'), 'vSwingVideo', max(vv) - min(vv), ...
            'vSwingAcc', max(vA) - min(vA)); %#ok<AGROW>
        f = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 900 420]); hold on
        plot(1000*tv, vv - mean(vv), 'k-', 'LineWidth', 2);
        plot(1000*tv, vA - mean(vA), '-', 'Color', [0.85 0.1 0.1], 'LineWidth', 1.4);
        legend({'video (real Pt8)', 'accelerometer (integrated)'}, 'Location', 'best');
        xlabel('video time (ms)');  ylabel('forward speed minus mean (m/s)');  box on
        title(sprintf('%s: speed, video vs accelerometer (sync %.3f s)', nm, T.S.tauX), 'Interpreter', 'none');
        exportgraphics(f, fullfile(dDir, [nm '_speed.png']));  close(f);
    end
    D = struct2table(D);
    fprintf('\nSize check (SD of forward acceleration, m/s^2, real-Pt8 frames):\n');
    disp(D)
    fprintf('median SD: video %.2f | accelerometer %.2f (ratio %.1f)\n', ...
        median(D.sdVideo), median(D.sdAcc), median(D.ratio));
    writetable(D, fullfile(dDir, 'size_check.csv'));
end

save(fullfile(folder, 'PowerPhaseAccOnN_results.mat'), 'Cmp', 'Xfit', 'tauAcc', 'cA');
writetable(struct2table(Cmp), fullfile(folder, 'PowerPhaseAccOnN_results.csv'));
end

%% ---- per-duck least squares: d = c_duck - dx * x ----
function [dx, c, ducks] = duckFit(d, x, duck)
ducks = unique(duck);
D = double(duck(:) == ducks(:)');               % one column per duck
b = [D, -x(:)] \ d(:);
c = b(1:end-1);  dx = b(end);
end

%% ---- speed + acceleration of one point: low-pass with edge padding ----
% P [nF x 3]; returns velocity, acceleration [nF x 3] and the median vx
function [Vv, Av, vx] = pointKin(P, bV, aV, FR, padFrames, padFit)
nF = size(P, 1);  Vv = nan(nF, 3);  Av = Vv;  vx = NaN;
ok = ~isnan(P(:,1));
if nnz(ok) < 30, return, end
seg = find(ok, 1) : find(ok, 1, 'last');
Xs = fillmissing(P(seg, :), 'linear');  nS = size(Xs, 1);  nFit = min(padFit, nS);
c0 = [(1:nFit)' ones(nFit,1)] \ Xs(1:nFit, :);
c1 = [(nS-nFit+1:nS)' ones(nFit,1)] \ Xs(end-nFit+1:end, :);
pre  = [(-padFrames+1:0)' ones(padFrames,1)] * c0;
post = [(nS+1:nS+padFrames)' ones(padFrames,1)] * c1;
Xf = filtfilt(bV, aV, [pre; Xs; post]);
X = nan(nF, 3);  X(seg, :) = Xf(padFrames+1 : padFrames+nS, :);
for k = 1:3
    Vv(:,k) = gradient(X(:,k)) .* FR;
    Av(:,k) = gradient(Vv(:,k)) .* FR;
end
Vv(~ok, :) = NaN;  Av(~ok, :) = NaN;
vx = median(Vv(ok, 1), 'omitnan');
end

%% ---- best lag of the logger acceleration vs the video acceleration ----
function [cBest, tauBest] = accLag(T, Lg, q, maxLag, step)
aLog = accAxis(Lg.a, q);
tv = T.t(T.ok);  av = T.aVid(T.ok);
lags = T.S.tauX + (-maxLag : step : maxLag);
c = nan(size(lags));
for j = 1:numel(lags)
    m = interp1(Lg.t, aLog, tv + lags(j));
    u = ~isnan(m) & ~isnan(av);
    if nnz(u) < 20, continue, end
    R = corrcoef(m(u), av(u));  c(j) = R(1,2);
end
[cBest, jm] = max(c);
tauBest = lags(jm);
if isnan(cBest), tauBest = NaN; end
end

function a = accAxis(A, q)
if numel(q) == 3, a = A * q(:); return, end    % fitted direction (unit vector)
a = A(:, ceil(q/2)) .* (1 - 2*(mod(q, 2) == 0));
end

%% ---- read columns of a logger csv (';' or ',') ----
function B = readCols(f, cols)
fid = fopen(f, 'r', 'n', 'UTF-8');
hdr = fgetl(fid);
if contains(hdr, ';'), dl = ';'; else, dl = ','; end
C = textscan(fid, [repmat('%s', 1, max(cols)) '%*[^\n]'], 'Delimiter', dl);
fclose(fid);
B = zeros(numel(C{1}), numel(cols));
for k = 1:numel(cols), B(:,k) = str2double(C{cols(k)}); end
B(all(B == 0, 2) | any(isnan(B), 2), :) = [];
end
