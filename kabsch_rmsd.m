
function [rmsd, Pfit, R, t] = kabsch_rmsd(P, Q)
%KABSCH_RMSD
% P, Q : N x 3
% Q を P に最適重ね合わせした RMSD を返す

if size(P,1) ~= size(Q,1) || size(P,2) ~= 3 || size(Q,2) ~= 3
    error('P and Q must be N x 3 with same N.');
end

Pc = mean(P,1);
Qc = mean(Q,1);

P0 = P - Pc;
Q0 = Q - Qc;

H = Q0.' * P0;
[U,~,V] = svd(H);

d = sign(det(V*U.'));
D = diag([1 1 d]);

R = V * D * U.';
Qrot = Q0 * R;

Pfit = Qrot + Pc;
t = Pc.' - R * Qc.';

diff = P - Pfit;
rmsd = sqrt(mean(sum(diff.^2, 2)));

end