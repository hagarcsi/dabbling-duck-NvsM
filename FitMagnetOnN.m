% FitMagnetOnN  –  where are the (unseen) surface magnets? Fit from the data.
%
% The magnets on the surface are above the water and not in the video;
% only the tape (middle of the near magnet) is seen. This script finds the
% magnet geometry that makes the EXPECTED magnetometer peak (from the duck's
% video track) best match the MEASURED peak, over all trials at once.
%
% Model: two plates (W x H x T, magnetized through T, broad face parallel
% to the wall = lab X), facing each other across the lane:
%   near magnet: centre at the tape (X, Y) + [dx, 0, 0], height zc
%   far  magnet: same X and height, gap metres further along +Y
%   polarity: +1 = same direction (field adds between them), -1 = opposite
%   gap = 0  -> near magnet only
% Score = mean (over trials) of the best correlation between model and
% measured |B| peak, with the clock offset free per trial (as in MagSync).
%
% NOTE on X: shifting both magnets along X shifts the expected peak in time
% by about dx/speed, which the free clock offset of each trial absorbs.
% So the magnet X can NOT really be fitted from these data: the scan over
% dx below shows how flat the score is. The tape gives X.
%
% Needs: MagDistOnN_results.mat, MagSyncOnN_results.mat (same folder).

function [Best, Grid] = FitMagnetOnN()

folder = fileparts(mfilename('fullpath'));
load(fullfile(folder, 'MagDistOnN_results.mat'), 'MagOnN', 'magC');
load(fullfile(folder, 'MagSyncOnN_results.mat'), 'Sync');

magW = 0.100;  magH = 0.145;  magT = 0.025;
nGrid = [6 6 2];
maxLag = 0.4;  lagStep = 0.002;           % s, around the peak-to-peak offset
minCorrUse = 0;                           % trials used: all

gaps = [0, 0.4:0.1:1.0];                  % m, near -> far magnet (centre to centre)
zcs  = 0.00:0.05:0.80;                    % m, magnet centre height (lab Z)
pols = 1;                                 % same direction (known from the experiment)
dxs  = -0.15:0.025:0.15;                  % m, X shift (with the best geometry)

% dipole grid of one plate, centred at 0, axis along Y
[gw, gh, gt] = ndgrid(((1:nGrid(1)) - 0.5) ./ nGrid(1) - 0.5, ...
                      ((1:nGrid(2)) - 0.5) ./ nGrid(2) - 0.5, ...
                      ((1:nGrid(3)) - 0.5) ./ nGrid(3) - 0.5);
plate = [magW .* gw(:), magT .* gt(:), magH .* gh(:)];
ax = [0 1 0];

% trials: video track + measured window
T = struct('file', {}, 'P', {}, 't', {}, 'ta', {}, 'dev', {}, 'tau0', {});
for i = 1:numel(Sync)
    V = MagOnN(strcmp({MagOnN.file}, Sync(i).file));
    if isempty(V), continue, end
    T(end+1) = struct('file', Sync(i).file, 'P', V.P, 't', V.t, 'ta', Sync(i).ta, ...
        'dev', Sync(i).dev, 'tau0', Sync(i).tauPeak); %#ok<AGROW>
end
fprintf('%d trials, tape at [%.3f %.3f %.3f]\n', numel(T), magC);

score = @(g) evalGeom(T, g, plate, ax, magC, maxLag, lagStep);

% --- grid: gap x height x polarity ---
Grid = nan(numel(gaps), numel(zcs), numel(pols));
for a = 1:numel(gaps)
    for b = 1:numel(zcs)
        for c = 1:numel(pols)
            if gaps(a) == 0 && c == 2, continue, end   % polarity irrelevant
            Grid(a, b, c) = mean(score([0 gaps(a) zcs(b) pols(c)]));
        end
    end
end
[~, k] = max(Grid(:));
[a, b, c] = ind2sub(size(Grid), k);
Best.gap = gaps(a);  Best.zc = zcs(b);  Best.pol = pols(c);
[cAll, tauAll] = score([0 Best.gap Best.zc Best.pol]);
Best.corr = cAll;  Best.tau = tauAll;  Best.file = {T.file};

fprintf('\nScore (mean best correlation) per far-magnet gap, best height & polarity:\n');
for a = 1:numel(gaps)
    G = reshape(Grid(a, :, :), numel(zcs), numel(pols));
    [m, kk] = max(G(:));  [bb, cc] = ind2sub(size(G), kk);
    lbl = sprintf('gap %.1f m', gaps(a));  if gaps(a) == 0, lbl = 'near only'; end
    fprintf('   %-10s  %.3f  (height %.2f m, polarity %+d)\n', lbl, m, zcs(bb), pols(cc));
end
fprintf('\nBEST: gap %.2f m, height %.2f m, polarity %+d, mean corr %.3f (single near magnet at the tape height: %.3f)\n', ...
    Best.gap, Best.zc, Best.pol, mean(cAll), mean(score([0 0 magC(3) 1])));
fprintf('   per trial:\n');
for i = 1:numel(T)
    fprintf('   %-24s corr %.3f\n', T(i).file, cAll(i));
end

% --- X: how much does the score depend on it? ---
fprintf('\nX shift of the magnets vs the tape (best geometry):\n');
Best.dxScore = nan(size(dxs));
for q = 1:numel(dxs)
    Best.dxScore(q) = mean(score([dxs(q) Best.gap Best.zc Best.pol]));
    fprintf('   dx %+6.3f m : mean corr %.4f\n', dxs(q), Best.dxScore(q));
end
[~, q] = max(Best.dxScore);
Best.dx = dxs(q);

% --- what matters for the power phase: the clock offset (tau) ---
%   per trial: fitted model minus tape-X crossing, and how much tau moves
%   when the magnets move by Best.dx or by +5 cm along X
[~, tau0] = score([0 Best.gap Best.zc Best.pol]);
[~, tauD] = score([Best.dx Best.gap Best.zc Best.pol]);
[~, tauP] = score([0.05 Best.gap Best.zc Best.pol]);
fprintf('\nClock offset (ms): model - tape-X crossing | shift if dx = %+.3f | shift if dx = +0.05\n', Best.dx);
for i = 1:numel(T)
    S = Sync(strcmp({Sync.file}, T(i).file));
    fprintf('   %-24s video %+d | %+7.1f | %+7.1f | %+7.1f\n', T(i).file, S.vidDir, ...
        1000*(tau0(i) - S.tauCross), 1000*(tauD(i) - tau0(i)), 1000*(tauP(i) - tau0(i)));
end
Best.tau = tau0;

save(fullfile(folder, 'FitMagnetOnN_results.mat'), 'Best', 'Grid', 'gaps', 'zcs', 'pols', 'dxs');
end

%% ---- score of one geometry g = [dx gap zc pol] for every trial ----
function [cBest, tauBest] = evalGeom(T, g, plate, ax, magC, maxLag, lagStep)
cNear = [magC(1) + g(1), magC(2), g(3)];
src = cNear + plate;
mom = repmat(ax, size(plate, 1), 1);
if g(2) > 0
    src = [src; cNear + [0 g(2) 0] + plate];
    mom = [mom; g(4) .* repmat(ax, size(plate, 1), 1)];
end
cBest = nan(1, numel(T));  tauBest = cBest;
for i = 1:numel(T)
    B = vecnorm(fieldOf(T(i).P, src, mom), 2, 2);
    ok = ~isnan(B);
    if nnz(ok) < 10, continue, end
    [~, iv] = max(B);
    % centre the search on the measured peak vs THIS model's peak
    [~, ia] = max(T(i).dev);
    lags = (T(i).ta(ia) - T(i).t(iv)) + (-maxLag : lagStep : maxLag);
    c = nan(size(lags));
    for j = 1:numel(lags)
        m = interp1(T(i).t(ok), B(ok), T(i).ta - lags(j));
        u = ~isnan(m);
        if nnz(u) < 10, continue, end
        R = corrcoef(m(u), T(i).dev(u));
        c(j) = R(1, 2);
    end
    [cBest(i), jm] = max(c);
    tauBest(i) = lags(jm);
end
end

%% ---- field of dipoles with moments mom at src, at points P ----
function B = fieldOf(P, src, mom)
B = zeros(size(P));
for k = 1:size(src, 1)
    d = P - src(k, :);
    r = sqrt(sum(d.^2, 2));
    md = (d * mom(k, :)') ./ r;
    B = B + (3 .* md .* d ./ r - mom(k, :)) ./ r.^3;
end
end
