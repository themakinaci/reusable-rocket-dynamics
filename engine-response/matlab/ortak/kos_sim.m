function S = kos_sim(m, L)
%KOS_SIM  Hücre dizisi L'deki her değişken takımı için modeli koşar.
for i = numel(L):-1:1
    si(i) = Simulink.SimulationInput(m);
    for a = fieldnames(L{i})'
        d = L{i}.(a{1});
        if isnumeric(d), si(i) = si(i).setVariable(a{1}, d, 'Workspace', m); end
    end
end
o = sim(si, 'ShowProgress', 'off');
for i = numel(L):-1:1
    if ~isempty(o(i).ErrorMessage), error('Simulink koşusu %d: %s', i, o(i).ErrorMessage); end
    if ~strcmp(char(o(i).SimulationMetadata.ExecutionInfo.StopEvent), 'ModelStop')
        error('Koşu %d olayla bitmedi.', i);
    end
    al = @(k) double(squeeze(o(i).yout{k}.Values.Data));
    r = struct();
    r.t = o(i).tout;  r.y = al(1);  r.v = al(2);  r.u = al(3);
    ates = al(4);  t4 = o(i).yout{4}.Values.Time;      % mantıksal kaydın kendi zaman ekseni
    if o(i).yout.numElements > 4, r.m = al(5); else, r.m = 126*ones(size(r.t)); end
    j = find(ates > 0.5, 1);
    if isempty(j), r.t_ates = NaN; else, r.t_ates = t4(j); end
    S(i) = bitis(r);
end
end
