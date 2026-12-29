# METOD-3D

METOD-3D (Modeling Electromagnetics Tetrahedrally by Özcan & Deniz) is a set of MATLAB codes for 3D magnetotelluric (MT) forward modeling with edge-based finite elements on unstructured tetrahedral meshes. Hierarchical vector basis functions from first to fourth order are included, and the linear systems are solved with a direct solver on one or more GPUs (NVIDIA cuDSS) or on the CPU (Intel oneMKL PARDISO).

The repository belongs to the paper

> D. Varılsüha and Ö. Özyıldırım, *3D Magnetotelluric Forward Modeling on Unstructured Meshes: The Interplay of Polynomial Order, Mesh Resolution, and Multi-GPU Acceleration*, submitted to Computers & Geosciences.

It contains the meshes, the reference solutions, the scripts of the numerical experiments and the scripts that draw the figures.

## The two models

**DTM1** is the Dublin Test Model 1 of Miensopust et al. (2013). All basis orders are run on the same mesh (49,926 cells), so the system grows with the order. The results are compared with the integral equation solution at 21 frequencies between 10 and 0.0001 Hz.

**The sphere model** is a conductive sphere (0.1 Ω·m, radius 500 m, center at 1000 m depth) in a half-space of 1000 Ω·m. It has an analytic solution, computed at 18 frequencies between 1000 and 0.01 Hz with the MTSphere program of Vallée and Moussaoui (2023). There are four meshes. The mesh gets coarser as the order increases, so the number of unknowns stays at about 935,000.

## Folders

| Folder | Content |
|---|---|
| `DTM1/` | one script for each order: mixed and full, first to fourth |
| `sphere/` | one script for each mixed order, and `sphere_coarse_meshes.m` (first against second order on the coarser meshes) |
| `others/` | the finite element code: edge and face numbering, element matrices of each order, basis functions, responses at the receivers, wRMS |
| `solver/` | `solve_system.m`, the two MEX files and their sources |
| `meshes/`, `data/` | meshes and reference solutions, each with a README.txt |
| `results/` | results of the scripts in `DTM1/` and `sphere/` |
| `plotting/` | one script for each figure of the paper |

## Requirements

- MATLAB with the Parallel Computing Toolbox. The codes were tested with R2026b on Windows. The assembly uses `spmdIndex`, so R2022b is the oldest release that can work.
- For the GPU solver: an NVIDIA GPU with a driver that supports CUDA 13, and [cuDSS 1.0](https://developer.nvidia.com/cudss) (the CUDA 13 build).
- For the CPU solver: [Intel oneMKL](https://www.intel.com/content/www/us/en/developer/tools/oneapi/onemkl.html) 2026. One of the two solvers is enough.
- For figures 2 and 5: [iso2mesh](https://github.com/fangq/iso2mesh) (only `qmeshcut` is used).

The libraries are not included. If MATLAB cannot find them, add their folders to the path of the session before the first solve, for example

```matlab
setenv('PATH',['C:\Program Files\NVIDIA cuDSS\v1.0\bin\13;' ...
    'C:\Program Files (x86)\Intel\oneAPI\mkl\latest\bin;' getenv('PATH')])
```

The MEX files in `solver/` are for 64-bit Windows and MATLAB R2026b. For another MATLAB release, change the paths at the top of `solver/build_solvers.m` and run it. Linux was not tested. Building also needs the CUDA Toolkit (13.5 was used) and a C++ compiler.

## Running the experiments

Open one of the scripts in `DTM1/` or `sphere/` and run it. The paths are set inside the script. The first lines select the solver:

```matlab
solver = 'cudss';        % 'cudss' (GPU) or 'pardiso' (CPU)
gpus   = 0;              % CUDA device numbers, starting from 0
```

`dtm1_mixed_first_order` is a good first test. It needs 0.3 GiB on the GPU and takes about a minute. The script prints the factorization time, the residual of each frequency and the wRMS, and writes a file into `results/`. This file replaces the one in the repository. `git checkout results` brings the original back.

Values you should get:

| Script | Unknowns | GPU memory (GiB) | wRMS |
|---|---:|---:|---:|
| `dtm1_mixed_first_order` | 58,208 | 0.28 | 0.348 |
| `dtm1_full_first_order` | 116,416 | 0.96 | 0.126 |
| `dtm1_mixed_second_order` | 315,576 | 2.9 | 0.0759 |
| `dtm1_full_second_order` | 473,364 | 6.4 | 0.0512 |
| `dtm1_mixed_third_order` | 921,882 | 13.4 | 0.0503 |
| `dtm1_full_third_order` | 1,229,176 | 26.1 (2 GPUs) | 0.0433 |
| `dtm1_mixed_fourth_order` | 2,026,904 | 54.2 (4 GPUs) | 0.0432 |
| `dtm1_full_fourth_order` | 2,533,630 | 89.9 (5 GPUs) | 0.0404 |
| `sphere_mixed_first_order` | 936,962 | 14.0 | 0.142 |
| `sphere_mixed_second_order` | 934,008 | 14.8 | 0.020 |
| `sphere_mixed_third_order` | 937,497 | 15.9 | 0.029 |
| `sphere_mixed_fourth_order` | 934,836 | 15.1 | 0.022 |

The unknowns and the wRMS values are those of the paper. The memory values belong to the runs in `results/` and differ from the paper by a few percent. The solution times will also be different on another computer. The mixed fourth order of DTM1 needs four 24 GB cards here. In the paper it was factorized on three (47 GB), because the matrix was ordered with another library. The full fourth order needs five, and one of them is almost full (22.9 of 24 GB).

The element matrices of the fourth order are integrated numerically, which takes 10 to 30 minutes on DTM1. The DTM1 systems up to the mixed third order and all sphere systems fit on one 24 GB card. The CPU solver can be used instead if there is enough memory. The impedances of the two solvers agree to a relative difference of about 1e-5.

The condition numbers of the paper are not included.

## Figures

The scripts in `plotting/` read `results/`, `meshes/` and `data/`, so the figures can be drawn without solving anything.

| Script | Figure |
|---|---|
| `figure_1_basis_functions` | edge and face functions on a tetrahedron |
| `figure_2_dtm1_model` | DTM1, surface and cross-section |
| `figure_3_dtm1_responses` | DTM1 responses and errors, mixed first to fourth order |
| `figure_4_sphere_model` | sphere model and receivers |
| `figure_5_sphere_meshes` | the four sphere meshes |
| `figure_6_dihedral_angles` | minimum dihedral angles of the sphere meshes |
| `figure_7_sphere_profile` | sphere responses at 1000 and 0.01 Hz |

The numbers in Tables 2 and 3 of the paper come from the scripts in `DTM1/`, those in Tables 4 and 5 from the four mixed-order scripts in `sphere/`, and those in Table 6 from `sphere_coarse_meshes`. For the PARDISO times, run the same scripts with `solver = 'pardiso'`.

## How the codes work

The total electric field is computed for the time dependence exp(+iωt). The matrix is `A = R1 + 1i*w*mu*M1`, where `R1` is the double-curl matrix and `M1` is the mass matrix multiplied by the conductivity. They are assembled once and used for all frequencies. The tangential electric field is given on the boundary of the box, and the two columns of `sag` are the two source polarizations.

`others/build_tet_topology_maps.m` numbers the edges and faces of the mesh. Each order has its own assembly function (`first_mixed_order_fun.m` to `fourth_mixed_order_fun.m`, `first_full_order_fun.m` to `fourth_full_order_fun.m`), and the order of the unknowns is written in its header. The fourth-order volume functions and the additional functions of the full fourth order follow Ingelström (2006). `others/station_response.m` gives the impedance, tipper, apparent resistivity and phase. It averages E and H over the ground-surface triangles around the receiver. The wRMS is computed with an error of 5% of the largest impedance element of each receiver and frequency.

The meshes use x east, y north and z up. The impedances in `results/` are in these axes, computed with H = curl(E)/(iωμ), which has the opposite sign of H for exp(+iωt). `data/README.txt` gives the conversion to x north, y east and z down.

## Changes in version 2.1.0

- The full fourth order was added for DTM1 (`dtm1_full_fourth_order.m`, `fourth_full_order_fun.m`).

## Changes in version 2.0.0

- The Two-Mountain Model and the hybrid order test were replaced by the sphere model, which has an analytic solution.
- The mixed fourth order was corrected. Four of its twelve volume functions repeated others, and in the DTM1 script some matrix entries were overwritten during the assembly. Fourth-order results of version 1.0.0 should not be used.
- The systems are now solved as complex symmetric (LDLᵀ) with cuDSS 1.0 or PARDISO. The sources of the MEX files are included.
- The element matrices, which were inside the scripts, are now functions in `others/`.
- The scripts of all figures were added.

## Related codes

- [3DMTHYBRID](https://github.com/varilsuhad/3DMTHYBRID): hybrid finite element and finite difference MT modeling
- [DEVA3DMT](https://github.com/varilsuhad/DEVA3DMT): 3D MT inversion on GPUs

## References

Ingelström, P., 2006. A new set of H(curl)-conforming hierarchical basis functions for tetrahedral meshes. IEEE Transactions on Microwave Theory and Techniques, 54(1), 106-114.

Miensopust, M. P., Queralt, P., Jones, A. G., and the 3D MT modellers, 2013. Magnetotelluric 3-D inversion: a review of two successful workshops on forward and inversion code testing and comparison. Geophysical Journal International, 193(3), 1216-1238.

Vallée, M. A., Moussaoui, M., 2023. Modelling the electromagnetic response of a sphere located in a layered earth. Exploration Geophysics, 54(4), 362-375.

## Contact and license

Deniz Varılsüha, deniz.varilsuha@itu.edu.tr

If you use the codes, please cite the paper above. The codes are distributed under the MIT License, see `LICENSE`.
