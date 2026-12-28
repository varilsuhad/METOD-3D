% Figure 6: histograms of the minimum dihedral angle of the cells in the four sphere
% meshes (all cells, air included). The smallest angle of each mesh is printed.
% Reads meshes/sphere_linear.mat, _quadratic, _cubic, _quartic.
%
% Deniz Varılsüha, Istanbul Technical University

clear;clc;close all;

yol      = fileparts(mfilename('fullpath'));
dosya    = {'sphere_linear','sphere_quadratic','sphere_cubic','sphere_quartic'};
baslik   = {'Linear','Quadratic','Cubic','Quartic'};
yaziBoyu = 14;

figure('Position',[100 100 900 620],'Color','w');
if exist('theme','file'), theme(gcf,'light'); end     % R2025a and later

for k=1:4

    load(fullfile(yol,'..','meshes',[dosya{k} '.mat']),'node','eleman');
    aci=min_dihedral(node,eleman);
    fprintf('%-9s: %6d cells, smallest dihedral angle %.2f, median %.2f degrees\n', ...
        baslik{k},length(aci),min(aci),median(aci));

    ax=subplot(2,2,k);
    hh=histogram(aci,0:2.5:75,'FaceColor',[0.3 0.3 0.3],'EdgeColor','k','FaceAlpha',1);
    title(baslik{k});
    xlim([0 75]);
    set(ax,'FontSize',yaziBoyu,'XTick',0:10:70);
    if mod(k,2)==1, ylabel('number of cells'); end
    if k>=3, xlabel('minimum dihedral angle (\circ)'); end
    box on;
    ax.YAxis.Exponent=floor(log10(max(hh.Values)));

end


function aci=min_dihedral(node,eleman)
% smallest of the six dihedral angles of every tetrahedron (degree)
yuz=[2 3 4;1 3 4;1 2 4;1 2 3];              % face k is opposite to node k
n=zeros(3,size(eleman,2),4);
for k=1:4
    a=node(:,eleman(yuz(k,1),:));
    b=node(:,eleman(yuz(k,2),:));
    c=node(:,eleman(yuz(k,3),:));
    nk=cross(b-a,c-a);
    d=sum(nk.*(node(:,eleman(k,:))-a));
    nk=-nk.*sign(d);                        % outward normal
    n(:,:,k)=nk./vecnorm(nk);
end
aci=180*ones(1,size(eleman,2));
for i=1:3
    for j=i+1:4
        c=sum(n(:,:,i).*n(:,:,j));
        aci=min(aci,180-acosd(c));          % angle between the faces i and j
    end
end
end
