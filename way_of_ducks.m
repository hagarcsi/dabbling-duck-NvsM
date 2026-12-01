clear all
close all
cd('C:\Users\hagar\OneDrive\Desktop\for Phd!\question1\surface swimming')
load('HemiduckOnN_results.mat')
load('HemiduckR_results.mat')
load('HemiduckD_results.mat')

%% OnN
for k = 1:length(ResOnN)
    A = ResOnN(k).A;
    figure(1)
    subplot(6,6,k)
    plot3(A(:,22),A(:,23),A(:,24), 'k');
    hold on
    plot3(A(:,13),A(:,14),A(:,15), 'r');
    plot3(A(:,16),A(:,17),A(:,18), 'g');
    plot3(A(:,19),A(:,20),A(:,21), 'b');
    plot3(A(1,22),A(1,23),A(1,24), 'ok');
    plot3(A(1,13),A(1,14),A(1,15), 'or');
    plot3(A(1,16),A(1,17),A(1,18), 'og');
    plot3(A(1,19),A(1,20),A(1,21), 'ob');
    axis equal
    grid on
    box on
    view(3)
    title(strcat('V = ', num2str(ResOnN(k).Vswim)));
end

%% R
for k = 1:length(ResR)
    A = ResR(k).dataf;
    figure(2)
    subplot(7,6,k)
    plot3(A(:,22),A(:,23),A(:,24), 'k');
    hold on
    plot3(A(:,13),A(:,14),A(:,15), 'r');
    plot3(A(:,16),A(:,17),A(:,18), 'g');
    plot3(A(:,19),A(:,20),A(:,21), 'b');
    plot3(A(1,22),A(1,23),A(1,24), 'ok');
    plot3(A(1,13),A(1,14),A(1,15), 'or');
    plot3(A(1,16),A(1,17),A(1,18), 'og');
    plot3(A(1,19),A(1,20),A(1,21), 'ob');
    axis equal
    grid on
    box on
    view(3)
    title(strcat('V = ', num2str(ResR(k).Vswim)));
end

%% D
for k = 1:length(ResD)
    A = ResD(k).dataf;
    figure(3)
    subplot(5,6,k)
    plot3(A(:,1),A(:,2),A(:,3), 'k');
    hold on
    plot3(A(:,13),A(:,14),A(:,15), 'r');
    plot3(A(:,16),A(:,17),A(:,18), 'g');
    plot3(A(:,19),A(:,20),A(:,21), 'b');
    plot3(A(1,1),A(1,2),A(1,3), 'ok');
    plot3(A(1,13),A(1,14),A(1,15), 'or');
    plot3(A(1,16),A(1,17),A(1,18), 'og');
    plot3(A(1,19),A(1,20),A(1,21), 'ob');
    axis equal
    grid on
    box on
    view(3)
    title(strcat('V = ', num2str(ResD(k).Vswim)));
end

for k = 1:length(ResOnN)
    A = ResOnN(k).BC;
    figure(4)
    subplot(6,6,k)
    plot3(A(:,22),A(:,23),A(:,24), 'k');
    hold on
    plot3(A(:,13),A(:,14),A(:,15), 'r');
    plot3(A(:,16),A(:,17),A(:,18), 'g');
    plot3(A(:,19),A(:,20),A(:,21), 'b');
    plot3(A(1,22),A(1,23),A(1,24), 'ok');
    plot3(A(1,13),A(1,14),A(1,15), 'or');
    plot3(A(1,16),A(1,17),A(1,18), 'og');
    plot3(A(1,19),A(1,20),A(1,21), 'ob');
    axis equal
    grid on
    box on
    view(3)
    title(strcat('V = ', num2str(ResOnN(k).Vswim)));
end

%% R
for k = 1:length(ResR)
    A = ResR(k).BC;
    figure(5)
    subplot(7,6,k)
    plot3(A(:,22),A(:,23),A(:,24), 'k');
    hold on
    plot3(A(:,13),A(:,14),A(:,15), 'r');
    plot3(A(:,16),A(:,17),A(:,18), 'g');
    plot3(A(:,19),A(:,20),A(:,21), 'b');
    plot3(A(1,22),A(1,23),A(1,24), 'ok');
    plot3(A(1,13),A(1,14),A(1,15), 'or');
    plot3(A(1,16),A(1,17),A(1,18), 'og');
    plot3(A(1,19),A(1,20),A(1,21), 'ob');
    axis equal
    grid on
    box on
    view(3)
    title(strcat('V = ', num2str(ResR(k).Vswim)));
end

for k = 1:length(ResD)
    A = ResD(k).BC;
    figure(6)
    subplot(5,6,k)
   plot3(A(:,22),A(:,23),A(:,24), 'k');
    hold on
    plot3(A(:,13),A(:,14),A(:,15), 'r');
    plot3(A(:,16),A(:,17),A(:,18), 'g');
    plot3(A(:,19),A(:,20),A(:,21), 'b');
    plot3(A(1,22),A(1,23),A(1,24), 'ok');
    plot3(A(1,13),A(1,14),A(1,15), 'or');
    plot3(A(1,16),A(1,17),A(1,18), 'og');
    plot3(A(1,19),A(1,20),A(1,21), 'ob');
    axis equal
    grid on
    box on
    view(3)
    title(strcat('V = ', num2str(ResD(k).Vswim)));
end

%% OnN
for k = 1:length(ResOnN)
    A = ResOnN(k).A;
    figure(7)
    subplot(6,6,k)
    plot(A(:,22),A(:,24), 'k');
    hold on
    plot(A(:,13),A(:,15), 'r');
    plot(A(:,16),A(:,18), 'g');
    plot(A(:,19),A(:,21), 'b');
    plot(A(1,22),A(1,24), 'ok');
    plot(A(1,13),A(1,15), 'or');
    plot(A(1,16),A(1,18), 'og');
    plot(A(1,19),A(1,21), 'ob');
    axis equal
    grid on
    box on
    title(strcat('V = ', num2str(ResOnN(k).Vswim)));
end

%% R
for k = 1:length(ResR)
    A = ResR(k).dataf;
    figure(8)
    subplot(7,6,k)
    plot(A(:,22),A(:,24), 'k');
    hold on
    plot(A(:,13),A(:,15), 'r');
    plot(A(:,16),A(:,18), 'g');
    plot(A(:,19),A(:,21), 'b');
    plot(A(1,22),A(1,24), 'ok');
    plot(A(1,13),A(1,15), 'or');
    plot(A(1,16),A(1,18), 'og');
    plot(A(1,19),A(1,21), 'ob');
    axis equal
    grid on
    box on
    title(strcat('V = ', num2str(ResR(k).Vswim)));
end

%% D
for k = 1:length(ResD)
    A = ResD(k).dataf;
    figure(9)
    subplot(5,6,k)
    plot(A(:,22),A(:,24), 'k');
    hold on
    plot(A(:,13),A(:,15), 'r');
    plot(A(:,16),A(:,18), 'g');
    plot(A(:,19),A(:,21), 'b');
    plot(A(1,22),A(1,24), 'ok');
    plot(A(1,13),A(1,15), 'or');
    plot(A(1,16),A(1,18), 'og');
    plot(A(1,19),A(1,21), 'ob');
    axis equal
    grid on
    box on
    title(strcat('V = ', num2str(ResD(k).Vswim)));
end

for k = 1:length(ResOnN)
    A = ResOnN(k).BC;
    figure(10)
    subplot(6,6,k)
    plot(A(:,22),A(:,24), 'k');
    hold on
    plot(A(:,13),A(:,15), 'r');
    plot(A(:,16),A(:,18), 'g');
    plot(A(:,19),A(:,21), 'b');
    plot(A(1,22),A(1,24), 'ok');
    plot(A(1,13),A(1,15), 'or');
    plot(A(1,16),A(1,18), 'og');
    plot(A(1,19),A(1,21), 'ob');
    axis equal
    grid on
    box on
    title(strcat('V = ', num2str(ResOnN(k).Vswim)));
end

%% R
for k = 1:length(ResR)
    A = ResR(k).BC;
    figure(11)
    subplot(7,6,k)
    plot(A(:,22),A(:,24), 'k');
    hold on
    plot(A(:,13),A(:,15), 'r');
    plot(A(:,16),A(:,18), 'g');
    plot(A(:,19),A(:,21), 'b');
    plot(A(1,22),A(1,24), 'ok');
    plot(A(1,13),A(1,15), 'or');
    plot(A(1,16),A(1,18), 'og');
    plot(A(1,19),A(1,21), 'ob');
    axis equal
    grid on
    box on
    title(strcat('V = ', num2str(ResR(k).Vswim)));
end

for k = 1:length(ResD)
    A = ResD(k).BC;
    figure(12)
    subplot(5,6,k)
    plot(A(:,22),A(:,24), 'k');
    hold on
    plot(A(:,13),A(:,15), 'r');
    plot(A(:,16),A(:,18), 'g');
    plot(A(:,19),A(:,21), 'b');
    plot(A(1,22),A(1,24), 'ok');
    plot(A(1,13),A(1,15), 'or');
    plot(A(1,16),A(1,18), 'og');
    plot(A(1,19),A(1,21), 'ob');
    axis equal
    grid on
    box on
    title(strcat('V = ', num2str(ResD(k).Vswim)));
end