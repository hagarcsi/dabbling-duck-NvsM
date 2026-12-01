%For Kobi
close all;
[ResOnN] = NettaSurfaceduckforKOBE();

   
t_cap = 0: 0.04: 1.0;
   tn(:,1) = t_cap;

  for ta = 1:32

       nrmp5xnsurf(:,ta) = spline(ResOnN(ta).timenorm, ResOnN(ta).A(:,10), t_cap);
       nrmp5ynsurf(:,ta) = spline(ResOnN(ta).timenorm, ResOnN(ta).A(:,11), t_cap);
       nrmp5znsurf(:,ta) = spline(ResOnN(ta).timenorm, ResOnN(ta).A(:,12), t_cap);
       nrmp6xnsurf(:,ta) = spline(ResOnN(ta).timenorm, ResOnN(ta).A(:,13), t_cap);
       nrmp6ynsurf(:,ta) = spline(ResOnN(ta).timenorm, ResOnN(ta).A(:,14), t_cap);
       nrmp6znsurf(:,ta) = spline(ResOnN(ta).timenorm, ResOnN(ta).A(:,15), t_cap);
       nrmp7xnsurf(:,ta) = spline(ResOnN(ta).timenorm, ResOnN(ta).A(:,16), t_cap);
       nrmp7ynsurf(:,ta) = spline(ResOnN(ta).timenorm, ResOnN(ta).A(:,17), t_cap);
       nrmp7znsurf(:,ta) = spline(ResOnN(ta).timenorm, ResOnN(ta).A(:,18), t_cap);
       nrmp8xnsurf(:,ta) = spline(ResOnN(ta).timenorm, ResOnN(ta).A(:,19), t_cap);
       nrmp8ynsurf(:,ta) = spline(ResOnN(ta).timenorm, ResOnN(ta).A(:,20), t_cap);
       nrmp8znsurf(:,ta) = spline(ResOnN(ta).timenorm, ResOnN(ta).A(:,21), t_cap);
       Vp7Ns(:,ta) = spline(ResOnN(ta).timenorm, ResOnN(ta).Vtip(:,1), t_cap);
       tetaNs(:,ta) = spline(ResOnN(ta).timenorm, ResOnN(ta).TETA(:,1), t_cap);

       newp5xnsurf(:,ta) = spline(ResOnN(ta).timenorm, ResOnN(ta).relate5(:,1), t_cap);
       newp5ynsurf(:,ta) = spline(ResOnN(ta).timenorm, ResOnN(ta).relate5(:,2), t_cap);
       newp5znsurf(:,ta) = spline(ResOnN(ta).timenorm, ResOnN(ta).relate5(:,3), t_cap);
       newp6xnsurf(:,ta) = spline(ResOnN(ta).timenorm, ResOnN(ta).relate5(:,4), t_cap);
       newp6ynsurf(:,ta) = spline(ResOnN(ta).timenorm, ResOnN(ta).relate5(:,5), t_cap);
       newp6znsurf(:,ta) = spline(ResOnN(ta).timenorm, ResOnN(ta).relate5(:,6), t_cap);
       newp7xnsurf(:,ta) = spline(ResOnN(ta).timenorm, ResOnN(ta).relate5(:,7), t_cap);
       newp7ynsurf(:,ta) = spline(ResOnN(ta).timenorm, ResOnN(ta).relate5(:,8), t_cap);
       newp7znsurf(:,ta) = spline(ResOnN(ta).timenorm, ResOnN(ta).relate5(:,9), t_cap);
       newp8xnsurf(:,ta) = spline(ResOnN(ta).timenorm, ResOnN(ta).relate5(:,10), t_cap);
       newp8ynsurf(:,ta) = spline(ResOnN(ta).timenorm, ResOnN(ta).relate5(:,11), t_cap);
       newp8znsurf(:,ta) = spline(ResOnN(ta).timenorm, ResOnN(ta).relate5(:,12), t_cap);


   end

   Ns = 32  ;                        %numbers of mandarins videos
  
   mp5xNs = mean(nrmpx5mr,2);             %for mandarins: mean and std movment on z axis
   sp5xNs = std(nrmpx5mr,0,2)./sqrt(MR);
   mp5yNs = mean(nrmp5ymr,2);
   sp5yNs = std(nrmp5ymr,0,2)./sqrt(MR);
   mp5zNs = mean(nrmp5zmr,2);  
   sp5zNs = std(nrmp5zmr,0,2)./sqrt(MR);
   mp6xNs = mean(nrmp6xmr,2);
   sp6xNs = std(nrmp6xmr,0,2)./sqrt(MR);
   mp6yNs = mean(nrmp6ymr,2);
   sp6yNs = std(nrmp6ymr,0,2)./sqrt(MR);
   mp6zNs = mean(nrmp6zmr,2);
   sp6zNs = std(nrmp6zmr,0,2)./sqrt(MR);
   mp7xNs = mean(nrmp7xmr,2);
   sp7xNs = std(nrmp7xmr,0,2)./sqrt(MR);
   mp7yNs = mean(nrmp7ymr,2);  
   sp7yNs = std(nrmp7ymr,0,2)./sqrt(MR);
   mp7zNs = mean(nrmp7zmr,2);  
   sp7zNs = std(nrmp7zmr,0,2)./sqrt(MR);
   mp8xNs = mean(nrmp8xmr,2);
   sp8xNs = std(nrmp8xmr,0,2)./sqrt(MR);
   mp8yNs = mean(nrmp8ymr,2);  
   sp8yNs = std(nrmp8ymr,0,2)./sqrt(MR);
   mp8zNs = mean(nrmp8zmr,2);  
   sp8zNs = std(nrmp8zmr,0,2)./sqrt(MR);

   mN5xNs = mean(newp5xmr,2);
   sN5xNs = std(newp5xmr,0,2)./sqrt(MR);
   mN5yNs = mean(newp5ymr,2);
   sN5yNs = std(newp5ymr,0,2)./sqrt(MR);
   mN5zNs = mean(newp5zmr,2);  
   sN5zNs = std(newp5zmr,0,2)./sqrt(MR);
   mN6xNs = mean(newp6xmr,2);
   sN6xNs = std(newp6xmr,0,2)./sqrt(MR);
   mN6yNs = mean(newp6ymr,2);
   sN6yNs = std(newp6ymr,0,2)./sqrt(MR);
   mN6zNs = mean(newp6zmr,2);
   sN6zNs = std(newp6zmr,0,2)./sqrt(MR);
   mN7xNs = mean(newp7xmr,2);
   sN7xNs = std(newp7xmr,0,2)./sqrt(MR);
   mN7yNs = mean(newp7ymr,2);  
   sN7yNs = std(newp7ymr,0,2)./sqrt(MR);
   mN7zNs = mean(newp7zmr,2);  
   sN7zNs = std(newp7zmr,0,2)./sqrt(MR);
   mN8xNs = mean(newp8xmr,2);
   sN8xNs = std(newp8xmr,0,2)./sqrt(MR);
   mN8yNs = mean(newp8ymr,2);  
   sN8yNs = std(newp8ymr,0,2)./sqrt(MR);
   mN8zNs = mean(newp8zmr,2);  
   sN8zNs = std(newp8zmr,0,2)./sqrt(MR);

   mVp7Ns = mean(Vp7Ns,2);  
   sVp7Ns = std(Vp7Ns,0,2)./sqrt(MR);
   mtetaNs = mean(tetaNs,2);  
   stetaNs = std(tetaNs,0,2)./sqrt(MR);


   figure(1)


P5 = [mp5xNs, mp5yNs, mp5zNs];
P6 = [mp6xNs, mp6yNs, mp6zNs];
P7 = [mp7xNs, mp7yNs, mp7zNs];
P8 = [mp8xNs, mp8yNs, mp8zNs];
for index = 1:2:length(P7)
            TC1 = [P5(index,:); P6(index,:)];
            TC2 = [P6(index,:); P8(index,:)];
            TC3 = [P5(index,:); P8(index,:)];
    plot3(TC1(:,1),TC1(:,2),TC1(:,3),'b')
    plot3(TC2(:,1),TC2(:,2),TC2(:,3),'b')
    plot3(TC3(:,1),TC3(:,2),TC3(:,3),'b')
    plot3(P6(:,1),P6(:,2),P6(:,3),'r')
    plot3(P6(1,1),P6(1,2),P6(1,3),'or')
    hold on
end

    grid on
    box on
    title ('Netta surface')
    xlabel ('Longitudinal axis (m)','FontSize',16);
    ylabel('Lateral axis (m)','FontSize',16);
    zlabel('Vertical axis (m)','FontSize',16);


   
figure(3)


P5 = [mN5xNs, mN5yNs, mN5zNs];
P6 = [mN6xNs, mN6yNs, mN6zNs];
P7 = [mN7xNs, mN7yNs, mN7zNs];
P8 = [mN8xNs, mN8yNs, mN8zNs];
for index = 1:2:length(P7)
            TC1 = [P5(index,:); P6(index,:)];
            TC2 = [P6(index,:); P8(index,:)];
            TC3 = [P5(index,:); P8(index,:)];
    plot3(TC1(:,1),TC1(:,2),TC1(:,3),'b')
    plot3(TC2(:,1),TC2(:,2),TC2(:,3),'b')
    plot3(TC3(:,1),TC3(:,2),TC3(:,3),'b')
    hold on
end

    grid on
    box on
    title ('Mandarin surface')
    xlabel ('Longitudinal axis (m)','FontSize',16);
    ylabel('Lateral axis (m)','FontSize',16);
    zlabel('Vertical axis (m)','FontSize',16);

 
    
    POINT(:,1) = mp7xM*1000;
    POINT(:,2) = mp7yM*1000;
    POINT(:,3) = mp7zM*1000;
    MPoint7 (:,1:3) = POINT(:,1:3) - POINT(1,1:3);
    MPOINT7 (:,1) = MPoint7(:,1) -32;
    MPOINT7 (:,2) = MPoint7(:,3) -654;
    MPOINT7 (:,3) = MPoint7(:,2) +341;
    POINT(:,1) = mp7xP*1000;
    POINT(:,2) = mp7yP*1000;
    POINT(:,3) = mp7zP*1000;
    PPoint7 (:,1:3) = POINT(:,1:3) - POINT(1,1:3);
    PPOINT7 (:,1) = PPoint7(:,1) -32;
    PPOINT7 (:,2) = PPoint7(:,3) -654;
    PPOINT7 (:,3) = PPoint7(:,2) +341;

for i = 1
    figure(i+100)

p1 = [mN6xNs(i,1), mN6yNs(i,1), mN6zNs(i,1)];%tip
p2 = [mN5xNs(i,1), mN5yNs(i,1), mN5zNs(i,1)];%base
p3 = [mN8xNs(i,1), mN8yNs(i,1), mN8zNs(i,1)];%trailing


p4 = [mN6xNs(i,1),-0.05,mN6zNs(i,1)];%tipd
p5 = [mN5xNs(i,1),-0.05,mN5zNs(i,1)];%based
p6 = [mN8xNs(i,1),-0.05,mN8zNs(i,1)];%trailingd

p7 = [mN6xNs(i,1),-0.05,-0.1];%behind base
p8 = [mN8xNs(i,1),-0.05,-0.1];%behind trailing

X1 = [p1(1,1),p2(1,1),p3(1,1),p1(1,1)];
Y1 = [p1(1,2),p2(1,2),p3(1,2),p1(1,2)];
Z1 = [p1(1,3),p2(1,3),p3(1,3),p1(1,3)];

X2 = [p4(1,1),p5(1,1),p6(1,1),p4(1,1)];
Y2 = [p4(1,2),p5(1,2),p6(1,2),p4(1,2)];
Z2 = [p4(1,3),p5(1,3),p6(1,3),p4(1,3)];

X3 = [p7(1,1),p8(1,1)];
Y3 = [p7(1,2),p8(1,2)];
Z3 = [p7(1,3),p8(1,3)];

X4 = [p4(1,1),p7(1,1)];
Y4 = [p4(1,2),p7(1,2)];
Z4 = [p4(1,3),p7(1,3)];

X5 = [p6(1,1),p8(1,1)];%
Y5 = [p6(1,2),p8(1,2)];
Z5 = [p6(1,3),p8(1,3)];

base1X = [mN6xNs(i,1),mN6xNs(i,1)];
base1Y = [mN6yNs(i,1),-0.05];
base1Z = [mN6zNs(i,1),mN6zNs(i,1)];

base2X = [mN8xNs(i,1),mN8xNs(i,1)];
base2Y = [mN8yNs(i,1),-0.05];
base2Z = [mN8zNs(i,1),mN8zNs(i,1)];


base3X = [mN5xNs(i,1),mN5xNs(i,1)];
base3Y = [mN5yNs(i,1),-0.05];
base3Z = [mN5zNs(i,1),mN5zNs(i,1)];
j=1;
pnts(:,j:j+2) = [p1;p2;p3;p4;p5;p6;p7;p8];%כ

j=j+4;
%pnts(:,i+3:i+4) = nan;

plot3(X1,Y1,Z1,'r')
hold on
plot3(X2,Y2,Z2,'r')
plot3(X3,Y3,Z3,'r')
plot3(base1X,base1Y,base1Z,"r",LineWidth=1)
plot3(base2X,base2Y,base2Z,"r",LineWidth=1)
plot3(base3X,base3Y,base3Z,"r",LineWidth=1)
scatter3(p1(1,1),p1(1,2),p1(1,3))
scatter3(p3(1,1),p3(1,2),p3(1,3))
plot3(X4,Y4,Z4,'r')
plot3(X5,Y5,Z5,'r')
% plot3(base1X,base1Y,base1Z,"r",LineWidth=1)
% plot3(base2X,base2Y,base2Z,"r",LineWidth=1)
% plot3(base3X,base3Y,base3Z,"r",LineWidth=1)

axis equal
xlabel ('Longitudinal axis (m)','FontSize',16);
    ylabel('Lateral axis (m)','FontSize',16);
    zlabel('Vertical axis (m)','FontSize',16);
% hold off

end
hold off


clearvars -except ResOnN ResOnNV FR FN frms flg pnts nrmp5xpd


