function jobs = gaussian_parse_link1_jobs(filePath)
% 1つの Gaussian 出力を Link1 job ごとに分割して構造体配列にする

txt = fileread(filePath);

% "Entering Link 1" の位置を基準に分ける
startIdx = regexp(txt, 'Entering Link 1', 'start');

if isempty(startIdx)
    % Link1 区切りがなくても単一ジョブとして扱う
    blocks = {txt};
else
    blocks = cell(numel(startIdx),1);
    for k = 1:numel(startIdx)
        i1 = startIdx(k);
        if k < numel(startIdx)
            i2 = startIdx(k+1) - 1;
        else
            i2 = numel(txt);
        end
        blocks{k} = txt(i1:i2);
    end
end

jobs = repmat(struct( ...
    'JobIndex', NaN, ...
    'RouteLine', "", ...
    'NormalTermination', false, ...
    'EnergyHartree', NaN, ...
    'Text', "" ), numel(blocks), 1);

for k = 1:numel(blocks)
    b = blocks{k};
    jobs(k).JobIndex = k;
    jobs(k).Text = string(b);
    jobs(k).RouteLine = gaussian_extract_route_line(b);
    jobs(k).NormalTermination = contains(b, 'Normal termination of Gaussian');
    jobs(k).EnergyHartree = gaussian_extract_final_energy(b);
end
end