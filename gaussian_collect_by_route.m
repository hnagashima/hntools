function T = gaussian_collect_by_route(folderPath, routeQuery, varargin)
%GAUSSIAN_COLLECT_BY_ROUTE
% 指定フォルダ内の Gaussian 出力ファイル (*.out, *.log) から,
% 指定 route line にマッチする job の最終エネルギーを収集する。
%
% T = gaussian_collect_by_route(folderPath, routeQuery)
%
% Inputs
%   folderPath  : 対象フォルダ
%   routeQuery  : route line を識別する文字列または string/cellstr
%                 例:
%                   "opt epr-iii"
%                   ["opt","epr-iii"]
%
% Name-Value
%   "Recursive"             : true/false (default=false)
%   "RequireNormalTermination" : true/false (default=true)
%   "MatchMode"             : "allTokens" or "contains" (default="allTokens")
%   "FilePattern"           : "*.out" (default), "*.log", etc
%   "Verbose"               : true/false (default=true)
%
% Output
%   T : table
%       File, JobIndex, RouteLine, EnergyHartree, NormalTermination, Status

p = inputParser;
addRequired(p, 'folderPath', @(x)ischar(x) || isstring(x));
addRequired(p, 'routeQuery');
addParameter(p, 'Recursive', false, @(x)islogical(x) && isscalar(x));
addParameter(p, 'RequireNormalTermination', true, @(x)islogical(x) && isscalar(x));
addParameter(p, 'MatchMode', "allTokens", @(x)any(validatestring(string(x), ["allTokens","contains"])));
addParameter(p, 'FilePattern', "*.out", @(x)ischar(x) || isstring(x));
addParameter(p, 'Verbose', true, @(x)islogical(x) && isscalar(x));
parse(p, folderPath, routeQuery, varargin{:});
opt = p.Results;

folderPath = char(folderPath);
filePattern = char(opt.FilePattern);

if opt.Recursive
    files = dir(fullfile(folderPath, '**', filePattern));
else
    files = dir(fullfile(folderPath, filePattern));
end

% .log も欲しければ追加で集める
if strcmpi(filePattern, '*.out')
    if opt.Recursive
        files2 = dir(fullfile(folderPath, '**', '*.log'));
    else
        files2 = dir(fullfile(folderPath, '*.log'));
    end
    files = [files; files2];
end

n = numel(files);
rows = cell(n, 6);

for i = 1:n
    fpath = fullfile(files(i).folder, files(i).name);
    try
        jobs = gaussian_parse_link1_jobs(fpath);

        matched = false;
        selectedIdx = NaN;
        selectedRoute = "";
        selectedEnergy = NaN;
        selectedTerm = false;
        status = "No matched route";

        for j = numel(jobs):-1:1   % 後ろから探す: 最後に実行された job を優先
            rt = jobs(j).RouteLine;
            if route_line_matches(rt, routeQuery, opt.MatchMode)
                matched = true;

                if opt.RequireNormalTermination && ~jobs(j).NormalTermination
                    status = "Matched route but not normally terminated";
                    continue
                end

                if ~isnan(jobs(j).EnergyHartree)
                    selectedIdx = j;
                    selectedRoute = rt;
                    selectedEnergy = jobs(j).EnergyHartree;
                    selectedTerm = jobs(j).NormalTermination;
                    status = "OK";
                    break
                else
                    status = "Matched route but energy not found";
                end
            end
        end

        if ~matched
            warning('gaussian:RouteNotFound', ...
                'Route not found in file: %s', fpath);
        elseif isnan(selectedEnergy) && opt.Verbose
            warning('gaussian:NoUsableEnergy', ...
                'Matched route found but usable energy not obtained: %s', fpath);
        end

        rows(i,:) = {fpath, selectedIdx, char(selectedRoute), selectedEnergy, selectedTerm, char(status)};

    catch ME
        warning('gaussian:ParseFailed', ...
            'Failed to parse file: %s\n%s', fpath, ME.message);
        rows(i,:) = {fpath, NaN, '', NaN, false, ['ERROR: ' ME.message]};
    end
end

T = cell2table(rows, 'VariableNames', ...
    {'File','JobIndex','RouteLine','EnergyHartree','NormalTermination','Status'});

% 取得成功分だけ relative energy と Boltzmann を追加
ok = isfinite(T.EnergyHartree);
if any(ok)
    E = T.EnergyHartree(ok);
    Emin = min(E);
    dE_h = E - Emin;
    dE_kJmol = dE_h * 2625.49962;
    T.RelEnergy_kJmol = nan(height(T),1);
    T.RelEnergy_kJmol(ok) = dE_kJmol;
    T.RelEnergy_Hartree = dE_h;
else
    T.RelEnergy_kJmol = nan(height(T),1);
    T.RelEnergy_Hartree = nan(height(T),1);
end

end

function tf = route_line_matches(routeLine, routeQuery, matchMode)
routeNorm = normalize_route_line(routeLine);

if isstring(routeQuery) || ischar(routeQuery)
    q = string(routeQuery);
    if isscalar(q)
        if matchMode == "contains"
            tf = contains(routeNorm, normalize_route_line(q));
        else
            tokens = split(normalize_route_line(q));
            tokens = tokens(strlength(tokens) > 0);
            tf = all(arrayfun(@(t) contains(routeNorm, t), tokens));
        end
    else
        tokens = normalize_route_line(join(q, " "));
        tokens = split(tokens);
        tokens = tokens(strlength(tokens) > 0);
        tf = all(arrayfun(@(t) contains(routeNorm, t), tokens));
    end
elseif iscell(routeQuery)
    tokens = string(routeQuery);
    tokens = arrayfun(@normalize_route_line, tokens);
    tf = all(arrayfun(@(t) contains(routeNorm, t), tokens));
else
    error('routeQuery must be char, string, string array, or cellstr.');
end
end

function s = normalize_route_line(s)
s = lower(string(s));
s = regexprep(s, '\s+', ' ');
s = strtrim(s);
end