% Sphere model, mixed second-order basis functions (mixed2)
% A sphere of 0.1 Ohm.m (radius 500 m, center at 1000 m depth) in a half-space of 1000 Ohm.m.
% The four meshes of this model have about the same number of unknowns, one for each order.
% Solves the forward problem at 18 frequencies (1000 ... 0.01 Hz) and compares the
% impedances at 29 receivers with the analytic solution.
% Input : meshes/sphere_quadratic.mat, data/sphere_analytic.mat
% Output: results/sphere_mixed2.mat
% Deniz Varılsüha, Istanbul Technical University

clear;clc;close all;

solver = 'cudss';        % 'cudss' (GPU) or 'pardiso' (CPU)
gpus   = 0;              % CUDA device numbers, starting from 0; 15 GiB on one GPU

yol=fileparts(mfilename('fullpath'));
addpath(fullfile(yol,'..','others'),fullfile(yol,'..','solver'));
mu=4*pi*10^-7;

%% Mesh
load(fullfile(yol,'..','meshes','sphere_quadratic.mat'),'node','eleman','rho','recv');
eleman=sort(eleman,1);
[EL,~,~,totkenar,totyuzey]=build_tet_topology_maps(node,eleman,rho);

%% System matrices, A = R1 + i*w*mu*M1
[R1,M1,sag]=second_mixed_order_fun(eleman,node,EL);
info.N=size(R1,1);
info.nnzA=nnz(R1+M1);
fprintf('Sphere mixed second: %d elements, DoF = %d, nnz(A) = %d\n',size(eleman,2),info.N,info.nnzA);

%% Solution at each frequency
An=load(fullfile(yol,'..','data','sphere_analytic.mat'));
f=An.f;                  % for a short test: f=An.f([1 9 18]); the file in results/ is overwritten
nf=length(f);
ns=size(recv,1);
Z=complex(zeros(2,2,ns,nf));
T=complex(zeros(2,ns,nf));
roa=zeros(ns,4,nf);
faz=zeros(ns,4,nf);

for k=1:nf
    w=2*pi*f(k);
    A=R1+1i*w*mu*M1;
    [x,s]=solve_system(A,sag,solver,gpus);

    info.factor(k,1)=s.factor;
    info.solve(k,1)=s.solve;
    info.relres(k,:)=s.relres;

    [Z(:,:,:,k),T(:,:,k),roa(:,:,k),faz(:,:,k)]=station_response('mixed2',node,eleman,EL, ...
        rho,recv,totkenar,totyuzey,x,f(k));
    fprintf('f = %9.4g Hz: factor %.2f s, solve %.2f s, relres %.1e\n',f(k),s.factor,s.solve,max(s.relres));
end
info.nnzL=s.nnzL;
info.memory=s.memory;

%% Comparison with the analytic solution (all receivers, frequencies and 4 components)
[wrms,wrmsf,roahata,fazhata]=wrms_impedance(Z,f,recv,An);
fprintf('\n    f (Hz)    wRMS   max rho_a error (%%)  max phase error (deg)\n');
for k=1:nf
    fprintf('%10.4g  %6.4f  %15.2f  %18.3f\n',f(k),wrmsf(k), ...
        max(abs(roahata(k,:,:)),[],'all'),max(abs(fazhata(k,:,:)),[],'all'));
end

% the first factorization includes the start-up of the solver
fprintf('\nSphere mixed second, %s\n',solver);
fprintf('DoF %d, nnz(A) %d, nnz(L) %d\n',info.N,info.nnzA,info.nnzL);
fprintf('mean factorization time %.3f s\n',mean(info.factor(2:end)));
fprintf('memory %s GiB\n',mat2str(info.memory,4));
fprintf('wRMS %.4f\n',wrms);

save(fullfile(yol,'..','results','sphere_mixed2.mat'),'f','Z','T','roa','faz','wrms','info');
