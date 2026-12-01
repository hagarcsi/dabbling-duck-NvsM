%% ============================================================
% פייפליין מאוחד: זיהוי פיקים+כיוונים ותאוצה קדימה בעזרת מעקב כבידה
% ============================================================
% משלב את שני החלקים שדיברנו עליהם בנפרד:
%  (א) זיהוי פיקים (מעברים ליד מגנטים) + הזנת כיוונים ידנית מהמחברת
%      -> "מתי ולאיזה כיוון" הברווז שחה בכל קטע.
%  (ב) מעקב כבידה עם מסנן משלים (גירו+תאוצה) והטלת מה שנשאר על ציר
%      "קדימה" של גוף הברווז -> אות רציף של תאוצה קדימה, בלי צורך
%      בהמרה לצירי עולם אמיתיים ובלי תלות במצפן.
%      בנוסף (חלק ד2): תאוצה בצירי עולם לפי הכבידה - קדימה אופקי, צד
%      אופקי, ולמעלה אנכי - בלי מצפן (ResOnA.AccWorld).
% בסוף מצרפים לכל דגימה בתאוצה-קדימה תווית קטע/כיוון, לפי הפיקים.
%       
% שינויים לעומת הרצה נפרדת של שני הסקריפטים המקוריים:
%  - gravityStatic וגם gyroBias מחושבים פעם אחת בצורה עקבית, אבל
%    gyroBias מחושב בשתי הדרכים שדיברנו עליהן (מהחלונות הכיווניים
%    ומהכיול החופשי) כדי שתוכלי להשוות ביניהן - ולבחור באיזו להשתמש
%    בפועל דרך ההגדרה gyroBiasSource למטה.
%  - תנאי האמון במד-התאוצה במסנן המשלים הוחמר: מתקנים רק כשגודל וקטור
%    התאוצה קרוב ל-g (לא רק שונה מאפס) - כדי לא לתת לתאוצה קווית
%    אמיתית (בעיטות) "להיכנס" כאילו היא כבידה.
%  - נוסף חילוץ pitch משוער מתוך gEstimate, לאימות מול ה-BP (body
%    pitch) שכבר מחושב בפייפליין מבוסס-הוידאו (HemiduckR), אם יש
%    לך טריאל עם גם וידאו וגם IMU.
clear; clc;
%% -------- כל קבצי הלוגר: הגדרות לכל קובץ --------
% הקוד רץ על כל הקבצים בטבלה, אחד אחרי השני. לכל קובץ:
%   שם הקובץ | חלון כיול מערב | חלון כיול מזרח | זמן שחרור | כיוונים מהמחברת
% חלונות הכיול בפורמט שעון hh:mm:ss.ss, כמו שמופיע בגרף / בהדפסת הפיקים.
% זמן שחרור = מהמחברת: סוף הכיול הכיווני, הברווז משוחרר ומתחיל הניסוי.
% פיקים לפניו לא נספרים, וממנו מתחיל "זמן השחייה" בבדיקות האמינות.
% קובץ בלי חלונות כיול ([]) מדולג, עם הודעה - צריך למלא אותם.
% כיוונים ריקים ([]) = הקוד עדיין מזהה ושומר את הפיקים (עם "?" ככיוון),
% ומדפיס את הזמנים שלהם - כך אפשר להשלים את הכיוונים מהמחברת אחר כך.
% *** גרסת שחייה על פני המים (OnN) ***
% חלונות הכיול מהמחברת (עמוד "זמני כיול"): כיול לכיוון מערב = ציר y הכי
% שלילי, כיול לכיוון מזרח = ציר y הכי חיובי. זמן השחרור = מיד אחרי סוף
% חלון הכיול המאוחר (לא נרשם במחברת). כיוונים: [] - לא מוזנים כאן; השיוך
% סרט <-> מעבר נעשה ב-MagSyncOnN (AccMap).
dataFolder = "C:\Users\hagar\OneDrive\Desktop\for Phd!\נטה אדומת ראש\שחייה על פני המים\נתוני תאוצה";
% לאן נשמרות התוצאות (קובץ mat לכל ברווז + all_acce_results.mat)
resultsFolder = "C:\Users\hagar\OneDrive\Desktop\for Phd!\question3\surface";
if ~isfolder(resultsFolder), mkdir(resultsFolder); end
FILES = {
% קובץ                  כיול מערב                          כיול מזרח                        שחרור
%    כיוונים
"Yosef 1 duck1_S1.csv", ["00:08:29.74", "00:08:37.04"],    ["00:07:58.97", "00:08:11.81"],  "00:08:38.00", []
"Yosef 1 duck1_S2.csv", ["00:01:36.84", "00:01:44.40"],    ["00:01:07.61", "00:01:18.41"],  "00:01:45.00", []
"Yosef1 duck2_S1.csv",  ["00:04:21.42", "00:04:31.22"],    ["00:03:53.03", "00:04:05.41"],  "00:04:32.00", []
"Yosef 1 duck3_S1.csv", ["00:05:14.47", "00:05:22.52"],    ["00:04:28.46", "00:04:38.03"],  "00:05:23.00", []
"Yosef 1 duck4_S1.csv", ["00:03:49.81", "00:03:57.86"],    ["00:03:23.65", "00:03:34.43"],  "00:03:58.50", []
"Yosef 1 duck5_S1.csv", ["00:04:01.03", "00:04:09.62"],    ["00:03:31.96", "00:03:41.17"],  "00:04:10.00", []
"Yosef 1 duck5_S2.csv", ["00:01:29.15", "00:01:36.68"],    ["00:01:18.02", "00:01:23.06"],  "00:01:37.00", []
"Yosef 1 duck5_S3.csv", ["00:02:51.98", "00:02:59.33"],    ["00:02:32.13", "00:02:40.22"],  "00:03:00.00", []
};
ResAll = struct([]);     % התוצאות של כל הקבצים יחד

for iF = 1:size(FILES, 1)
filePath       = fullfile(dataFolder, FILES{iF,1});
westRangeClock = FILES{iF,2};
eastRangeClock = FILES{iF,3};
swimStartClock = FILES{iF,4};
manualDirections = string(FILES{iF,5});
[~, baseName] = fileparts(filePath);
fprintf('\n\n==================== %s ====================\n', FILES{iF,1});
if ~isfile(filePath)
    fprintf('הקובץ לא נמצא - מדלגים\n');
    continue
end
if isempty(westRangeClock) || isempty(eastRangeClock) || isempty(swimStartClock)
    fprintf('אין חלונות כיול / זמן שחרור בטבלה FILES - מדלגים (למלא ולהריץ שוב)\n');
    continue
end
clear ResOnA
try
%% -------- הגדרות משתמש (משותפות לכל הקבצים) --------
% המפריד מזוהה אוטומטית מהשורה הראשונה (";" בקובץ המקורי מהלוגר,
% "," בקובץ שנפתח ונשמר באקסל - למשל Yosef1duck5_S1.csv)
fid = fopen(filePath, 'r', 'n', 'UTF-8');  hdrLine = fgetl(fid);  fclose(fid);
if contains(hdrLine, ";"), delimiter = ";"; else, delimiter = ","; end
Fs_nominal = 100;        % קצב הדגימה של הלוגר (Hz) - לבניית ציר זמן ממספר השורה
accelUnit  = "g";        % <<< "g" או "m/s2" - ודאי מול הקובץ שלך בפועל
gyroUnit   = "deg/s";    % <<< "deg/s" או "rad/s" - ודאי מול הקובץ שלך בפועל
% זיהוי פיקים (מעברים ליד מגנטים) - לפי גודל וקטור המצפן הכולל
minProminence = 200;     % <<< שני אם צריך - עודכן ע"פ הפער שנצפה בנתונים שלך
%     בין רעש (~50-120) לפיקים אמיתיים (~200+). הועלה מ-150: ב-Yosef2duck3
%     וב-Yosef1duck5 היה פיק חלש (~155-165) שניות אחרי השחרור, שאינו מעבר.
minPeakDist   = 250;     % <<< שני אם צריך (ביחידות דגימות, לא שניות)
% רוחב מינימלי של פיק (בדגימות). תקלות חיישן הן קפיצה של דגימה אחת לערך
% של כ-8200 (בברווז 4 ובברווז 3 קובץ Yosef2 יש כמה כאלה גם אחרי הכיול),
% ומעבר אמיתי ליד המגנט רחב 20-50 דגימות. בלי זה התקלות נספרות כפיקים
% והכיוונים מ-manualDirections זזים מהתקלה הראשונה והלאה.
minPeakWidth  = 5;       % <<< 5 דגימות = 50 אלפיות שנייה
% בסוף כל הקלטה יש אירוע חזק מאוד (3000-4700) כשהלוגר מוסר מהברווז -
% זה לא מעבר ליד המגנט. פיקים בשניות האחרונות של ההקלטה לא נספרים.
endCut_s      = 10;      % <<< שניות בסוף ההקלטה שבהן מתעלמים מפיקים
% הכיוונים וחלונות הכיול מגיעים מהטבלה FILES למעלה (לכל קובץ בנפרד).
% הכיוונים בדיוק לפי הסדר הכרונולוגי של הפיקים - האורך חייב להיות זהה
% למספר הפיקים שיזוהו.
westRange = seconds(duration(westRangeClock));
eastRange = seconds(duration(eastRangeClock));
swimStart_s = seconds(duration(swimStartClock));
freeRotationStart = 5;            % <<< מדלגים על רגעי הדלקה/טיפול ידני
% חלון "הכיול החופשי" = מתחילת ההקלטה (אחרי freeRotationStart) עד
% תחילת הכיול הכיווני הראשון - אפשרות שנייה לחישוב bias הגירוסקופ.
% min - כי בחלק מהקבצים (למשל Yosef1duck3) כיול המזרח בוצע לפני המערב.
freeRotationRange = [freeRotationStart, min(westRange(1), eastRange(1))];
% מקור ה-gyro bias שבו נשתמש בפועל בהמשך לתיקון:
%   "directional"  = מהחלונות מערב/מזרח (כמו בכיול הכבידה)
%   "freeRotation" = מחלון הכיול החופשי בתחילת ההקלטה
gyroBiasSource = "directional";   % <<< שני אם תרצי להשתמש בחלון האחר
% ציר "קדימה" המשוער של החיישן (לפני תיקון), וסימנים
nominalForwardAxis = [1 0 0];     % <<< שני לפי שרטוט הרכבת החיישן בפועל
forwardSign = 1;                  % <<< שני ל-1- אם התאוצה קדימה יוצאת הפוכה
gyroSign    = [1 1 1];            % <<< שני אם יש היפוך צירים בגירוסקופ
% מסנן משלים למעקב כבידה
gravityCorrectionHz = 0.20;       % <<< קבוע זמן ~0.8 שנ' - שני אם צריך
% טווח אמון במד-התאוצה: מתקנים רק כש|accNorm-g| קטן מהאחוז הזה מ-g.
% ערך קטן = סומכים על מד-התאוצה רק כשהוא ממש קרוב ל-g (שמרני יותר).
accelTrustBand = 0.10;            % <<< שני אם צריך (0.10 = טווח של 10%)
% פילטר תדר-נמוך אופציונלי (רעש תנועת צוואר מהירה)
applyNeckFilter    = true;
neckFilterCutoffHz = 2.0;
%% -------- קריאה וניקוי --------
opts = detectImportOptions(filePath, "Delimiter", delimiter);
T = readtable(filePath, opts);
requiredColumns = ["Time","accX","accY","accZ","gyroX","gyroY","gyroZ", ...
"compX","compY","compZ"];
missingColumns = requiredColumns(~ismember(requiredColumns, ...
    string(T.Properties.VariableNames)));
if ~isempty(missingColumns)
    error("חסרות עמודות בקובץ: %s", strjoin(missingColumns, ", "));
end
try
    if isduration(T.Time) || isdatetime(T.Time)
        t_s = seconds(T.Time - T.Time(1));
    else
        parsedTime = duration(string(T.Time));
        t_s = seconds(parsedTime - parsedTime(1));
    end
catch
    t_s = nan(height(T), 1);
end
% קובץ שנשמר באקסל מאבד את אלפיות השנייה (00:20.0 במקום 00:00:20.010),
% ואז עשר שורות רצופות מקבלות אותו זמן. במקרה כזה בונים את הזמן ממספר
% השורה - הלוגר דוגם בדיוק Fs_nominal בלי דגימות חסרות.
if any(~isfinite(t_s)) || mean(diff(t_s) <= 0) > 0.01
    fprintf('עמודת הזמן לא שמישה (קובץ שנשמר באקסל?) - הזמן נבנה ממספר השורה, %g Hz\n', Fs_nominal);
    t_s = (0:height(T)-1)' / Fs_nominal;
end
acc  = [T.accX, T.accY, T.accZ];
gyro = [T.gyroX, T.gyroY, T.gyroZ];
comp = [T.compX, T.compY, T.compZ];
% הסרת שורות פגומות/ריפוד: אפסים בכל הערוצים, ערכים לא-סופיים, או
% וקטור תאוצה בגודל אפס (שיגרום לחלוקה באפס בהמשך).
badRow = all([acc, gyro, comp]==0, 2) | ...
         ~isfinite(t_s) | any(~isfinite([acc, gyro, comp]), 2) | ...
         vecnorm(acc, 2, 2) <= eps;
if any(badRow)
    fprintf('הוסרו %d שורות פגומות\n', sum(badRow));
    t_s(badRow)    = [];
    acc(badRow,:)  = [];
    gyro(badRow,:) = [];
    comp(badRow,:) = [];
end
if any(diff(t_s) <= 0)
    error("ציר הזמן לא עולה באופן מונוטוני אחרי הניקוי - יש לבדוק את הקובץ.");
end
if accelUnit == "g"
    acc = acc * 9.80665;
elseif accelUnit ~= "m/s2"
    error("accelUnit חייב להיות ""g"" או ""m/s2""");
end
if gyroUnit == "deg/s"
    gyro = deg2rad(gyro);
elseif gyroUnit ~= "rad/s"
    error("gyroUnit חייב להיות ""deg/s"" או ""rad/s""");
end
gyro = gyro .* gyroSign;
dtMedian = median(diff(t_s));
Fs = 1 / dtMedian;
fprintf('קצב דגימה משוער: %.2f Hz, סה"כ %d דגימות\n', Fs, numel(t_s));
%% -------- חלק א: זיהוי פיקים (מעברים ליד מגנטים) --------
compMag = vecnorm(comp, 2, 2);
% הסרת תקלות חיישן (קפיצה בודדת): דגימה שרחוקה מאוד מהחציון של 5
% השכנות שלה מוחלפת בחציון. מעבר אמיתי ליד המגנט לא מושפע, כי הוא רחב.
dMag  = abs(compMag - movmedian(compMag, 5));
glitch = dMag > 200 & dMag > 5 * max(median(dMag), 1);
if any(glitch)
    gClock = seconds(t_s(glitch)); gClock.Format = 'hh:mm:ss.SS';
    fprintf('הוסרו %d תקלות חיישן (קפיצה בודדת) במצפן, בזמנים: %s\n', ...
        nnz(glitch), strjoin(string(gClock), ', '));
    for c = 1:3
        mc = movmedian(comp(:,c), 5);
        comp(glitch, c) = mc(glitch);
    end
    compMag = vecnorm(comp, 2, 2);
end
[pkVals, pkLocs, ~, pkProm] = findpeaks(compMag, ...
'MinPeakProminence', minProminence, 'MinPeakDistance', minPeakDist, ...
'MinPeakWidth', minPeakWidth);
peakTime_s = t_s(pkLocs);
isPowerOn = false(size(peakTime_s));
if ~isempty(peakTime_s) && peakTime_s(1) < 5
    isPowerOn(1) = true;
end
realIdx    = find(~isPowerOn);
peakTime_s = peakTime_s(realIdx);
pkVals     = pkVals(realIdx);
pkProm     = pkProm(realIdx);
% פיקים שקורים לפני שחרור הברווז (זמן מהמחברת, סוף הכיול הכיווני) הם
% ארטיפקט של הכיול/הטיפול הידני - לא מעבר אמיתי בזמן שחייה. לכן סופרים
% "פיק אמיתי" רק החל מזמן השחרור.
if swimStart_s < max(westRange(2), eastRange(2))
    fprintf(2, '  אזהרה: זמן השחרור (%.2f שנ׳) לפני סוף חלון הכיול האחרון (%.2f שנ׳) - לבדוק בטבלה\n', ...
        swimStart_s, max(westRange(2), eastRange(2)));
end
isCalibration = peakTime_s <= swimStart_s;
if any(isCalibration)
    fprintf('הוסרו %d פיקים שקרו לפני שחרור הברווז (%.2f שנ׳)\n', ...
        sum(isCalibration), swimStart_s);
end
isEnd = peakTime_s >= t_s(end) - endCut_s;
if any(isEnd)
    fprintf('הוסרו %d פיקים ב-%g השניות האחרונות (הסרת הלוגר)\n', sum(isEnd), endCut_s);
end
realIdx    = find(~isCalibration & ~isEnd);
peakTime_s = peakTime_s(realIdx);
pkVals     = pkVals(realIdx);
pkProm     = pkProm(realIdx);
nPeaks     = numel(peakTime_s);
fprintf('\nנמצאו %d פיקים אמיתיים (לא כולל הדלקה/כיול)\n', nPeaks);
for i = 1:nPeaks
    d = seconds(peakTime_s(i)); d.Format = 'hh:mm:ss.SS';
    fprintf('  #%d: %s  (|vec|=%.1f, prominence=%.1f)\n', i, string(d), pkVals(i), pkProm(i));
end
if isempty(manualDirections)
    fprintf('אין כיוונים בטבלה FILES - הפיקים נשמרים עם "?" (להשלים מהמחברת)\n');
    manualDirections = repmat("?", 1, nPeaks);
end
if numel(manualDirections) ~= nPeaks
    error(['מספר הכיוונים שהזנת (%d) לא תואם למספר הפיקים שזוהו (%d) - ' ...
'בדקי מול הזמנים שהודפסו למעלה איפה ההבדל.'], ...
           numel(manualDirections), nPeaks);
end
peaksTable = table((1:nPeaks)', peakTime_s, pkVals, pkProm, manualDirections(:), ...
'VariableNames', {'PeakNum','PeakTime_s','MaxVecMag','Prominence','Direction'});
disp(peaksTable)
%% -------- חלק ב: כיול (כבידה + גירוסקופ) --------
westMask = t_s>=westRange(1) & t_s<=westRange(2);
eastMask = t_s>=eastRange(1) & t_s<=eastRange(2);
dirMask  = westMask | eastMask;
freeMask = t_s>=freeRotationRange(1) & t_s<=freeRotationRange(2);
% שני הכיוונים (מערב+מזרח) יחד: סיבוב במקום לא אמור לשנות את כיוון
% הכבידה, ולכן אפשר לאחד אותם לרפרנס כבידה יציב יותר (פחות רעש).
gravityStatic     = mean(acc(dirMask,:), 1, 'omitnan');
gMagnitude        = norm(gravityStatic);
gravityStaticUnit = gravityStatic / gMagnitude;
gyroBiasDirectional  = mean(gyro(dirMask,:),  1, 'omitnan');
gyroBiasFreeRotation = mean(gyro(freeMask,:), 1, 'omitnan');
fprintf('\n--- כיול ---\n');
fprintf('גודל כבידה סטטית (ממוצע מערב+מזרח): %.3f m/s^2\n', gMagnitude);
fprintf('gyro bias (חלונות כיווניים):  [%.4f %.4f %.4f]\n', gyroBiasDirectional);
fprintf('gyro bias (כיול חופשי):       [%.4f %.4f %.4f]\n', gyroBiasFreeRotation);
fprintf('(הפרש גדול בין השתיים = דגל אזהרה - שווה לבדוק איזו מהן אמינה)\n');
if gyroBiasSource == "directional"
    gyroBias = gyroBiasDirectional;
else
    gyroBias = gyroBiasFreeRotation;
end
gyro = gyro - gyroBias;
%% -------- חלק ג: ציר "קדימה" בגוף החיישן --------
nominalForwardAxis = nominalForwardAxis / norm(nominalForwardAxis);
forwardAxisSensor = nominalForwardAxis - ...
    dot(nominalForwardAxis, gravityStaticUnit) * gravityStaticUnit;
if norm(forwardAxisSensor) < 0.1
    error("nominalForwardAxis כמעט מאונך למישור האופקי בכיול - בדקי את הציר שבחרת.");
end
forwardAxisSensor = forwardSign * forwardAxisSensor / norm(forwardAxisSensor);
mountTilt_deg = asind(abs(dot(nominalForwardAxis, gravityStaticUnit)));
fprintf('זווית הרכבה משוערת: %.2f מעלות\n', mountTilt_deg);
fprintf('ציר קדימה בצירי החיישן: [%.4f %.4f %.4f]\n', forwardAxisSensor);
%% -------- חלק ד: מעקב כבידה (מסנן משלים) והסרתה --------
n = numel(t_s);
gEstimate = zeros(n,3);
gEstimate(1,:) = acc(1,:) / norm(acc(1,:)) * gMagnitude;
tau = 1/(2*pi*gravityCorrectionHz);
for k = 2:n
    dt = t_s(k) - t_s(k-1);
    omega = gyro(k-1,:);
    gPredicted = gEstimate(k-1,:) - cross(omega, gEstimate(k-1,:)) * dt;
    accNorm = norm(acc(k,:));
% תיקון רק כשגודל וקטור התאוצה קרוב ל-g, כלומר כנראה שאין כרגע
% תאוצה קווית משמעותית - לא רק הגנה נומרית מחלוקה באפס כמו במקור.
if abs(accNorm - gMagnitude) < accelTrustBand * gMagnitude
        gMeasured = acc(k,:) / accNorm * gMagnitude;
        alpha = tau / (tau + dt);
        gBlended = alpha*gPredicted + (1-alpha)*gMeasured;
else
        gBlended = gPredicted;
end
    gEstimate(k,:) = gBlended / norm(gBlended) * gMagnitude;
end
linearAccSensor = acc - gEstimate;
aForwardRaw_ms2 = linearAccSensor * forwardAxisSensor.';
forwardBias = mean(aForwardRaw_ms2(dirMask), 'omitnan');
aForwardRaw_ms2 = aForwardRaw_ms2 - forwardBias;
if applyNeckFilter
if neckFilterCutoffHz >= Fs/2
        error("neckFilterCutoffHz חייב להיות מתחת לתדר נייקוויסט (Fs/2).");
end
    aForwardFiltered_ms2 = lowpass(aForwardRaw_ms2, neckFilterCutoffHz, Fs);
else
    aForwardFiltered_ms2 = aForwardRaw_ms2;
end
%% -------- חלק ד2: תאוצה בצירי עולם (לפי הכבידה, בלי מצפן) --------
% upHat = כיוון "למעלה" האמיתי בכל דגימה (ממעקב הכבידה), בצירי החיישן.
% קדימה-עולם = ציר הקדימה של הברווז משוטח לאופק בכל דגימה, כלומר
% הכיוון האופקי שאליו הברווז פונה. כך הנטייה (pitch/roll) של הגוף לא
% נכנסת לתאוצה:
%   עמ' 1 = קדימה אופקית (בכיוון שהברווז פונה)
%   עמ' 2 = צד אופקי (שמאלה חיובי)
%   עמ' 3 = למעלה (אנכי אמיתי, למעלה חיובי)
% ה-yaw (כיוון מצפן) לא ידוע בלי מגנטומטר (והמגנט ליד המסלול משבש אותו),
% אז "קדימה" הולך עם הכיוון האופקי של הברווז. בשחייה ישרה לאורך הבריכה
% זה כיוון השחייה.
upHat = gEstimate ./ vecnorm(gEstimate, 2, 2);
fwdH  = forwardAxisSensor - (upHat * forwardAxisSensor.') .* upHat;
fwdHn = vecnorm(fwdH, 2, 2);
fwdH  = fwdH ./ fwdHn;
fwdH(fwdHn < 0.17, :) = NaN;   % גוף כמעט אנכי (>80 מעלות) - אין כיוון אופקי מוגדר
latH  = cross(upHat, fwdH, 2);
accWorld_ms2 = [sum(linearAccSensor .* fwdH, 2), ...
                sum(linearAccSensor .* latH, 2), ...
                sum(linearAccSensor .* upHat, 2)];
% bias: בזמן הכיול הברווז לא זז, אז התאוצה שם אמורה להיות 0 (כמו forwardBias)
accWorldBias = mean(accWorld_ms2(dirMask, :), 1, 'omitnan');
accWorld_ms2 = accWorld_ms2 - accWorldBias;
if applyNeckFilter
    accWorldFiltered_ms2 = lowpass(fillmissing(accWorld_ms2, 'linear'), neckFilterCutoffHz, Fs);
    accWorldFiltered_ms2(isnan(accWorld_ms2)) = NaN;
else
    accWorldFiltered_ms2 = accWorld_ms2;
end
% pitch משוער: הזווית שבה "הכבידה כפי שנראית מהחיישן" סטתה מתנוחת
% הכיול (=0 מעלות בדיוק בכיול, לפי הבנייה). מחושב בתוך המישור שנפרש
% ע"י forwardAxisSensor ו-gravityStaticUnit - ציר ה-pitch עצמו.
% הסימן (חיובי=אף למטה/למעלה) לא אומת - כדאי לבדוק אמפירית ע"י הטיה
% ידנית מוכרת של המכשיר ולראות איזה סימן מתקבל, כמו עם forwardSign.
gHatEstimate = gEstimate ./ vecnorm(gEstimate, 2, 2);
pitchEstimate_deg = atan2d(gHatEstimate*forwardAxisSensor', gHatEstimate*gravityStaticUnit');
%% -------- חלק ה: צירוף תווית כיוון/קטע לכל דגימה --------
% מוסכמה: הקטע שבין פיק i לפיק i+1 מתויג בכיוון שנקבע בפיק i (הכיוון
% שהתחיל אחרי אותו מעבר ליד מגנט). <<< ודאי שזו המוסכמה הנכונה מול
% המחברת שלך - אם לא, שני לכיוון של פיק i+1 במקום.
segmentLabel = strings(n,1);
segmentLabel(:) = "לפני הפיק הראשון";
for i = 1:nPeaks
    segStart = peakTime_s(i);
if i < nPeaks
        segEnd = peakTime_s(i+1);
else
        segEnd = t_s(end);
end
    inSeg = t_s >= segStart & t_s <= segEnd;
    segmentLabel(inSeg) = manualDirections(i);
end
%% -------- חלק ו: בדיקות אמינות (Sanity Checks) בלי צורך בוידאו --------
% כמה בדיקות עצמאיות - לא מוכיחות שהכל תקין, אבל תופסות הרבה מהטעויות
% הנפוצות (bias שיורי, ציר הפוך, יחידות לא נכונות) בלי להזדקק לוידאו.
% "זמן שחייה" = משחרור הברווז ועד endCut_s שניות לפני הסוף. כך לא נכנסים
% לבדיקות ההדלקה, הכיול, הסיבוב הידני בין חלונות הכיול, והסרת הלוגר בסוף.
swimMask = t_s >= swimStart_s & t_s < t_s(end) - endCut_s;
% 1) יחס אות/רעש: בזמן הכיול הברווז ודאי לא שוחה, אז אחרי הסרת הכבידה
%    התאוצה-קדימה שם אמורה להיות קרובה לאפס - זו "רצפת הרעש". אם המשרעת
%    בזמן שחייה בפועל לא הרבה מעבר לרצפת הרעש הזו, אי אפשר לסמוך על האות.
noiseStd = std(aForwardRaw_ms2(dirMask), 'omitnan');
swimRMS  = rms(aForwardFiltered_ms2(swimMask), 'omitnan');
fprintf('\n--- בדיקות אמינות ---\n');
fprintf('רעש בזמן כיול (std, אמור להיות קרוב ל-0): %.4f m/s^2\n', noiseStd);
fprintf('RMS תאוצה-קדימה בזמן שחייה: %.4f m/s^2  (יחס אות/רעש: %.1f)\n', ...
    swimRMS, swimRMS/noiseStd);
% אין כלל אצבע אוניברסלי, אבל יחס נמוך מ-3-5 הוא דגל אזהרה שהאות
% "טובע" ברעש/bias שיורי ולא בהכרח משקף תאוצה אמיתית.
snrWarnThreshold = 3;   % <<< שני אם תרצי סף אחר (טווח מקובל: 3-5)
if swimRMS/noiseStd < snrWarnThreshold
    fprintf(['  אזהרה: יחס אות/רעש נמוך מ-%.1f - האות עלול "לטבוע" ' ...
'ברעש/bias שיורי ולא לשקף תנועה אמיתית.\n'], snrWarnThreshold);
end
% 2) סבירות פיזית של סדר הגודל - <<< עדכני את הסף אם יש לך ספרות/ניסיון
%    קודם שאומר אחרת עבור שחיית שטח של ברווזים.
peakForward = max(abs(aForwardFiltered_ms2(swimMask)));
fprintf('שיא |תאוצה-קדימה| בזמן שחייה: %.3f m/s^2 (=%.3f g)\n', ...
    peakForward, peakForward/9.80665);
if peakForward/9.80665 > 2
    fprintf(['  אזהרה: זה גבוה מהצפוי לשחיית שטח - בדקי סימני צירים/' ...
'יחידות/bias לפני שסומכים על זה.\n']);
end
% 3) פריודיות: אם יש תדירות בעיטה ידועה בערך (מספירה ידנית/מהוידאו),
%    האם היא מופיעה כפיק דומיננטי בספקטרום התאוצה-קדימה בזמן שחייה?
% על האות הלא-מסונן: המסונן (2 Hz) מוחק תדרי בעיטה מעל 2 Hz
swimSignal = aForwardRaw_ms2(swimMask) - mean(aForwardRaw_ms2(swimMask), 'omitnan');
[pxx, f] = periodogram(swimSignal, [], [], Fs);
% מחפשים רק מעל 0.5 Hz - מתחת לזה שינויים איטיים (לא בעיטות) "מנצחים"
fSearch = find(f > 0.5);
[~, k] = max(pxx(fSearch));  domIdx = fSearch(k);
fprintf('תדר דומיננטי בתאוצה-קדימה בזמן שחייה: %.2f Hz\n', f(domIdx));
fprintf(['  (אין סף אוטומטי כאן - השוו ידנית לתדר הבעיטה הידוע לך ' ...
'מספירה/מהוידאו, אם יש; פיק לא ברור/רועש בספקטרום הוא דגל אזהרה)\n']);
figure('Name', baseName + " - ספקטרום");
plot(f, pxx); xlim([0, 10]); grid on;
xlabel('תדר [Hz]'); ylabel('הספק');
title('ספקטרום התאוצה-קדימה בזמן שחייה (לזיהוי תדר הבעיטה)');
% 4) עקביות בין כיוונים: בסביבה סימטרית (מים שקטים, בלי זרם), ה-RMS
%    בקטעי East וקטעי West אמור להיות דומה. הפרש שיטתי גדול מרמז על
%    ארטיפקט תלוי-כיוון (בעיית ציר/כיול) ולא על תופעה ביולוגית אמיתית.
rmsEast = rms(aForwardFiltered_ms2(segmentLabel=="East"), 'omitnan');
rmsWest = rms(aForwardFiltered_ms2(segmentLabel=="West"), 'omitnan');
fprintf('RMS תאוצה-קדימה: East=%.4f, West=%.4f (יחס=%.2f)\n', ...
    rmsEast, rmsWest, rmsEast/rmsWest);
ewRatioTolerance = 0.20;   % <<< שני אם תרצי סף אחר (0.20 = סטייה מותרת של 20% מיחס 1:1)
if abs(rmsEast/rmsWest - 1) > ewRatioTolerance
    fprintf(['  אזהרה: הפרש גדול בין East ל-West (סטייה של מעל %.0f%% מיחס 1:1) - ' ...
'ייתכן ארטיפקט תלוי-כיוון (בעיית ציר/כיול) ולא הבדל ביולוגי אמיתי.\n'], ...
        ewRatioTolerance*100);
end
%% -------- תוצאות --------
results = table(t_s, aForwardRaw_ms2, aForwardFiltered_ms2, pitchEstimate_deg, ...
    segmentLabel, ...
'VariableNames', {'Time_s','ForwardRaw_ms2','ForwardFiltered_ms2', ...
'PitchEstimate_deg','Segment'});

%% -------- חלק ז: תאוצה-קדימה סביב כל פיק בנפרד (שנייה לפני/אחרי) --------
% לכל פיק, חותכים חלון קבוע סביב זמן הפיק (ברירת מחדל: שנייה לפני עד
% שנייה אחרי), על ציר זמן יחסי משותף (0 = בדיוק זמן הפיק). כל פיק מקבל
% עמודה משלו בטבלה, עם כותרת לפי מספר הפיק (Peak1, Peak2, ...).
peakWindow_s    = 1;   % <<< שני אם תרצי חלון שונה (שניות לפני/אחרי הפיק)
halfWinSamples  = round(peakWindow_s * Fs);
relTime_s       = (-halfWinSamples:halfWinSamples)' / Fs;   % ציר זמן יחסי לפיק

peakWindowsRaw      = nan(numel(relTime_s), nPeaks);
peakWindowsFiltered = nan(numel(relTime_s), nPeaks);
for p = 1:nPeaks
    [~, peakIdx] = min(abs(t_s - peakTime_s(p)));   % הדגימה הקרובה ביותר לזמן הפיק
    idxRange = (peakIdx - halfWinSamples):(peakIdx + halfWinSamples);
    validIdx = idxRange >= 1 & idxRange <= n;   % הגנה מקצוות ההקלטה (תחילה/סוף)
    peakWindowsRaw(validIdx, p)      = aForwardRaw_ms2(idxRange(validIdx));
    peakWindowsFiltered(validIdx, p) = aForwardFiltered_ms2(idxRange(validIdx));
end

peakColumnNames = "Peak" + string(1:nPeaks);
peakWindowsRawTable      = array2table(peakWindowsRaw,      'VariableNames', peakColumnNames);
peakWindowsFilteredTable = array2table(peakWindowsFiltered, 'VariableNames', peakColumnNames);
peakWindowsRawTable.RelTime_s      = relTime_s;
peakWindowsFilteredTable.RelTime_s = relTime_s;
peakWindowsRawTable      = movevars(peakWindowsRawTable,      'RelTime_s', 'Before', 1);
peakWindowsFilteredTable = movevars(peakWindowsFilteredTable, 'RelTime_s', 'Before', 1);

% מצרפים את הזמן המוחלט של כל פיק כ"תיאור" של העמודה שלו - כך שלכל
% Peak1, Peak2... יש צמוד גם את הזמן (בשעון ובשניות) שבו הפיק הזה קרה
% בפועל בהקלטה המקורית. אפשר לראות את זה עם:
%   peakWindowsFilteredTable.Properties.VariableDescriptions
peakClock = seconds(peakTime_s);
peakClock.Format = 'hh:mm:ss.SS';
peakTimeDescriptions = "זמן הפיק: " + string(peakClock) + " (" + string(peakTime_s) + " שנ')";
peakWindowsRawTable.Properties.VariableDescriptions = ...
    ["ציר זמן יחסי לפיק [שנ']", cellstr(peakTimeDescriptions)'];
peakWindowsFilteredTable.Properties.VariableDescriptions = ...
    ["ציר זמן יחסי לפיק [שנ']", cellstr(peakTimeDescriptions)'];

%% -------- אריזה בסגנון ResOnN הקיים שלך + שמירה ל-mat --------
% כל קובץ נשמר בנפרד ב-ResOnA (כמו קודם), ובנוסף כל הקבצים יחד ב-ResAll.
i = 1;
ResOnA(i).FileName             = filePath;
ResOnA(i).Time_s                = t_s;
ResOnA(i).Acceleration           = [aForwardRaw_ms2, aForwardFiltered_ms2];  % עמ' 1=גולמי, 2=מסונן
ResOnA(i).Pitch_deg              = pitchEstimate_deg;
ResOnA(i).Segment                = segmentLabel;
ResOnA(i).Peaks                  = peaksTable;
ResOnA(i).SwimStart_s            = swimStart_s;   % זמן שחרור הברווז, מהמחברת
ResOnA(i).GravityMagnitude       = gMagnitude;
ResOnA(i).ForwardAxisSensor      = forwardAxisSensor;
ResOnA(i).MountTilt_deg          = mountTilt_deg;
ResOnA(i).GyroBiasDirectional    = gyroBiasDirectional;
ResOnA(i).GyroBiasFreeRotation   = gyroBiasFreeRotation;
ResOnA(i).GyroBiasUsed           = gyroBias;   % זה שבפועל הוחסר, לפי gyroBiasSource
ResOnA(i).PeakWindowsRaw          = peakWindowsRawTable;       % ±peakWindow_s סביב כל פיק, גולמי
ResOnA(i).PeakWindowsFiltered     = peakWindowsFilteredTable;  % ±peakWindow_s סביב כל פיק, מסונן
ResOnA(i).LinearAccSensor         = linearAccSensor;  % תאוצה בלי כבידה, 3 צירי החיישן (m/s^2) - ל-Y ו-Z ב-PowerPhaseAccUnN
ResOnA(i).GravityStatic           = gravityStatic;    % כבידה בזמן הכיול, בצירי החיישן - קובע "למעלה"
ResOnA(i).AccWorld                = accWorld_ms2;          % צירי עולם: [קדימה-אופקי, צד-אופקי(שמאל+), למעלה] m/s^2, גולמי
ResOnA(i).AccWorldFiltered        = accWorldFiltered_ms2;  % אותו דבר, מסונן (neckFilterCutoffHz)
ResOnA(i).AccWorldBias            = accWorldBias;          % ה-bias שהוחסר (ממוצע בזמן הכיול)
% נשמר בתיקיית התוצאות (resultsFolder), בשם לפי הקובץ (למשל
% Yosef2duck4_S1_acce_results.mat), כך שהרצה על ברווז אחר לא דורסת את
% התוצאות הקודמות.
[~, baseName] = fileparts(filePath);
outFile = fullfile(resultsFolder, baseName + "_acce_results.mat");
save(outFile, 'ResOnA');
fprintf('\nנשמר: %s\n', outFile);
if isempty(ResAll), ResAll = ResOnA; else, ResAll(end+1) = ResOnA; end
figure('Name', baseName + " - תאוצה קדימה");
plot(t_s, aForwardRaw_ms2, 'Color', [0.72 0.72 0.72], 'DisplayName','תאוצה קדימה - גולמי');
hold on;
plot(t_s, aForwardFiltered_ms2, 'b', 'LineWidth', 1.3, 'DisplayName','תאוצה קדימה - מסונן');
yline(0, 'k:');
for i = 1:nPeaks
    xline(peakTime_s(i), '--', manualDirections(i), 'Color',[0.8 0.2 0.2]);
end
hold off;
grid on;
xlabel('זמן [שנ׳]'); ylabel('תאוצה קדימה [מ/שנ״ר]');
title(baseName + ": תאוצה קדימה משוערת + סימון פיקים/כיוונים", 'Interpreter', 'none');
legend('Location','best');
figure('Name', baseName + " - Pitch");
plot(t_s, pitchEstimate_deg, 'Color', [0.2 0.5 0.2]);
grid on;
xlabel('זמן [שנ׳]'); ylabel('Pitch משוער [מעלות]');
title(baseName + ": Pitch משוער מה-IMU - לאימות מול BP מהוידאו (HemiduckR)", 'Interpreter', 'none');
% ייצוא אופציונלי:
% writetable(results, baseName + "_forward_acceleration_with_segments.csv");
% writetable(peaksTable, baseName + "_peaks_directions.csv");

catch ME
    % שגיאה בקובץ אחד (למשל מספר כיוונים לא תואם) לא עוצרת את השאר
    fprintf(2, '\n*** %s: %s\n*** מדלגים לקובץ הבא\n', FILES{iF,1}, ME.message);
end
end   % for iF – סוף הלולאה על הקבצים

%% -------- סיכום + שמירה של כל הקבצים יחד --------
fprintf('\n\n==================== סיכום ====================\n');
done = strings(0);
for k = 1:numel(ResAll)
    [~, nm] = fileparts(ResAll(k).FileName);
    done(end+1) = nm; %#ok<SAGROW>
    fprintf('%-18s %2d פיקים\n', nm, height(ResAll(k).Peaks));
end
for k = 1:size(FILES, 1)
    [~, nm] = fileparts(FILES{k,1});
    if ~ismember(nm, done), fprintf('%-18s לא עובד (ראי הודעות למעלה)\n', nm); end
end
if ~isempty(ResAll)
    save(fullfile(resultsFolder, "all_acce_results.mat"), 'ResAll');
    fprintf('כל התוצאות יחד נשמרו: %s\n', fullfile(resultsFolder, "all_acce_results.mat"));
end