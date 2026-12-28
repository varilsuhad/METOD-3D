Meshes used in the paper

DTM1_mesh.mat         Dublin Test Model 1, 49926 cells. The same mesh is used for all orders.
sphere_linear.mat     sphere model, 807464 cells, for the mixed first order
sphere_quadratic.mat  sphere model, 147874 cells, for the mixed second order
sphere_cubic.mat      sphere model,  50779 cells, for the mixed third order
sphere_quartic.mat    sphere model,  23044 cells, for the mixed fourth order

The four sphere meshes give about the same number of unknowns (934008 to 937497) when each one
is used with its own order. The DTM1 mesh was made with the MATLAB PDE Toolbox and the sphere
meshes with CGAL.

Variables
    node    3 x Nn, coordinates in metres: x east, y north, z up, ground surface at z = 0
    eleman  4 x Ne, node numbers of the tetrahedra. They are not sorted, the scripts call
            sort(eleman,1) so that shared edges and faces have one direction.
    rho     Ne x 1, resistivity (Ohm.m). Air is 1e8.
    recv    one row for each receiver: x, y, z, cell number, node number. Every receiver is
            on a mesh node of the ground surface.
