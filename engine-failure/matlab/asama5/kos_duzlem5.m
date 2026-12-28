function S = kos_duzlem5(m, L)
%KOS_DUZLEM5  kos_duzlem.m'nin kopyası, hızlı yeniden başlatma kapalı (Fcn bloğundaki xb ve vb her koşuda değişsin).
% L'deki her değişken takımı için Simulink modelini koşar; varış değerlerini döndürür.
for i = numel(L):-1:1
    si(i) = Simulink.SimulationInput(m);
    for a = fieldnames(L{i})'
        d = L{i}.(a{1});  if isnumeric(d), d(isinf(d)) = 1e6;  si(i) = si(i).setVariable(a{1}, d, 'Workspace', m); end
    end
end
o = sim(si, 'ShowProgress', 'off');
for i = numel(L):-1:1
    if ~isempty(o(i).ErrorMessage), error('Simulink koşusu %d: %s', i, o(i).ErrorMessage); end
    al = @(k) son(o(i).yout{k}.Values.Data);
    c = al(1);  h = al(2);
    S(i) = struct('t', o(i).tout(end), 'x', c(1), 'y', c(2), 'vx', h(1), 'vy', -h(2), 'th', al(3)*180/pi, 'u', al(4), 'n', al(5), ...
        'vardi', strcmp(char(o(i).SimulationMetadata.ExecutionInfo.StopEvent), 'ModelStop'));
end
end
function v = son(d)
d = squeeze(double(d));  if isvector(d), v = d(end); elseif size(d,1) == 2, v = d(:,end); else, v = d(end,:)'; end
end
