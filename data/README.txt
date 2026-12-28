Reference solutions used in the paper

DTM1_IE.mat
  Integral equation (IE) solution of the Dublin Test Model 1, from the comparison data of
  Miensopust, M. P., Queralt, P., Jones, A. G., and the 3D MT modellers (2013), Magnetotelluric
  3-D inversion: a review of two successful workshops on forward and inversion code testing and
  comparison, Geophysical Journal International, 193, 1216-1238.
    f     frequencies (Hz), 21 x 1, 10 ... 0.0001 Hz
    x, y  receiver coordinates (m), 15 x 1 (only the profile used in the paper: x = 0
          in the axes of this file, y = 0 in the mesh)
    Z     impedance E/H (Ohm), 21 x 15 x 2 x 2, Z(:,:,1,2) = Zxy = Ex/Hy
  Two receivers of the mesh (-17.5 and -12.5 km) have no IE value.

sphere_analytic.mat
  Analytic solution of a sphere (0.1 Ohm.m, radius 500 m, center at 1000 m depth) in a
  1000 Ohm.m half-space, calculated with the MTSphere program of Vallee and Moussaoui (2023).
    f     frequencies (Hz), 18 x 1, 1000 ... 0.01 Hz
    x, y  receiver coordinates (m), 29 x 1
    Z     impedance E/H (Ohm), 18 x 29 x 2 x 2
    T     tipper, 18 x 29 x 2 (Tzx, Tzy)

Axes: in both files x is north, y is east and z is down. The meshes and the files in results/
use x east and y north. With P = [0 1; 1 0] the two are related by
    Z_mesh = -P*Z*P,   T_mesh = [Tzy Tzx]
so that the phase of Zxy is about +45 degrees over a half-space in both. The time dependence
is exp(+iwt). The minus sign comes from others/station_response.m, which uses H = curl(E)/(i*w*mu),
the opposite sign of H for exp(+iwt).
