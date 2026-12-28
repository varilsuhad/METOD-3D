function [R1,M1,sag] = second_full_order_fun(eleman,node,EL)
% Double-curl and mass matrices for the full second order basis
% (30 functions per tetrahedron). System matrix: A = R1 + 1i*w*mu*M1
%   eleman : 4 x Ne, node numbers, sorted with sort(eleman,1)
%   node   : 3 x Nn, coordinates (m)
%   EL     : element table of build_tet_topology_maps
%   R1, M1 : double-curl matrix, mass matrix multiplied by the conductivity
%   sag    : right-hand sides of the two source polarizations
% Order of the unknowns: edge1, edge2, edge3, face1 (2 per face), face2
% Deniz Varılsüha, Istanbul Technical University

% 5 points, exact for degree 3
xa1= [ 0.2500000000000000, 0.5000000000000000, 0.1666666666666667, 0.1666666666666667, 0.1666666666666667];
ya1= [ 0.2500000000000000, 0.1666666666666667, 0.1666666666666667, 0.1666666666666667, 0.5000000000000000];
za1= [ 0.2500000000000000, 0.1666666666666667, 0.1666666666666667, 0.5000000000000000, 0.1666666666666667];
wt1= [-0.8000000000000000, 0.4500000000000000, 0.4500000000000000, 0.4500000000000000, 0.4500000000000000]/6;

% 11 points, degree 4
xa2= [0.2500000000000000, 0.7857142857142857, 0.0714285714285714, 0.0714285714285714, 0.0714285714285714, ...
     0.1005964238332008, 0.3994035761667992, 0.3994035761667992, 0.3994035761667992, 0.1005964238332008, 0.1005964238332008];
ya2= [0.2500000000000000, 0.0714285714285714, 0.0714285714285714, 0.0714285714285714, 0.7857142857142857, ...
     0.3994035761667992, 0.1005964238332008, 0.3994035761667992, 0.1005964238332008, 0.3994035761667992, 0.1005964238332008];
za2= [0.2500000000000000, 0.0714285714285714, 0.0714285714285714, 0.7857142857142857, 0.0714285714285714, ...
     0.3994035761667992, 0.3994035761667992, 0.1005964238332008, 0.1005964238332008, 0.1005964238332008, 0.3994035761667992];
wt2=[-0.0789333333333333, 0.0457333333333333, 0.0457333333333333, 0.0457333333333333, 0.0457333333333333, ...
     0.1493333333333333, 0.1493333333333333, 0.1493333333333333, 0.1493333333333333, 0.1493333333333333, 0.1493333333333333]/6;

eleman=eleman';
node=node';

ep=10^-5;

% Basis functions, L: barycentric coordinate, p: its gradient
%   edge1 : L1*p2-L2*p1
%   edge2 : L1*p2+L2*p1 = grad(L1*L2)
%   edge3 : grad(L1^2*L2-L1*L2^2)
%   face1 : 2*L2*L3*p1-L1*L3*p2-L1*L2*p3, two per face
%   face2 : grad(L1*L2*L3)

lis=[1 2;1 3; 1 4 ; 2 3; 2 4 ;3 4];  % end nodes of the six edges
lis2=[3 2 4 ; 3 1 4; 2 1 4; 2 1 3];  % nodes of the four faces, face i is opposite to node i

M=ones(4,4);

al=EL(:,5:10);
totkenar=max(al(:));

al=EL(:,16:19);
totyuzey=max(al(:));

sag=zeros(totkenar*3+totyuzey*3,2);

ix1=[];iy1=[];iv1a=[];iv1b=[];sayac1=0;  % triplets of R1 and M1

rot1=zeros(6,6);
F1=zeros(6,6);

kler=zeros(1,6);

spmd
    for ii=1:size(eleman,1)
        % the elements are shared among the workers
        if(mod(ii,spmdSize)==spmdIndex-1)
        else
            continue;
        end

        sigma=1./EL(ii,11);
        nler=eleman(ii,1:4);

        XYZ=node(nler,:)';

        M(2:end,:)=XYZ;

        Ve=det(M)/6;

        % Jacobian of the reference element, its inverse gives the gradients of L
        sgn=sign(Ve);

        Jabc=[ (-XYZ(1,1)+XYZ(1,2)) (-XYZ(2,1)+XYZ(2,2)) (-XYZ(3,1)+XYZ(3,2));...
               (-XYZ(1,1)+XYZ(1,3)) (-XYZ(2,1)+XYZ(2,3)) (-XYZ(3,1)+XYZ(3,3));...
               (-XYZ(1,1)+XYZ(1,4)) (-XYZ(2,1)+XYZ(2,4)) (-XYZ(3,1)+XYZ(3,4))];

        det1=det(Jabc)*sgn;
        Jxyz=inv(Jabc);

        % Double curl: edge1 * edge1
        xa=xa1;
        ya=ya1;
        za=za1;
        wt=wt1;
        for i=1:6
            for j=1:6
                i1=lis(i,1);
                i2=lis(i,2);
                j1=lis(j,1);
                j2=lis(j,2);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    sek1=2*cross(p1,p2);

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    sek2=2*cross(p1,p2);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                rot1(i,j)=sum1;
            end
        end

        % Double curl: edge1 * face1
        xa=xa1;
        ya=ya1;
        za=za1;
        wt=wt1;
        for i=1:6
            for j=1:4
                i1=lis(i,1);
                i2=lis(i,2);
                j1=lis2(j,1);
                j2=lis2(j,2);
                j3=lis2(j,3);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    sek1=2*cross(p1,p2);

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=3*cross(L3*p2+L2*p3,p1);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                rot4(i,j)=sum1;

                j1=lis2(j,2);
                j2=lis2(j,3);
                j3=lis2(j,1);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    sek1=2*cross(p1,p2);

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=3*cross(L3*p2+L2*p3,p1);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                rot4(i,j+4)=sum1;
            end
        end

        % Double curl: face1 * face1
        xa=xa1;
        ya=ya1;
        za=za1;
        wt=wt1;
        for i=1:4
            for j=1:4
                i1=lis2(i,1);
                i2=lis2(i,2);
                i3=lis2(i,3);
                j1=lis2(j,1);
                j2=lis2(j,2);
                j3=lis2(j,3);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=3*cross(L3*p2+L2*p3,p1);

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=3*cross(L3*p2+L2*p3,p1);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                rot6(i,j)=sum1;

                j1=lis2(j,2);
                j2=lis2(j,3);
                j3=lis2(j,1);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=3*cross(L3*p2+L2*p3,p1);

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=3*cross(L3*p2+L2*p3,p1);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                rot6(i,j+4)=sum1;
                rot6(j+4,i)=sum1;

                i1=lis2(i,2);
                i2=lis2(i,3);
                i3=lis2(i,1);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=3*cross(L3*p2+L2*p3,p1);

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=3*cross(L3*p2+L2*p3,p1);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                rot6(i+4,j+4)=sum1;
            end
        end

        % Mass: edge1 * edge1
        xa=xa1;
        ya=ya1;
        za=za1;
        wt=wt1;
        for i=1:6
            for j=1:6
                i1=lis(i,1);
                i2=lis(i,2);
                j1=lis(j,1);
                j2=lis(j,2);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=L1*p2-L2*p1;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=L1*p2-L2*p1;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F1(i,j)=sum1;
            end
        end

        % Mass: edge1 * edge2
        xa=xa1;
        ya=ya1;
        za=za1;
        wt=wt1;
        for i=1:6
            for j=1:6
                i1=lis(i,1);
                i2=lis(i,2);
                j1=lis(j,1);
                j2=lis(j,2);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=L1*p2-L2*p1;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=L1*p2+L2*p1;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F2(i,j)=sum1;
            end
        end

        % Mass: edge2 * edge2
        xa=xa1;
        ya=ya1;
        za=za1;
        wt=wt1;
        for i=1:6
            for j=1:6
                i1=lis(i,1);
                i2=lis(i,2);
                j1=lis(j,1);
                j2=lis(j,2);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=L1*p2+L2*p1;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=L1*p2+L2*p1;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F3(i,j)=sum1;
            end
        end

        % Mass: edge1 * face1
        xa=xa1;
        ya=ya1;
        za=za1;
        wt=wt1;
        for i=1:6
            for j=1:4
                i1=lis(i,1);
                i2=lis(i,2);
                j1=lis2(j,1);
                j2=lis2(j,2);
                j3=lis2(j,3);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=(L1*p2-L2*p1);

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=L2*(L3*p1-L1*p3)+L3*(L2*p1-L1*p2);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F4(i,j)=sum1;

                j1=lis2(j,2);
                j2=lis2(j,3);
                j3=lis2(j,1);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=(L1*p2-L2*p1);

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=L2*(L3*p1-L1*p3)+L3*(L2*p1-L1*p2);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F4(i,j+4)=sum1;
            end
        end

        % Mass: edge2 * face1
        xa=xa1;
        ya=ya1;
        za=za1;
        wt=wt1;
        for i=1:6
            for j=1:4
                i1=lis(i,1);
                i2=lis(i,2);
                j1=lis2(j,1);
                j2=lis2(j,2);
                j3=lis2(j,3);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=(L1*p2+L2*p1);

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=L2*(L3*p1-L1*p3)+L3*(L2*p1-L1*p2);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F5(i,j)=sum1;

                j1=lis2(j,2);
                j2=lis2(j,3);
                j3=lis2(j,1);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=(L1*p2+L2*p1);

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=L2*(L3*p1-L1*p3)+L3*(L2*p1-L1*p2);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F5(i,j+4)=sum1;
            end
        end

        % Mass: face1 * face1
        xa=xa2;
        ya=ya2;
        za=za2;
        wt=wt2;
        for i=1:4
            for j=1:4
                i1=lis2(i,1);
                i2=lis2(i,2);
                i3=lis2(i,3);
                j1=lis2(j,1);
                j2=lis2(j,2);
                j3=lis2(j,3);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=L2*(L3*p1-L1*p3)+L3*(L2*p1-L1*p2);

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=L2*(L3*p1-L1*p3)+L3*(L2*p1-L1*p2);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F6(i,j)=sum1;

                j1=lis2(j,2);
                j2=lis2(j,3);
                j3=lis2(j,1);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=L2*(L3*p1-L1*p3)+L3*(L2*p1-L1*p2);

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=L2*(L3*p1-L1*p3)+L3*(L2*p1-L1*p2);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F6(i,j+4)=sum1;
                F6(j+4,i)=sum1;

                i1=lis2(i,2);
                i2=lis2(i,3);
                i3=lis2(i,1);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=L2*(L3*p1-L1*p3)+L3*(L2*p1-L1*p2);

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=L2*(L3*p1-L1*p3)+L3*(L2*p1-L1*p2);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F6(i+4,j+4)=sum1;
            end
        end

        % Mass: edge1 * edge3
        xa=xa1;
        ya=ya1;
        za=za1;
        wt=wt1;
        for i=1:6
            for j=1:6
                i1=lis(i,1);
                i2=lis(i,2);
                j1=lis(j,1);
                j2=lis(j,2);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=L1*p2-L2*p1;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(2*L1*L2-L2^2)*p1+(L1^2-2*L1*L2)*p2;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F7(i,j)=sum1;
            end
        end

        % Mass: edge1 * face2
        xa=xa1;
        ya=ya1;
        za=za1;
        wt=wt1;
        for i=1:6
            for j=1:4
                i1=lis(i,1);
                i2=lis(i,2);
                j1=lis2(j,3);
                j2=lis2(j,1);
                j3=lis2(j,2);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=(L1*p2-L2*p1);

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=L1*L2*p3+L1*L3*p2+L2*L3*p1;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F8(i,j)=sum1;
            end
        end

        % Mass: edge2 * edge3
        xa=xa1;
        ya=ya1;
        za=za1;
        wt=wt1;
        for i=1:6
            for j=1:6
                i1=lis(i,1);
                i2=lis(i,2);
                j1=lis(j,1);
                j2=lis(j,2);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=L1*p2+L2*p1;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(2*L1*L2-L2^2)*p1+(L1^2-2*L1*L2)*p2;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F9(i,j)=sum1;
            end
        end

        % Mass: edge2 * face2
        xa=xa1;
        ya=ya1;
        za=za1;
        wt=wt1;
        for i=1:6
            for j=1:4
                i1=lis(i,1);
                i2=lis(i,2);
                j1=lis2(j,3);
                j2=lis2(j,1);
                j3=lis2(j,2);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=(L1*p2+L2*p1);

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=L1*L2*p3+L1*L3*p2+L2*L3*p1;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F10(i,j)=sum1;
            end
        end

        % Mass: edge3 * edge3
        xa=xa2;
        ya=ya2;
        za=za2;
        wt=wt2;
        for i=1:6
            for j=1:6
                i1=lis(i,1);
                i2=lis(i,2);
                j1=lis(j,1);
                j2=lis(j,2);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=(2*L1*L2-L2^2)*p1+(L1^2-2*L1*L2)*p2;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(2*L1*L2-L2^2)*p1+(L1^2-2*L1*L2)*p2;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F11(i,j)=sum1;
            end
        end

        % Mass: edge3 * face1
        xa=xa2;
        ya=ya2;
        za=za2;
        wt=wt2;
        for i=1:6
            for j=1:4
                i1=lis(i,1);
                i2=lis(i,2);
                j1=lis2(j,1);
                j2=lis2(j,2);
                j3=lis2(j,3);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=(2*L1*L2-L2^2)*p1+(L1^2-2*L1*L2)*p2;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=L2*(L3*p1-L1*p3)+L3*(L2*p1-L1*p2);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F12(i,j)=sum1;

                j1=lis2(j,2);
                j2=lis2(j,3);
                j3=lis2(j,1);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=(2*L1*L2-L2^2)*p1+(L1^2-2*L1*L2)*p2;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=L2*(L3*p1-L1*p3)+L3*(L2*p1-L1*p2);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F12(i,j+4)=sum1;
            end
        end

        % Mass: edge3 * face2
        xa=xa2;
        ya=ya2;
        za=za2;
        wt=wt2;
        for i=1:6
            for j=1:4
                i1=lis(i,1);
                i2=lis(i,2);
                j1=lis2(j,3);
                j2=lis2(j,1);
                j3=lis2(j,2);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=(2*L1*L2-L2^2)*p1+(L1^2-2*L1*L2)*p2;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=L1*L2*p3+L1*L3*p2+L2*L3*p1;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F13(i,j)=sum1;
            end
        end

        % Mass: face1 * face2
        xa=xa2;
        ya=ya2;
        za=za2;
        wt=wt2;
        for i=1:4
            for j=1:4
                i1=lis2(i,1);
                i2=lis2(i,2);
                i3=lis2(i,3);
                j1=lis2(j,3);
                j2=lis2(j,1);
                j3=lis2(j,2);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=L2*(L3*p1-L1*p3)+L3*(L2*p1-L1*p2);

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=L1*L2*p3+L1*L3*p2+L2*L3*p1;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F14(i,j)=sum1;

                i1=lis2(i,2);
                i2=lis2(i,3);
                i3=lis2(i,1);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=L2*(L3*p1-L1*p3)+L3*(L2*p1-L1*p2);

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=L1*L2*p3+L1*L3*p2+L2*L3*p1;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F14(i+4,j)=sum1;
            end
        end

        % Mass: face2 * face2
        xa=xa2;
        ya=ya2;
        za=za2;
        wt=wt2;
        for i=1:4
            for j=1:4
                i1=lis2(i,3);
                i2=lis2(i,1);
                i3=lis2(i,2);
                j1=lis2(j,3);
                j2=lis2(j,1);
                j3=lis2(j,2);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=L1*L2*p3+L1*L3*p2+L2*L3*p1;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=L1*L2*p3+L1*L3*p2+L2*L3*p1;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F15(i,j)=sum1;
            end
        end

        F1=sigma*F1;  % i*w*mu is multiplied later, the matrix stays real here
        F2=sigma*F2;
        F3=sigma*F3;
        F4=sigma*F4;
        F5=sigma*F5;
        F6=sigma*F6;
        F7=sigma*F7;
        F8=sigma*F8;
        F9=sigma*F9;
        F10=sigma*F10;
        F11=sigma*F11;
        F12=sigma*F12;
        F13=sigma*F13;
        F14=sigma*F14;
        F15=sigma*F15;

        FF=[F1 F2 F7 F4 F8;
            F2' F3 F9 F5 F10;
            F7' F9' F11 F12 F13;
            F4' F5' F12' F6 F14;
            F8' F10' F13' F14' F15];

        RR=zeros(30,30);
        RR(1:6,1:6)=rot1;
        RR(1:6,19:26)=rot4;
        RR(19:26,1:6)=rot4';
        RR(19:26,19:26)=rot6;

        kler=EL(ii,5:10);

        kler2=EL(ii,16:19);
        al=EL(ii,16:19);
        al(al>0)=al(al>0)+totyuzey;
        kler2(5:8)=al;
        al(al>0)=al(al>0)+totyuzey;
        kler2(9:12)=al;

        % global numbers of the local unknowns, negative on the boundary
        klerv2=zeros(1,30);

        for i=1:6
            if(kler(i)>0)
                klerv2(i)=kler(i);
                klerv2(i+6)=kler(i)+totkenar;
                klerv2(i+12)=kler(i)+totkenar*2;
            else
                klerv2(i)=kler(i);
                klerv2(i+6)=kler(i);
                klerv2(i+12)=kler(i);
            end
        end

        for i=19:30
            if(kler2(i-18)>0)
                klerv2(i)=kler2(i-18)+totkenar*3;
            else
                klerv2(i)=kler2(i-18);
            end
        end

        iszerov2=length(find(klerv2<0));

        if(iszerov2==0)
            rr=repmat(klerv2',[1 30]);  % row indices
            cc=rr';  % column indices
            ix1(sayac1+1:sayac1+900)=rr(:);
            iy1(sayac1+1:sayac1+900)=cc(:);
            iv1a(sayac1+1:sayac1+900)=RR(:);
            iv1b(sayac1+1:sayac1+900)=FF(:);
            sayac1=sayac1+900;
        else
            nke=find(klerv2>0);  % interior unknowns
            rr=repmat(klerv2(nke)',[1 length(nke)]);  % row indices
            cc=rr';  % column indices
            nonz=length(nke)^2;
            RRm=RR(nke,nke);
            FFm=FF(nke,nke);
            ix1(sayac1+1:sayac1+nonz)=rr(:);
            iy1(sayac1+1:sayac1+nonz)=cc(:);
            iv1a(sayac1+1:sayac1+nonz)=RRm(:);
            iv1b(sayac1+1:sayac1+nonz)=FFm(:);
            sayac1=sayac1+nonz;
        end

        % Dirichlet values go to the right-hand side. A boundary edge gets the cosine of its
        % angle with the source field: Ey for the first column of sag, Ex for the second.
        iszero=length(find(kler<0));

        if(iszero~=0)  % the element has boundary edges
            ke=find(kler<0);  % known boundary values
            nke=find(kler>0);  % interior unknowns
            nke2=find(kler2(1:8)>0);  % interior unknowns

            sag_local1=zeros(6,2);
            sag_local3=zeros(8,2);

            for i=1:length(ke)
                % the edge points from n1 to n2 (n1<n2 in the local numbering)
                if(ke(i)==1)
                    n1=nler(1);
                    n2=nler(2);
                elseif(ke(i)==2)
                    n1=nler(1);
                    n2=nler(3);
                elseif(ke(i)==3)
                    n1=nler(1);
                    n2=nler(4);
                elseif(ke(i)==4)
                    n1=nler(2);
                    n2=nler(3);
                elseif(ke(i)==5)
                    n1=nler(2);
                    n2=nler(4);
                elseif(ke(i)==6)
                    n1=nler(3);
                    n2=nler(4);
                end

                xyz1=node(n1,:);
                xyz2=node(n2,:);

                % vertical edges of the top or bottom group belong to a side face
                if(kler(ke(i))==-5 || kler(ke(i))==-6)
                    if( abs(xyz1(3)-xyz2(3))>ep)
                        if(abs(xyz1(2)-xyz2(2))<ep)
                            kler(ke(i))=-3;
                        end

                        if(abs(xyz1(1)-xyz2(1))<ep)
                            kler(ke(i))=-1;
                        end
                    end
                end

                % on which face of the box is it
                if(kler(ke(i))==-1 || kler(ke(i))==-2)  % left or right face, angle in the y-z plane
                    xyz1=node(n1,:);
                    xyz2=node(n2,:);

                    if( abs(xyz1(1)-xyz2(1))>ep)
                        error('x should be the same');
                    end

                    if( abs(xyz1(2)-xyz2(2))<ep)
                        continue;
                    end

                    nor(1)=xyz2(2)-xyz1(2);
                    nor(2)=(xyz2(3)-xyz1(3));
                    aci=atan2(nor(2),nor(1))/pi*180;
                    aci=360-aci;

                    vec=[1;0];
                    R1=[cosd(aci) -sind(aci) ; sind(aci) cosd(aci)];
                    al=R1*vec;
                    val=al(1);
                    sag_local1(nke,1)=sag_local1(nke,1)-rot1(nke,ke(i))*val;
                    sag_local3(nke2,1)=sag_local3(nke2,1)-rot4(ke(i),nke2)'*val;
                elseif(kler(ke(i))==-3 || kler(ke(i))==-4)  % front or back face, angle in the x-z plane
                    xyz1=node(n1,:);
                    xyz2=node(n2,:);

                    if( abs(xyz1(2)-xyz2(2))>ep)
                        error('y should be the same');
                    end

                    if( abs(xyz1(1)-xyz2(1))<ep)
                        continue;
                    end

                    nor(1)=xyz2(1)-xyz1(1);
                    nor(2)=(xyz2(3)-xyz1(3));
                    aci=atan2(nor(2),nor(1))/pi*180;
                    aci=360-aci;

                    vec=[1;0];
                    R1=[cosd(aci) -sind(aci) ; sind(aci) cosd(aci)];
                    al=R1*vec;
                    val=al(1);
                    sag_local1(nke,2)=sag_local1(nke,2)-rot1(nke,ke(i))*val;
                    sag_local3(nke2,2)=sag_local3(nke2,2)-rot4(ke(i),nke2)'*val;
                elseif(kler(ke(i))==-5 || kler(ke(i))==-6)  % top or bottom face, angle in the x-y plane
                    if( abs(xyz1(3)-xyz2(3))>ep)
                        error('z should be the same');
                    end

                    xyz1=node(n1,:);
                    xyz2=node(n2,:);

                    nor(1)=xyz2(1)-xyz1(1);
                    nor(2)=xyz2(2)-xyz1(2);
                    aci=atan2(nor(2),nor(1))/pi*180;

                    vec=[1;0];
                    R1=[cosd(aci) -sind(aci) ; sind(aci) cosd(aci)];
                    al=R1*vec;
                    val=al(1);
                    sag_local1(nke,2)=sag_local1(nke,2)-rot1(nke,ke(i))*val;
                    sag_local3(nke2,2)=sag_local3(nke2,2)-rot4(ke(i),nke2)'*val;
                    val=al(2);
                    sag_local1(nke,1)=sag_local1(nke,1)-rot1(nke,ke(i))*val;
                    sag_local3(nke2,1)=sag_local3(nke2,1)-rot4(ke(i),nke2)'*val;
                else
                    error('must be between 1 and 6');
                end
            end

            sag(kler(nke),:)=sag(kler(nke),:)+sag_local1(nke,:);
            sag(kler2(nke2)+totkenar*3,:)=sag(kler2(nke2)+totkenar*3,:)+sag_local3(nke2,:);
        end

        % boundary faces
        iszero2=length(find(kler2<0));

        if(iszero2~=0)
            nke=find(kler>0);  % interior unknowns
            nke2=find(kler2(1:8)>0);  % interior unknowns
            ke=find(kler2(1:8)<0);  % known boundary values

            sag_local1=zeros(6,2);
            sag_local3=zeros(8,2);

            for i=1:length(ke)
                % the edge points from n1 to n2 (n1<n2 in the local numbering)
                if(ke(i)==1)
                    n1=nler(2);
                    n2=nler(4);
                elseif(ke(i)==2)
                    n1=nler(1);
                    n2=nler(4);
                elseif(ke(i)==3)
                    n1=nler(1);
                    n2=nler(4);
                elseif(ke(i)==4)
                    n1=nler(1);
                    n2=nler(3);
                elseif(ke(i)==5)
                    n1=nler(2);
                    n2=nler(3);
                elseif(ke(i)==6)
                    n1=nler(1);
                    n2=nler(3);
                elseif(ke(i)==7)
                    n1=nler(1);
                    n2=nler(2);
                elseif(ke(i)==8)
                    n1=nler(1);
                    n2=nler(2);
                end

                xyz1=node(n1,:);
                xyz2=node(n2,:);

                % on which face of the box is it
                if( abs(xyz1(1)-xyz2(1))<ep)
                    kler2(ke(i))=-1;
                elseif(abs(xyz1(2)-xyz2(2))<ep)
                    kler2(ke(i))=-3;
                else
                    kler2(ke(i))=-5;
                end

                if(kler2(ke(i))==-1 || kler2(ke(i))==-2)  % left or right face, angle in the y-z plane
                    xyz1=node(n1,:);
                    xyz2=node(n2,:);

                    if( abs(xyz1(1)-xyz2(1))>ep)
                        error('x should be the same');
                    end

                    if( abs(xyz1(2)-xyz2(2))<ep)
                        continue;
                    end

                    nor(1)=xyz2(2)-xyz1(2);
                    nor(2)=(xyz2(3)-xyz1(3));
                    aci=atan2(nor(2),nor(1))/pi*180;
                    aci=360-aci;

                    vec=[1;0];
                    R1=[cosd(aci) -sind(aci) ; sind(aci) cosd(aci)];
                    al=R1*vec;
                    val=al(1);
                    sag_local1(nke,1)=sag_local1(nke,1)-rot4(nke,ke(i))*val;
                    sag_local3(nke2,1)=sag_local3(nke2,1)-rot6(nke2,ke(i))*val;
                elseif(kler2(ke(i))==-3 || kler2(ke(i))==-4)  % front or back face, angle in the x-z plane
                    xyz1=node(n1,:);
                    xyz2=node(n2,:);

                    if( abs(xyz1(2)-xyz2(2))>ep)
                        error('y should be the same');
                    end

                    if( abs(xyz1(1)-xyz2(1))<ep)
                        continue;
                    end

                    nor(1)=xyz2(1)-xyz1(1);
                    nor(2)=(xyz2(3)-xyz1(3));
                    aci=atan2(nor(2),nor(1))/pi*180;
                    aci=360-aci;

                    vec=[1;0];
                    R1=[cosd(aci) -sind(aci) ; sind(aci) cosd(aci)];
                    al=R1*vec;
                    val=al(1);
                    sag_local1(nke,2)=sag_local1(nke,2)-rot4(nke,ke(i))*val;
                    sag_local3(nke2,2)=sag_local3(nke2,2)-rot6(nke2,ke(i))*val;
                elseif(kler2(ke(i))==-5 || kler2(ke(i))==-6)  % top or bottom face, angle in the x-y plane
                    if( abs(xyz1(3)-xyz2(3))>ep)
                        error('z should be the same');
                    end

                    xyz1=node(n1,:);
                    xyz2=node(n2,:);

                    nor(1)=xyz2(1)-xyz1(1);
                    nor(2)=xyz2(2)-xyz1(2);
                    aci=atan2(nor(2),nor(1))/pi*180;

                    vec=[1;0];
                    R1=[cosd(aci) -sind(aci) ; sind(aci) cosd(aci)];
                    al=R1*vec;
                    val=al(1);
                    sag_local1(nke,2)=sag_local1(nke,2)-rot4(nke,ke(i))*val;
                    sag_local3(nke2,2)=sag_local3(nke2,2)-rot6(nke2,ke(i))*val;
                    val=al(2);
                    sag_local1(nke,1)=sag_local1(nke,1)-rot4(nke,ke(i))*val;
                    sag_local3(nke2,1)=sag_local3(nke2,1)-rot6(nke2,ke(i))*val;
                else
                    error('must be between 1 and 6');
                end
            end

            sag(kler(nke),:)=sag(kler(nke),:)+sag_local1(nke,:);
            sag(kler2(nke2)+totkenar*3,:)=sag(kler2(nke2)+totkenar*3,:)+sag_local3(nke2,:);
        end
    end

    R1=sparse(ix1,iy1,iv1a,totkenar*3+totyuzey*3,totkenar*3+totyuzey*3);  % double curl
    M1=sparse(ix1,iy1,iv1b,totkenar*3+totyuzey*3,totkenar*3+totyuzey*3);

    R1=spmdReduce(@plus,R1,1);
    M1=spmdReduce(@plus,M1,1);

    sag=spmdReduce(@plus,sag,1);
end

R1=R1{1};
M1=M1{1};
sag=sag{1};

end
