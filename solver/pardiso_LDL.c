/* Solves the complex symmetric sparse system A x = b with Intel oneMKL PARDISO (LDL^T, CPU)
 *
 * [x,info] = pardiso_LDL(ia,ja,a,b)
 *   ia, ja : one-based CSR of triu(A), int64, column numbers increasing in each row
 *   a      : values of triu(A), complex double
 *   b      : right-hand sides, N x nrhs, complex double (full)
 *   info   : analysis, factor, solve (s), nnzL, memory (GiB)
 *
 * Deniz Varılsüha, Istanbul Technical University
 */

#include "mex.h"
#include "mkl.h"

void mexFunction(int nlhs, mxArray *plhs[], int nrhs, const mxArray *prhs[])
{
    /* pardiso_64: nnz(L) may be larger than 2^31 */
    void *pt[64] = {0};
    long long iparm[64] = {0};
    long long maxfct = 1, mnum = 1, mtype = 6, msglvl = 0;   /* 6: complex symmetric */
    long long phase, error = 0, error2 = 0, idum = 0;
    long long n, nnz, nb;
    long long *ia, *ja;
    MKL_Complex16 *a, *b, *x, zdum;
    double t0, t1, t2, t3, memory;

    if (nrhs != 4) mexErrMsgIdAndTxt("pardiso_LDL:input", "Usage: [x,info] = pardiso_LDL(ia,ja,a,b)");
    if (!mxIsInt64(prhs[0]) || !mxIsInt64(prhs[1]))
        mexErrMsgIdAndTxt("pardiso_LDL:input", "ia and ja must be int64");
    if (!mxIsDouble(prhs[2]) || !mxIsComplex(prhs[2]) || mxIsSparse(prhs[2]) ||
        !mxIsDouble(prhs[3]) || !mxIsComplex(prhs[3]) || mxIsSparse(prhs[3]))
        mexErrMsgIdAndTxt("pardiso_LDL:input", "a and b must be full complex double arrays");

    n   = (long long)mxGetNumberOfElements(prhs[0]) - 1;
    nnz = (long long)mxGetNumberOfElements(prhs[2]);
    nb  = (long long)mxGetN(prhs[3]);
    ia  = (long long *)mxGetData(prhs[0]);
    ja  = (long long *)mxGetData(prhs[1]);
    a   = (MKL_Complex16 *)mxGetComplexDoubles(prhs[2]);
    b   = (MKL_Complex16 *)mxGetComplexDoubles(prhs[3]);

    if (n < 1 || ia[0] != 1 || ia[n] != nnz + 1)
        mexErrMsgIdAndTxt("pardiso_LDL:input", "ia must have N+1 elements, from 1 to nnz+1");
    if ((long long)mxGetNumberOfElements(prhs[1]) != nnz)
        mexErrMsgIdAndTxt("pardiso_LDL:input", "ja and a must have the same length");
    if ((long long)mxGetM(prhs[3]) != n || nb < 1)
        mexErrMsgIdAndTxt("pardiso_LDL:input", "b must have N rows");

    plhs[0] = mxCreateDoubleMatrix((mwSize)n, (mwSize)nb, mxCOMPLEX);
    x = (MKL_Complex16 *)mxGetComplexDoubles(plhs[0]);

    iparm[0]  = 1;     /* use the values below */
    iparm[1]  = 3;     /* METIS nested dissection, parallel */
    iparm[7]  = 2;     /* steps of iterative refinement */
    iparm[9]  = 16;    /* pivot perturbation 1e-16; the default 1e-8 gives a wrong x at low frequencies */
    iparm[10] = 0;     /* no scaling */
    iparm[12] = 0;     /* no matching */
    iparm[17] = -1;    /* return nnz(L) */
    iparm[20] = 1;     /* 1x1 and 2x2 pivots */
    iparm[26] = 1;     /* check ia and ja */

    /* Analysis, factorization, solve */
    t0 = dsecnd();
    phase = 11;
    pardiso_64(pt, &maxfct, &mnum, &mtype, &phase, &n, a, ia, ja, &idum, &nb, iparm, &msglvl, &zdum, &zdum, &error);
    t1 = dsecnd();
    if (!error) {
        phase = 22;
        pardiso_64(pt, &maxfct, &mnum, &mtype, &phase, &n, a, ia, ja, &idum, &nb, iparm, &msglvl, &zdum, &zdum, &error);
    }
    t2 = dsecnd();
    if (!error) {
        phase = 33;
        pardiso_64(pt, &maxfct, &mnum, &mtype, &phase, &n, a, ia, ja, &idum, &nb, iparm, &msglvl, b, x, &error);
    }
    t3 = dsecnd();

    /* iparm(15): peak of the analysis, iparm(16)+iparm(17): factorization and solve, KB */
    memory = (double)(iparm[15] + iparm[16]);
    if ((double)iparm[14] > memory) memory = (double)iparm[14];

    /* Release the memory of PARDISO */
    phase = -1;
    pardiso_64(pt, &maxfct, &mnum, &mtype, &phase, &n, &zdum, ia, ja, &idum, &nb, iparm, &msglvl, &zdum, &zdum, &error2);

    if (error == -1) mexErrMsgIdAndTxt("pardiso_LDL:input", "PARDISO: ia or ja is not a sorted upper triangle");
    if (error == -2) mexErrMsgIdAndTxt("pardiso_LDL:memory", "PARDISO: not enough memory");
    if (error) mexErrMsgIdAndTxt("pardiso_LDL:pardiso", "PARDISO error %lld", error);

    if (nlhs > 1) {
        const char *names[5] = {"analysis", "factor", "solve", "nnzL", "memory"};
        plhs[1] = mxCreateStructMatrix(1, 1, 5, names);
        mxSetField(plhs[1], 0, "analysis", mxCreateDoubleScalar(t1 - t0));
        mxSetField(plhs[1], 0, "factor",   mxCreateDoubleScalar(t2 - t1));
        mxSetField(plhs[1], 0, "solve",    mxCreateDoubleScalar(t3 - t2));
        mxSetField(plhs[1], 0, "nnzL",     mxCreateDoubleScalar((double)iparm[17]));
        mxSetField(plhs[1], 0, "memory",   mxCreateDoubleScalar(memory/1048576.0));
    }
}
