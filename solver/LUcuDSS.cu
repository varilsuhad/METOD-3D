// Solves the complex symmetric sparse system A x = b with NVIDIA cuDSS 1.0 (LDL^T, one or more GPUs)
//
// [x,info] = LUcuDSS(row,col,val,b,gpus)
//   row, col : zero-based CSR of triu(A), int32 gpuArray
//   val      : values of triu(A), complex double gpuArray
//   b        : right-hand sides, N x nrhs, complex double gpuArray
//   gpus     : CUDA device numbers (int32), the first one must be the device selected in MATLAB
//   x        : solution, N x nrhs, complex double gpuArray
//   info     : analysis, factor, solve (s), nnzL, memory (peak estimate of cuDSS, GiB per GPU)
//
// Deniz Varılsüha, Istanbul Technical University

#include <cuda_runtime.h>
#include <cuComplex.h>
#include <chrono>
#include "cudss.h"
#include "mex.h"
#include "gpu/mxGPUArray.h"

#define MAXGPU 16

// Mantissa bits of the emulated double precision products of cuDSS. The factorization is about 3 times
// faster with it on an RTX 3090. For cards with full double precision units (A100, H100 ...) try 0 (off).
#define EMULATION_BITS 54

// Everything that has to be released at the end or after an error
static mxGPUArray const *row, *col, *val, *b;
static mxGPUArray *x;
static cudssHandle_t handle;
static cudssConfig_t config;
static cudssData_t data;
static cudssMatrix_t A, vecx, vecb;
static int device0;

static void releaseAll()
{
    cudaSetDevice(device0);
    if (A)      cudssMatrixDestroy(A);
    if (vecx)   cudssMatrixDestroy(vecx);
    if (vecb)   cudssMatrixDestroy(vecb);
    if (data)   cudssDataDestroy(handle, data);
    if (config) cudssConfigDestroy(config);
    if (handle) cudssDestroy(handle);
    A = NULL; vecx = NULL; vecb = NULL; data = NULL; config = NULL; handle = NULL;

    if (row) mxGPUDestroyGPUArray(row);
    if (col) mxGPUDestroyGPUArray(col);
    if (val) mxGPUDestroyGPUArray(val);
    if (b)   mxGPUDestroyGPUArray(b);
    if (x)   mxGPUDestroyGPUArray(x);
    row = NULL; col = NULL; val = NULL; b = NULL; x = NULL;
}

static void inputError(const char *message)
{
    releaseAll();
    mexErrMsgIdAndTxt("LUcuDSS:input", "%s", message);
}

static void check(cudssStatus_t status, const char *step)
{
    if (status == CUDSS_STATUS_SUCCESS) return;

    const char *reason = "unknown status";
    if (status == CUDSS_STATUS_NOT_INITIALIZED)  reason = "not initialized";
    if (status == CUDSS_STATUS_ALLOC_FAILED)     reason = "not enough memory, try more GPUs";
    if (status == CUDSS_STATUS_INVALID_VALUE)    reason = "invalid value";
    if (status == CUDSS_STATUS_NOT_SUPPORTED)    reason = "not supported";
    if (status == CUDSS_STATUS_EXECUTION_FAILED) reason = "execution failed";
    if (status == CUDSS_STATUS_INTERNAL_ERROR)   reason = "internal error";
    if (status == CUDSS_STATUS_IR_FAILED)        reason = "iterative refinement failed";

    releaseAll();
    mexErrMsgIdAndTxt("LUcuDSS:cudss", "cuDSS %s: %s (status %d)", step, reason, (int)status);
}

static double seconds()
{
    cudaDeviceSynchronize();
    return std::chrono::duration<double>(std::chrono::steady_clock::now().time_since_epoch()).count();
}

void mexFunction(int nlhs, mxArray *plhs[], int nrhs, const mxArray *prhs[])
{
    if (nrhs != 5) mexErrMsgIdAndTxt("LUcuDSS:input", "Usage: [x,info] = LUcuDSS(row,col,val,b,gpus)");
    if (mxInitGPU() != MX_GPU_SUCCESS) mexErrMsgIdAndTxt("LUcuDSS:gpu", "MATLAB could not initialize the GPU");
    for (int i = 0; i < 4; i++)
        if (!mxIsGPUArray(prhs[i]))
            mexErrMsgIdAndTxt("LUcuDSS:input", "row, col, val and b must be gpuArrays");
    row = NULL; col = NULL; val = NULL; b = NULL; x = NULL;
    if (!mxIsInt32(prhs[4])) mexErrMsgIdAndTxt("LUcuDSS:input", "gpus must be int32");

    // GPU list
    int ngpu = (int)mxGetNumberOfElements(prhs[4]);
    int *gpus = (int *)mxGetData(prhs[4]);
    int total = 0;
    cudaGetDeviceCount(&total);
    cudaGetDevice(&device0);
    if (ngpu < 1 || ngpu > MAXGPU) inputError("gpus must have 1 to 16 elements");
    for (int i = 0; i < ngpu; i++) {
        if (gpus[i] < 0 || gpus[i] >= total) inputError("there is no GPU with this number");
        for (int j = 0; j < i; j++)
            if (gpus[i] == gpus[j]) inputError("a GPU is listed twice");
    }
    if (gpus[0] != device0) inputError("the first GPU must be the one selected with gpuDevice");

    // Matrix and right-hand sides
    row = mxGPUCreateFromMxArray(prhs[0]);
    col = mxGPUCreateFromMxArray(prhs[1]);
    val = mxGPUCreateFromMxArray(prhs[2]);
    b   = mxGPUCreateFromMxArray(prhs[3]);

    if (mxGPUGetClassID(row) != mxINT32_CLASS || mxGPUGetClassID(col) != mxINT32_CLASS)
        inputError("row and col must be int32");
    if (mxGPUGetClassID(val) != mxDOUBLE_CLASS || mxGPUGetComplexity(val) != mxCOMPLEX ||
        mxGPUGetClassID(b)   != mxDOUBLE_CLASS || mxGPUGetComplexity(b)   != mxCOMPLEX)
        inputError("val and b must be complex double");
    if (mxGPUIsSparse(val) || mxGPUIsSparse(b)) inputError("val and b must be full arrays");
    if (mxGPUGetNumberOfElements(row) < 2) inputError("row must have N+1 elements");

    int64_t N   = (int64_t)mxGPUGetNumberOfElements(row) - 1;
    int64_t nnz = (int64_t)mxGPUGetNumberOfElements(val);
    int64_t nb  = (int64_t)mxGPUGetNumberOfElements(b) / N;

    if ((int64_t)mxGPUGetNumberOfElements(col) != nnz) inputError("col and val must have the same length");
    if (nb < 1 || (int64_t)mxGPUGetNumberOfElements(b) != N*nb) inputError("b must have N rows");

    const int *d_row = (const int *)mxGPUGetDataReadOnly(row);
    const int *d_col = (const int *)mxGPUGetDataReadOnly(col);
    const cuDoubleComplex *d_val = (const cuDoubleComplex *)mxGPUGetDataReadOnly(val);
    const cuDoubleComplex *d_b   = (const cuDoubleComplex *)mxGPUGetDataReadOnly(b);

    int ends[2] = {0, 0};
    cudaDeviceSynchronize();
    cudaMemcpy(&ends[0], d_row, sizeof(int), cudaMemcpyDeviceToHost);
    cudaMemcpy(&ends[1], d_row + N, sizeof(int), cudaMemcpyDeviceToHost);
    if (ends[0] != 0 || ends[1] != nnz) inputError("row must start with 0 and end with nnz");

    mwSize dims[2] = {(mwSize)N, (mwSize)nb};
    x = mxGPUCreateGPUArray(2, dims, mxDOUBLE_CLASS, mxCOMPLEX, MX_GPU_INITIALIZE_VALUES);
    cuDoubleComplex *d_x = (cuDoubleComplex *)mxGPUGetData(x);

    // cuDSS handle, settings and data
    if (ngpu == 1) check(cudssCreate(&handle), "create");
    else           check(cudssCreateMg(&handle, ngpu, gpus), "create (multi-GPU)");
    check(cudssConfigCreate(&config), "config");
    check(cudssDataCreate(handle, &data), "data");
    if (ngpu > 1) {
        check(cudssConfigSet(config, CUDSS_CONFIG_DEVICE_COUNT, &ngpu, sizeof(int)), "device count");
        check(cudssConfigSet(config, CUDSS_CONFIG_DEVICE_INDICES, gpus, ngpu*sizeof(int)), "device indices");
    }
    int refinement = 1, bits = EMULATION_BITS;
    check(cudssConfigSet(config, CUDSS_CONFIG_IR_N_STEPS, &refinement, sizeof(int)), "refinement steps");
    check(cudssConfigSet(config, CUDSS_CONFIG_EMULATION_MANTISSA_BIT_COUNT, &bits, sizeof(int)), "emulation bits");

    // Matrix (upper triangle) and one column of x and b
    check(cudssMatrixCreateCsr(&A, N, N, nnz, d_row, NULL, d_col, d_val, CUDA_R_32I, CUDA_R_32I, CUDA_C_64F,
                               CUDSS_MTYPE_SYMMETRIC, CUDSS_MVIEW_UPPER, CUDSS_BASE_ZERO), "matrix");
    check(cudssMatrixCreateDn(&vecx, N, 1, N, d_x, CUDA_C_64F, CUDSS_LAYOUT_COL_MAJOR), "x");
    check(cudssMatrixCreateDn(&vecb, N, 1, N, d_b, CUDA_C_64F, CUDSS_LAYOUT_COL_MAJOR), "b");

    // Analysis: ordering and symbolic factorization
    double t0 = seconds();
    check(cudssExecute(handle, CUDSS_PHASE_ANALYSIS, config, data, A, vecx, vecb), "analysis");
    double t1 = seconds();

    // Memory estimate, asked on each GPU
    double memory[MAXGPU];
    int tooSmall = -1;
    for (int i = 0; i < ngpu; i++) {
        int64_t estimate[16] = {0};
        size_t written = 0, freeMem = 0, allMem = 0;
        cudaSetDevice(gpus[i]);
        cudssStatus_t status = cudssDataGet(handle, data, CUDSS_DATA_MEMORY_ESTIMATES, estimate, sizeof(estimate), &written);
        cudaMemGetInfo(&freeMem, &allMem);
        cudaSetDevice(device0);
        check(status, "memory estimate");
        memory[i] = estimate[1]/1073741824.0;
        if (estimate[1] > (int64_t)allMem) tooSmall = i;
    }
    if (tooSmall >= 0) {
        releaseAll();
        mexErrMsgIdAndTxt("LUcuDSS:memory", "GPU %d is too small, the factorization needs %.1f GiB on it. Use more GPUs.",
                          gpus[tooSmall], memory[tooSmall]);
    }

    int64_t nnzL = 0;
    size_t written = 0;
    check(cudssDataGet(handle, data, CUDSS_DATA_LU_NNZ, &nnzL, sizeof(nnzL), &written), "nnz of the factor");

    // Numerical factorization
    double t2 = seconds();
    check(cudssExecute(handle, CUDSS_PHASE_FACTORIZATION, config, data, A, vecx, vecb), "factorization");
    double t3 = seconds();

    // The right-hand sides are solved one by one, this was more reliable than several columns in one call
    for (int64_t i = 0; i < nb; i++) {
        check(cudssMatrixSetValues(vecx, d_x + i*N), "x");
        check(cudssMatrixSetValues(vecb, d_b + i*N), "b");
        check(cudssExecute(handle, CUDSS_PHASE_SOLVE, config, data, A, vecx, vecb), "solve");
    }
    double t4 = seconds();

    plhs[0] = mxGPUCreateMxArrayOnGPU(x);

    if (nlhs > 1) {
        const char *names[5] = {"analysis", "factor", "solve", "nnzL", "memory"};
        plhs[1] = mxCreateStructMatrix(1, 1, 5, names);
        mxSetField(plhs[1], 0, "analysis", mxCreateDoubleScalar(t1 - t0));
        mxSetField(plhs[1], 0, "factor",   mxCreateDoubleScalar(t3 - t2));
        mxSetField(plhs[1], 0, "solve",    mxCreateDoubleScalar(t4 - t3));
        mxSetField(plhs[1], 0, "nnzL",     mxCreateDoubleScalar((double)nnzL));
        mxArray *mem = mxCreateDoubleMatrix(1, ngpu, mxREAL);
        for (int i = 0; i < ngpu; i++) mxGetDoubles(mem)[i] = memory[i];
        mxSetField(plhs[1], 0, "memory", mem);
    }

    releaseAll();
}
