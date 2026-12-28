function [son] = evaluate_shape_function(i1,a,b,c,J,ok)
% Barycentric coordinate i1 of the tetrahedron (ok=1) or its gradient (ok=2)
%   a, b, c : coordinates in the reference element, L1=1-a-b-c, L2=a, L3=b, L4=c
%   J       : inverse of the Jacobian (3 x 3)
%   son     : scalar for ok=1, 3 x 1 gradient otherwise
% Deniz Varılsüha, Istanbul Technical University

if(ok==1)
    if(i1==1)
        son=1-a-b-c;
    elseif(i1==2)
        son=a;
    elseif(i1==3)
        son=b;
    elseif(i1==4)
        son=c;
    else
        error('i1 must be between 1 and 4');
    end
else
    if(i1==1)
        son=-J(:,1)-J(:,2)-J(:,3);
    elseif(i1==2)
        son=J(:,1);
    elseif(i1==3)
        son=J(:,2);
    elseif(i1==4)
        son=J(:,3);
    else
        error('i1 must be between 1 and 4');
    end
end

end
