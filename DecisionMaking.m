function correctWord = DecisionMaking(codeWord, failedPairCheck, iter_num)
    correctWord = codeWord;
    t = min(3, 1 + floor(iter_num/5));
              % находим макс. количество невып. проверок
    maxFailed = max(failedPairCheck);
    
     % Если макс. знач. > 0, переворачиваем все биты с этим значением
    if maxFailed > t
        bits_flip = find(failedPairCheck == maxFailed);
         max_flip = max(1, round(length(codeWord) * 0.02));  
        
        if length(bits_flip) >= max_flip
            [~, idx] = sort(failedPairCheck(bits_flip), 'descend');
            bits_flip = bits_flip(idx(1:max_flip));
        end
        correctWord(bits_flip) = ~codeWord(bits_flip);
    end
end