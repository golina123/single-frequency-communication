% Вычисляет количество невыполненных проверок для каждого бита - это его
% элементы
function failedPairCheck = CalculateScores(syndrome, dictOr)
    failedPairCheck = zeros(1, length(dictOr));
    M = length(syndrome);
    for I = 1:length(dictOr)
        checks = dictOr(I); %список проверок для бита
        
        if isempty(checks)
            continue;
        end
        k = length(checks);
        checks = checks(:)';
        for J = 1:k % Считаем, сколько из этих проверок не выполнились 
            c = checks(J);
            if c >= 1 && c <= M
                if syndrome(c) == 1 %нашли 1 в элементах синдрома
                    failedPairCheck(I) = failedPairCheck(I) + 1;
                else
                   failedPairCheck(I) = failedPairCheck(I) - 1;  
                end
            else
                fprintf('индекс c=%d вне диапазона [1, %d]\n', c, M);
                continue;
            end
        end
    end
end

