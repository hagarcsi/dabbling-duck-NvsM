function Ldir = incidence(a)   %וקטור יחידה של העילוי!
[r,c] = size(a);
teta = a(:,3) ; 
psi = a(:,4);
  
for i = 1:r
Ldir(i,1:3) = [0 0 1]; % lift direction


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

end
