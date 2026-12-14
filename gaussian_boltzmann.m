function B = gaussian_boltzmann(Ehartree, temperature)
% Hartree のエネルギー列からボルツマン分布を計算
%
% B = gaussian_boltzmann(Ehartree, temperature)
%
% Output fields:
%   .Ehartree
%   .dE_hartree
%   .dE_kJmol
%   .weights
%   .partitionFunction

if nargin < 2
    temperature = 298.15;
end

E = Ehartree(:);
ok = isfinite(E);
if ~any(ok)
    error('No finite energies were provided.');
end

E0 = min(E(ok));
dE_h = E - E0;
dE_kJmol = dE_h * 2625.49962;

R = 8.31446261815324e-3; % kJ mol^-1 K^-1
w = exp(-dE_kJmol ./ (R * temperature));
w(~ok) = NaN;

Z = nansum(w);
p = w ./ Z;

B = struct();
B.Ehartree = E;
B.dE_hartree = dE_h;
B.dE_kJmol = dE_kJmol;
B.weights = p;
B.partitionFunction = Z;
B.temperature = temperature;
end