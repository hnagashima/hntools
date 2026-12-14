function G = gaussian_read_final_geometry(filePath)
%GAUSSIAN_READ_FINAL_GEOMETRY
% Gaussian output から最後の Standard orientation を読む
%
% Output:
%   G.Elements   : string array (N x 1)
%   G.AtomicNum  : double      (N x 1)
%   G.Coord      : double      (N x 3) [Angstrom]
%   G.File       : string

txt = fileread(filePath);

% 最後の Standard orientation ブロックを取る
pat = ['Standard orientation:\s*' ...
       '---------------------------------------------------------------------\s*' ...
       'Center\s+Atomic\s+Atomic\s+Coordinates\s+\(Angstroms\)\s*' ...
       'Number\s+Number\s+Type\s+X\s+Y\s+Z\s*' ...
       '---------------------------------------------------------------------\s*' ...
       '([\s\S]*?)' ...
       '---------------------------------------------------------------------'];

tok = regexp(txt, pat, 'tokens');

if isempty(tok)
    error('No Standard orientation block found: %s', filePath);
end

block = tok{end}{1};
lines = regexp(strtrim(block), '\r\n|\n|\r', 'split');

atomicNum = [];
coord = [];

for i = 1:numel(lines)
    line = strtrim(lines{i});
    if isempty(line)
        continue
    end

    nums = sscanf(line, '%f');
    % 典型的には:
    % center  atomicNum  atomicType   x   y   z
    if numel(nums) >= 6
        atomicNum(end+1,1) = nums(2); %#ok<AGROW>
        coord(end+1,1:3) = nums(4:6).'; %#ok<AGROW>
    end
end

if isempty(atomicNum)
    error('Failed to parse final geometry: %s', filePath);
end

elements = arrayfun(@atomic_number_to_symbol, atomicNum, 'UniformOutput', false);

G = struct();
G.File = string(filePath);
G.AtomicNum = atomicNum;
G.Elements = string(elements(:));
G.Coord = coord;

end

function sym = atomic_number_to_symbol(Z)
tbl = { ...
    '', ...
    'H','He', ...
    'Li','Be','B','C','N','O','F','Ne', ...
    'Na','Mg','Al','Si','P','S','Cl','Ar', ...
    'K','Ca', ...
    'Sc','Ti','V','Cr','Mn','Fe','Co','Ni','Cu','Zn', ...
    'Ga','Ge','As','Se','Br','Kr', ...
    'Rb','Sr','Y','Zr','Nb','Mo','Tc','Ru','Rh','Pd','Ag','Cd', ...
    'In','Sn','Sb','Te','I','Xe'};
if Z >= 1 && Z <= numel(tbl)-1
    sym = tbl{Z+1};
else
    sym = sprintf('Z%d', Z);
end
end