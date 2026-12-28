% Figure 2: Dublin Test Model 1 (DTM1).
% Top: surface triangles, receivers and the profile. Bottom: cross-section at y = 0.
% Reads meshes/DTM1_mesh.mat (x east, y north, z up, in metres).
% Needs the iso2mesh toolbox (qmeshcut) on the MATLAB path.
%
% Deniz Varılsüha, Istanbul Technical University

clear;clc;close all;

yol = fileparts(mfilename('fullpath'));
assert(exist('qmeshcut','file')==2,'Add iso2mesh to the MATLAB path first: https://github.com/fangq/iso2mesh');

yaziBoyu = 18;          % font size
sekilEni = 700;         % figure width (pixels), the height is computed below

load(fullfile(yol,'..','meshes','DTM1_mesh.mat'));      % node, eleman, rho, recv

figure('Color','w');
if exist('theme','file'), theme(gcf,'light'); end     % R2025a and later

%% Cross-section at y = 0
y0=0;
plane = [0    y0  0;
         1e3  y0  0;    % just two arbitrary points spanning x and z
         0    y0  1e3];

logrho = log10(rho);
logrho(logrho==8)=NaN;      % air is not coloured

[cutpos, cutvalue, facedata] = qmeshcut(eleman', node', logrho, plane);

% remove the polygons outside the plotted region
xmin=-50000; xmax=50000;
zmin=-70000; zmax=10000;
dis=find(cutpos(:,1)<xmin | cutpos(:,1)>xmax | cutpos(:,3)<zmin | cutpos(:,3)>zmax);
jj=any(ismember(facedata,dis),2);
facedata(jj,:)=[];
cutvalue(jj)=[];

% the 1 Ohm.m block only touches the plane y = 0, its polygons are set by hand
ii1=find(cutpos(:,1)<22500 & cutpos(:,1)>2500);
ii2=find(cutpos(:,3)>-25000 & cutpos(:,3)<-20000);
jj=any(ismember(facedata,ii1),2) & any(ismember(facedata,ii2),2);
cutvalue(jj)=log10(1);

ax1=subplot(2,1,2);
patch('Faces',facedata,'Vertices',cutpos/1000,'FaceVertexCData',cutvalue,'FaceColor','flat');

view(30,0);
xlabel('x (km)'); zlabel('z (km)');
set(gca,'YDir','reverse');
t=colorbar('southoutside'); caxis([0 4]);
xlabel(t,['log_{10}(\rho [\Omega' char(183) 'm])']);
title(sprintf('Cross-section at y = %.0f km',y0));

cmap=hsv;
cmap(180:end,:)=[];
colormap(ax1,cmap);
camlight headlight;
lighting gouraud;
view(0,0);

set(ax1,'XLim',[-42 42],'ZLim',[-55 5]);
h=get(ax1,'DataAspectRatio');
set(ax1,'DataAspectRatio',[h(3) 1 h(3)]);

%% Surface view
yuzeynode=find(node(3,:)==0 & abs(node(1,:))<50000 & abs(node(2,:))<50000);

% elements that have a face on the surface
els=find(sum(ismember(eleman,yuzeynode))==3);
T=zeros(length(els),3);
for i=1:length(els)
    nds=eleman(:,els(i));
    T(i,:)=nds(ismember(nds,yuzeynode));
end

ax2=subplot(2,1,1);
trisurf(T,node(1,:)/1000,node(2,:)/1000,node(3,:)/1000,'EdgeColor','k'); axis equal;
xlabel('x (km)'); ylabel('y (km)');
colormap(ax2,summer);
hold on;
plot3(recv(:,1)/1000,recv(:,2)/1000,recv(:,3)/1000+0.5,'vr','MarkerFaceColor','r');
plot3([-45 45],[0 0],[0.1 0.1],'w--','LineWidth',2);
set(ax2,'XLim',[-43 43],'YLim',[-33 33]);
view(-24,30.2);
grid off;
title('Surface view');

%% Font sizes and layout
set([ax1 ax2 t],'FontSize',yaziBoyu);
set([ax1.XLabel ax1.ZLabel ax2.XLabel ax2.YLabel t.Label ax1.Title ax2.Title],'FontSize',yaziBoyu);
set([ax1 ax2],'XTick',-40:20:40);
set(ax2,'YTick',-20:20:20,'ZTick',[]);
set(t,'Ticks',0:4);

f=yaziBoyu*get(groot,'ScreenPixelsPerInch')/72;     % font height in pixels
sol=4.0*f;                                          % left margin of the section
en=sekilEni-sol-1.3*f;
cubukAlt=3.4*f;                                     % bottom of the colorbar
altAlt=cubukAlt+4.3*f;                              % bottom of the section
altBoy=en*diff(ax1.ZLim)/diff(ax1.XLim);
ustAlt=altAlt+altBoy+4.8*f;                         % bottom of the surface view
ustEn=sekilEni-4.2*f;
ustBoy=0.47*ustEn;
sekilBoy=ustAlt+ustBoy+2.2*f;

ekran=get(groot,'ScreenSize');
set(gcf,'Position',[60 max(40,ekran(4)-sekilBoy-90) sekilEni sekilBoy]);
set([ax1 ax2],'Units','pixels');
set(ax1,'Position',[sol altAlt en altBoy]);
set(ax2,'Position',[2.6*f ustAlt ustEn ustBoy]);
set([ax1 ax2],'Units','normalized'); drawnow;
set(t,'Position',[sol/sekilEni cubukAlt/sekilBoy en/sekilEni 0.9*f/sekilBoy]);
