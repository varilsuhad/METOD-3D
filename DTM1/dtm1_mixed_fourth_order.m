% DTM1, mixed fourth-order basis functions (mixed4)
% Solves the forward problem at the 21 frequencies (10 ... 0.0001 Hz) of the integral
% equation (IE) solution and compares the impedances with it.
% Input : meshes/DTM1_mesh.mat, data/DTM1_IE.mat
% Output: results/DTM1_mixed4.mat
% Deniz Varılsüha, Istanbul Technical University

clear;clc;close all;

solver = 'cudss';        % 'cudss' (GPU) or 'pardiso' (CPU)
gpus   = [0 1 2 3];      % CUDA device numbers, starting from 0; needs 54 GiB: four 24 GB GPUs

yol=fileparts(mfilename('fullpath'));
addpath(fullfile(yol,'..','others'),fullfile(yol,'..','solver'));
mu=4*pi*10^-7;

%% Mesh
load(fullfile(yol,'..','meshes','DTM1_mesh.mat'),'node','eleman','rho','recv');
eleman=sort(eleman,1);
[EL,~,~,totkenar,totyuzey]=build_tet_topology_maps(node,eleman,rho);

%% System matrices, A = R1 + i*w*mu*M1
% the numerical integration of this order takes 10 to 25 minutes
[R1,M1,sag]=fourth_mixed_order_fun(eleman,node,EL);
info.N=size(R1,1);
info.nnzA=nnz(R1+M1);
fprintf('DTM1 mixed fourth: %d elements, DoF = %d, nnz(A) = %d\n',size(eleman,2),info.N,info.nnzA);

%% Solution at each frequency
IE=load(fullfile(yol,'..','data','DTM1_IE.mat'));
f=IE.f;                  % for a short test: f=IE.f([1 11 21]); the file in results/ is overwritten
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

    [Z(:,:,:,k),T(:,:,k),roa(:,:,k),faz(:,:,k)]=station_response('mixed4',node,eleman,EL, ...
        rho,recv,totkenar,totyuzey,x,f(k));
    fprintf('f = %9.4g Hz: factor %.2f s, solve %.2f s, relres %.1e\n',f(k),s.factor,s.solve,max(s.relres));
end
info.nnzL=s.nnzL;
info.memory=s.memory;

%% Comparison with the IE solution (15 receivers, all frequencies, 4 components)
wrms=wrms_impedance(Z,f,recv,IE);

% the first factorization includes the start-up of the solver
fprintf('\nDTM1 mixed fourth, %s\n',solver);
fprintf('DoF %d, nnz(A) %d, nnz(L) %d\n',info.N,info.nnzA,info.nnzL);
fprintf('mean factorization time %.3f s\n',mean(info.factor(2:end)));
fprintf('memory %s GiB\n',mat2str(info.memory,4));
fprintf('wRMS %.4f\n',wrms);

save(fullfile(yol,'..','results','DTM1_mixed4.mat'),'f','Z','T','roa','faz','wrms','info');
