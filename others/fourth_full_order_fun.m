function [R1,M1,sag] = fourth_full_order_fun(eleman,node,EL)
% Double-curl and mass matrices for the full fourth order basis
% (105 functions per tetrahedron). System matrix: A = R1 + 1i*w*mu*M1
%   eleman : 4 x Ne, node numbers, sorted with sort(eleman,1)
%   node   : 3 x Nn, coordinates (m)
%   EL     : element table of build_tet_topology_maps
%   R1, M1 : double-curl matrix, mass matrix multiplied by the conductivity
%   sag    : right-hand sides of the two source polarizations
% Order of the unknowns: edge1, edge2, edge3, edge4, face1 (2 per face), face2, face3 (3),
% face4 (2), vol1 (3), vol2, face5 (3), face6, vol3 (4), vol4 (4), edge5, face7 (3), vol5 (3)
% The first 84 functions are those of the mixed fourth order. The other 21 are gradients
% (Ingelstrom, 2006, Table I) and have no curl:
%   edge5 : grad(L1*L2*(L1^3-6*L1^2*L2+6*L1*L2^2-L2^3))
%   face7 : grad(L1*L2*L3*(L2^2-3*L2*L3+L3^2)), three per face
%   vol5  : grad(L1*L2*L3*L4*(L1-L2)), three per element
% Deniz Varılsüha, Istanbul Technical University

% 45 points, degree 8
xyz=[
                    0.25                      0.25                      0.25; ...
       0.617587190300083         0.127470936566639         0.127470936566639; ...
       0.127470936566639         0.127470936566639         0.127470936566639; ...
       0.127470936566639         0.127470936566639         0.617587190300083; ...
       0.127470936566639         0.617587190300083         0.127470936566639; ...
       0.903763508822103        0.0320788303926323        0.0320788303926323; ...
      0.0320788303926323        0.0320788303926323        0.0320788303926323; ...
      0.0320788303926323        0.0320788303926323         0.903763508822103; ...
      0.0320788303926323         0.903763508822103        0.0320788303926323; ...
       0.450222904356719         0.049777095643281         0.049777095643281; ...
       0.049777095643281         0.450222904356719         0.049777095643281; ...
       0.049777095643281         0.049777095643281         0.450222904356719; ...
       0.049777095643281         0.450222904356719         0.450222904356719; ...
       0.450222904356719         0.049777095643281         0.450222904356719; ...
       0.450222904356719         0.450222904356719         0.049777095643281; ...
        0.31626955260145          0.18373044739855          0.18373044739855; ...
        0.18373044739855          0.31626955260145          0.18373044739855; ...
        0.18373044739855          0.18373044739855          0.31626955260145; ...
        0.18373044739855          0.31626955260145          0.31626955260145; ...
        0.31626955260145          0.18373044739855          0.31626955260145; ...
        0.31626955260145          0.31626955260145          0.18373044739855; ...
      0.0229177878448171         0.231901089397151         0.231901089397151; ...
       0.231901089397151        0.0229177878448171         0.231901089397151; ...
       0.231901089397151         0.231901089397151        0.0229177878448171; ...
       0.513280033360881         0.231901089397151         0.231901089397151; ...
       0.231901089397151         0.513280033360881         0.231901089397151; ...
       0.231901089397151         0.231901089397151         0.513280033360881; ...
       0.231901089397151        0.0229177878448171         0.513280033360881; ...
      0.0229177878448171         0.513280033360881         0.231901089397151; ...
       0.513280033360881         0.231901089397151        0.0229177878448171; ...
       0.231901089397151         0.513280033360881        0.0229177878448171; ...
      0.0229177878448171         0.231901089397151         0.513280033360881; ...
       0.513280033360881        0.0229177878448171         0.231901089397151; ...
       0.730313427807538        0.0379700484718286        0.0379700484718286; ...
      0.0379700484718286         0.730313427807538        0.0379700484718286; ...
      0.0379700484718286        0.0379700484718286         0.730313427807538; ...
       0.193746475248804        0.0379700484718286        0.0379700484718286; ...
      0.0379700484718286         0.193746475248804        0.0379700484718286; ...
      0.0379700484718286        0.0379700484718286         0.193746475248804; ...
      0.0379700484718286         0.730313427807538         0.193746475248804; ...
       0.730313427807538         0.193746475248804        0.0379700484718286; ...
       0.193746475248804        0.0379700484718286         0.730313427807538; ...
      0.0379700484718286         0.193746475248804         0.730313427807538; ...
       0.730313427807538        0.0379700484718286         0.193746475248804; ...
       0.193746475248804         0.730313427807538        0.0379700484718286];
xa6=xyz(:,1);
ya6=xyz(:,2);
za6=xyz(:,3);
wt6=[ -0.235962039847756
      0.0244878963560562
      0.0244878963560562
      0.0244878963560562
      0.0244878963560562
     0.00394852063982605
     0.00394852063982605
     0.00394852063982605
     0.00394852063982605
      0.0263055529507371
      0.0263055529507371
      0.0263055529507371
      0.0263055529507371
      0.0263055529507371
      0.0263055529507371
      0.0829803830550589
      0.0829803830550589
      0.0829803830550589
      0.0829803830550589
      0.0829803830550589
      0.0829803830550589
      0.0254426245481023
      0.0254426245481023
      0.0254426245481023
      0.0254426245481023
      0.0254426245481023
      0.0254426245481023
      0.0254426245481023
      0.0254426245481023
      0.0254426245481023
      0.0254426245481023
      0.0254426245481023
      0.0254426245481023
      0.0134324384376852
      0.0134324384376852
      0.0134324384376852
      0.0134324384376852
      0.0134324384376852
      0.0134324384376852
      0.0134324384376852
      0.0134324384376852
      0.0134324384376852
      0.0134324384376852
      0.0134324384376852
      0.0134324384376852]/6;

eleman=eleman';
node=node';

ep=10^-5;

% One row per local function: the nodes that are 1, 2, 3 and 4 in its formula below
% (1 where a function does not use the entry)
lisa=[1 2 1 1;1 3 1 1; 1 4 1 1; 2 3 1 1; 2 4 1 1;3 4 1 1;...  % edge1
      1 2 1 1;1 3 1 1; 1 4 1 1; 2 3 1 1; 2 4 1 1;3 4 1 1;...  % edge2
      1 2 1 1;1 3 1 1; 1 4 1 1; 2 3 1 1; 2 4 1 1;3 4 1 1;...  % edge3
      1 2 1 1;1 3 1 1; 1 4 1 1; 2 3 1 1; 2 4 1 1;3 4 1 1;...  % edge4
      3 2 4 1; 3 1 4 1; 2 1 4 1; 2 1 3 1;  % face1
      2 4 3 1; 1 4 3 1; 1 4 2 1; 1 3 2 1;  % face1
      4 3 2 1; 4 3 1 1; 4 2 1 1; 3 2 1 1;  % face2
      3 2 4 1; 3 1 4 1; 2 1 4 1; 2 1 3 1;  % face3
      2 4 3 1; 1 4 3 1; 1 4 2 1; 1 3 2 1;  % face3
      4 3 2 1; 4 3 1 1; 4 2 1 1; 3 2 1 1;  % face3
      3 2 4 1; 3 1 4 1; 2 1 4 1; 2 1 3 1;  % face4
      2 4 3 1; 1 4 3 1; 1 4 2 1; 1 3 2 1;  % face4
      1 2 3 4; 2 3 4 1; 3 4 1 2; 4 1 2 3;  % vol1 and vol2
      3 2 4 1; 3 1 4 1; 2 1 4 1; 2 1 3 1;  % face5
      2 4 3 1; 1 4 3 1; 1 4 2 1; 1 3 2 1;  % face5
      4 3 2 1; 4 3 1 1; 4 2 1 1; 3 2 1 1;  % face5
      3 2 4 1; 3 1 4 1; 2 1 4 1; 2 1 3 1;  % face6
      1 2 3 4 ; 2 3 4 1; 3 4 1 2; 4 1 2 3;  % vol3
      1 2 3 4 ; 2 3 4 1; 3 4 1 2; 4 1 2 3;  % vol4
      1 2 1 1;1 3 1 1; 1 4 1 1; 2 3 1 1; 2 4 1 1;3 4 1 1;...  % edge5
      3 2 4 1; 3 1 4 1; 2 1 4 1; 2 1 3 1;  % face7
      2 4 3 1; 1 4 3 1; 1 4 2 1; 1 3 2 1;  % face7
      4 3 2 1; 4 3 1 1; 4 2 1 1; 3 2 1 1;  % face7
      1 2 3 4 ; 2 3 4 1; 3 4 1 2];  % vol5

M=ones(4,4);

al=EL(:,5:10);
totkenar=max(al(:));

al=EL(:,16:19);
totyuzey=max(al(:));

totel=size(EL,1);
sag=zeros(totkenar*5+totyuzey*15+totel*15,2);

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

        xa=xa6;
        ya=ya6;
        za=za6;
        wt=wt6;
        % Double curl, the last 21 functions have no curl
        rot1=zeros(105,105);
        for i=1:84
            for j=i:84
                i1=lisa(i,1);
                i2=lisa(i,2);
                i3=lisa(i,3);
                i4=lisa(i,4);
                j1=lisa(j,1);
                j2=lisa(j,2);
                j3=lisa(j,3);
                j4=lisa(j,4);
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

                    if(i>=1 && i<=6)  % edge1
                        sek1=2*cross(p1,p2);
                    elseif(i>=7 && i<=12)  % edge2
                        sek1=zeros(3,1);
                    elseif(i>=13 && i<=18)  % edge3
                        sek1=zeros(3,1);
                    elseif(i>=19 && i<=24)  % edge4
                        sek1=zeros(3,1);
                    elseif(i>=25 && i<=32)  % face1
                        sek1=3*cross(L3*p2+L2*p3,p1);
                    elseif(i>=33 && i<=36)  % face2
                        sek1=zeros(3,1);
                    elseif(i>=37 && i<=48)  % face3
                        sek1=4*cross((L2^2-2*L2*L3)*p3+(2*L2*L3-L3^2)*p2,p1);
                    elseif(i>=49 && i<=56)  % face4
                        sek1=zeros(3,1);
                    elseif(i>=57 && i<=59)  % vol1
                        sek1=4*cross(L3*L4*p2+L2*L4*p3+L2*L3*p4,p1);
                    elseif(i>=60 && i<=60)  % vol2
                        sek1=zeros(3,1);
                    elseif(i>=61 && i<=72)  % face5
                        sek1=cross((4*L2^3*p3 + 4*L3^3*p2 - 24*L2*L3^2*p2 + 12*L2^2*L3*p2 + 12*L2*L3^2*p3 - 24*L2^2*L3*p3),p1) ...
                            +cross((6*L1*L3^2*p2 - 3*L1*L2^2*p3 - L3^3*p1 + 6*L2*L3^2*p1 - 3*L2^2*L3*p1 - 3*L1*L3^2*p3 - 6*L1*L2*L3*p2 + 12*L1*L2*L3*p3),p2) ...
                            +cross((6*L1*L2^2*p3 - 3*L1*L2^2*p2 - L2^3*p1 - 3*L1*L3^2*p2 - 3*L2*L3^2*p1 + 6*L2^2*L3*p1 + 12*L1*L2*L3*p2 - 6*L1*L2*L3*p3),p3);
                    elseif(i>=73 && i<=76)  % face6
                        sek1=cross((L3^3*p2 - L2^3*p3 + 6*L1*L2^2*p3 - 6*L1*L3^2*p2 - 6*L2*L3^2*p1 + 6*L2^2*L3*p1 - 3*L2^2*L3*p2 + 3*L2*L3^2*p3 + 12*L1*L2*L3*p2 - 12*L1*L2*L3*p3),p1) ...
                            +cross((L1^3*p3 - L3^3*p1 + 3*L1^2*L3*p1 + 6*L1*L3^2*p2 + 6*L2*L3^2*p1 - 6*L1^2*L2*p3 - 6*L1^2*L3*p2 - 3*L1*L3^2*p3 - 12*L1*L2*L3*p1 + 12*L1*L2*L3*p3),p2) ...
                            +cross((L2^3*p1 - L1^3*p2 - 3*L1^2*L2*p1 + 3*L1*L2^2*p2 - 6*L1*L2^2*p3 + 6*L1^2*L2*p3 + 6*L1^2*L3*p2 - 6*L2^2*L3*p1 + 12*L1*L2*L3*p1 - 12*L1*L2*L3*p2),p3);
                    elseif(i>=77 && i<=80)  % vol3
                        sek1=cross((4*L2^2*L3*p4 - 4*L2*L3^2*p4 + 4*L2^2*L4*p3 - 4*L3^2*L4*p2 + 8*L2*L3*L4*p2 - 8*L2*L3*L4*p3),p1) ...
                            +cross((L1*L3^2*p4 + L3^2*L4*p1 - 2*L1*L2*L3*p4 - 2*L1*L2*L4*p3 - 2*L1*L3*L4*p2 - 2*L2*L3*L4*p1 + 2*L1*L3*L4*p3),p2) ...
                            +cross((2*L1*L2*L3*p4 - L2^2*L4*p1 - 2*L1*L2*L4*p2 - L1*L2^2*p4 + 2*L1*L2*L4*p3 + 2*L1*L3*L4*p2 + 2*L2*L3*L4*p1),p3) ...
                            +cross((L1*L3^2*p2 - L1*L2^2*p3 + L2*L3^2*p1 - L2^2*L3*p1 - 2*L1*L2*L3*p2 + 2*L1*L2*L3*p3),p4);
                    elseif(i>=81 && i<=84)  % vol4, Ingelstrom (2006), Table II
                        sek1=5*cross(L3^2*L4*p2-L3*L4^2*p2+2*L2*L3*L4*p3-L2*L4^2*p3+L2*L3^2*p4-2*L2*L3*L4*p4,p1);
                    end

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);

                    if(j>=1 && j<=6)  % edge1
                        sek2=2*cross(p1,p2);
                    elseif(j>=7 && j<=12)  % edge2
                        sek2=zeros(3,1);
                    elseif(j>=13 && j<=18)  % edge3
                        sek2=zeros(3,1);
                    elseif(j>=19 && j<=24)  % edge4
                        sek2=zeros(3,1);
                    elseif(j>=25 && j<=32)  % face1
                        sek2=3*cross(L3*p2+L2*p3,p1);
                    elseif(j>=33 && j<=36)  % face2
                        sek2=zeros(3,1);
                    elseif(j>=37 && j<=48)  % face3
                        sek2=4*cross((L2^2-2*L2*L3)*p3+(2*L2*L3-L3^2)*p2,p1);
                    elseif(j>=49 && j<=56)  % face4
                        sek2=zeros(3,1);
                    elseif(j>=57 && j<=59)  % vol1
                        sek2=4*cross(L3*L4*p2+L2*L4*p3+L2*L3*p4,p1);
                    elseif(j>=60 && j<=60)  % vol2
                        sek2=zeros(3,1);
                    elseif(j>=61 && j<=72)  % face5
                        sek2=cross((4*L2^3*p3 + 4*L3^3*p2 - 24*L2*L3^2*p2 + 12*L2^2*L3*p2 + 12*L2*L3^2*p3 - 24*L2^2*L3*p3),p1) ...
                            +cross((6*L1*L3^2*p2 - 3*L1*L2^2*p3 - L3^3*p1 + 6*L2*L3^2*p1 - 3*L2^2*L3*p1 - 3*L1*L3^2*p3 - 6*L1*L2*L3*p2 + 12*L1*L2*L3*p3),p2) ...
                            +cross((6*L1*L2^2*p3 - 3*L1*L2^2*p2 - L2^3*p1 - 3*L1*L3^2*p2 - 3*L2*L3^2*p1 + 6*L2^2*L3*p1 + 12*L1*L2*L3*p2 - 6*L1*L2*L3*p3),p3);
                    elseif(j>=73 && j<=76)  % face6
                        sek2=cross((L3^3*p2 - L2^3*p3 + 6*L1*L2^2*p3 - 6*L1*L3^2*p2 - 6*L2*L3^2*p1 + 6*L2^2*L3*p1 - 3*L2^2*L3*p2 + 3*L2*L3^2*p3 + 12*L1*L2*L3*p2 - 12*L1*L2*L3*p3),p1) ...
                            +cross((L1^3*p3 - L3^3*p1 + 3*L1^2*L3*p1 + 6*L1*L3^2*p2 + 6*L2*L3^2*p1 - 6*L1^2*L2*p3 - 6*L1^2*L3*p2 - 3*L1*L3^2*p3 - 12*L1*L2*L3*p1 + 12*L1*L2*L3*p3),p2) ...
                            +cross((L2^3*p1 - L1^3*p2 - 3*L1^2*L2*p1 + 3*L1*L2^2*p2 - 6*L1*L2^2*p3 + 6*L1^2*L2*p3 + 6*L1^2*L3*p2 - 6*L2^2*L3*p1 + 12*L1*L2*L3*p1 - 12*L1*L2*L3*p2),p3);
                    elseif(j>=77 && j<=80)  % vol3
                        sek2=cross((4*L2^2*L3*p4 - 4*L2*L3^2*p4 + 4*L2^2*L4*p3 - 4*L3^2*L4*p2 + 8*L2*L3*L4*p2 - 8*L2*L3*L4*p3),p1) ...
                            +cross((L1*L3^2*p4 + L3^2*L4*p1 - 2*L1*L2*L3*p4 - 2*L1*L2*L4*p3 - 2*L1*L3*L4*p2 - 2*L2*L3*L4*p1 + 2*L1*L3*L4*p3),p2) ...
                            +cross((2*L1*L2*L3*p4 - L2^2*L4*p1 - 2*L1*L2*L4*p2 - L1*L2^2*p4 + 2*L1*L2*L4*p3 + 2*L1*L3*L4*p2 + 2*L2*L3*L4*p1),p3) ...
                            +cross((L1*L3^2*p2 - L1*L2^2*p3 + L2*L3^2*p1 - L2^2*L3*p1 - 2*L1*L2*L3*p2 + 2*L1*L2*L3*p3),p4);
                    elseif(j>=81 && j<=84)  % vol4, Ingelstrom (2006), Table II
                        sek2=5*cross(L3^2*L4*p2-L3*L4^2*p2+2*L2*L3*L4*p3-L2*L4^2*p3+L2*L3^2*p4-2*L2*L3*L4*p4,p1);
                    end

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                rot1(i,j)=sum1;
                rot1(j,i)=sum1;
            end
        end

        % Mass, all 105 functions
        M1=zeros(105,105);

        xa=xa6;
        ya=ya6;
        za=za6;
        wt=wt6;
        for i=1:105
            for j=i:105
                i1=lisa(i,1);
                i2=lisa(i,2);
                i3=lisa(i,3);
                i4=lisa(i,4);
                j1=lisa(j,1);
                j2=lisa(j,2);
                j3=lisa(j,3);
                j4=lisa(j,4);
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

                    if(i>=1 && i<=6)  % edge1
                        sek1=L1*p2-L2*p1;
                    elseif(i>=7 && i<=12)  % edge2
                        sek1=L1*p2+L2*p1;
                    elseif(i>=13 && i<=18)  % edge3
                        sek1=(2*L1*L2-L2^2)*p1+(L1^2-2*L1*L2)*p2;
                    elseif(i>=19 && i<=24)  % edge4
                        sek1=(3*L1^2*L2-6*L1*L2^2+L2^3)*p1+(L1^3-6*L2*L1^2+3*L1*L2^2)*p2;
                    elseif(i>=25 && i<=32)  % face1
                        sek1=L2*(L3*p1-L1*p3)+L3*(L2*p1-L1*p2);
                    elseif(i>=33 && i<=36)  % face2
                        sek1=L1*L2*p3+L1*L3*p2+L2*L3*p1;
                    elseif(i>=37 && i<=48)  % face3
                        sek1=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;
                    elseif(i>=49 && i<=56)  % face4
                        sek1=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;
                    elseif(i>=57 && i<=59)  % vol1
                        sek1=3*L2*L3*L4*p1-L1*L3*L4*p2-L1*L2*L4*p3-L1*L2*L3*p4;
                    elseif(i>=60 && i<=60)  % vol2
                        sek1=(L2*L3*L4)*p1+(L1*L3*L4)*p2+(L1*L2*L4)*p3+(L1*L2*L3)*p4;
                    elseif(i>=61 && i<=72)  % face5
                        sek1=4*p1*L2*L3*(L2^2 - 3*L2*L3 + L3^2) - p3*L1*L2*(L2^2 - 6*L2*L3 + 3*L3^2) - p2*L1*L3*(3*L2^2 - 6*L2*L3 + L3^2);
                    elseif(i>=73 && i<=76)  % face6
                        sek1=p2*L1*L3*(L1 - L3)*(L1 - 6*L2 + L3) - p3*L1*L2*(L1 - L2)*(L1 + L2 - 6*L3) - p1*L2*L3*(L2 - L3)*(L2 - 6*L1 + L3);
                    elseif(i>=77 && i<=80)  % vol3
                        sek1=p4*(L1*L2*L3^2 - L1*L2^2*L3) - p1*(4*L2*L3^2*L4 - 4*L2^2*L3*L4) + p2*(L1*L3^2*L4 - 2*L1*L2*L3*L4) - p3*(L1*L2^2*L4 - 2*L1*L2*L3*L4);
                    elseif(i>=81 && i<=84)  % vol4, Ingelstrom (2006), Table II
                        sek1=(4*L2*L3^2*L4-4*L2*L3*L4^2)*p1-(L1*L3^2*L4-L1*L3*L4^2)*p2-(2*L1*L2*L3*L4-L1*L2*L4^2)*p3-(L1*L2*L3^2-2*L1*L2*L3*L4)*p4;
                    elseif(i>=85 && i<=90)  % edge5
                        sek1=(4*L1^3*L2-18*L1^2*L2^2+12*L1*L2^3-L2^4)*p1+(L1^4-12*L1^3*L2+18*L1^2*L2^2-4*L1*L2^3)*p2;
                    elseif(i>=91 && i<=102)  % face7
                        sek1=(L2^3*L3-3*L2^2*L3^2+L2*L3^3)*p1+(3*L1*L2^2*L3-6*L1*L2*L3^2+L1*L3^3)*p2+(L1*L2^3-6*L1*L2^2*L3+3*L1*L2*L3^2)*p3;
                    elseif(i>=103 && i<=105)  % vol5
                        sek1=(2*L1*L2-L2^2)*L3*L4*p1+(L1^2-2*L1*L2)*L3*L4*p2+(L1^2*L2-L1*L2^2)*L4*p3+(L1^2*L2-L1*L2^2)*L3*p4;
                    end

                    p1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,2);
                    p4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,2);
                    L1=evaluate_shape_function(j1,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L2=evaluate_shape_function(j2,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L3=evaluate_shape_function(j3,xa(jj),ya(jj),za(jj),Jxyz,1);
                    L4=evaluate_shape_function(j4,xa(jj),ya(jj),za(jj),Jxyz,1);

                    if(j>=1 && j<=6)  % edge1
                        sek2=L1*p2-L2*p1;
                    elseif(j>=7 && j<=12)  % edge2
                        sek2=L1*p2+L2*p1;
                    elseif(j>=13 && j<=18)  % edge3
                        sek2=(2*L1*L2-L2^2)*p1+(L1^2-2*L1*L2)*p2;
                    elseif(j>=19 && j<=24)  % edge4
                        sek2=(3*L1^2*L2-6*L1*L2^2+L2^3)*p1+(L1^3-6*L2*L1^2+3*L1*L2^2)*p2;
                    elseif(j>=25 && j<=32)  % face1
                        sek2=L2*(L3*p1-L1*p3)+L3*(L2*p1-L1*p2);
                    elseif(j>=33 && j<=36)  % face2
                        sek2=L1*L2*p3+L1*L3*p2+L2*L3*p1;
                    elseif(j>=37 && j<=48)  % face3
                        sek2=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;
                    elseif(j>=49 && j<=56)  % face4
                        sek2=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;
                    elseif(j>=57 && j<=59)  % vol1
                        sek2=3*L2*L3*L4*p1-L1*L3*L4*p2-L1*L2*L4*p3-L1*L2*L3*p4;
                    elseif(j>=60 && j<=60)  % vol2
                        sek2=(L2*L3*L4)*p1+(L1*L3*L4)*p2+(L1*L2*L4)*p3+(L1*L2*L3)*p4;
                    elseif(j>=61 && j<=72)  % face5
                        sek2=4*p1*L2*L3*(L2^2 - 3*L2*L3 + L3^2) - p3*L1*L2*(L2^2 - 6*L2*L3 + 3*L3^2) - p2*L1*L3*(3*L2^2 - 6*L2*L3 + L3^2);
                    elseif(j>=73 && j<=76)  % face6
                        sek2=p2*L1*L3*(L1 - L3)*(L1 - 6*L2 + L3) - p3*L1*L2*(L1 - L2)*(L1 + L2 - 6*L3) - p1*L2*L3*(L2 - L3)*(L2 - 6*L1 + L3);
                    elseif(j>=77 && j<=80)  % vol3
                        sek2=p4*(L1*L2*L3^2 - L1*L2^2*L3) - p1*(4*L2*L3^2*L4 - 4*L2^2*L3*L4) + p2*(L1*L3^2*L4 - 2*L1*L2*L3*L4) - p3*(L1*L2^2*L4 - 2*L1*L2*L3*L4);
                    elseif(j>=81 && j<=84)  % vol4, Ingelstrom (2006), Table II
                        sek2=(4*L2*L3^2*L4-4*L2*L3*L4^2)*p1-(L1*L3^2*L4-L1*L3*L4^2)*p2-(2*L1*L2*L3*L4-L1*L2*L4^2)*p3-(L1*L2*L3^2-2*L1*L2*L3*L4)*p4;
                    elseif(j>=85 && j<=90)  % edge5
                        sek2=(4*L1^3*L2-18*L1^2*L2^2+12*L1*L2^3-L2^4)*p1+(L1^4-12*L1^3*L2+18*L1^2*L2^2-4*L1*L2^3)*p2;
                    elseif(j>=91 && j<=102)  % face7
                        sek2=(L2^3*L3-3*L2^2*L3^2+L2*L3^3)*p1+(3*L1*L2^2*L3-6*L1*L2*L3^2+L1*L3^3)*p2+(L1*L2^3-6*L1*L2^2*L3+3*L1*L2*L3^2)*p3;
                    elseif(j>=103 && j<=105)  % vol5
                        sek2=(2*L1*L2-L2^2)*L3*L4*p1+(L1^2-2*L1*L2)*L3*L4*p2+(L1^2*L2-L1*L2^2)*L4*p3+(L1^2*L2-L1*L2^2)*L3*p4;
                    end

                    sum1=sum1+dot(sek1,sek2)*wt(jj)*det1;
                end
                M1(i,j)=sum1;
                M1(j,i)=sum1;
            end
        end

        FF=sigma*M1;

        RR=rot1;

        % blocks that are needed for the right-hand side
        rot1=RR(1:6,1:6);
        rot4=RR(1:6,25:32);
        rot6=RR(25:32,25:32);
        rot22=RR(25:32,37:48);
        rot23=RR(25:32,57:59);
        rot27=RR(37:48,57:59);
        rot28=RR(57:59,57:59);
        rot26=RR(37:48,37:48);

        kler=EL(ii,5:10);

        kler2=EL(ii,16:19);
        al=EL(ii,16:19);
        al(al>0)=al(al>0)+totyuzey;
        kler2(5:8)=al;
        al(al>0)=al(al>0)+totyuzey;
        kler2(9:12)=al;

        % global numbers of the local unknowns, negative on the boundary
        klerv2=zeros(1,105);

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
        ko=kler2;
        ko(ko>0)=ko(ko>0)+totkenar*4+totyuzey*8+totel*4;
        klerv2(61:72)=ko;
        ko=kler2(1:4);
        ko(ko>0)=ko(ko>0)+totkenar*4+totyuzey*11+totel*4;
        klerv2(73:76)=ko;
        ko=[ii ii+totel ii+totel*2 ii+totel*3 ii+totel*4 ii+totel*5 ii+totel*6 ii+totel*7];
        ko(ko>0)=ko(ko>0)+totkenar*4+totyuzey*12+totel*4;
        klerv2(77:84)=ko;

        % additional gradient functions
        ko=kler;
        ko(ko>0)=ko(ko>0)+totkenar*4+totyuzey*12+totel*12;
        klerv2(85:90)=ko;
        al=kler2(1:4);
        for i=1:3
            ko=al;
            ko(ko>0)=ko(ko>0)+totkenar*5+totyuzey*(11+i)+totel*12;
            klerv2(86+4*i+(1:4))=ko;
        end
        klerv2(103:105)=[ii ii+totel ii+totel*2]+totkenar*5+totyuzey*15+totel*12;

        iszerov2=length(find(klerv2<0));

        if(iszerov2==0)
            rr=repmat(klerv2',[1 105]);  % row indices
            cc=rr';  % column indices
            ix1(sayac1+1:sayac1+11025)=rr(:);
            iy1(sayac1+1:sayac1+11025)=cc(:);
            iv1a(sayac1+1:sayac1+11025)=RR(:);
            iv1b(sayac1+1:sayac1+11025)=FF(:);
            sayac1=sayac1+11025;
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

    R1=sparse(ix1,iy1,iv1a,totkenar*5+totyuzey*15+totel*15,totkenar*5+totyuzey*15+totel*15);  % double curl
    M1=sparse(ix1,iy1,iv1b,totkenar*5+totyuzey*15+totel*15,totkenar*5+totyuzey*15+totel*15);

    R1=spmdReduce(@plus,R1,1);
    M1=spmdReduce(@plus,M1,1);

    sag=spmdReduce(@plus,sag,1);
end

R1=R1{1};
M1=M1{1};
sag=sag{1};

end
