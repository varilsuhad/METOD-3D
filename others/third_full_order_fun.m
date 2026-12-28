function [R1,M1,sag] = third_full_order_fun(eleman,node,EL)
% Double-curl and mass matrices for the full third order basis
% (60 functions per tetrahedron). System matrix: A = R1 + 1i*w*mu*M1
%   eleman : 4 x Ne, node numbers, sorted with sort(eleman,1)
%   node   : 3 x Nn, coordinates (m)
%   EL     : element table of build_tet_topology_maps
%   R1, M1 : double-curl matrix, mass matrix multiplied by the conductivity
%   sag    : right-hand sides of the two source polarizations
% Order of the unknowns: edge1, edge2, edge3, edge4, face1 (2 per face), face2, face3 (3),
% face4 (2), vol1 (3), vol2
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

% 15 points, degree 5
xa3=[0.2500000000000000, 0.0000000000000000, 0.3333333333333333, 0.3333333333333333, 0.3333333333333333, ...
    0.7272727272727273, 0.0909090909090909, 0.0909090909090909, 0.0909090909090909, 0.4334498464263357, ...
    0.0665501535736643, 0.0665501535736643, 0.0665501535736643, 0.4334498464263357, 0.4334498464263357];
ya3=[0.2500000000000000, 0.3333333333333333, 0.3333333333333333, 0.3333333333333333, 0.0000000000000000, ...
    0.0909090909090909, 0.0909090909090909, 0.0909090909090909, 0.7272727272727273, 0.0665501535736643, ...
    0.4334498464263357, 0.0665501535736643, 0.4334498464263357, 0.0665501535736643, 0.4334498464263357];
za3=[0.2500000000000000, 0.3333333333333333, 0.3333333333333333, 0.0000000000000000, 0.3333333333333333, ...
    0.0909090909090909, 0.0909090909090909, 0.7272727272727273, 0.0909090909090909, 0.0665501535736643, ...
    0.0665501535736643, 0.4334498464263357, 0.4334498464263357, 0.4334498464263357, 0.0665501535736643];
wt3=[0.1817020685825351, 0.0361607142857143, 0.0361607142857143, 0.0361607142857143, 0.0361607142857143, ...
    0.0698714945161738, 0.0698714945161738, 0.0698714945161738, 0.0698714945161738, 0.0656948493683187, ...
    0.0656948493683187, 0.0656948493683187, 0.0656948493683187, 0.0656948493683187, 0.0656948493683187]/6;

% 24 points, degree 6
wt4(1:24,1) = [ ...
  0.039922750257869636194, ...
  0.039922750257869636194, ...
  0.039922750257869636194, ...
  0.039922750257869636194, ...
  0.010077211055345822612, ...
  0.010077211055345822612, ...
  0.010077211055345822612, ...
  0.010077211055345822612, ...
  0.055357181543927398338, ...
  0.055357181543927398338, ...
  0.055357181543927398338, ...
  0.055357181543927398338, ...
  0.048214285714285714286, ...
  0.048214285714285714286, ...
  0.048214285714285714286, ...
  0.048214285714285714286, ...
  0.048214285714285714286, ...
  0.048214285714285714286, ...
  0.048214285714285714286, ...
  0.048214285714285714286, ...
  0.048214285714285714286, ...
  0.048214285714285714286, ...
  0.048214285714285714286, ...
  0.048214285714285714286 ]/6;
xyz(1:3,1:24) = [ ...
  0.35619138622025439121,  0.21460287125991520293,  0.21460287125991520293; ...
  0.21460287125991520293,  0.35619138622025439121,  0.21460287125991520293; ...
  0.21460287125991520293,  0.21460287125991520293,  0.35619138622025439121; ...
  0.21460287125991520293,  0.21460287125991520293,  0.21460287125991520293; ...
  0.87797812439616594065,  0.040673958534611353116,  0.040673958534611353116; ...
  0.040673958534611353116,  0.87797812439616594065,  0.040673958534611353116; ...
  0.040673958534611353116,  0.040673958534611353116,  0.87797812439616594065; ...
  0.040673958534611353116,  0.040673958534611353116,  0.040673958534611353116; ...
  0.032986329573173468968,  0.32233789014227551034,  0.32233789014227551034; ...
  0.32233789014227551034,  0.032986329573173468968,  0.32233789014227551034; ...
  0.32233789014227551034,  0.32233789014227551034,  0.032986329573173468968; ...
  0.32233789014227551034,  0.32233789014227551034,  0.32233789014227551034; ...
  0.60300566479164914137,  0.26967233145831580803,  0.063661001875017525299; ...
  0.60300566479164914137,  0.063661001875017525299,  0.26967233145831580803; ...
  0.60300566479164914137,  0.063661001875017525299,  0.063661001875017525299; ...
  0.063661001875017525299,  0.60300566479164914137,  0.26967233145831580803; ...
  0.063661001875017525299,  0.60300566479164914137,  0.063661001875017525299; ...
  0.063661001875017525299,  0.063661001875017525299,  0.60300566479164914137; ...
  0.26967233145831580803,  0.60300566479164914137,  0.063661001875017525299; ...
  0.26967233145831580803,  0.063661001875017525299,  0.60300566479164914137; ...
  0.26967233145831580803,  0.063661001875017525299,  0.063661001875017525299; ...
  0.063661001875017525299,  0.26967233145831580803,  0.60300566479164914137; ...
  0.063661001875017525299,  0.26967233145831580803,  0.063661001875017525299; ...
  0.063661001875017525299,  0.063661001875017525299,  0.26967233145831580803 ]';
xa4=xyz(1,:);
ya4=xyz(2,:);
za4=xyz(3,:);

% 31 points, degree 7
xyz=[                    0.25                      0.25                      0.25; ...
       0.765360423009044        0.0782131923303186        0.0782131923303186; ...
      0.0782131923303186        0.0782131923303186        0.0782131923303186; ...
      0.0782131923303186        0.0782131923303186         0.765360423009044; ...
      0.0782131923303186         0.765360423009044        0.0782131923303186; ...
       0.634470350008287         0.121843216663904         0.121843216663904; ...
       0.121843216663904         0.121843216663904         0.121843216663904; ...
       0.121843216663904         0.121843216663904         0.634470350008287; ...
       0.121843216663904         0.634470350008287         0.121843216663904; ...
     0.00238250666073835         0.332539164446421         0.332539164446421; ...
       0.332539164446421         0.332539164446421         0.332539164446421; ...
       0.332539164446421         0.332539164446421       0.00238250666073835; ...
       0.332539164446421       0.00238250666073835         0.332539164446421; ...
                       0                       0.5                       0.5; ...
                     0.5                         0                       0.5; ...
                     0.5                       0.5                         0; ...
                     0.5                         0                         0; ...
                       0                       0.5                         0; ...
                       0                         0                       0.5; ...
                     0.2                       0.1                       0.1; ...
                     0.1                       0.2                       0.1; ...
                     0.1                       0.1                       0.2; ...
                     0.6                       0.1                       0.1; ...
                     0.1                       0.6                       0.1; ...
                     0.1                       0.1                       0.6; ...
                     0.1                       0.2                       0.6; ...
                     0.2                       0.6                       0.1; ...
                     0.6                       0.1                       0.2; ...
                     0.1                       0.6                       0.2; ...
                     0.2                       0.1                       0.6; ...
                     0.6                       0.2                       0.1];
xa5=xyz(:,1);
ya5=xyz(:,2);
za5=xyz(:,3);
wt5=[  0.109585340796653
       0.063599649146485
       0.063599649146485
       0.063599649146485
       0.063599649146485
       -0.37510644068598
       -0.37510644068598
       -0.37510644068598
       -0.37510644068598
      0.0293485515784412
      0.0293485515784412
      0.0293485515784412
      0.0293485515784412
     0.00582010582010578
     0.00582010582010578
     0.00582010582010578
     0.00582010582010578
     0.00582010582010578
     0.00582010582010578
       0.165343915343911
       0.165343915343911
       0.165343915343911
       0.165343915343911
       0.165343915343911
       0.165343915343911
       0.165343915343911
       0.165343915343911
       0.165343915343911
       0.165343915343911
       0.165343915343911
       0.165343915343911]/6;

eleman=eleman';
node=node';

ep=10^-5;

% Basis functions, L: barycentric coordinate, p: its gradient
%   edge1 : L1*p2-L2*p1
%   edge2 : L1*p2+L2*p1 = grad(L1*L2)
%   edge3 : grad(L1^2*L2-L1*L2^2)
%   edge4 : grad(L1^3*L2-3*L1^2*L2^2+L1*L2^3)
%   face1 : 2*L2*L3*p1-L1*L3*p2-L1*L2*p3, two per face
%   face2 : grad(L1*L2*L3)
%   face3 : (3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3, three per face
%   face4 : grad(L1*L2^2*L3-L1*L2*L3^2), two per face
%   vol1  : 3*L2*L3*L4*p1-L1*L3*L4*p2-L1*L2*L4*p3-L1*L2*L3*p4, three per element
%   vol2  : grad(L1*L2*L3*L4)

lis=[1 2;1 3; 1 4 ; 2 3; 2 4 ;3 4];  % end nodes of the six edges
lis2=[3 2 4 ; 3 1 4; 2 1 4; 2 1 3];  % nodes of the four faces, face i is opposite to node i
lis3=[1 2 3 4 ; 2 3 4 1; 3 4 1 2; 4 1 2 3];  % node order for the interior functions

M=ones(4,4);

al=EL(:,5:10);
totkenar=max(al(:));

al=EL(:,16:19);
totyuzey=max(al(:));

totel=size(EL,1);
sag=zeros(totkenar*4+totyuzey*8+totel*4,2);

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

        % Double curl: face1 * face3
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
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=3*cross(L3*p2+L2*p3,p1);

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=4*cross((L2^2-2*L2*L3)*p3+(2*L2*L3-L3^2)*p2,p1);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                rot22(i,j)=sum1;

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
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=4*cross((L2^2-2*L2*L3)*p3+(2*L2*L3-L3^2)*p2,p1);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                rot22(i,j+4)=sum1;

                j1=lis2(j,3);
                j2=lis2(j,1);
                j3=lis2(j,2);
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
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=4*cross((L2^2-2*L2*L3)*p3+(2*L2*L3-L3^2)*p2,p1);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                rot22(i,j+8)=sum1;

                i1=lis2(i,2);
                i2=lis2(i,3);
                i3=lis2(i,1);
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
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=4*cross((L2^2-2*L2*L3)*p3+(2*L2*L3-L3^2)*p2,p1);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                rot22(i+4,j)=sum1;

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
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=4*cross((L2^2-2*L2*L3)*p3+(2*L2*L3-L3^2)*p2,p1);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                rot22(i+4,j+4)=sum1;

                j1=lis2(j,3);
                j2=lis2(j,1);
                j3=lis2(j,2);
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
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=4*cross((L2^2-2*L2*L3)*p3+(2*L2*L3-L3^2)*p2,p1);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                rot22(i+4,j+8)=sum1;
            end
        end

        % Double curl: face1 * vol1
        xa=xa2;
        ya=ya2;
        za=za2;
        wt=wt2;
        for i=1:4
            for j=1:3
                i1=lis2(i,1);
                i2=lis2(i,2);
                i3=lis2(i,3);
                j1=lis3(j,1);
                j2=lis3(j,2);
                j3=lis3(j,3);
                j4=lis3(j,4);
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
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=4*cross(L3*L4*p2+L2*L4*p3+L2*L3*p4,p1);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                rot23(i,j)=sum1;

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
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=4*cross(L3*L4*p2+L2*L4*p3+L2*L3*p4,p1);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                rot23(i+4,j)=sum1;
            end
        end

        % Double curl: face3 * face3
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
                    sek1=4*cross((L2^2-2*L2*L3)*p3+(2*L2*L3-L3^2)*p2,p1);

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=4*cross((L2^2-2*L2*L3)*p3+(2*L2*L3-L3^2)*p2,p1);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                rot26(i,j)=sum1;

                i1=lis2(i,2);
                i2=lis2(i,3);
                i3=lis2(i,1);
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
                    sek1=4*cross((L2^2-2*L2*L3)*p3+(2*L2*L3-L3^2)*p2,p1);

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=4*cross((L2^2-2*L2*L3)*p3+(2*L2*L3-L3^2)*p2,p1);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                rot26(i+4,j+4)=sum1;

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
                    sek1=4*cross((L2^2-2*L2*L3)*p3+(2*L2*L3-L3^2)*p2,p1);

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=4*cross((L2^2-2*L2*L3)*p3+(2*L2*L3-L3^2)*p2,p1);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                rot26(i+8,j+8)=sum1;

                i1=lis2(i,1);
                i2=lis2(i,2);
                i3=lis2(i,3);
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
                    sek1=4*cross((L2^2-2*L2*L3)*p3+(2*L2*L3-L3^2)*p2,p1);

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=4*cross((L2^2-2*L2*L3)*p3+(2*L2*L3-L3^2)*p2,p1);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                rot26(i,j+4)=sum1;
                rot26(j+4,i)=sum1;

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
                    sek1=4*cross((L2^2-2*L2*L3)*p3+(2*L2*L3-L3^2)*p2,p1);

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=4*cross((L2^2-2*L2*L3)*p3+(2*L2*L3-L3^2)*p2,p1);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                rot26(i,j+8)=sum1;
                rot26(j+8,i)=sum1;

                i1=lis2(i,2);
                i2=lis2(i,3);
                i3=lis2(i,1);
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
                    sek1=4*cross((L2^2-2*L2*L3)*p3+(2*L2*L3-L3^2)*p2,p1);

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=4*cross((L2^2-2*L2*L3)*p3+(2*L2*L3-L3^2)*p2,p1);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                rot26(i+4,j+8)=sum1;
                rot26(j+8,i+4)=sum1;
            end
        end

        % Double curl: face3 * vol1
        xa=xa2;
        ya=ya2;
        za=za2;
        wt=wt2;
        for i=1:4
            for j=1:3
                i1=lis2(i,1);
                i2=lis2(i,2);
                i3=lis2(i,3);
                j1=lis3(j,1);
                j2=lis3(j,2);
                j3=lis3(j,3);
                j4=lis3(j,4);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=4*cross((L2^2-2*L2*L3)*p3+(2*L2*L3-L3^2)*p2,p1);

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=4*cross(L3*L4*p2+L2*L4*p3+L2*L3*p4,p1);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                rot27(i,j)=sum1;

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
                    sek1=4*cross((L2^2-2*L2*L3)*p3+(2*L2*L3-L3^2)*p2,p1);

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=4*cross(L3*L4*p2+L2*L4*p3+L2*L3*p4,p1);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                rot27(i+4,j)=sum1;

                i1=lis2(i,3);
                i2=lis2(i,1);
                i3=lis2(i,2);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=4*cross((L2^2-2*L2*L3)*p3+(2*L2*L3-L3^2)*p2,p1);

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=4*cross(L3*L4*p2+L2*L4*p3+L2*L3*p4,p1);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                rot27(i+8,j)=sum1;
            end
        end

        % Double curl: vol1 * vol1
        xa=xa2;
        ya=ya2;
        za=za2;
        wt=wt2;
        for i=1:3
            for j=1:3
                i1=lis3(i,1);
                i2=lis3(i,2);
                i3=lis3(i,3);
                i4=lis3(i,4);
                j1=lis3(j,1);
                j2=lis3(j,2);
                j3=lis3(j,3);
                j4=lis3(j,4);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p4=evaluate_shape_function(i4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(i4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=4*cross(L3*L4*p2+L2*L4*p3+L2*L3*p4,p1);

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=4*cross(L3*L4*p2+L2*L4*p3+L2*L3*p4,p1);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                rot28(i,j)=sum1;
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

        % Mass: edge1 * face3
        xa=xa2;
        ya=ya2;
        za=za2;
        wt=wt2;
        for i=1:6
            i1=lis(i,1);
            i2=lis(i,2);
            for j=1:4
                j1=lis2(j,1);
                j2=lis2(j,2);
                j3=lis2(j,3);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=L1*p2-L2*p1;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F16(i,j)=sum1;

                j1=lis2(j,2);
                j2=lis2(j,3);
                j3=lis2(j,1);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=L1*p2-L2*p1;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F16(i,j+4)=sum1;

                j1=lis2(j,3);
                j2=lis2(j,1);
                j3=lis2(j,2);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=L1*p2-L2*p1;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F16(i,j+8)=sum1;
            end
        end

        % Mass: edge1 * vol1
        xa=xa2;
        ya=ya2;
        za=za2;
        wt=wt2;
        for i=1:6
            i1=lis(i,1);
            i2=lis(i,2);
            for j=1:3
                j1=lis3(j,1);
                j2=lis3(j,2);
                j3=lis3(j,3);
                j4=lis3(j,4);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=L1*p2-L2*p1;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=3*L2*L3*L4*p1-L1*L3*L4*p2-L1*L2*L4*p3-L1*L2*L3*p4;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F17(i,j)=sum1;
            end
        end

        % Mass: edge2 * face3
        xa=xa2;
        ya=ya2;
        za=za2;
        wt=wt2;
        for i=1:6
            i1=lis(i,1);
            i2=lis(i,2);
            for j=1:4
                j1=lis2(j,1);
                j2=lis2(j,2);
                j3=lis2(j,3);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=L1*p2+L2*p1;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F18(i,j)=sum1;

                j1=lis2(j,2);
                j2=lis2(j,3);
                j3=lis2(j,1);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=L1*p2+L2*p1;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F18(i,j+4)=sum1;

                j1=lis2(j,3);
                j2=lis2(j,1);
                j3=lis2(j,2);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=L1*p2+L2*p1;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F18(i,j+8)=sum1;
            end
        end

        % Mass: edge2 * vol1
        xa=xa2;
        ya=ya2;
        za=za2;
        wt=wt2;
        for i=1:6
            i1=lis(i,1);
            i2=lis(i,2);
            for j=1:3
                j1=lis3(j,1);
                j2=lis3(j,2);
                j3=lis3(j,3);
                j4=lis3(j,4);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=L1*p2+L2*p1;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=3*L2*L3*L4*p1-L1*L3*L4*p2-L1*L2*L4*p3-L1*L2*L3*p4;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F19(i,j)=sum1;
            end
        end

        % Mass: edge3 * face3
        xa=xa3;
        ya=ya3;
        za=za3;
        wt=wt3;
        for i=1:6
            i1=lis(i,1);
            i2=lis(i,2);
            for j=1:4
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
                    sek2=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F20(i,j)=sum1;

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
                    sek2=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F20(i,j+4)=sum1;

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
                    sek2=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F20(i,j+8)=sum1;
            end
        end

        % Mass: edge3 * vol1
        xa=xa3;
        ya=ya3;
        za=za3;
        wt=wt3;
        for i=1:6
            i1=lis(i,1);
            i2=lis(i,2);
            for j=1:3
                j1=lis3(j,1);
                j2=lis3(j,2);
                j3=lis3(j,3);
                j4=lis3(j,4);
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
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=3*L2*L3*L4*p1-L1*L3*L4*p2-L1*L2*L4*p3-L1*L2*L3*p4;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F21(i,j)=sum1;
            end
        end

        % Mass: face1 * face3
        xa=xa3;
        ya=ya3;
        za=za3;
        wt=wt3;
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
                    sek2=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F22(i,j)=sum1;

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
                    sek2=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F22(i,j+4)=sum1;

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
                    sek2=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F22(i,j+8)=sum1;

                i1=lis2(i,2);
                i2=lis2(i,3);
                i3=lis2(i,1);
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
                    sek2=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F22(i+4,j)=sum1;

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
                    sek2=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F22(i+4,j+4)=sum1;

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
                    sek2=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F22(i+4,j+8)=sum1;
            end
        end

        % Mass: face1 * vol1
        xa=xa3;
        ya=ya3;
        za=za3;
        wt=wt3;
        for i=1:4
            for j=1:3
                i1=lis2(i,1);
                i2=lis2(i,2);
                i3=lis2(i,3);
                j1=lis3(j,1);
                j2=lis3(j,2);
                j3=lis3(j,3);
                j4=lis3(j,4);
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
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=3*L2*L3*L4*p1-L1*L3*L4*p2-L1*L2*L4*p3-L1*L2*L3*p4;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F23(i,j)=sum1;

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
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=3*L2*L3*L4*p1-L1*L3*L4*p2-L1*L2*L4*p3-L1*L2*L3*p4;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F23(i+4,j)=sum1;
            end
        end

        % Mass: face2 * face3
        xa=xa3;
        ya=ya3;
        za=za3;
        wt=wt3;
        for i=1:4
            for j=1:4
                i1=lis2(i,3);
                i2=lis2(i,1);
                i3=lis2(i,2);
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
                    sek1=L1*L2*p3+L1*L3*p2+L2*L3*p1;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F24(i,j)=sum1;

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
                    sek1=L1*L2*p3+L1*L3*p2+L2*L3*p1;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F24(i,j+4)=sum1;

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
                    sek2=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F24(i,j+8)=sum1;
            end
        end

        % Mass: face2 * vol1
        xa=xa3;
        ya=ya3;
        za=za3;
        wt=wt3;
        for i=1:4
            for j=1:3
                i1=lis2(i,3);
                i2=lis2(i,1);
                i3=lis2(i,2);
                j1=lis3(j,1);
                j2=lis3(j,2);
                j3=lis3(j,3);
                j4=lis3(j,4);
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
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=3*L2*L3*L4*p1-L1*L3*L4*p2-L1*L2*L4*p3-L1*L2*L3*p4;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F25(i,j)=sum1;
            end
        end

        % Mass: face3 * face3
        xa=xa4;
        ya=ya4;
        za=za4;
        wt=wt4;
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
                    sek1=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F26(i,j)=sum1;

                i1=lis2(i,2);
                i2=lis2(i,3);
                i3=lis2(i,1);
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
                    sek1=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F26(i+4,j+4)=sum1;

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
                    sek1=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F26(i+8,j+8)=sum1;

                i1=lis2(i,1);
                i2=lis2(i,2);
                i3=lis2(i,3);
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
                    sek1=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F26(i,j+4)=sum1;
                F26(j+4,i)=sum1;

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
                    sek1=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F26(i,j+8)=sum1;
                F26(j+8,i)=sum1;

                i1=lis2(i,2);
                i2=lis2(i,3);
                i3=lis2(i,1);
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
                    sek1=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F26(i+4,j+8)=sum1;
                F26(j+8,i+4)=sum1;
            end
        end

        % Mass: face3 * vol1
        xa=xa4;
        ya=ya4;
        za=za4;
        wt=wt4;
        for i=1:4
            for j=1:3
                i1=lis2(i,1);
                i2=lis2(i,2);
                i3=lis2(i,3);
                j1=lis3(j,1);
                j2=lis3(j,2);
                j3=lis3(j,3);
                j4=lis3(j,4);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=3*L2*L3*L4*p1-L1*L3*L4*p2-L1*L2*L4*p3-L1*L2*L3*p4;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F27(i,j)=sum1;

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
                    sek1=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=3*L2*L3*L4*p1-L1*L3*L4*p2-L1*L2*L4*p3-L1*L2*L3*p4;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F27(i+4,j)=sum1;

                i1=lis2(i,3);
                i2=lis2(i,1);
                i3=lis2(i,2);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=3*L2*L3*L4*p1-L1*L3*L4*p2-L1*L2*L4*p3-L1*L2*L3*p4;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F27(i+8,j)=sum1;
            end
        end

        % Mass: vol1 * vol1
        xa=xa4;
        ya=ya4;
        za=za4;
        wt=wt4;
        for i=1:3
            for j=1:3
                i1=lis3(i,1);
                i2=lis3(i,2);
                i3=lis3(i,3);
                i4=lis3(i,4);
                j1=lis3(j,1);
                j2=lis3(j,2);
                j3=lis3(j,3);
                j4=lis3(j,4);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p4=evaluate_shape_function(i4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(i4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=3*L2*L3*L4*p1-L1*L3*L4*p2-L1*L2*L4*p3-L1*L2*L3*p4;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=3*L2*L3*L4*p1-L1*L3*L4*p2-L1*L2*L4*p3-L1*L2*L3*p4;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F28(i,j)=sum1;
            end
        end

        % Mass: edge3 * edge4
        xa=xa3;
        ya=ya3;
        za=za3;
        wt=wt3;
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
                    sek1=(L1^2-2*L1*L2)*p2-(L2^2-2*L1*L2)*p1;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(3*L1^2*L2-6*L1*L2^2+L2^3)*p1+(L1^3-6*L2*L1^2+3*L1*L2^2)*p2;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F31(i,j)=sum1;
            end
        end

        % Mass: edge4 * edge4
        xa=xa4;
        ya=ya4;
        za=za4;
        wt=wt4;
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
                    sek1=(3*L1^2*L2-6*L1*L2^2+L2^3)*p1+(L1^3-6*L2*L1^2+3*L1*L2^2)*p2;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(3*L1^2*L2-6*L1*L2^2+L2^3)*p1+(L1^3-6*L2*L1^2+3*L1*L2^2)*p2;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F32(i,j)=sum1;
            end
        end

        % Mass: edge4 * face1
        xa=xa4;
        ya=ya4;
        za=za4;
        wt=wt4;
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
                    sek1=(3*L1^2*L2-6*L1*L2^2+L2^3)*p1+(L1^3-6*L2*L1^2+3*L1*L2^2)*p2;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=L2*(L3*p1-L1*p3)+L3*(L2*p1-L1*p2);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F33(i,j)=sum1;

                j1=lis2(j,2);
                j2=lis2(j,3);
                j3=lis2(j,1);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=(3*L1^2*L2-6*L1*L2^2+L2^3)*p1+(L1^3-6*L2*L1^2+3*L1*L2^2)*p2;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=L2*(L3*p1-L1*p3)+L3*(L2*p1-L1*p2);

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F33(i,j+4)=sum1;
            end
        end

        % Mass: edge4 * face2
        xa=xa3;
        ya=ya3;
        za=za3;
        wt=wt3;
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
                    sek1=(3*L1^2*L2-6*L1*L2^2+L2^3)*p1+(L1^3-6*L2*L1^2+3*L1*L2^2)*p2;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    ara1=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1)*evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1)*p1;
                    ara2=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1)*evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1)*p2;
                    ara3=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1)*evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1)*p3;
                    sek2=ara1+ara2+ara3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F34(i,j)=sum1;
            end
        end

        % Mass: edge4 * face3
        xa=xa4;
        ya=ya4;
        za=za4;
        wt=wt4;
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
                    sek1=(3*L1^2*L2-6*L1*L2^2+L2^3)*p1+(L1^3-6*L2*L1^2+3*L1*L2^2)*p2;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    ara1=3*(L2^2*L3-L2*L3^2)*p1;
                    ara2=(L1*L3^2-2*L1*L2*L3)*p2;
                    ara3=(2*L1*L2*L3-L1*L2^2)*p3;
                    sek2=ara1+ara2+ara3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F35(i,j)=sum1;

                j1=lis2(j,2);
                j2=lis2(j,3);
                j3=lis2(j,1);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=(3*L1^2*L2-6*L1*L2^2+L2^3)*p1+(L1^3-6*L2*L1^2+3*L1*L2^2)*p2;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    ara1=3*(L2^2*L3-L2*L3^2)*p1;
                    ara2=(L1*L3^2-2*L1*L2*L3)*p2;
                    ara3=(2*L1*L2*L3-L1*L2^2)*p3;
                    sek2=ara1+ara2+ara3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F35(i,j+4)=sum1;

                j1=lis2(j,3);
                j2=lis2(j,1);
                j3=lis2(j,2);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=(3*L1^2*L2-6*L1*L2^2+L2^3)*p1+(L1^3-6*L2*L1^2+3*L1*L2^2)*p2;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    ara1=3*(L2^2*L3-L2*L3^2)*p1;
                    ara2=(L1*L3^2-2*L1*L2*L3)*p2;
                    ara3=(2*L1*L2*L3-L1*L2^2)*p3;
                    sek2=ara1+ara2+ara3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F35(i,j+8)=sum1;
            end
        end

        % Mass: edge1 * face4
        xa=xa3;
        ya=ya3;
        za=za3;
        wt=wt3;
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
                    sek1=L1*p2-L2*p1;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F36(i,j)=sum1;

                j1=lis2(j,2);
                j2=lis2(j,3);
                j3=lis2(j,1);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=L1*p2-L2*p1;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F36(i,j+4)=sum1;
            end
        end

        % Mass: edge2 * face4
        xa=xa3;
        ya=ya3;
        za=za3;
        wt=wt3;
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
                    sek1=L1*p2+L2*p1;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F37(i,j)=sum1;

                j1=lis2(j,2);
                j2=lis2(j,3);
                j3=lis2(j,1);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=L1*p2+L2*p1;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F37(i,j+4)=sum1;
            end
        end

        % Mass: edge3 * face4
        xa=xa3;
        ya=ya3;
        za=za3;
        wt=wt3;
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
                    sek1=(L1^2-2*L1*L2)*p2-(L2^2-2*L1*L2)*p1;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F38(i,j)=sum1;

                j1=lis2(j,2);
                j2=lis2(j,3);
                j3=lis2(j,1);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=(L1^2-2*L1*L2)*p2-(L2^2-2*L1*L2)*p1;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F38(i,j+4)=sum1;
            end
        end

        % Mass: edge4 * face4
        xa=xa5;
        ya=ya5;
        za=za5;
        wt=wt5;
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
                    sek1=(3*L1^2*L2-6*L1*L2^2+L2^3)*p1+(L1^3-6*L2*L1^2+3*L1*L2^2)*p2;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F39(i,j)=sum1;

                j1=lis2(j,2);
                j2=lis2(j,3);
                j3=lis2(j,1);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=(3*L1^2*L2-6*L1*L2^2+L2^3)*p1+(L1^3-6*L2*L1^2+3*L1*L2^2)*p2;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F39(i,j+4)=sum1;
            end
        end

        % Mass: face1 * face4
        xa=xa4;
        ya=ya4;
        za=za4;
        wt=wt4;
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
                    sek2=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F40(i,j)=sum1;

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
                    sek2=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F40(i,j+4)=sum1;

                i1=lis2(i,2);
                i2=lis2(i,3);
                i3=lis2(i,1);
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
                    sek2=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F40(i+4,j)=sum1;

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
                    sek2=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F40(i+4,j+4)=sum1;
            end
        end

        % Mass: face2 * face4
        xa=xa4;
        ya=ya4;
        za=za4;
        wt=wt4;
        for i=1:4
            for j=1:4
                i1=lis2(i,3);
                i2=lis2(i,1);
                i3=lis2(i,2);
                j1=lis2(j,1);
                j2=lis2(j,2);
                j3=lis2(j,3);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    ara1=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1)*evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,1)*p1;
                    ara2=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1)*evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,1)*p2;
                    ara3=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1)*evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1)*p3;
                    sek1=ara1+ara2+ara3;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F41(i,j)=sum1;

                j1=lis2(j,2);
                j2=lis2(j,3);
                j3=lis2(j,1);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    ara1=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1)*evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,1)*p1;
                    ara2=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1)*evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,1)*p2;
                    ara3=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1)*evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1)*p3;
                    sek1=ara1+ara2+ara3;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F41(i,j+4)=sum1;
            end
        end

        % Mass: face3 * face4
        xa=xa4;
        ya=ya4;
        za=za4;
        wt=wt4;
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
                    ara1=3*(L2^2*L3-L2*L3^2)*p1;
                    ara2=(L1*L3^2-2*L1*L2*L3)*p2;
                    ara3=(2*L1*L2*L3-L1*L2^2)*p3;
                    sek1=ara1+ara2+ara3;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F42(i,j)=sum1;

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
                    ara1=3*(L2^2*L3-L2*L3^2)*p1;
                    ara2=(L1*L3^2-2*L1*L2*L3)*p2;
                    ara3=(2*L1*L2*L3-L1*L2^2)*p3;
                    sek1=ara1+ara2+ara3;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F42(i,j+4)=sum1;

                i1=lis2(i,2);
                i2=lis2(i,3);
                i3=lis2(i,1);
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
                    ara1=3*(L2^2*L3-L2*L3^2)*p1;
                    ara2=(L1*L3^2-2*L1*L2*L3)*p2;
                    ara3=(2*L1*L2*L3-L1*L2^2)*p3;
                    sek1=ara1+ara2+ara3;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F42(i+4,j)=sum1;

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
                    ara1=3*(L2^2*L3-L2*L3^2)*p1;
                    ara2=(L1*L3^2-2*L1*L2*L3)*p2;
                    ara3=(2*L1*L2*L3-L1*L2^2)*p3;
                    sek1=ara1+ara2+ara3;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F42(i+4,j+4)=sum1;

                i1=lis2(i,3);
                i2=lis2(i,1);
                i3=lis2(i,2);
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
                    ara1=3*(L2^2*L3-L2*L3^2)*p1;
                    ara2=(L1*L3^2-2*L1*L2*L3)*p2;
                    ara3=(2*L1*L2*L3-L1*L2^2)*p3;
                    sek1=ara1+ara2+ara3;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F42(i+8,j)=sum1;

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
                    ara1=3*(L2^2*L3-L2*L3^2)*p1;
                    ara2=(L1*L3^2-2*L1*L2*L3)*p2;
                    ara3=(2*L1*L2*L3-L1*L2^2)*p3;
                    sek1=ara1+ara2+ara3;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F42(i+8,j+4)=sum1;
            end
        end

        % Mass: face4 * face4
        xa=xa4;
        ya=ya4;
        za=za4;
        wt=wt4;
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
                    sek1=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F43(i,j)=sum1;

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
                    sek1=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F43(i,j+4)=sum1;

                i1=lis2(i,2);
                i2=lis2(i,3);
                i3=lis2(i,1);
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
                    sek1=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F43(i+4,j)=sum1;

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
                    sek1=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F43(i+4,j+4)=sum1;
            end
        end

        % Mass: edge4 * vol1
        xa=xa4;
        ya=ya4;
        za=za4;
        wt=wt4;
        for i=1:6
            for j=1:3
                i1=lis(i,1);
                i2=lis(i,2);
                j1=lis3(j,1);
                j2=lis3(j,2);
                j3=lis3(j,3);
                j4=lis3(j,4);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=(3*L1^2*L2-6*L1*L2^2+L2^3)*p1+(L1^3-6*L2*L1^2+3*L1*L2^2)*p2;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    ara1=3*(L2*L3*L4)*p1;
                    ara2=(L1*L3*L4)*p2;
                    ara3=(L1*L2*L4)*p3;
                    ara4=(L1*L2*L3)*p4;
                    sek2=ara1-ara2-ara3-ara4;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F44(i,j)=sum1;
            end
        end

        % Mass: face4 * vol1
        xa=xa4;
        ya=ya4;
        za=za4;
        wt=wt4;
        for i=1:4
            for j=1:3
                i1=lis2(i,1);
                i2=lis2(i,2);
                i3=lis2(i,3);
                j1=lis3(j,1);
                j2=lis3(j,2);
                j3=lis3(j,3);
                j4=lis3(j,4);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    ara1=3*(L2*L3*L4)*p1;
                    ara2=(L1*L3*L4)*p2;
                    ara3=(L1*L2*L4)*p3;
                    ara4=(L1*L2*L3)*p4;
                    sek2=ara1-ara2-ara3-ara4;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F45(i,j)=sum1;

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
                    sek1=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    ara1=3*(L2*L3*L4)*p1;
                    ara2=(L1*L3*L4)*p2;
                    ara3=(L1*L2*L4)*p3;
                    ara4=(L1*L2*L3)*p4;
                    sek2=ara1-ara2-ara3-ara4;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F45(i+4,j)=sum1;
            end
        end

        % Mass: edge2 * vol2
        xa=xa3;
        ya=ya3;
        za=za3;
        wt=wt3;
        for i=1:6
            for j=1:1
                i1=lis(i,1);
                i2=lis(i,2);
                j1=lis3(j,1);
                j2=lis3(j,2);
                j3=lis3(j,3);
                j4=lis3(j,4);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=L1*p2+L2*p1;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2*L3*L4)*p1+(L1*L3*L4)*p2+(L1*L2*L4)*p3+(L1*L2*L3)*p4;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F47(i,j)=sum1;
            end
        end

        % Mass: edge3 * vol2
        xa=xa3;
        ya=ya3;
        za=za3;
        wt=wt3;
        for i=1:6
            for j=1:1
                i1=lis(i,1);
                i2=lis(i,2);
                j1=lis3(j,1);
                j2=lis3(j,2);
                j3=lis3(j,3);
                j4=lis3(j,4);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=(L1^2-2*L1*L2)*p2-(L2^2-2*L1*L2)*p1;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2*L3*L4)*p1+(L1*L3*L4)*p2+(L1*L2*L4)*p3+(L1*L2*L3)*p4;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F48(i,j)=sum1;
            end
        end

        % Mass: edge4 * vol2
        xa=xa5;
        ya=ya5;
        za=za5;
        wt=wt5;
        for i=1:6
            for j=1:1
                i1=lis(i,1);
                i2=lis(i,2);
                j1=lis3(j,1);
                j2=lis3(j,2);
                j3=lis3(j,3);
                j4=lis3(j,4);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=(3*L1^2*L2-6*L1*L2^2+L2^3)*p1+(L1^3-6*L2*L1^2+3*L1*L2^2)*p2;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2*L3*L4)*p1+(L1*L3*L4)*p2+(L1*L2*L4)*p3+(L1*L2*L3)*p4;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F49(i,j)=sum1;
            end
        end

        % Mass: face1 * vol2
        xa=xa3;
        ya=ya3;
        za=za3;
        wt=wt3;
        for i=1:4
            for j=1:1
                i1=lis2(i,1);
                i2=lis2(i,2);
                i3=lis2(i,3);
                j1=lis3(j,1);
                j2=lis3(j,2);
                j3=lis3(j,3);
                j4=lis3(j,4);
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
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2*L3*L4)*p1+(L1*L3*L4)*p2+(L1*L2*L4)*p3+(L1*L2*L3)*p4;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F50(i,j)=sum1;

                i1=lis2(i,2);
                i2=lis2(i,3);
                i3=lis2(i,1);
                j1=lis3(j,1);
                j2=lis3(j,2);
                j3=lis3(j,3);
                j4=lis3(j,4);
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
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2*L3*L4)*p1+(L1*L3*L4)*p2+(L1*L2*L4)*p3+(L1*L2*L3)*p4;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F50(i+4,j)=sum1;
            end
        end

        % Mass: face2 * vol2
        xa=xa3;
        ya=ya3;
        za=za3;
        wt=wt3;
        for i=1:4
            for j=1:1
                i1=lis2(i,3);
                i2=lis2(i,1);
                i3=lis2(i,2);
                j1=lis3(j,1);
                j2=lis3(j,2);
                j3=lis3(j,3);
                j4=lis3(j,4);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    ara1=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1)*evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,1)*p1;
                    ara2=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1)*evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,1)*p2;
                    ara3=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1)*evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1)*p3;
                    sek1=ara1+ara2+ara3;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2*L3*L4)*p1+(L1*L3*L4)*p2+(L1*L2*L4)*p3+(L1*L2*L3)*p4;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F51(i,j)=sum1;
            end
        end

        % Mass: face3 * vol2
        xa=xa4;
        ya=ya4;
        za=za4;
        wt=wt4;
        for i=1:4
            for j=1:1
                i1=lis2(i,1);
                i2=lis2(i,2);
                i3=lis2(i,3);
                j1=lis3(j,1);
                j2=lis3(j,2);
                j3=lis3(j,3);
                j4=lis3(j,4);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    ara1=3*(L2^2*L3-L2*L3^2)*p1;
                    ara2=(L1*L3^2-2*L1*L2*L3)*p2;
                    ara3=(2*L1*L2*L3-L1*L2^2)*p3;
                    sek1=ara1+ara2+ara3;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2*L3*L4)*p1+(L1*L3*L4)*p2+(L1*L2*L4)*p3+(L1*L2*L3)*p4;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F52(i,j)=sum1;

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
                    ara1=3*(L2^2*L3-L2*L3^2)*p1;
                    ara2=(L1*L3^2-2*L1*L2*L3)*p2;
                    ara3=(2*L1*L2*L3-L1*L2^2)*p3;
                    sek1=ara1+ara2+ara3;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2*L3*L4)*p1+(L1*L3*L4)*p2+(L1*L2*L4)*p3+(L1*L2*L3)*p4;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F52(i+4,j)=sum1;

                i1=lis2(i,3);
                i2=lis2(i,1);
                i3=lis2(i,2);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    ara1=3*(L2^2*L3-L2*L3^2)*p1;
                    ara2=(L1*L3^2-2*L1*L2*L3)*p2;
                    ara3=(2*L1*L2*L3-L1*L2^2)*p3;
                    sek1=ara1+ara2+ara3;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2*L3*L4)*p1+(L1*L3*L4)*p2+(L1*L2*L4)*p3+(L1*L2*L3)*p4;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F52(i+8,j)=sum1;
            end
        end

        % Mass: face4 * vol2
        xa=xa4;
        ya=ya4;
        za=za4;
        wt=wt4;
        for i=1:4
            for j=1:1
                i1=lis2(i,1);
                i2=lis2(i,2);
                i3=lis2(i,3);
                j1=lis3(j,1);
                j2=lis3(j,2);
                j3=lis3(j,3);
                j4=lis3(j,4);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2*L3*L4)*p1+(L1*L3*L4)*p2+(L1*L2*L4)*p3+(L1*L2*L3)*p4;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F53(i,j)=sum1;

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
                    sek1=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2*L3*L4)*p1+(L1*L3*L4)*p2+(L1*L2*L4)*p3+(L1*L2*L3)*p4;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F53(i+4,j)=sum1;
            end
        end

        % Mass: vol1 * vol2
        xa=xa4;
        ya=ya4;
        za=za4;
        wt=wt4;
        for i=1:3
            for j=1:1
                i1=lis3(i,1);
                i2=lis3(i,2);
                i3=lis3(i,3);
                i4=lis3(i,4);
                j1=lis3(j,1);
                j2=lis3(j,2);
                j3=lis3(j,3);
                j4=lis3(j,4);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p4=evaluate_shape_function(i4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(i4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    ara1=3*(L2*L3*L4)*p1;
                    ara2=(L1*L3*L4)*p2;
                    ara3=(L1*L2*L4)*p3;
                    ara4=(L1*L2*L3)*p4;
                    sek1=ara1-ara2-ara3-ara4;

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek2=(L2*L3*L4)*p1+(L1*L3*L4)*p2+(L1*L2*L4)*p3+(L1*L2*L3)*p4;

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                F54(i,j)=sum1;
            end
        end

        % Mass: vol2 * vol2
        xa=xa4;
        ya=ya4;
        za=za4;
        wt=wt4;
        for i=1:1
            for j=1:1
                i1=lis3(i,1);
                i2=lis3(i,2);
                i3=lis3(i,3);
                i4=lis3(i,4);
                sum1=0;
                for jj=1:length(xa)
                    p1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p4=evaluate_shape_function(i4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(i1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(i2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(i3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(i4,xa(jj),ya(jj),za(jj),Jxyz,1);
                    sek1=(L2*L3*L4)*p1+(L1*L3*L4)*p2+(L1*L2*L4)*p3+(L1*L2*L3)*p4;

                    sum1=sum1+dot(sek1,sek1)*wt(jj)*det1;
                end
                F55(i,j)=sum1;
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
        F16=sigma*F16;
        F17=sigma*F17;
        F18=sigma*F18;
        F19=sigma*F19;
        F20=sigma*F20;
        F21=sigma*F21;
        F22=sigma*F22;
        F23=sigma*F23;
        F24=sigma*F24;
        F25=sigma*F25;
        F26=sigma*F26;
        F27=sigma*F27;
        F28=sigma*F28;
        F31=sigma*F31;
        F32=sigma*F32;
        F33=sigma*F33;
        F34=sigma*F34;
        F35=sigma*F35;
        F36=sigma*F36;
        F37=sigma*F37;
        F38=sigma*F38;
        F39=sigma*F39;
        F40=sigma*F40;
        F41=sigma*F41;
        F42=sigma*F42;
        F43=sigma*F43;
        F44=sigma*F44;
        F45=sigma*F45;
        F47=sigma*F47;
        F48=sigma*F48;
        F49=sigma*F49;
        F50=sigma*F50;
        F51=sigma*F51;
        F52=sigma*F52;
        F53=sigma*F53;
        F54=sigma*F54;
        F55=sigma*F55;
        z1=zeros(6,6);
        z2=zeros(6,1);

        FF=[F1 F2 F7 z1 F4 F8 F16 F36 F17 z2;
            F2' F3 F9 z1 F5 F10 F18 F37 F19 F47;
            F7' F9' F11 F31 F12 F13 F20 F38 F21 F48;
            z1' z1' F31' F32 F33 F34 F35 F39 F44 F49;
            F4' F5' F12' F33' F6 F14 F22 F40 F23 F50;
            F8' F10' F13' F34' F14' F15 F24 F41 F25 F51;
            F16' F18' F20' F35' F22' F24' F26 F42 F27 F52;
            F36' F37' F38' F39' F40' F41' F42' F43 F45 F53;
            F17' F19' F21' F44' F23' F25' F27' F45' F28 F54;
            z2' F47' F48' F49' F50' F51' F52' F53' F54' F55];

        RR=zeros(60,60);
        RR(1:6,1:6)=rot1;
        RR(1:6,25:32)=rot4;
        RR(25:32,1:6)=rot4';
        RR(25:32,25:32)=rot6;
        RR(25:32,37:48)=rot22;
        RR(37:48,25:32)=rot22';
        RR(25:32,57:59)=rot23;
        RR(57:59,25:32)=rot23';
        RR(37:48,37:48)=rot26;
        RR(37:48,57:59)=rot27;
        RR(57:59,37:48)=rot27';
        RR(57:59,57:59)=rot28;

        kler=EL(ii,5:10);

        kler2=EL(ii,16:19);
        al=EL(ii,16:19);
        al(al>0)=al(al>0)+totyuzey;
        kler2(5:8)=al;
        al(al>0)=al(al>0)+totyuzey;
        kler2(9:12)=al;

        % global numbers of the local unknowns, negative on the boundary
        klerv2=zeros(1,60);

        for i=1:6
            if(kler(i)>0)
                klerv2(i)=kler(i);
                klerv2(i+6)=kler(i)+totkenar;
                klerv2(i+12)=kler(i)+totkenar*2;
                klerv2(i+18)=kler(i)+totkenar*3;
            else
                klerv2(i)=kler(i);
                klerv2(i+6)=kler(i);
                klerv2(i+12)=kler(i);
                klerv2(i+18)=kler(i);
            end
        end

        for i=25:36
            if(kler2(i-24)>0)
                klerv2(i)=kler2(i-24)+totkenar*4;
                klerv2(i+12)=kler2(i-24)+totkenar*4+totyuzey*3;
            else
                klerv2(i)=kler2(i-24);
                klerv2(i+12)=kler2(i-24);
            end
        end

        for i=49:56
            if(kler2(i-48)>0)
                klerv2(i)=kler2(i-48)+totkenar*4+totyuzey*6;
            else
                klerv2(i)=kler2(i-48);
            end
        end

        klerv=[ii ii+totel ii+totel*2 ii+totel*3];
        klerv2(57:60)=klerv+totkenar*4+totyuzey*8;

        iszerov2=length(find(klerv2<0));

        if(iszerov2==0)
            rr=repmat(klerv2',[1 60]);  % row indices
            cc=rr';  % column indices
            ix1(sayac1+1:sayac1+3600)=rr(:);
            iy1(sayac1+1:sayac1+3600)=cc(:);
            iv1a(sayac1+1:sayac1+3600)=RR(:);
            iv1b(sayac1+1:sayac1+3600)=FF(:);
            sayac1=sayac1+3600;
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
            nke3=find(kler2>0);  % interior unknowns

            sag_local1=zeros(6,2);
            sag_local4=zeros(8,2);
            sag_local6=zeros(12,2);
            sag_local7=zeros(3,2);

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
                    sag_local4(nke2,1)=sag_local4(nke2,1)-rot4(ke(i),nke2)'*val;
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
                    sag_local4(nke2,2)=sag_local4(nke2,2)-rot4(ke(i),nke2)'*val;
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
                    sag_local4(nke2,2)=sag_local4(nke2,2)-rot4(ke(i),nke2)'*val;
                    val=al(2);
                    sag_local1(nke,1)=sag_local1(nke,1)-rot1(nke,ke(i))*val;
                    sag_local4(nke2,1)=sag_local4(nke2,1)-rot4(ke(i),nke2)'*val;
                else
                    error('must be between 1 and 6');
                end
            end

            sag(kler(nke),:)=sag(kler(nke),:)+sag_local1(nke,:);
            sag(kler2(nke2)+totkenar*4,:)=sag(kler2(nke2)+totkenar*4,:)+sag_local4(nke2,:);
        end

        % boundary faces
        iszero2=length(find(kler2<0));

        if(iszero2~=0)
            nke=find(kler>0);  % interior unknowns
            nke2=find(kler2(1:8)>0);  % interior unknowns
            nke3=find(kler2>0);  % interior unknowns
            ke=find(kler2<0);  % known boundary values

            sag_local1=zeros(6,2);
            sag_local4=zeros(8,2);
            sag_local6=zeros(12,2);
            sag_local7=zeros(3,2);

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
                elseif(ke(i)==9)
                    n1=nler(3);
                    n2=nler(4);
                elseif(ke(i)==10)
                    n1=nler(3);
                    n2=nler(4);
                elseif(ke(i)==11)
                    n1=nler(2);
                    n2=nler(4);
                elseif(ke(i)==12)
                    n1=nler(2);
                    n2=nler(3);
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

                    if(ke(i)<=8)
                        sag_local1(nke,1)=sag_local1(nke,1)-rot4(nke,ke(i))*val;
                        sag_local4(nke2,1)=sag_local4(nke2,1)-rot6(nke2,ke(i))*val;
                        sag_local6(nke3,1)=sag_local6(nke3,1)-rot22(ke(i),nke3)'*val;
                        sag_local7(:,1)=sag_local7(:,1)-rot23(ke(i),:)'*val;
                    end

                    sag_local4(nke2,1)=sag_local4(nke2,1)-rot22(nke2,ke(i))*val;
                    sag_local6(nke3,1)=sag_local6(nke3,1)-rot26(nke3,ke(i))*val;
                    sag_local7(:,1)=sag_local7(:,1)-rot27(ke(i),:)'*val;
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

                    if(ke(i)<=8)
                        sag_local1(nke,2)=sag_local1(nke,2)-rot4(nke,ke(i))*val;
                        sag_local4(nke2,2)=sag_local4(nke2,2)-rot6(nke2,ke(i))*val;
                        sag_local6(nke3,2)=sag_local6(nke3,2)-rot22(ke(i),nke3)'*val;
                        sag_local7(:,2)=sag_local7(:,2)-rot23(ke(i),:)'*val;
                    end

                    sag_local4(nke2,2)=sag_local4(nke2,2)-rot22(nke2,ke(i))*val;
                    sag_local6(nke3,2)=sag_local6(nke3,2)-rot26(nke3,ke(i))*val;
                    sag_local7(:,2)=sag_local7(:,2)-rot27(ke(i),:)'*val;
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

                    if(ke(i)<=8)
                        sag_local1(nke,2)=sag_local1(nke,2)-rot4(nke,ke(i))*val;
                        sag_local4(nke2,2)=sag_local4(nke2,2)-rot6(nke2,ke(i))*val;
                        sag_local6(nke3,2)=sag_local6(nke3,2)-rot22(ke(i),nke3)'*val;
                        sag_local7(:,2)=sag_local7(:,2)-rot23(ke(i),:)'*val;
                    end

                    sag_local4(nke2,2)=sag_local4(nke2,2)-rot22(nke2,ke(i))*val;
                    sag_local6(nke3,2)=sag_local6(nke3,2)-rot26(nke3,ke(i))*val;
                    sag_local7(:,2)=sag_local7(:,2)-rot27(ke(i),:)'*val;
                    val=al(2);

                    if(ke(i)<=8)
                        sag_local1(nke,1)=sag_local1(nke,1)-rot4(nke,ke(i))*val;
                        sag_local4(nke2,1)=sag_local4(nke2,1)-rot6(nke2,ke(i))*val;
                        sag_local6(nke3,1)=sag_local6(nke3,1)-rot22(ke(i),nke3)'*val;
                        sag_local7(:,1)=sag_local7(:,1)-rot23(ke(i),:)'*val;
                    end

                    sag_local4(nke2,1)=sag_local4(nke2,1)-rot22(nke2,ke(i))*val;
                    sag_local6(nke3,1)=sag_local6(nke3,1)-rot26(nke3,ke(i))*val;
                    sag_local7(:,1)=sag_local7(:,1)-rot27(ke(i),:)'*val;
                else
                    error('must be between 1 and 6');
                end
            end

            sag(kler(nke),:)=sag(kler(nke),:)+sag_local1(nke,:);
            sag(kler2(nke2)+totkenar*4,:)=sag(kler2(nke2)+totkenar*4,:)+sag_local4(nke2,:);
            sag(kler2(nke3)+totkenar*4+totyuzey*3,:)=sag(kler2(nke3)+totkenar*4+totyuzey*3,:)+sag_local6(nke3,:);
            sag(klerv(1:3)+totkenar*4+totyuzey*8,:)=sag(klerv(1:3)+totkenar*4+totyuzey*8,:)+sag_local7;
        end
    end

    R1=sparse(ix1,iy1,iv1a,totkenar*4+totyuzey*8+totel*4,totkenar*4+totyuzey*8+totel*4);  % double curl
    M1=sparse(ix1,iy1,iv1b,totkenar*4+totyuzey*8+totel*4,totkenar*4+totyuzey*8+totel*4);

    R1=spmdReduce(@plus,R1,1);
    M1=spmdReduce(@plus,M1,1);

    sag=spmdReduce(@plus,sag,1);
end

R1=R1{1};
M1=M1{1};
sag=sag{1};

end
