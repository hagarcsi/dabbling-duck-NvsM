% DiagAccOnN  –  SURFACE: why is the accelerometer acceleration so much
% smaller than the video's? Compares the SIZE of the signals (does not
% depend on the sync), for every trial, over the video window:
%   video: forward acceleration of the body (mean of Pt8, neck, tail),
%          5 Hz, and the forward speed swing
%   accelerometer, 5 Hz, same duration around the magnetic sync:
%     world   = AccWorld (calibrated: forward-horizontal, lateral, up)
%     sensor  = LinearAccSensor (calibrated, gravity removed), X Y Z
%     raw     = csv acc minus a 1 s moving mean, X Y Z
%     |raw|   = magnitude of the raw 3D acceleration minus its 1 s mean
% Plots (PNG in folder\diag): speed, video vs accelerometer (integrated,
% each with its own mean removed), for every trial.

function T = DiagAccOnN()

folder    = 'C:\Users\hagar\OneDrive\Desktop\for Phd!\question3\surface';
accFolder = 'C:\Users\hagar\OneDrive\Desktop\for Phd!\נטה אדומת ראש\שחייה על פני המים\נתוני תאוצה';
FR = 250;  FRacc = 100;  cutHz = 5;  g0 = 9.81;
load(fullfile(folder, 'MagDistOnN_results.mat'), 'MagOnN');
load(fullfile(folder, 'MagSyncOnN_results.mat'), 'Sync');
[bV, aV] = butter(4, cutHz / (FR/2));
[bA, aA] = butter(4, cutHz / (FRacc/2));
outDir = fullfile(folder, 'diag');  if ~isfolder(outDir), mkdir(outDir); end

cache = containers.Map();
rows = {};
for S = Sync
    V = MagOnN(strcmp({MagOnN.file}, S.file));
    A = readmatrix(fullfile(accFolder, S.file));
    E = A(:,1:3) - A(:,4:6);  E = E ./ vecnorm(E,2,2);
    Em = mean(E, 1, 'omitnan');  Em = Em ./ norm(Em);
    pts = {V.P, A(:,1:3), A(:,4:6)};
    nF = size(V.P, 1);  aV3 = nan(nF, 3);  vV3 = aV3;
    for p = 1:3
        [vv, aa] = kin(pts{p}, bV, aV, FR);
        aV3(:,p) = aa * Em';  vV3(:,p) = vv * Em';
    end
    aVid = mean(aV3, 2, 'omitnan');  vVid = mean(vV3, 2, 'omitnan');
    ok = ~isnan(aVid) & ~isnan(V.P(:,1));
    tv = V.t(ok);

    % accelerometer signals (cached per file)
    if ~isKey(cache, S.accFile)
        [~, nm] = fileparts(S.accFile);
        R = load(fullfile(folder, [nm '_acce_results.mat']), 'ResOnA');  R = R.ResOnA;
        raw = readCols(fullfile(accFolder, S.accFile), 4:6) .* g0;
        n = min(size(raw,1), numel(R.Time_s));
        rawD = raw(1:n,:) - movmean(raw(1:n,:), FRacc);
        mag = vecnorm(raw(1:n,:), 2, 2);  magD = mag - movmean(mag, FRacc);
        Sg = [R.AccWorld(1:n,:), R.LinearAccSensor(1:n,:), rawD, magD];
        Sg = filtfilt(bA, aA, fillmissing(Sg, 'linear'));
        cache(S.accFile) = struct('t', (0:n-1)' ./ FRacc, 'a', Sg, 'fwd', R.ForwardAxisSensor);
    end
    C = cache(S.accFile);
    aAcc = interp1(C.t, C.a, tv + S.tauX);              % [n x 10]
    sdV = std(aVid(ok));  sdA = std(aAcc, 0, 1, 'omitnan');
    vSwing = max(vVid(ok)) - min(vVid(ok));
    rows(end+1, :) = {erase(S.file, 'xyzpts.csv'), sdV, sdA(1), sdA(2), sdA(3), ...
        sdA(4), sdA(5), sdA(6), sdA(7), sdA(8), sdA(9), sdA(10), vSwing}; %#ok<AGROW>

    % plot: speed (each minus its mean)
    f = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 900 420]); hold on
    plot(1000*tv, vVid(ok) - mean(vVid(ok)), 'k-', 'LineWidth', 2);
    nm3 = {'acc world fwd', 'acc sensor X', 'acc raw X', 'acc raw Z'};
    cl = lines(4);  cols = [1 4 7 9];
    for q = 1:4
        va = cumtrapz(tv, aAcc(:, cols(q)));
        plot(1000*tv, va - mean(va), '-', 'Color', cl(q,:), 'LineWidth', 1.2);
    end
    legend([{'video (body mean)'}, nm3], 'Location', 'best');
    xlabel('video time (ms)');  ylabel('forward speed minus mean (m/s)');
    title(sprintf('%s: speed swing, video vs accelerometer (sync %.3f s)', ...
        erase(S.file, 'xyzpts.csv'), S.tauX), 'Interpreter', 'none');
    box on;  exportgraphics(f, fullfile(outDir, [erase(S.file, 'xyzpts.csv') '_speed.png']));  close(f);
end
T = cell2table(rows, 'VariableNames', {'trial', 'vid', 'wFwd', 'wLat', 'wUp', ...
    'sX', 'sY', 'sZ', 'rX', 'rY', 'rZ', 'rMag', 'vSwingVid'});
fprintf('\nSD of the acceleration over the video window (m/s^2), 5 Hz:\n');
disp(T)
fprintf('median: video %.2f | world fwd %.2f lat %.2f up %.2f | sensor X %.2f Y %.2f Z %.2f | raw X %.2f Y %.2f Z %.2f |raw| %.2f\n', ...
    median(T.vid), median(T.wFwd), median(T.wLat), median(T.wUp), median(T.sX), median(T.sY), ...
    median(T.sZ), median(T.rX), median(T.rY), median(T.rZ), median(T.rMag));
fprintf('forward axis in the sensor (per file):\n');
for k = keys(cache), c = cache(k{1}); fprintf('   %-22s [%.2f %.2f %.2f]\n', k{1}, c.fwd); end
writetable(T, fullfile(outDir, 'DiagAccOnN_amplitudes.csv'));
end

function [Vv, Av] = kin(P, b, a, FR)
nF = size(P,1);  Vv = nan(nF,3);  Av = Vv;  ok = ~isnan(P(:,1));
if nnz(ok) < 30, return, end
s = find(ok,1):find(ok,1,'last');  X = fillmissing(P(s,:), 'linear');  n = size(X,1);  m = min(15,n);
c0 = [(1:m)' ones(m,1)] \ X(1:m,:);  c1 = [(n-m+1:n)' ones(m,1)] \ X(end-m+1:end,:);
Xf = filtfilt(b, a, [[(-59:0)' ones(60,1)]*c0; X; [(n+1:n+60)' ones(60,1)]*c1]);
Xa = nan(nF,3);  Xa(s,:) = Xf(61:60+n,:);
for k = 1:3, Vv(:,k) = gradient(Xa(:,k))*FR;  Av(:,k) = gradient(Vv(:,k))*FR; end
Vv(~ok,:) = NaN;  Av(~ok,:) = NaN;
end

function B = readCols(f, cols)
fid = fopen(f, 'r', 'n', 'UTF-8');  hdr = fgetl(fid);
if contains(hdr, ';'), dl = ';'; else, dl = ','; end
C = textscan(fid, [repmat('%s', 1, max(cols)) '%*[^\n]'], 'Delimiter', dl);  fclose(fid);
B = zeros(numel(C{1}), numel(cols));
for k = 1:numel(cols), B(:,k) = str2double(C{cols(k)}); end
B(all(B == 0, 2) | any(isnan(B), 2), :) = [];
end
