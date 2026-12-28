function [wrms,wrmsf,roahata,fazhata] = wrms_impedance(Z,f,recv,ref)
% Misfit between the computed impedances and a reference solution (IE or analytic)
% Z    : 2 x 2 x station x frequency, mesh axes (x east, y north, z up)
% f    : frequencies of Z (Hz), recv : receivers of the mesh, one row each
% ref  : reference with f, x, y, Z (x north, y east, z down), see data/README.txt
% wrms : all receivers, frequencies and components; wrmsf : one value for each frequency
% roahata, fazhata : errors of rho_a (percent) and phase (degree), frequency x receiver x (xy yx)
% The error of each impedance is 5 percent of max|Z| at that receiver and frequency.
% Deniz Varılsüha, Istanbul Technical University

nf=length(f);
kf=zeros(nf,1);
for k=1:nf
    [~,kf(k)]=min(abs(log(ref.f/f(k))));
end

r=[];roahata=[];fazhata=[];
for j=1:size(recv,1)

    % same receiver in the reference, the axes are different
    m=find(abs(ref.y-recv(j,1))<1 & abs(ref.x-recv(j,2))<1);
    if isempty(m)
        continue;
    end

    for k=1:nf
        Z0=squeeze(ref.Z(kf(k),m,:,:));
        Z1=-[Z(2,2,j,k) Z(2,1,j,k); Z(1,2,j,k) Z(1,1,j,k)];
        hata=0.05*max(abs(Z0(:)));
        r=[r; k*ones(4,1) abs(Z1(:)-Z0(:))/hata];

        roahata(k,j,1)=100*(abs(Z1(1,2)/Z0(1,2))^2-1);
        roahata(k,j,2)=100*(abs(Z1(2,1)/Z0(2,1))^2-1);
        fazhata(k,j,1)=angle(Z1(1,2)/Z0(1,2))*180/pi;
        fazhata(k,j,2)=angle(Z1(2,1)/Z0(2,1))*180/pi;
    end
end

wrms=sqrt(mean(r(:,2).^2));
wrmsf=zeros(nf,1);
for k=1:nf
    wrmsf(k)=sqrt(mean(r(r(:,1)==k,2).^2));
end

end
