function E = gaussian_extract_final_energy(jobText)
% job text から最終エネルギーを Hartree で返す
%
% 優先順位:
%   1) archive 部の HF=
%   2) SCF Done:
%   3) ONIOM / MP2 / etc は必要なら後で拡張

E = NaN;

% まず archive の HF= を後ろから探す
tok = regexp(jobText, 'HF=([-+]?\d+\.\d+)', 'tokens');
if ~isempty(tok)
    E = str2double(tok{end}{1});
    return
end

% 次に SCF Done
tok = regexp(jobText, 'SCF Done:\s+E\([RU]?[A-Z0-9]+\)\s*=\s*([-+]?\d+\.\d+)', 'tokens');
if ~isempty(tok)
    E = str2double(tok{end}{1});
    return
end

% 参考: 必要なら以下を追加
% MP2=
% EUMP2 =
% CCSD(T)=
% etc.

end