% Compiles LUcuDSS (GPU, needs CUDA and cuDSS) and pardiso_LDL (CPU, needs Intel oneMKL)
% A solver is skipped when its library is not found. Change the paths below if necessary.
% The paths are for Windows, on Linux the library folders have other names.
% The MEX files in this folder were built with MATLAB R2026b, CUDA 13.5, cuDSS 1.0 and oneMKL 2026.
% Build them again if you use another MATLAB release.
% A C++ compiler supported by MATLAB is needed (mex -setup C++).
% Deniz Varılsüha, Istanbul Technical University

cuda  = 'C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v13.5';
cudss = 'C:\Program Files\NVIDIA cuDSS\v1.0';
mkl   = 'C:\Program Files (x86)\Intel\oneAPI\mkl\latest';

clear LUcuDSS pardiso_LDL
folder = fileparts(mfilename('fullpath'));

if isfolder(cuda) && isfolder(cudss)
    mexcuda('-R2018a',fullfile(folder,'LUcuDSS.cu'),'-outdir',folder, ...
        ['-I' fullfile(cuda,'include')],['-I' fullfile(cudss,'include')], ...
        ['-L' fullfile(cuda,'lib','x64')],['-L' fullfile(cudss,'lib','13')],'-lcudss');
else
    disp('CUDA or cuDSS not found, LUcuDSS is not compiled');
end

if isfolder(mkl)
    mex('-R2018a',fullfile(folder,'pardiso_LDL.c'),'-outdir',folder, ...
        ['-I' fullfile(mkl,'include')],['-L' fullfile(mkl,'lib')],'-lmkl_rt');
else
    disp('oneMKL not found, pardiso_LDL is not compiled');
end
