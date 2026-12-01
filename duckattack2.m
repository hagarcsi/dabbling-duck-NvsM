% finding the AoA of the foot in 3D consideration 
% finding the velocity at 0.66 the foot chord and rotating so that it is
% along the X axis, then finding the AoA with the chord and the angle for
% side force (with the span)
% pts is the point 5-8 where  5 is the tip  6 is the exterior digit, 7 is
% the mid digit, 8 is the internal digit

function [a] = duckattack2(pts, fr)
[r,c] = size(pts);
% a point at 2/3 the mid digit
chord = pts(:,1:3) - pts(:,7:9);
p5 =  pts(:,7:9)+(chord(:,1:3)./3);
% the velocity of the foot at p5
Vp5 = velocity(p5,fr);
% the azimuth and zenith of velocity (in the xy plane) relative to the x axis
teta = atan2(Vp5(:,2),Vp5(:,1));
psi = atan2(Vp5(:,3),sqrt(Vp5(:,1).^2+Vp5(:,2).^2));
% rotating the coordinate system to align velocity on the x axis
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
AoA = atan2(C(:,3),C(:,1));
Span = P2(:,4:6) - P2(:,10:12);   % ext-int
dihedral = atan2(Span(:,3),Span(:,2));
a = [180.*AoA./pi, 180.*dihedral./pi, teta, psi];
end

