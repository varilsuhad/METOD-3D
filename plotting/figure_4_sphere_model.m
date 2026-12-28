% Figure 4: sphere model, 0.1 Ohm.m sphere (radius 500 m, center at 1000 m depth)
% in a 1000 Ohm.m half-space.
% Top: surface with the receivers and the profile. Middle: vertical section at y = 0.
% Bottom: horizontal section through the center of the sphere.
% Reads the receivers from meshes/sphere_quartic.mat (same in the four meshes).
%
% Deniz Varılsüha, Istanbul Technical University

clear;clc;close all;

yaziBoyu = 18;
r  = 0.5;               % radius (km)
zc = -1.0;              % z of the center (km)
L  = 2.5;               % plotted region, -L...L (km)

yol = fileparts(mfilename('fullpath'));
load(fullfile(yol,'..','meshes','sphere_quartic.mat'),'recv');
ix=recv(:,1)/1000;
iy=recv(:,2)/1000;
p=abs(iy)<1e-6;                         % receivers on the profile y = 0

th=linspace(0,2*pi,361);
ohm=[' ' char(937) char(183) 'm'];

figure('Position',[100 40 540 1290],'Color','w');
if exist('theme','file'), theme(gcf,'light'); end     % R2025a and later

%% Surface view
ax1=axes('Position',[0.10 0.745 0.83 0.215]);
[X,Y]=meshgrid([-L L],[-L L]);
surf(X,Y,0*X,'FaceColor',[0.05 0.45 0.30],'EdgeColor','none');
hold on;
plot3(ix,iy,0*ix+0.02,'kv','MarkerFaceColor','k','MarkerSize',5);
plot3([-L L],[0 0],[0.03 0.03],'w--','LineWidth',2);
view(-35,35);
xlim([-L L]); ylim([-L L]); zlim([0 0.1]);
set(ax1,'DataAspectRatio',[1 1 0.25],'FontSize',yaziBoyu,'ZColor','none','Color','none');
set(ax1,'XTick',-2:2:2,'YTick',-2:2);
xlabel('x (km)'); ylabel('y (km)');
title('Surface view');
grid off; box off;

%% Vertical section, y = 0 km
ax2=axes('Position',[0.145 0.485 0.822 0.193]);
patch([-L L L -L],[0 0 -L -L],'g','EdgeColor','none');
hold on;
patch(r*cos(th),zc+r*sin(th),'r','EdgeColor','k');
plot(ix(p),0*ix(p)+0.06,'kv','MarkerFaceColor','k','MarkerSize',5);
text(0,zc,['0.1' ohm],'FontSize',12,'FontWeight','bold','Color','w','HorizontalAlignment','center');
text(-2.2,-2.1,['1000' ohm],'FontSize',yaziBoyu);
set(ax2,'FontSize',yaziBoyu,'Layer','top','XTick',-2:2,'YTick',-2:0);
axis equal; xlim([-L L]); ylim([-L 0.3]);
ylabel('z (km)');
title('Cross-section at y = 0 km');
box on;

%% Horizontal section through the center
ax3=axes('Position',[0.145 0.058 0.822 0.344]);
patch([-L L L -L],[-L -L L L],'g','EdgeColor','none');
hold on;
patch(r*cos(th),r*sin(th),'r','EdgeColor','k');
plot(ix,iy,'kv','MarkerFaceColor','k','MarkerSize',5);
text(-2.2,2.1,['1000' ohm],'FontSize',yaziBoyu);
set(ax3,'FontSize',yaziBoyu,'Layer','top','XTick',-2:2,'YTick',-2:2);
axis equal; xlim([-L L]); ylim([-L L]);
xlabel('x (km)'); ylabel('y (km)');
title(sprintf('Cross-section at z = %g km',zc));
box on;
