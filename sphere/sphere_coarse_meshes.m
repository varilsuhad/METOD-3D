% Sphere model on coarser meshes, first- against second-order basis functions
% Both orders are run on the quadratic, cubic and quartic meshes of the sphere model
% (147874, 50779 and 23044 elements) and compared with the analytic solution.
% Input : meshes/sphere_*.mat, data/sphere_analytic.mat
% Output: results/sphere_coarse_meshes.mat, one row for each run
% Deniz Varılsüha, Istanbul Technical University

clear;clc;close all;

solver = 'cudss';        % 'cudss' (GPU) or 'pardiso' (CPU)
gpus   = 0;              % CUDA device numbers, starting from 0; at most 15 GiB on one GPU

yol=fileparts(mfilename('fullpath'));
addpath(fullfile(yol,'..','others'),fullfile(yol,'..','solver'));
mu=4*pi*10^-7;

aglar={'sphere_quadratic','sphere_cubic','sphere_quartic'};
An=load(fullfile(yol,'..','data','sphere_analytic.mat'));
f=An.f;
nf=length(f);

n=0;
for i=1:length(aglar)

    load(fullfile(yol,'..','meshes',[aglar{i} '.mat']),'node','eleman','rho','recv');
    eleman=sort(eleman,1);
    [EL,~,~,totkenar,totyuzey]=build_tet_topology_maps(node,eleman,rho);

    for p=1:2

        if p==1
            [R1,M1,sag]=first_mixed_order_fun(eleman,node,EL);
        else
            [R1,M1,sag]=second_mixed_order_fun(eleman,node,EL);
        end

        Z=complex(zeros(2,2,size(recv,1),nf));
        sure=zeros(nf,1);
        for k=1:nf
            w=2*pi*f(k);
            A=R1+1i*w*mu*M1;
            [x,s]=solve_system(A,sag,solver,gpus);
            sure(k)=s.factor;
            Z(:,:,:,k)=station_response(sprintf('mixed%d',p),node,eleman,EL,rho,recv, ...
                totkenar,totyuzey,x,f(k));
        end

        n=n+1;
        mesh{n,1}=aglar{i};
        order{n,1}=sprintf('mixed%d',p);
        cells(n,1)=size(eleman,2);
        dof(n,1)=size(R1,1);
        [wrms(n,1),~,roahata,fazhata]=wrms_impedance(Z,f,recv,An);
        roa_err(n,1)=max(abs(roahata(:)));       % largest rho_a error (percent)
        faz_err(n,1)=max(abs(fazhata(:)));       % largest phase error (degree)
        factor(n,1)=mean(sure(2:end));           % s, without the first one
        memory(n,1)=sum(s.memory);               % GiB
        fprintf('%s, order %d: DoF %d, factor %.2f s, wRMS %.4f\n',aglar{i},p,dof(n),factor(n),wrms(n));
    end
end

disp(table(mesh,order,cells,dof,wrms,roa_err,faz_err,factor,memory));
save(fullfile(yol,'..','results','sphere_coarse_meshes.mat'),'mesh','order','cells','dof', ...
    'wrms','roa_err','faz_err','factor','memory');
