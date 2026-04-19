% H is parity-check matrix
% Создадим словарь
function dict = CreateDict(H)
 [~, bits] = size(H);

 if isempty(bits)
     warning('Errors have not been fixed. Giving up ...')
 end
     
 dict = containers.Map('KeyType', 'int32', 'ValueType', 'any');
 for I = 1:bits
        % Находим все строки, где в этом столбeц 1
        c = find(H(:, I) == 1);
        dict(I) = c;  % сохраняем для бита I список номеров строк
 end
end