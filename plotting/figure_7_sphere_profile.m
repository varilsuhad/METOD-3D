% Figure 7: apparent resistivity and phase on the profile y = 0 of the sphere model at the
% highest and lowest frequencies, compared with the analytic solution.
% The wRMS values use all receivers and the four impedance components at that frequency.
% Reads results/sphere_mixed1...4.mat, data/sphere_analytic.mat and the receivers from
% meshes/sphere_quartic.mat.
%
% Deniz Varılsüha, Istanbul Technical University

clear;clc;close all;

ad       = {'Linear','Quadratic','Cubic','Quartic'};
isaret   = {'o','x','v','<'};
renk     = [0.85 0.33 0.10; 0 0 0; 0.49 0.18 0.56; 0.47 0.67 0.19];
yaziBoyu = 13;
mu = 4*pi*1e-7;

yol = fileparts(mfilename('fullpath'));
load(fullfile(yol,'..','meshes','sphere_quartic.mat'),'recv');
An = load(fullfile(yol,'..','data','sphere_analytic.mat'));
f  = An.f(:);
kf = [1 length(f)];                         % highest and lowest frequency
ns = size(recv,1);

%% Analytic solution in the mesh axes
% Analytic axes: x north, y east, z down. Mesh axes: x east, y north, z up.
for j=1:ns
    m=find(abs(An.y-recv(j,1))<1 & abs(An.x-recv(j,2))<1);
    Za(1,1,j,:)=-An.Z(:,m,2,2);
    Za(1,2,j,:)=-An.Z(:,m,2,1);
    Za(2,1,j,:)=-An.Z(:,m,1,2);
    Za(2,2,j,:)=-An.Z(:,m,1,1);
end

%% Finite element solutions and their wRMS at the two frequencies
w=0.05*max(abs(Za),[],[1 2]);               % 5 percent of the largest element
for k=1:4
    S=load(fullfile(yol,'..','results',sprintf('sphere_mixed%d.mat',k)));
    Z{k}=S.Z;
    e=abs((S.Z-Za)./w).^2;
    for c=1:2
        wr(k,c)=sqrt(mean(e(:,:,:,kf(c)),'all'));
    end
end

%% Plot
p=find(abs(recv(:,2))<1);                   % receivers on the profile
[x,i]=sort(recv(p,1)/1000);
p=p(i);

baslik = {'\rho_{xy}','\rho_{yx}','\phi_{xy}','\phi_{yx}'};
yad    = {['App. Res. (\Omega' char(183) 'm)'],'Phase (\circ)'};

figure('Position',[100 60 820 1000],'Color','w');
if exist('theme','file'), theme(gcf,'light'); end     % R2025a and later
for r=1:4
    for c=1:2
        ax=subplot(4,2,(r-1)*2+c); hold on;
        ya=deger(Za,r,p,kf(c),f,mu);
        hl=plot(x,ya,'.-','Color',[0 0.45 0.74],'LineWidth',1.5,'MarkerSize',14);
        v=ya;
        for k=1:4
            y=deger(Z{k},r,p,kf(c),f,mu);
            hm(k)=plot(x,y,isaret{k},'Color',renk(k,:),'LineWidth',1.3,'MarkerSize',6);
            v=[v;y];
        end
        title(sprintf('%s (%g Hz)',baslik{r},f(kf(c))));

        yl=[min(v) max(v)]+0.07*(max(v)-min(v))*[-1 1];
        if r==2                             % room for the wRMS values
            yl(2)=yl(1)+1.6*(yl(2)-yl(1));
            yz=sprintf('wRMS:  %s %.3f    %s %.3f\n%s %.3f    %s %.3f', ...
                ad{1},wr(1,c),ad{2},wr(2,c),ad{3},wr(3,c),ad{4},wr(4,c));
            text(0.5,0.96,yz,'Units','normalized','HorizontalAlignment','center', ...
                'VerticalAlignment','top','FontSize',10,'FontWeight','bold');
        end
        ylim(yl); xlim([-2 2]);
        box on; grid on;
        set(ax,'FontSize',yaziBoyu);
        if c==1, ylabel(yad{ceil(r/2)}); end
        if r==4, xlabel('x (km)'); end
        if r==1 && c==1
            lg=legend([hl hm],[{'Analytic'} ad],'Orientation','horizontal','FontSize',12);
        end
    end
end
lg.Position(1:2)=[0.5-lg.Position(3)/2 0.012];      % legend below the panels


function y=deger(Z,r,p,k,f,mu)
% row r of the figure: apparent resistivity xy, yx, phase xy, yx
if mod(r,2)==1, z=squeeze(Z(1,2,p,k)); else, z=squeeze(Z(2,1,p,k)); end
if r<=2
    y=abs(z).^2/(2*pi*f(k)*mu);
else
    y=angle(z)*180/pi;
end
end
