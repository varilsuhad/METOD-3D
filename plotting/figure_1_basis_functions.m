% Figure 1: edge- and face-based basis functions on a tetrahedron.
% Left: mixed first order (6 edge functions).
% Right: mixed second order (12 edge and 8 face functions).
% The drawing is made in 2D with hand-placed coordinates (y axis downwards).
%
% Deniz Varılsüha, Istanbul Technical University

clear;clc;close all;

yazi    = 28;                       % font size
mavi    = [0 0 1];
kirmizi = [1 0 0];
siyah   = [0 0 0];

figure('Position',[60 60 1290 820],'Color','w');
if exist('theme','file'), theme(gcf,'light'); end     % R2025a and later
axes('Position',[0 0 1 1]);
hold on; axis ij; axis off;
xlim([-32 1987]); ylim([-16 1270]);
set(gca,'DataAspectRatio',[1 1 1]);

kenar = [1 2;1 3;1 4;2 3;2 4;3 4];      % nodes of the edges

%% Left: mixed first order
S = [364 597; 50 879; 798 802; 364 80];                       % nodes n1...n4
tetra(S,kenar);
yer = [264 788; 543 762; 420 355; 431 906; 152 456; 527 483]; % labels N1...N6
for k=1:6
    p=S(kenar(k,1),:); q=S(kenar(k,2),:);
    ok(p+0.36*(q-p),p+0.62*(q-p),mavi);
    etiket(yer(k,:),sprintf('N_{%d}',k),mavi,yazi);
end
yer = [315 553; 16 949; 836 752; 312 54];
for k=1:4
    etiket(yer(k,:),sprintf('n_{%d}',k),siyah,yazi);
end

%% Right: mixed second order
D = [1270 630; 850 1045; 1920 770; 1270 80];
tetra(D,kenar);
yer = [1175 828; 1376 722; 1326 421; 1182 1033; 909 756; 1776 516; ...   % N1...N6
       1094 905; 1724 667; 1326 266; 1565 938; 1044 410; 1559 272];      % N7...N12
for k=1:6
    p=D(kenar(k,1),:); q=D(kenar(k,2),:);
    ok(p+0.18*(q-p),p+0.38*(q-p),mavi);
    ok(p+0.55*(q-p),p+0.75*(q-p),mavi);
    etiket(yer(k,:),sprintf('N_{%d}',k),mavi,yazi);
    etiket(yer(k+6,:),sprintf('N_{%d}',k+6),mavi,yazi);
end
yer = [1298 706; 816 1115; 1946 714; 1218 54];
for k=1:4
    etiket(yer(k,:),sprintf('n_{%d}',k),siyah,yazi);
end

% face functions: two arrows per face, parallel to two edges of that face
bas = [1351 622; 1507 520; 1229 560; 1395 778];               % starting points
yon = [2 3 118; 1 3 118; 1 2 84; 1 3 118; ...                 % N13...N16: from node, to node, length
       2 4 118; 1 4 108; 1 4 108; 1 2 84];                    % N17...N20
yer = [1536 613; 1639 609; 1105 642; 1581 784; ...
       1418 459; 1431 369; 1165 517; 1270 861];
for k=1:8
    a=bas(mod(k-1,4)+1,:);
    v=D(yon(k,2),:)-D(yon(k,1),:);
    ok(a,a+yon(k,3)*v/norm(v),kirmizi);
    etiket(yer(k,:),sprintf('N_{%d}',k+12),kirmizi,yazi);
end

%% Coordinate axes
o=[95 330];
ok(o,o+[0 -95],siyah);  etiket([95 192],'z',siyah,yazi);
ok(o,o+[78 28],siyah);  etiket([206 327],'y',siyah,yazi);
ok(o,o+[-66 52],siyah); etiket([-3 420],'x',siyah,yazi);

%% Legend
plot([265 365],[1216 1216],'-','Color',mavi,'LineWidth',4);
text(383,1216,'edge-based functions','FontSize',yazi,'Color',siyah);
plot([1033 1133],[1216 1216],'-','Color',kirmizi,'LineWidth',4);
text(1151,1216,'face-based functions','FontSize',yazi,'Color',siyah);


function tetra(P,kenar)
for k=1:6
    plot(P(kenar(k,:),1),P(kenar(k,:),2),'k-','LineWidth',2.5);
end
plot(P(:,1),P(:,2),'ko','MarkerFaceColor','k','MarkerSize',11);
end

function ok(p,q,renk)
% arrow from p to q
u=(q-p)/norm(q-p); n=[-u(2) u(1)];
L=34; g=10;
plot([p(1) q(1)-0.8*L*u(1)],[p(2) q(2)-0.8*L*u(2)],'-','Color',renk,'LineWidth',4);
V=[q; q-L*u+g*n; q-0.75*L*u; q-L*u-g*n];
patch(V(:,1),V(:,2),renk,'EdgeColor',renk);
end

function etiket(p,ad,renk,yazi)
text(p(1),p(2),ad,'Color',renk,'FontSize',yazi,'FontWeight','bold','HorizontalAlignment','center');
end
