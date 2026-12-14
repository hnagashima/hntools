function maskMethylH = gaussian_identify_methyl_hydrogens(elements, bonds)
%GAUSSIAN_IDENTIFY_METHYL_HYDROGENS
% CH3 の3つのHを true にする
%
% 定義:
%   - H が C に1本だけ結合
%   - その C に H がちょうど3つ結合

n = numel(elements);
maskMethylH = false(n,1);

for i = 1:n
    if elements(i) ~= "H"
        continue
    end

    nbr = find(bonds(i,:));
    if numel(nbr) ~= 1
        continue
    end

    c = nbr(1);
    if elements(c) ~= "C"
        continue
    end

    nbrC = find(bonds(c,:));
    Hnbr = nbrC(elements(nbrC) == "H");

    if numel(Hnbr) == 3
        maskMethylH(i) = true;
    end
end

end