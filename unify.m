% A function to convert vector A to unit vector a
% we assume the vector elements are three columns
% r is the number of rows (times/samples)

function a = unify(A,r)
for i=1:r
    b = sqrt(dot(A(i,1:3),A(i,1:3)));
    a(i,1:3) = A(i,1:3)./b;
end
end