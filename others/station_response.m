function [Z,T,roa,faz] = station_response(order,node,eleman,EL,rho,recv,totkenar,totyuzey,x,f)
% MT responses at the stations for one frequency.
% E and H are evaluated at the centroids of the ground-surface triangles that touch the
% station node, with the basis functions of the ground cell below each triangle, and are
% averaged with the triangle areas.
% order : 'mixed1'...'mixed4' or 'full1'...'full4'
% node (3xNn), eleman (4xNe, sorted), EL, totkenar, totyuzey : as in the assembly
% rho   : resistivity of the cells (air > 1e6), recv(:,1:3) : station coordinates
% x     : solution for the two polarizations (Nx2), f : frequency (Hz)
% Z (2x2xns), T (2xns), roa and faz (ns x 4, order xx xy yx yy, faz in degrees)
%
% Mesh axes are x east, y north, z up. H = curl(E)/(i*w*mu) is used, which has the opposite sign
% of H for exp(+iwt), and T is positive for a downward Hz. With the usual axes (x north, y east,
% z down) the impedance is -[Z(2,2) Z(2,1); Z(1,2) Z(1,1)] and the tipper is [T(2) T(1)].
%
% Deniz Varılsüha, Istanbul Technical University

mu=4*pi*10^-7;
w=2*pi*f;

ns=size(recv,1);
Z=complex(zeros(2,2,ns));
T=complex(zeros(2,ns));
roa=zeros(ns,4);
faz=zeros(ns,4);

for jj=1:ns

    % mesh node of the station, ground and air cells around it
    [~,nd]=min(sum((node-recv(jj,1:3)').^2,1));
    hucre=find(any(eleman==nd,1));
    yer=hucre(rho(hucre)<=1e6);
    hava=hucre(rho(hucre)>1e6);

    E=zeros(3,2);
    H=zeros(3,2);
    topalan=0;

    for ii=yer
        for kk=hava

            % a ground and an air cell with three common nodes share a surface triangle
            ucgen=eleman(ismember(eleman(:,ii),eleman(:,kk)),ii);
            if(length(ucgen)<3)
                continue;
            end

            P=node(:,ucgen);
            x0=mean(P,2);
            alan=norm(cross(P(:,2)-P(:,1),P(:,3)-P(:,1)))/2;

            XYZ=node(:,eleman(:,ii));
            [duzkenar,rotkenar,kler]=hierarchical_basis(order,XYZ,x0,ii,EL,totkenar,totyuzey);

            % boundary unknowns (kler=0) are not in x, stations are far from the boundary
            ic=kler>0;
            e=x(kler(ic),:);

            E=E+alan*(duzkenar(ic,:).'*e);
            H=H+alan*(rotkenar(ic,:).'*e)/(sqrt(-1)*w*mu);
            topalan=topalan+alan;
        end
    end

    if(topalan==0)
        error('station %d is not on the ground surface',jj);
    end
    E=E/topalan;
    H=H/topalan;

    % rows are the two polarizations: [ex ey hz] = [hx hy]*[Z.' -T]
    Zt=[H(1,1) H(2,1);H(1,2) H(2,2)]\[E(1,1) E(2,1) H(3,1);E(1,2) E(2,2) H(3,2)];
    Z(:,:,jj)=Zt(1:2,1:2).';
    T(:,jj)=-Zt(:,3);

    Zler=[Z(1,1,jj) Z(1,2,jj) Z(2,1,jj) Z(2,2,jj)];
    roa(jj,:)=abs(Zler).^2/(mu*w);
    faz(jj,:)=angle(Zler)/pi*180;

end

end
