function [EL,node_number,K2,totkenar,totyuzey,Y1,yuzeybd] = build_tet_topology_maps(node,eleman,rho)
% Numbers of the edges and faces of a tetrahedral mesh in a box
%   node, eleman, rho : coordinates (3 x Nn), elements (4 x Ne), resistivity (Ne x 1)
%   EL       : one row per element: nodes, edges, resistivity, node numbers, faces
%   node_number, K2, Y1 : numbers of the interior nodes, edges and faces
%   totkenar, totyuzey  : how many edges and faces carry unknowns
%   yuzeybd  : codes and numbers of the faces that are not in Y1 (Ne x 4)
% Edges and faces on the boundary have negative numbers: -1 xmin, -2 xmax, -3 ymin, -4 ymax,
% -5 zmin, -6 zmax
% Deniz Varılsüha, Istanbul Technical University

% ascending node numbers, so that shared edges and faces get the same direction in every element
eleman=sort(eleman,1);

% limits of the box
xmin=min(node(1,:));
xmax=max(node(1,:));

ymin=min(node(2,:));
ymax=max(node(2,:));

zmin=min(node(3,:));
zmax=max(node(3,:));

% edges: nonzeros of a node by node sparse matrix
c=0;
ix=[];iy=[];iv=[];
for i=1:size(eleman,2)
    al=eleman(:,i);
    al=sort(al,'ascend');

    % six edges
    for j=2:4
        c=c+1;
        ix(c)=al(1);iy(c)=al(j);iv(c)=1;
    end

    for j=3:4
        c=c+1;
        ix(c)=al(2);iy(c)=al(j);iv(c)=1;
    end

    c=c+1;
    ix(c)=al(3);iy(c)=al(4);iv(c)=1;
end

tot=size(node,2);
K=sparse(ix,iy,iv,tot,tot);

ep=10^-5;

% Type of each node: 0 inside, 1-6 on a face, 7-14 corner, 15-26 on an edge of the box
sinir_node=zeros(size(node,2),1);
for i=1:size(node,2)
    xi=node(1,i);
    yi=node(2,i);
    zi=node(3,i);

    con1=abs(xi-xmin)<ep;
    con2=abs(xi-xmax)<ep;
    con3=abs(yi-ymin)<ep;
    con4=abs(yi-ymax)<ep;
    con5=abs(zi-zmin)<ep;
    con6=abs(zi-zmax)<ep;

    if(con1==1 && (con2==0 && con3==0 && con4==0 && con5==0 && con6==0))
        sinir_node(i)=1;  % left
    elseif (con2==1 && (con1==0 && con3==0 && con4==0 && con5==0 && con6==0))
        sinir_node(i)=2;  % right
    elseif(con3==1 && (con1==0 && con2==0 && con4==0 && con5==0 && con6==0))
        sinir_node(i)=3;  % front
    elseif(con4==1 && (con1==0 && con2==0 && con3==0 && con5==0 && con6==0))
        sinir_node(i)=4;  % back
    elseif(con5==1 && (con1==0 && con2==0 && con3==0 && con4==0 && con6==0))
        sinir_node(i)=5;  % zmin
    elseif(con6==1 && (con1==0 && con2==0 && con3==0 && con4==0 && con5==0))
        sinir_node(i)=6;  % zmax
    elseif(con1==1 && con3==1 && con5==1 && (con2==0 && con4==0 && con6==0))
        sinir_node(i)=7;  % corner no.1
    elseif(con2==1 && con3==1 && con5==1 && (con1==0 && con4==0 && con6==0))
        sinir_node(i)=8;  % corner no.2
    elseif(con2==1 && con4==1 && con5==1 && (con1==0 && con3==0 && con6==0))
        sinir_node(i)=9;  % corner no.3
    elseif(con1==1 && con4==1 && con5==1 && (con2==0 && con3==0 && con6==0))
        sinir_node(i)=10;  % corner no.4
    elseif(con1==1 && con3==1 && con6==1 && (con2==0 && con4==0 && con5==0))
        sinir_node(i)=11;  % corner no.5
    elseif(con2==1 && con3==1 && con6==1 && (con1==0 && con4==0 && con5==0))
        sinir_node(i)=12;  % corner no.6
    elseif(con2==1 && con4==1 && con6==1 && (con1==0 && con3==0 && con5==0))
        sinir_node(i)=13;  % corner no.7
    elseif(con1==1 && con4==1 && con6==1 && (con2==0 && con3==0 && con5==0))
        sinir_node(i)=14;  % corner no.8
    elseif(con1==1 && con5==1 && (con2==0 && con3==0 && con4==0 && con6==0 ))
        sinir_node(i)=15;  % Ey1
    elseif(con2==1 && con5==1 && (con1==0 && con3==0 && con4==0 && con6==0 ))
        sinir_node(i)=16;  % Ey3
    elseif(con1==1 && con6==1 && (con2==0 && con3==0 && con4==0 && con5==0 ))
        sinir_node(i)=17;  % Ey2
    elseif(con2==1 && con6==1 && (con1==0 && con3==0 && con4==0 && con5==0 ))
        sinir_node(i)=18;  % Ey4
    elseif(con3==1 && con5==1 && (con1==0 && con2==0 && con4==0 && con6==0 ))
        sinir_node(i)=19;  % Ex1
    elseif(con4==1 && con5==1 && (con1==0 && con2==0 && con3==0 && con6==0 ))
        sinir_node(i)=20;  % Ex2
    elseif(con3==1 && con6==1 && (con1==0 && con2==0 && con4==0 && con5==0 ))
        sinir_node(i)=21;  % Ex3
    elseif(con4==1 && con6==1 && (con1==0 && con2==0 && con3==0 && con5==0 ))
        sinir_node(i)=22;  % Ex4
    elseif(con1==1 && con3==1 && (con2==0 && con4==0 && con5==0 && con6==0 ))
        sinir_node(i)=23;  % Ez1
    elseif(con2==1 && con3==1 && (con1==0 && con4==0 && con5==0 && con6==0 ))
        sinir_node(i)=24;  % Ez2
    elseif(con1==1 && con4==1 && (con2==0 && con3==0 && con5==0 && con6==0 ))
        sinir_node(i)=25;  % Ez3
    elseif(con2==1 && con4==1 && (con1==0 && con3==0 && con5==0 && con6==0 ))
        sinir_node(i)=26;  % Ez4
    else
        sinir_node(i)=0;
    end
end

[ix,iy,iv]=find(K);

% Edge numbers: 1..totkenar inside, -1..-6 on a face of the box
c=0;
for i=1:length(ix)
    xi=ix(i);
    yi=iy(i);

    if(sinir_node(xi)==0 || sinir_node(yi)==0)
        c=c+1;
        iv(i)=c;
    else
        if ((sinir_node(xi)==1 || sinir_node(xi)==7 || sinir_node(xi)==10 || sinir_node(xi)==11 || sinir_node(xi)==14 ...
            || sinir_node(xi)==15 || sinir_node(xi)==17 || sinir_node(xi)==23 || sinir_node(xi)==25) && ...
            (sinir_node(yi)==1 || sinir_node(yi)==7 || sinir_node(yi)==10 || sinir_node(yi)==11 || sinir_node(yi)==14 ...
            || sinir_node(yi)==15 || sinir_node(yi)==17 || sinir_node(yi)==23 || sinir_node(yi)==25))
            iv(i)=-1;
        elseif ((sinir_node(xi)==2 || sinir_node(xi)==8 || sinir_node(xi)==9 || sinir_node(xi)==12 || sinir_node(xi)==13 ...
            || sinir_node(xi)==16 || sinir_node(xi)==18 || sinir_node(xi)==24 || sinir_node(xi)==26) && ...
            (sinir_node(yi)==2 || sinir_node(yi)==8 || sinir_node(yi)==9 || sinir_node(yi)==12 || sinir_node(yi)==13 ...
            || sinir_node(yi)==16 || sinir_node(yi)==18 || sinir_node(yi)==24 || sinir_node(yi)==26))
            iv(i)=-2;
        elseif ((sinir_node(xi)==3 || sinir_node(xi)==7 || sinir_node(xi)==8 || sinir_node(xi)==11 || sinir_node(xi)==12 ...
            || sinir_node(xi)==19 || sinir_node(xi)==21 || sinir_node(xi)==23 || sinir_node(xi)==24) && ...
            (sinir_node(yi)==3 || sinir_node(yi)==7 || sinir_node(yi)==8 || sinir_node(yi)==11 || sinir_node(yi)==12 ...
            || sinir_node(yi)==19 || sinir_node(yi)==21 || sinir_node(yi)==23 || sinir_node(yi)==24))
            iv(i)=-3;
        elseif ((sinir_node(xi)==4 || sinir_node(xi)==9 || sinir_node(xi)==10 || sinir_node(xi)==13 || sinir_node(xi)==14 ...
            || sinir_node(xi)==20 || sinir_node(xi)==22 || sinir_node(xi)==25 || sinir_node(xi)==26) && ...
            (sinir_node(yi)==4 || sinir_node(yi)==9 || sinir_node(yi)==10 || sinir_node(yi)==13 || sinir_node(yi)==14 ...
            || sinir_node(yi)==20 || sinir_node(yi)==22 || sinir_node(yi)==25 || sinir_node(yi)==26))
            iv(i)=-4;
        elseif ((sinir_node(xi)==5 || sinir_node(xi)==7 || sinir_node(xi)==8 || sinir_node(xi)==9 || sinir_node(xi)==10 ...
            || sinir_node(xi)==19 || sinir_node(xi)==20 || sinir_node(xi)==15 || sinir_node(xi)==16) && ...
            (sinir_node(yi)==5 || sinir_node(yi)==7 || sinir_node(yi)==8 || sinir_node(yi)==9 || sinir_node(yi)==10 ...
            || sinir_node(yi)==19 || sinir_node(yi)==20 || sinir_node(yi)==15 || sinir_node(yi)==16))
            iv(i)=-5;
        elseif ((sinir_node(xi)==6 || sinir_node(xi)==11 || sinir_node(xi)==12 || sinir_node(xi)==13 || sinir_node(xi)==14 ...
            || sinir_node(xi)==21 || sinir_node(xi)==22 || sinir_node(xi)==17 || sinir_node(xi)==18) && ...
            (sinir_node(yi)==6 || sinir_node(yi)==11 || sinir_node(yi)==12 || sinir_node(yi)==13 || sinir_node(yi)==14 ...
            || sinir_node(yi)==21 || sinir_node(yi)==22 || sinir_node(yi)==17 || sinir_node(yi)==18))
            iv(i)=-6;
        elseif ((sinir_node(xi)==7 || sinir_node(xi)==8) && (sinir_node(yi)==7 || sinir_node(yi)==8))
            iv(i)=-3;  % Ex1
        elseif ((sinir_node(xi)==9 || sinir_node(xi)==10) && (sinir_node(yi)==9 || sinir_node(yi)==10))
            iv(i)=-4;  % Ex2
        elseif ((sinir_node(xi)==11 || sinir_node(xi)==12) && (sinir_node(yi)==11 || sinir_node(yi)==12))
            iv(i)=-3;  % Ex3
        elseif ((sinir_node(xi)==13 || sinir_node(xi)==14) && (sinir_node(yi)==13 || sinir_node(yi)==14))
            iv(i)=-4;  % Ex4
        elseif ((sinir_node(xi)==7 || sinir_node(xi)==10) && (sinir_node(yi)==7 || sinir_node(yi)==10))
            iv(i)=-1;  % Ey1
        elseif ((sinir_node(xi)==11 || sinir_node(xi)==14) && (sinir_node(yi)==11 || sinir_node(yi)==14))
            iv(i)=-1;  % Ey2
        elseif ((sinir_node(xi)==8 || sinir_node(xi)==9) && (sinir_node(yi)==8 || sinir_node(yi)==9))
            iv(i)=-2;  % Ey3
        elseif ((sinir_node(xi)==12 || sinir_node(xi)==13) && (sinir_node(yi)==12 || sinir_node(yi)==13))
            iv(i)=-2;  % Ey4
        elseif ((sinir_node(xi)==7 || sinir_node(xi)==11) && (sinir_node(yi)==7 || sinir_node(yi)==11))
            iv(i)=-1;  % Ez1
        elseif ((sinir_node(xi)==8 || sinir_node(xi)==12) && (sinir_node(yi)==8 || sinir_node(yi)==12))
            iv(i)=-2;  % Ez2
        elseif ((sinir_node(xi)==9 || sinir_node(xi)==13) && (sinir_node(yi)==9 || sinir_node(yi)==13))
            iv(i)=-2;  % Ez3
        elseif ((sinir_node(xi)==10 || sinir_node(xi)==14) && (sinir_node(yi)==10 || sinir_node(yi)==14))
            iv(i)=-1;  % Ez4
        elseif( (sinir_node(xi)<=6) && (sinir_node(yi)<=6) && abs(sinir_node(xi)-sinir_node(yi))~=0)
            % joins two faces of the box through the interior
            c=c+1;
            iv(i)=c;
        elseif( ((sinir_node(xi)==23 || sinir_node(xi)==24 || sinir_node(xi)==25 || sinir_node(xi)==26 ) && (sinir_node(yi)==5 || sinir_node(yi)==6)) ...
             || ((sinir_node(yi)==23 || sinir_node(yi)==24 || sinir_node(yi)==25 || sinir_node(yi)==26) && (sinir_node(xi)==5 || sinir_node(xi)==6)))
            % from a vertical edge of the box to the zmin or zmax face, through the interior
            c=c+1;
            iv(i)=c;
        elseif( ((sinir_node(xi)==19 || sinir_node(xi)==20 || sinir_node(xi)==21 || sinir_node(xi)==22) && (sinir_node(yi)==1 || sinir_node(yi)==2)) ...
             || ((sinir_node(yi)==19 || sinir_node(yi)==20 || sinir_node(yi)==21 || sinir_node(yi)==22) && (sinir_node(xi)==1 || sinir_node(xi)==2)))
            % from an x edge of the box to the left or right face, through the interior
            c=c+1;
            iv(i)=c;
        elseif( ((sinir_node(xi)==15 || sinir_node(xi)==16 || sinir_node(xi)==17 || sinir_node(xi)==18) && (sinir_node(yi)==3 || sinir_node(yi)==4)) ...
             || ((sinir_node(yi)==15 || sinir_node(yi)==16 || sinir_node(yi)==17 || sinir_node(yi)==18) && (sinir_node(xi)==3 || sinir_node(xi)==4)))
            % from a y edge of the box to the front or back face, through the interior
            c=c+1;
            iv(i)=c;
        else
            warning('edge %d-%d (node types %d and %d) is not recognized',xi,yi,sinir_node(xi),sinir_node(yi));
        end
    end
end

sinirdakenar=length(find(iv<0));

totkenar=max(iv);

fprintf("\n %d edges are on the boundary and %d edges are inside\n", sinirdakenar,totkenar);

% K2(n1,n2): number of the edge n1-n2
K2=sparse(ix,iy,iv,tot,tot);

% Columns of EL: 1-4 nodes, 5-10 edges (12 13 14 23 24 34), 11 resistivity,
% 12-15 numbers of the nodes, 16-19 faces (face i is opposite to node i)
EL=zeros(size(eleman,2),15);

ii=find(sinir_node==0);
vec=1:length(ii);
node_number=ones(length(sinir_node),1)*-7;
node_number(ii)=vec;
totnode=length(vec);  % nodes that are not on the boundary

fprintf("\n %d nodes are on the boundary and %d nodes are inside\n", length(sinir_node)-totnode,totnode);

for i=1:size(eleman,2)
    EL(i,1:4)=eleman(:,i);

    n1=eleman(1,i);
    n2=eleman(2,i);
    n3=eleman(3,i);
    n4=eleman(4,i);

    nn=sort([n1 n2]);
    EL(i,5)=K2(nn(1),nn(2));

    nn=sort([n1 n3]);
    EL(i,6)=K2(nn(1),nn(2));

    nn=sort([n1 n4]);
    EL(i,7)=K2(nn(1),nn(2));

    nn=sort([n2 n3]);
    EL(i,8)=K2(nn(1),nn(2));

    nn=sort([n2 n4]);
    EL(i,9)=K2(nn(1),nn(2));

    nn=sort([n3 n4]);
    EL(i,10)=K2(nn(1),nn(2));

    EL(i,11)=rho(i);

    if(node_number(n1)<0)
        EL(i,12)=node_number(n1);
    else
        EL(i,12)=node_number(n1)+totkenar;
    end

    if(node_number(n2)<0)
        EL(i,13)=node_number(n2);
    else
        EL(i,13)=node_number(n2)+totkenar;
    end

    if(node_number(n3)<0)
        EL(i,14)=node_number(n3);
    else
        EL(i,14)=node_number(n3)+totkenar;
    end

    if(node_number(n4)<0)
        EL(i,15)=node_number(n4);
    else
        EL(i,15)=node_number(n4)+totkenar;
    end
end

% Faces: a face is identified by its two smallest edge numbers. yuzeybd gets the boundary
% code, or the number of a face that has only one interior edge.
ix=[];iy=[];iv=[];
c=0;c2=0;
yuzeybd=zeros(size(EL,1),4);

for i=1:size(EL,1)
    % face 1 2 3
    k1=EL(i,5);
    k2=EL(i,6);
    k3=EL(i,8);

    kk=[k1 k2 k3];
    nzk=nnz(kk<0);

    if(nzk==3)
        yuzeybd(i,4)=mode(kk);
    elseif(nzk==2)
        c2=c2+1;
        nod=sort(EL(i,1:3));
        addi(c2,:)=[i nod kk(kk>0) 4];
    elseif (nzk==1 || nzk==0)
        kk=sort(kk(kk>0));
        c=c+1;
        ix(c)=kk(1);iy(c)=kk(2);iv(c)=1;
    else
        error('face 4');
    end

    % face 1 2 4
    k1=EL(i,5);
    k2=EL(i,7);
    k3=EL(i,9);

    kk=[k1 k2 k3];
    nzk=nnz(kk<0);

    if(nzk==3)
        yuzeybd(i,3)=mode(kk);
    elseif(nzk==2)
        c2=c2+1;
        nod=sort(EL(i,[1 2 4]));
        addi(c2,:)=[i nod kk(kk>0) 3];
    elseif (nzk==1 || nzk==0)
        kk=sort(kk(kk>0));
        c=c+1;
        ix(c)=kk(1);iy(c)=kk(2);iv(c)=1;
    else
        error('face 3');
    end

    % face 1 3 4
    k1=EL(i,6);
    k2=EL(i,7);
    k3=EL(i,10);

    kk=[k1 k2 k3];
    nzk=nnz(kk<0);

    if(nzk==3)
        yuzeybd(i,2)=mode(kk);
    elseif(nzk==2)
        c2=c2+1;
        nod=sort(EL(i,[1 3 4]));
        addi(c2,:)=[i nod kk(kk>0) 2];
    elseif (nzk==1 || nzk==0)
        kk=sort(kk(kk>0));
        c=c+1;
        ix(c)=kk(1);iy(c)=kk(2);iv(c)=1;
    else
        error('face 2');
    end

    % face 2 3 4
    k1=EL(i,8);
    k2=EL(i,9);
    k3=EL(i,10);

    kk=[k1 k2 k3];
    nzk=nnz(kk<0);

    if(nzk==3)
        yuzeybd(i,1)=mode(kk);
    elseif(nzk==2)
        c2=c2+1;
        nod=sort(EL(i,[2 3 4]));
        addi(c2,:)=[i nod kk(kk>0) 1];
    elseif (nzk==1 || nzk==0)
        kk=sort(kk(kk>0));
        c=c+1;
        ix(c)=kk(1);iy(c)=kk(2);iv(c)=1;
    else
        error('face 1');
    end
end

Y1=sparse(ix,iy,iv,totkenar,totkenar);
[ix,iy,iv]=find(Y1);

iv=1:length(iv);
Y1=sparse(ix,iy,iv,totkenar,totkenar);
totyuzey1=length(iv);

if(c2>0)
    ix=[];iy=[];iv=[];
    addj=addi(:,1:4);
    c=0;
    for i=1:size(addi,1)
        al1=addj(i,2:4);
        for j=1:size(addi,1)
            if(i==j)
                continue;
            end

            al2=addj(j,2:4);

            bak=ismember(al1,al2);
            if(nnz(bak)==3)
                kk=sort([addi(i,1) addi(j,1)]);

                c=c+1;
                ix(c)=kk(1);iy(c)=kk(2);iv(c)=1;
            end
        end
    end

    Y2=sparse(ix,iy,iv,totkenar,totkenar);
    [ix,iy,iv]=find(Y2);
    totyuzey2=length(iv);
    iv=1:length(iv);
    Y2=sparse(ix,iy,iv,totkenar,totkenar);

    for i=1:size(addi,1)
        al1=addj(i,2:4);
        for j=i:size(addi,1)
            if(i==j)
                continue;
            end

            al2=addj(j,2:4);

            bak=ismember(al1,al2);
            if(nnz(bak)==3)
                ii1=addi(i,1);
                ii2=addi(j,1);

                [ii,ind]=sort([ii1 ii2]);
                ii1=ii(1);
                ii2=ii(2);

                jj=[i j];
                jj=jj(ind);

                jj1=addi(jj(1),6);
                jj2=addi(jj(2),6);
                % yuzeybd holds boundary codes (negative) and face numbers (positive)
                yuzeybd(ii1,jj1)=full(Y2(ii1,ii2))+totyuzey1;
                yuzeybd(ii2,jj2)=full(Y2(ii1,ii2))+totyuzey1;
            end
        end
    end

    totyuzey=totyuzey1+totyuzey2;
else
    totyuzey=totyuzey1;
end

nz1=nnz(yuzeybd<0);

fprintf("\n %d surfaces are on the boundary and %d surfaces are inside\n", nz1,totyuzey);

EL=[EL zeros(size(EL,1),4)];

for ii=1:size(EL,1)
    nler=eleman(1:4,ii);

    kler=zeros(1,6);

    cc=0;
    for i=1:3
        for j=i+1:4
            cc=cc+1;
            kler(cc)=full(K2(nler(i),nler(j)));
        end
    end

    kler2=zeros(1,4);
    for i=1:4
        if(i==1)
            al=kler([4 5 6]);
            sw=1;
        elseif(i==2)
            al=kler([2 3 6]);
            sw=2;
        elseif(i==3)
            al=kler([1 3 5]);
            sw=3;
        elseif(i==4)
            al=kler([1 2 4]);
            sw=4;
        end

        al(al<0)=0;

        if(nnz(al)>1)
            al=sort(al(al>0));
            kler2(i)=full(Y1(al(1),al(2)));
        elseif(nnz(al)==1)
            kler2(i)=yuzeybd(ii,sw);
            if(kler2(i)==0)
                error('0 index');
            end
        else
            kler2(i)=yuzeybd(ii,sw);
            if(kler2(i)==0)
                error('0 index');
            end
        end
    end

    EL(ii,16:19)=kler2;
end

end
