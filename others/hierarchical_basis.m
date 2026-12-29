function [duzkenar,rotkenar,kler] = hierarchical_basis(order,XYZ,x0,ii,EL,totkenar,totyuzey)
% Hierarchical basis functions of tetrahedron ii and their curls at the point x0.
% order : 'mixed1','full1','mixed2','full2','mixed3','full3','mixed4' or 'full4'
% XYZ   : 3x4 node coordinates of the element, x0 : 3x1 point
% EL, totkenar, totyuzey : from build_tet_topology_maps
% duzkenar, rotkenar : basis functions and curls, one row per function (x,y,z)
% kler  : global unknown numbers of the rows, 0 on the outer boundary
%
% Deniz Varılsüha, Istanbul Technical University

lis=[1 2;1 3;1 4;2 3;2 4;3 4];              % edge-node list
lis2=[3 2 4;3 1 4;2 1 4;2 1 3];             % face-node list
lis3=[1 2 3 4;2 3 4 1;3 4 1 2;4 1 2 3];     % node orders of the volume functions
don=[1 2 3;2 3 1;3 1 2];                    % cyclic orders of the face nodes

% barycentric coordinates of x0 and their gradients
Mi=inv([1 1 1 1;XYZ]);
duzkose=Mi*[1;x0];
G=Mi(:,2:4);

duzkenar=zeros(105,3);
rotkenar=zeros(105,3);

% edge functions (1-24 and 85-90), only the first group has a curl
for i=1:6
    L1=duzkose(lis(i,1));  p1=G(lis(i,1),:);
    L2=duzkose(lis(i,2));  p2=G(lis(i,2),:);

    duzkenar(i,:)=L1*p2-L2*p1;
    rotkenar(i,:)=2*cross(p1,p2);
    duzkenar(i+6,:)=L1*p2+L2*p1;
    duzkenar(i+12,:)=(2*L1*L2-L2^2)*p1+(L1^2-2*L1*L2)*p2;
    duzkenar(i+18,:)=(3*L1^2*L2-6*L1*L2^2+L2^3)*p1+(L1^3-6*L2*L1^2+3*L1*L2^2)*p2;
    duzkenar(i+84,:)=(4*L1^3*L2-18*L1^2*L2^2+12*L1*L2^3-L2^4)*p1+(L1^4-12*L1^3*L2+18*L1^2*L2^2-4*L1*L2^3)*p2;
end

% face functions (25-56, 61-76 and 91-102)
for i=1:4
    for j=1:3
        nler=lis2(i,don(j,:));
        L1=duzkose(nler(1));  p1=G(nler(1),:);
        L2=duzkose(nler(2));  p2=G(nler(2),:);
        L3=duzkose(nler(3));  p3=G(nler(3),:);
        k=i+4*(j-1);

        if(j<3)
            duzkenar(k+24,:)=2*L2*L3*p1-L1*L2*p3-L1*L3*p2;
            rotkenar(k+24,:)=3*cross(L3*p2+L2*p3,p1);
            duzkenar(k+48,:)=(L2^2*L3-L2*L3^2)*p1+(2*L1*L2*L3-L1*L3^2)*p2+(L1*L2^2-2*L1*L2*L3)*p3;
        else
            duzkenar(k+24,:)=L2*L3*p1+L1*L2*p3+L1*L3*p2;
        end

        duzkenar(k+36,:)=(3*L2^2*L3-3*L2*L3^2)*p1+(L1*L3^2-2*L1*L2*L3)*p2+(2*L1*L2*L3-L1*L2^2)*p3;
        rotkenar(k+36,:)=4*cross((L2^2-2*L2*L3)*p3+(2*L2*L3-L3^2)*p2,p1);

        duzkenar(k+60,:)=4*L2*L3*(L2^2-3*L2*L3+L3^2)*p1-L1*L3*(3*L2^2-6*L2*L3+L3^2)*p2-L1*L2*(L2^2-6*L2*L3+3*L3^2)*p3;
        rotkenar(k+60,:)=5*cross((3*L2^2*L3-6*L2*L3^2+L3^3)*p2+(L2^3-6*L2^2*L3+3*L2*L3^2)*p3,p1);

        duzkenar(k+90,:)=L2*L3*(L2^2-3*L2*L3+L3^2)*p1+L1*L3*(3*L2^2-6*L2*L3+L3^2)*p2+L1*L2*(L2^2-6*L2*L3+3*L3^2)*p3;

        if(j==1)
            duzkenar(k+72,:)=L1*L3*(L1-L3)*(L1-6*L2+L3)*p2-L1*L2*(L1-L2)*(L1+L2-6*L3)*p3-L2*L3*(L2-L3)*(L2-6*L1+L3)*p1;
            rotkenar(k+72,:)=cross((L3^3-6*L1*L3^2-3*L2^2*L3+12*L1*L2*L3)*p2+(6*L1*L2^2-L2^3+3*L2*L3^2-12*L1*L2*L3)*p3,p1) ...
                +cross((3*L1^2*L3-L3^3+6*L2*L3^2-12*L1*L2*L3)*p1+(L1^3-6*L1^2*L2-3*L1*L3^2+12*L1*L2*L3)*p3,p2) ...
                +cross((L2^3-3*L1^2*L2-6*L2^2*L3+12*L1*L2*L3)*p1+(3*L1*L2^2-L1^3+6*L1^2*L3-12*L1*L2*L3)*p2,p3);
        end
    end
end

% volume functions (57-60, 77-84 and 103-105)
for i=1:4
    L1=duzkose(lis3(i,1));  p1=G(lis3(i,1),:);
    L2=duzkose(lis3(i,2));  p2=G(lis3(i,2),:);
    L3=duzkose(lis3(i,3));  p3=G(lis3(i,3),:);
    L4=duzkose(lis3(i,4));  p4=G(lis3(i,4),:);

    if(i<4)
        duzkenar(i+56,:)=3*L2*L3*L4*p1-L1*L3*L4*p2-L1*L2*L4*p3-L1*L2*L3*p4;
        rotkenar(i+56,:)=4*cross(L3*L4*p2+L2*L4*p3+L2*L3*p4,p1);
    else
        duzkenar(i+56,:)=L2*L3*L4*p1+L1*L3*L4*p2+L1*L2*L4*p3+L1*L2*L3*p4;
    end

    duzkenar(i+76,:)=4*L2*L3*L4*(L2-L3)*p1+L1*L3*L4*(L3-2*L2)*p2-L1*L2*L4*(L2-2*L3)*p3+L1*L2*L3*(L3-L2)*p4;
    rotkenar(i+76,:)=5*cross((2*L2*L3*L4-L3^2*L4)*p2+(L2^2*L4-2*L2*L3*L4)*p3+(L2^2*L3-L2*L3^2)*p4,p1);
    duzkenar(i+80,:)=4*L2*L3*L4*(L3-L4)*p1-L1*L3*L4*(L3-L4)*p2-L1*L2*L4*(2*L3-L4)*p3-L1*L2*L3*(L3-2*L4)*p4;
    rotkenar(i+80,:)=5*cross((L3^2*L4-L3*L4^2)*p2+(2*L2*L3*L4-L2*L4^2)*p3+(L2*L3^2-2*L2*L3*L4)*p4,p1);

    if(i<4)
        duzkenar(i+102,:)=L3*L4*(2*L1*L2-L2^2)*p1+L3*L4*(L1^2-2*L1*L2)*p2+L1*L2*L4*(L1-L2)*p3+L1*L2*L3*(L1-L2)*p4;
    end
end

% number of edge, face, volume, face and volume groups used by each order,
% then the edge, face and volume groups that only full4 has
switch order
    case 'mixed1', ng=[1 0 0 0 0 0 0 0];
    case 'full1',  ng=[2 0 0 0 0 0 0 0];
    case 'mixed2', ng=[2 2 0 0 0 0 0 0];
    case 'full2',  ng=[3 3 0 0 0 0 0 0];
    case 'mixed3', ng=[3 6 3 0 0 0 0 0];
    case 'full3',  ng=[4 8 4 0 0 0 0 0];
    case 'mixed4', ng=[4 8 4 4 8 0 0 0];
    case 'full4',  ng=[4 8 4 4 8 1 3 3];
    otherwise, error('unknown order %s',order);
end
sec=[1:6*ng(1), 24+(1:4*ng(2)), 56+(1:ng(3)), 60+(1:4*ng(4)), 76+(1:ng(5)), ...
    84+(1:6*ng(6)), 90+(1:4*ng(7)), 102+(1:ng(8))];
duzkenar=duzkenar(sec,:);
rotkenar=rotkenar(sec,:);

% global numbers: the groups follow each other in the same sequence
totel=size(EL,1);
kenar=EL(ii,5:10);    kenar(kenar<0)=-Inf;
yuzey=EL(ii,16:19);   yuzey(yuzey<0)=-Inf;
kler=[];
son=0;
for i=1:ng(1), kler=[kler kenar+son]; son=son+totkenar; end
for i=1:ng(2), kler=[kler yuzey+son]; son=son+totyuzey; end
for i=1:ng(3), kler=[kler ii+son];    son=son+totel;    end
for i=1:ng(4), kler=[kler yuzey+son]; son=son+totyuzey; end
for i=1:ng(5), kler=[kler ii+son];    son=son+totel;    end
for i=1:ng(6), kler=[kler kenar+son]; son=son+totkenar; end
for i=1:ng(7), kler=[kler yuzey+son]; son=son+totyuzey; end
for i=1:ng(8), kler=[kler ii+son];    son=son+totel;    end
kler(kler<0)=0;

end
