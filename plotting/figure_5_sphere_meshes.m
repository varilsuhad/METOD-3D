% Figure 5: vertical sections (y = 0) of the four sphere meshes. The meshes give about
% the same number of unknowns when used with the mixed first- to fourth-order bases.
% Reads meshes/sphere_linear.mat, _quadratic, _cubic, _quartic (z up, in metres).
% Needs the iso2mesh toolbox (qmeshcut) on the MATLAB path.
%
% Deniz Varılsüha, Istanbul Technical University

clear;clc;close all;

yol = fileparts(mfilename('fullpath'));
assert(exist('qmeshcut','file')==2,'Add iso2mesh to the MATLAB path first: https://github.com/fangq/iso2mesh');

dosya    = {'sphere_linear','sphere_quadratic','sphere_cubic','sphere_quartic'};
ad       = {'Linear','Quadratic','Cubic','Quartic'};
yaziBoyu = 13;
kalinlik = 0.25;                % width of the cell edges

cmap=hsv;
cmap(180:end,:)=[];

plane = [0    0  0;
         1e3  0  0;    % just two arbitrary points spanning x and z
         0    0  1e3];

figure('Position',[100 100 1100 520],'Color','w');
if exist('theme','file'), theme(gcf,'light'); end     % R2025a and later
tl=tiledlayout(2,2);
tl.TileSpacing='tight'; tl.Padding='compact';

for k=1:4

    load(fullfile(yol,'..','meshes',[dosya{k} '.mat']));    % node, eleman, rho, recv
    hava=rho==1e8;

    % section of the ground and of the air
    v=log10(rho); v(hava)=NaN;
    [cutpos,cutvalue,facedata]=qmeshcut(eleman',node',v,plane);
    [facedata,cutvalue]=kirp(cutpos,facedata,cutvalue);

    v=double(hava); v(~hava)=NaN;
    [cutposH,cutvalueH,facedataH]=qmeshcut(eleman',node',v,plane);
    facedataH=kirp(cutposH,facedataH,cutvalueH);

    yer=cutvalue>0;             % half-space
    kure=cutvalue<0;            % sphere, log10(0.1)

    ax=nexttile(tl);
    patch('Faces',facedataH,'Vertices',cutposH/1000,'FaceColor','none', ...
        'EdgeColor',[0.6 0.6 0.6],'LineWidth',kalinlik,'FaceLighting','none');
    hold on;
    lH=patch('Faces',facedata(yer,:),'Vertices',cutpos/1000,'FaceVertexCData',cutvalue(yer), ...
        'FaceColor','flat','EdgeColor','k','LineWidth',kalinlik);

    view(30,0);
    set(ax,'YDir','reverse','FontSize',yaziBoyu);
    colormap(ax,cmap); caxis([-1 7]);
    title(sprintf('%s order, %d,%03d tetrahedra',ad{k},floor(size(eleman,2)/1000),mod(size(eleman,2),1000)));

    camlight headlight;
    lighting gouraud;
    set(lH,'AmbientStrength',0.7,'DiffuseStrength',0.45);

    % the sphere is a separate patch to keep its red bright
    patch('Faces',facedata(kure,:),'Vertices',cutpos/1000,'FaceColor','r','EdgeColor','k', ...
        'LineWidth',kalinlik,'FaceLighting','gouraud','EdgeLighting','none', ...
        'AmbientStrength',0.8,'DiffuseStrength',0.2,'BackFaceLighting','lit');

    view(0,0);
    set(ax,'XLim',[-2.5 2.5],'ZLim',[-2 0.5]);
    h=get(ax,'DataAspectRatio');
    set(ax,'DataAspectRatio',[h(3) 1 h(3)]);

    if k<=2, xticks(ax,[]); else, xlabel('x (km)'); end
    if mod(k,2)==0, zticks(ax,[]); else, zlabel('z (km)'); end

end


function [facedata,cutvalue]=kirp(cutpos,facedata,cutvalue)
% drops the polygons without a value and those far outside the plotted region
dis=find(abs(cutpos(:,1))>32500 | cutpos(:,3)<-32000 | cutpos(:,3)>30500);
jj=any(ismember(facedata,dis),2) | isnan(cutvalue);
facedata(jj,:)=[];
cutvalue(jj)=[];
end
