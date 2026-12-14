function bonds = gaussian_infer_connectivity(elements, coord, scale)
%GAUSSIAN_INFER_CONNECTIVITY
% 距離 + 共価半径で簡易結合判定
%
% bonds(i,j)=true if bonded

if nargin < 3
    scale = 1.20;
end

n = numel(elements);
bonds = false(n,n);

r = arrayfun(@covalent_radius, elements);

for i = 1:n-1
    for j = i+1:n
        dij = norm(coord(i,:) - coord(j,:));
        cutoff = scale * (r(i) + r(j));
        if dij <= cutoff
            bonds(i,j) = true;
            bonds(j,i) = true;
        end
    end
end

end

function r = covalent_radius(el)
el = char(string(el));
switch el
    case 'H',  r = 0.31;
    case 'C',  r = 0.76;
    case 'N',  r = 0.71;
    case 'O',  r = 0.66;
    case 'F',  r = 0.57;
    case 'P',  r = 1.07;
    case 'S',  r = 1.05;
    case 'Cl', r = 1.02;
    case 'Br', r = 1.20;
    case 'I',  r = 1.39;
    case 'Fe', r = 1.32;
    case 'Co', r = 1.26;
    case 'Ni', r = 1.24;
    case 'Cu', r = 1.32;
    case 'Zn', r = 1.22;
    otherwise, r = 0.85;
end
end