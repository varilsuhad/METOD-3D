% Figure 3: DTM1 responses of the mixed first- to fourth-order bases on the same mesh.
% Rows 1 and 3: apparent resistivity and phase at the receiver x = -7.5 km.
% Rows 2 and 4: difference from the integral equation (IE) solution, median over
% 14 receivers of the profile (the center receiver is not included).
% Reads results/DTM1_mixed1...4.mat, data/DTM1_IE.mat and meshes/DTM1_mesh.mat.
%
% Deniz Varılsüha, Istanbul Technical University

clear;clc;close all;

xist     = -7500;                 % receiver of the curves (m)
ad       = {'1st mixed','2nd mixed','3rd mixed','4th mixed'};
isaret   = {'o','x','v','<'};
renk     = [0.85 0.33 0.10; 0 0 0; 0.49 0.18 0.56; 0.47 0.67 0.19];
yaziBoyu = 13;
mu = 4*pi*1e-7;

yol = fileparts(mfilename('fullpath'));
load(fullfile(yol,'..','meshes','DTM1_mesh.mat'),'recv');
IE = load(fullfile(yol,'..','data','DTM1_IE.mat'));
for d=1:4
    S = load(fullfile(yol,'..','results',sprintf('DTM1_mixed%d.mat',d)));
    Zs{d} = S.Z;
end
f  = S.f(:);
nf = length(f);

%% Receivers that exist in the IE solution, component order xx xy yx yy
% IE axes: x north, y east, z down. Mesh axes: x east, y north, z up.
n=0;
for j=1:size(recv,1)
    m=find(abs(IE.y-recv(j,1))<1 & abs(IE.x-recv(j,2))<1);
    if isempty(m) || abs(recv(j,1))<1, continue; end
    n=n+1;
    x(n)=recv(j,1);
    Z0(:,:,n)=[IE.Z(:,m,1,1) IE.Z(:,m,1,2) IE.Z(:,m,2,1) IE.Z(:,m,2,2)];
    for d=1:4
        Z=squeeze(Zs{d}(:,:,j,:));
        Z1(:,:,n,d)=-[squeeze(Z(2,2,:)) squeeze(Z(2,1,:)) squeeze(Z(1,2,:)) squeeze(Z(1,1,:))];
    end
end
[~,st]=min(abs(x-xist));

%% Apparent resistivity and phase at one receiver
roa0=abs(Z0(:,:,st)).^2./(2*pi*f*mu);
roa1=squeeze(abs(Z1(:,:,st,:)).^2./(2*pi*f*mu));

% the IE phase is unwrapped starting from the lowest frequency
faz0=flipud(unwrap(flipud(angle(Z0(:,:,st)))))*180/pi;
faz0(:,3)=mod(faz0(:,3),360)-360;                       % yx in the third quadrant
if faz0(end,4)<0, faz0(:,4)=faz0(:,4)+360; end
for c=[1 4]                                             % xx and yy decrease with frequency
    for i=nf-1:-1:1
        while faz0(i,c)>faz0(i+1,c)+1, faz0(1:i,c)=faz0(1:i,c)-360; end
    end
end
faz1=faz0+squeeze(angle(Z1(:,:,st,:)./Z0(:,:,st)))*180/pi;

%% Errors, median over the receivers
hroa=squeeze(median(100*abs(abs(Z1).^2./abs(Z0).^2-1),3));      % percent
hfaz=squeeze(median(abs(angle(Z1./Z0))*180/pi,3));              % degree

%% Plot
bil = {'xx','xy','yx','yy'};
sut = [1 4 2 3];                                        % columns: xx yy xy yx
yl  = {[1e-12 1], [1e-12 1], [55 115],  [90 130]; ...
       [1 100],   [1 100],   [1e-3 10], [1e-3 10]; ...
       [-360 90], [-270 270],[44 53],   [-139 -133]; ...
       [1e-2 30], [1e-2 30], [1e-4 10], [1e-4 10]};
yt  = {10.^(-12:4:0), 10.^(-12:4:0), 60:20:100,    90:10:130; ...
       10.^(0:2),     10.^(0:2),     10.^(-3:1),   10.^(-3:1); ...
       -360:90:90,    -270:90:270,   44:2:52,      -138:2:-134; ...
       10.^(-2:1),    10.^(-2:1),    10.^(-4:1),   10.^(-4:1)};
yad = {['App. Res. (\Omega' char(183) 'm)'],'Error (%)','Phase (\circ)','Error (\circ)'};
bas = {'\\rho_{%s}','\\rho_{%s}','\\phi_{%s}','\\phi_{%s}'};
egri = {roa1,hroa,faz1,hfaz};

figure('Position',[40 40 1000 960],'Color','w');
if exist('theme','file'), theme(gcf,'light'); end     % R2025a and later
for r=1:4
    for q=1:4
        c=sut(q);
        ax=subplot(4,4,(r-1)*4+q); hold on;
        cz='-';
        if r==1 || r==3
            if r==1, y0=roa0(:,c); else, y0=faz0(:,c); end
            hl=plot(f,y0,'.-','Color',[0 0.45 0.74],'LineWidth',1.5,'MarkerSize',14);
            cz='';
        end
        for d=1:4
            hm(d)=plot(f,egri{r}(:,c,d),[cz isaret{d}],'Color',renk(d,:),'LineWidth',1.3,'MarkerSize',6);
        end
        set(ax,'XScale','log','FontSize',yaziBoyu); box on; grid on;
        if r==2 || r==4 || (r==1 && q<3), set(ax,'YScale','log'); end
        xlim([10^-4.1 10^1.1]); xticks(10.^(-4:2:0)); xtickangle(0);
        ylim(yl{r,q}); yticks(yt{r,q});
        title(sprintf(bas{r},bil{c}));
        if q==1, ylabel(yad{r}); end
        if r==4, xlabel('Frequency (Hz)'); end
        if r==1 && q==1
            lg=legend([hl hm],[{'IE'} ad],'Orientation','horizontal','FontSize',12);
        end
    end
end
lg.Position(1:2)=[0.5-lg.Position(3)/2 0.012];          % legend below the panels
