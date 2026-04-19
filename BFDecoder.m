function correctWord = BFDecoder(codeWord, maxIterations, H)


% Inputs:
% codeWord is recieved word that may have errors
% maxIteration is a way to stop if errors can not be fixed
% H - is a parity check matrix
% Outputs:
% correctWord is a codeword that yields zero syndrome.

    % specify same global variable name in outside code to change default
    % level

    persistent  isHighDebugLevel            
    if isempty(isHighDebugLevel)
        isHighDebugLevel = false;
    end


    % Bit-Flipping LDPC decoder proposed by Gallager
    % preparation: convert parity-check matrix into some structure of your
    % choice
    % for example, you can use dictionary and map every bit of the syndrome
    % to the bits of received word that participate in parity check for
    % this bit
    % https://www.mathworks.com/help/matlab/ref/dictionary.html
    %
    % For Matlab before 2023b. Code should be easy convertable to it.
    % https://www.mathworks.com/help/matlab/ref/containers.map.html
    % Consider what values should be put in container (Map or Cell) to find
    % scores. The keys correspond to a bit number.    
    
    
    dictOr = CreateDict(H); 
    check_Word = codeWord;

    iter_num = 0;
    syndrome = [];

    prev_syndromes = zeros(5, size(H,1));
    prev_idx = 1;
    t_start = tic;

    while (true)
        % A Practical Guide to Error-Control Coding using Matlab p 259-260
        
                                  % Calculate syndrome
	    syndrome = mod(H * double(check_Word(:)), 2);

                                % Check syndrome
    	if (sum(syndrome) == 0)	   
	       break;
        end

        iter_num = iter_num + 1;

        %проверка на цикл
        prev_syndromes(prev_idx, :) = syndrome';
        prev_idx = mod(prev_idx, 5) + 1;
        
        if iter_num > 10
            % повторяется ли синдром
            for i = 1:4
                if isequal(prev_syndromes(i,:), prev_syndromes(5,:))
                    correctWord = check_Word;
                    return;
                end
            end
        end

        % Count the number of failed and successful parity checks for each codeword bit
        failedPairCheck = CalculateScores(syndrome, dictOr);

        % Flip the bits according to some rule (e.g. the bit with most failed checks)   
        check_Word = DecisionMaking(check_Word, failedPairCheck, iter_num); 

        if toc(t_start) > 0.5
            fprintf('  Таймаут после %d итераций\n', iter_num);
            break;
        end

        % exit if maximum number of iterations is reached
        if iter_num == maxIterations
            break
        end
    end
    
    correctWord = check_Word;

    if sum(syndrome) ~= 0 && isHighDebugLevel
        warning('Errors have not been fixed. Giving up ...')
    end
end




