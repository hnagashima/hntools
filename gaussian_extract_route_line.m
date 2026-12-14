function routeLine = gaussian_extract_route_line(jobText)
% Gaussian job text から route line (# で始まる部分) を抽出する

lines = regexp(jobText, '\r\n|\n|\r', 'split');
routeLine = "";

for i = 1:numel(lines)
    line = strtrim(lines{i});
    if startsWith(line, '#')
        buf = string(line);

        % route section の続き行を連結
        for j = i+1:numel(lines)
            lj = strtrim(lines{j});

            % 空行で route section 終了
            if isempty(lj)
                break
            end

            % Gaussian 出力の区切りっぽい線でも終了
            if all(lj == '-')
                break
            end

            buf = buf + " " + string(lj);
        end

        routeLine = regexprep(buf, '\s+', ' ');
        routeLine = strtrim(routeLine);
        return
    end
end
end