function [x,info] = solve_system(A,sag,solver,gpus)
% Direct solution of the complex symmetric finite element system A x = sag (LDL^T)
% A      : sparse complex symmetric matrix, N x N (both triangles)
% sag    : right-hand sides, N x nrhs
% solver : 'cudss' (GPU, default) or 'pardiso' (CPU)
% gpus   : zero-based CUDA device numbers, e.g. [0 1] (default: the current device of MATLAB)
% x      : solution, full double, N x nrhs
% info   : analysis, factor, solve (s), nnzL, memory (GiB, one value per GPU), relres = |sag-A*x|/|sag|
% Deniz Varılsüha, Istanbul Technical University

if nargin < 3 || isempty(solver), solver = 'cudss'; end
if nargin < 4, gpus = []; end

N = size(A,1);
if size(A,2) ~= N || size(sag,1) ~= N
    error('solve_system:input','A must be N x N and sag must have N rows');
end
sag = complex(full(sag));

% CSR format of the upper triangle: the columns of triu(A).' are the rows of triu(A)
[col,row,val] = find(triu(A).');
row = cumsum([0; accumarray(row,1,[N 1])]);
val = complex(val);

switch lower(solver)
    case 'cudss'
        if numel(val) > double(intmax('int32'))
            error('solve_system:size','Too many nonzeros for 32-bit indices, use ''pardiso''');
        end
        check_mex('LUcuDSS','NVIDIA cuDSS 1.0 (folder bin\13)');
        g = gpuDevice;
        if isempty(gpus), gpus = g.Index-1; end
        if gpus(1) ~= g.Index-1
            if any(gpus < 0) || any(gpus >= gpuDeviceCount)
                error('solve_system:gpus','There is no GPU with this number');
            end
            gpuDevice(gpus(1)+1);    % MATLAB counts from 1; gpuArrays on the previous device are lost
        end
        [x,info] = LUcuDSS(gpuArray(int32(row)),gpuArray(int32(col-1)),gpuArray(val),gpuArray(sag),int32(gpus));
        x = gather(x);
    case 'pardiso'
        check_mex('pardiso_LDL','Intel oneMKL (folder bin)');
        [x,info] = pardiso_LDL(int64(row+1),int64(col),val,sag);
    otherwise
        error('solve_system:solver','solver must be ''cudss'' or ''pardiso''');
end

% True relative residual of each right-hand side
info.relres = vecnorm(sag-A*x)./vecnorm(sag);
if any(~(info.relres < 1e-8))
    warning('solve_system:residual','Large relative residual: %s',mat2str(info.relres,3));
end
end

function check_mex(name,library)
% Calls the MEX without input: its own usage error means that it could be loaded
if exist(name,'file') ~= 3
    error('solve_system:mex','%s.%s is missing, run build_solvers',name,mexext);
end
try
    feval(name);
catch err
    if ~strcmp(err.identifier,[name ':input'])
        error('solve_system:library','%s could not be loaded. Is %s installed and on the PATH?\n%s', ...
            name,library,err.message);
    end
end
end
