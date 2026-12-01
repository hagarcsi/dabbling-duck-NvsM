% finding the AoA of the foot in 3D consideration 
% finding the velocity at 0.66 the foot chord and rotating so that it is
% along the X axis, then finding the AoA with the chord and the angle for
% side force (with the span)
% pts is the point 5-8 where  5 is the tip  6 is the exterior digit, 7 is
% the mid digit, 8 is the internal digit

function [a,p5] = duckattack5_V2(pts, fps)

[r,c] = size(pts);
%  m20 = round(0.91.*r);
% a point at 2/3 the mid digit
mid(:,1:3) = pts(:,7:9);
chord = pts(:,1:3) - mid(:,1:3);   % pointing towards the tip
p5 =  mid(:,1:3)+(chord(:,1:3)./3);
% the velocity of the foot at p5
Vp5 = velocity(p5,fps);
% AoA1 = Rot2Foot(pts,p5,Vp5)

% the azimuth and zenith of the chord (in the xy plane) relative to the x axis
teta = atan2(chord(:,2),chord(:,1));
psi = atan2(chord(:,3),sqrt(chord(:,1).^2+chord(:,2).^2));
% rotating the coordinate system to align the chord on the x axis

for j =1:3:10
    for i=1:r
    P(i,j:j+2) = pts(i,j:j+2)-p5(i,1:3);
% rotation about the z axis
 Zrot = [cos(-teta(i,1)) -sin(-teta(i,1)) 0
     sin(-teta(i,1)) cos(-teta(i,1)) 0
     0 0 1
     ];
 VP5(i,1:3) =  (Zrot*(Vp5(i,1:3)'))';
 P1(i,j:j+2) = (Zrot*(P(i,j:j+2)'))';
 
 
Yrot = [cos(psi(i,1)) 0 sin(psi(i,1))
     0 1 0
     -sin(psi(i,1)) 0 cos(psi(i,1))
     ];
 VP5a(i,1:3) =  (Yrot*(VP5(i,1:3)'))';
 P2(i,j:j+2) = (Yrot*(P1(i,j:j+2)'))';
    end
  end

% finding the aoa and dihedral angle
C = P2(:,1:3) - P2(:,7:9);
AoA = atan2(VP5a(:,3),VP5a(:,1));   % in the plane of the chord (no spanwise flow)
Vscal = sqrt(VP5a(:,3).^2+VP5a(:,1).^2);

% for m=1:15
% if AoA(m,1)<0
%     AoA(m,1) = 2.*pi+AoA(m,1);
% elseif and(AoA(m,1)>0,AoA(m,1)<0.4)
%     AoA(m,1) = pi+AoA(m,1);
% end
% end
Span = P2(:,4:6) - P2(:,10:12);   % ext-int
Span(:,4) = sqrt(Span(:,1).^2+Span(:,2).^2+Span(:,3).^2);
dihedral = atan2(Span(:,3),Span(:,2));

% for i=m20:r    % for the last 20% of the power phase
%     AoA(i,1) = atan2(VP5a(i,2),VP5a(i,1));
% end


% Finding the direction of lift

L = [1 0 0]; 

for i=1:r
    if isnan(AoA(i,1))
        break
    elseif and(AoA(i,1)>0,AoA(i,1)<=pi./2)   % between 0 an 90 degrees 
        rotL = pi./2-AoA(i,1);
    elseif and(AoA(i,1)<=0,AoA(i,1)>=-pi./2)
        rotL = -(pi./2+AoA(i,1));
    elseif and(AoA(i,1)>pi./2,AoA(i,1)<=pi)
        rotL = -(pi./2+AoA(i,1));
    elseif and(AoA(i,1)<0,AoA(i,1)<-pi./2)
        rotL = -(AoA(i,1)-pi./2);
    end


    % finding the direction of lift
Yroti = [cos(rotL) 0 sin(rotL)
     0 1 0
     -sin(rotL) 0 cos(rotL)
     ];
Ldir(i,1:3) = (Yroti*(L'))';

% Rotating back to to camera frame fo referecne
 
Yrot = [cos(-psi(i,1)) 0 sin(-psi(i,1))
     0 1 0
     -sin(-psi(i,1)) 0 cos(-psi(i,1))
     ];

Ldir(i,1:3) = (Yrot*(Ldir(i,1:3)'))';

Zrot = [cos(teta(i,1)) -sin(teta(i,1)) 0
     sin(teta(i,1)) cos(teta(i,1)) 0
     0 0 1
     ];
Ldir(i,1:3) = (Zrot*(Ldir(i,1:3)'))';
end

a = [AoA, 180.*dihedral./pi, Vscal(:,1), Span(:,4), Ldir];
end

