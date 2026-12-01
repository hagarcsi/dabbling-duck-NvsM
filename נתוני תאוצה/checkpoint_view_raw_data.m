close all
%% ============================================================
%  שלב בסיסי: ייבוא כל הגיליון למטלאב + גרפים דו-ממדיים
%  (זמן מול תאוצה, זמן מול גירוסקופ, זמן מול מצפן)
%  אבן דרך לבדיקה ויזואלית - איפה הכיול ואיפה הפיקים - לפני שממשיכים
%  (בלי חיתוך לפי frames, בלי סיבובים - רק לראות הכל)
%  ============================================================

%% -------- קלט --------
filePath = "C:\Users\hagar\OneDrive\Desktop\for Phd!\נטה אדומת ראש\שחייה על פני המים\נתוני תאוצה\Yosef1 duck2_S1.csv";   % <<< שני לנתיב שלך

%% -------- קריאת הקובץ פעם אחת --------
% שימוש ב-detectImportOptions שומר על שמות העמודות המקוריים
% ומייבא הכל בעמודות עם הטיפוס הנכון (מספרי/טקסט) בקריאה אחת,
% שזה בדיוק מה שמטלאב עושה טוב יותר מאקסל על קבצים כבדים.
%
% הקובץ הוא CSV (לא Excel) - לכן אין פרמטר "Sheet",
% ובמקום זה מציינים את המפריד (Delimiter) במפורש.
% אם הקובץ נוצר עם הגדרות אזוריות ישראליות/אירופאיות,
% המפריד הוא לרוב נקודה-פסיק ";" ולא פסיק רגיל.
opts = detectImportOptions(filePath, "Delimiter", ";");
T = readtable(filePath, opts);
fprintf("נטענו %d שורות ו-%d עמודות\n", height(T), width(T));
disp(T.Properties.VariableNames)   % <-- הצג את שמות העמודות בפועל,
%     כדי לוודא ששמות עמודות המצפן/תאוצה/גירו למטה נכונים

%% -------- עמודות המצפן --------
% שני כאן לשמות המדויקים כפי שהם מופיעים בכותרות שלך (מה שמודפס למעלה)
compCols = ["compX", "compY", "compZ"];   % <<< שני אם צריך
missingComp = compCols(~ismember(compCols, string(T.Properties.VariableNames)));
if ~isempty(missingComp)
    error("חסרות עמודות בקובץ: %s", strjoin(missingComp, ", "));
end
compX = T.(compCols(1));
compY = T.(compCols(2));
compZ = T.(compCols(3));

%% -------- עמודות התאוצה --------
accCols = ["accX", "accY", "accZ"];
missingAcc = accCols(~ismember(accCols, string(T.Properties.VariableNames)));
if ~isempty(missingAcc)
    error("חסרות עמודות בקובץ: %s", strjoin(missingAcc, ", "));
end
accX = T.(accCols(1));
accY = T.(accCols(2));
accZ = T.(accCols(3));

%% -------- עמודות הגירוסקופ --------
gyroCols = ["gyroX", "gyroY", "gyroZ"];   % <<< שני אם צריך
missingGyro = gyroCols(~ismember(gyroCols, string(T.Properties.VariableNames)));
if ~isempty(missingGyro)
    error("חסרות עמודות בקובץ: %s", strjoin(missingGyro, ", "));
end
gyroX = T.(gyroCols(1));
gyroY = T.(gyroCols(2));
gyroZ = T.(gyroCols(3));

%% -------- ציר הזמן --------
% בקובץ שלך יש עמודת Time ייעודית - נשתמש בה ישירות כציר X.
timeVec = T.Time;
% הערה 1: אם ההקלטה בקובץ הזה חוצה חצות (כלומר משתרעת על יותר מיום
% קלנדרי אחד), עמודת Time לבד לא תשקף את זה נכון (היא "מתאפסת" בכל
% חצות). במקרה כזה עדיף לשלב את Date ו-Time לזמן מלא:
%   timeVec = T.Date + timeofday(T.Time);
% אם מדובר בהקלטה בת כמה שניות/דקות/שעות בודדות באותו יום - אין צורך בזה.
%
% הערה 2: אם T.Time יובאה כטקסט (string/cell) ולא כ-duration/datetime
% (אפשר לבדוק עם: class(T.Time) ), צריך להמיר אותה קודם, למשל:
%   timeVec = duration(T.Time, 'InputFormat', 'hh:mm:ss.SSS');
% (התאימי את ה-InputFormat לפורמט השעה בפועל בקובץ שלך)

%% -------- גרף 1: זמן מול נתוני התאוצה --------
figure;
plot(timeVec, accX, '-', 'LineWidth', 1, 'DisplayName', 'Acc X'); hold on;
plot(timeVec, accY, '-', 'LineWidth', 1, 'DisplayName', 'Acc Y');
plot(timeVec, accZ, '-', 'LineWidth', 1, 'DisplayName', 'Acc Z');
hold off;
grid on;
xlabel('זמן');
ylabel('ערכי תאוצה');
title('נתוני התאוצה לאורך זמן');
legend('show', 'Location', 'best');

%% -------- גרף 2: זמן מול נתוני הגירוסקופ --------
figure;
plot(timeVec, gyroX, '-', 'LineWidth', 1, 'DisplayName', 'Gyro X'); hold on;
plot(timeVec, gyroY, '-', 'LineWidth', 1, 'DisplayName', 'Gyro Y');
plot(timeVec, gyroZ, '-', 'LineWidth', 1, 'DisplayName', 'Gyro Z');
hold off;
grid on;
xlabel('זמן');
ylabel('ערכי גירוסקופ');
title('נתוני הגירוסקופ לאורך זמן');
legend('show', 'Location', 'best');

%% -------- גרף 3: זמן מול נתוני המצפן --------
% שלוש העמודות (compX, compY, compZ) מוצגות יחד מול ציר הזמן,
% כל אחת בקו/צבע נפרד, כדי לראות את המגמה של כל אחת לאורך הזמן.
figure;
plot(timeVec, compX, '-', 'LineWidth', 1, 'DisplayName', 'Compass X'); hold on;
plot(timeVec, compY, '-', 'LineWidth', 1, 'DisplayName', 'Compass Y');
plot(timeVec, compZ, '-', 'LineWidth', 1, 'DisplayName', 'Compass Z');
hold off;
grid on;
xlabel('זמן');
ylabel('ערכי מצפן');
title('נתוני המצפן לאורך זמן');
legend('show', 'Location', 'best');

%% -------- ממוצעי תאוצה לשני קטעי הקליברציה --------
% הזמנים הבאים זוהו ידנית מתוך הגרף (שני כיווני הקליברציה).
% ההנחה: timeVec הוא מטיפוס duration (כי עמודת Time בקובץ היא שעה בפורמט
% hh:mm:ss.SSS). אם class(timeVec) הוא datetime ולא duration, יש להחליף
% את שורות ה-duration למטה בבניית datetime מתאימה במקום.
calib1_start = duration("00:01:53.540", "InputFormat", "hh:mm:ss.SSS");
calib1_end   = duration("00:02:29.200", "InputFormat", "hh:mm:ss.SSS");
calib2_start = duration("00:04:06.300", "InputFormat", "hh:mm:ss.SSS");
calib2_end   = duration("00:04:56.230", "InputFormat", "hh:mm:ss.SSS");

mask1 = timeVec >= calib1_start & timeVec <= calib1_end;
mask2 = timeVec >= calib2_start & timeVec <= calib2_end;

meanAcc1 = [mean(accX(mask1), 'omitnan'), mean(accY(mask1), 'omitnan'), mean(accZ(mask1), 'omitnan')];
meanAcc2 = [mean(accX(mask2), 'omitnan'), mean(accY(mask2), 'omitnan'), mean(accZ(mask2), 'omitnan')];

fprintf("\nקטע קליברציה 1 (%s - %s), %d דגימות:\n", string(calib1_start), string(calib1_end), nnz(mask1));
fprintf("  ממוצע accX = %.4f\n  ממוצע accY = %.4f\n  ממוצע accZ = %.4f\n", meanAcc1);

fprintf("\nקטע קליברציה 2 (%s - %s), %d דגימות:\n", string(calib2_start), string(calib2_end), nnz(mask2));
fprintf("  ממוצע accX = %.4f\n  ממוצע accY = %.4f\n  ממוצע accZ = %.4f\n", meanAcc2);

% הכל יחד בטבלה נוחה לעין, שני הכיוונים אחד מול השני:
calibTable = array2table([meanAcc1; meanAcc2], ...
    'VariableNames', {'accX_mean', 'accY_mean', 'accZ_mean'}, ...
    'RowNames', {'כיוון1', 'כיוון2'});
disp(calibTable)
