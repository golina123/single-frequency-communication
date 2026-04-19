function M = mapper(bits, type)
switch type
    case 'BPSK'  
        M = 2*bits - 1; 
        M = M(:);
    case 'QPSK'
        N = floor(length(bits)/2);
        M = zeros(1, N);
        norm = 1/sqrt(2);
        QAM = [2, 0, 1, 3];  
        points = [1+1i, -1+1i, -1-1i, 1-1i]  * norm ;  %сопоставляем каждой паре бит точку 
        %         10      00     01    11
        for a = 1:N
            pair = bits(2*a - 1) * 2 + bits(2*a);
            I = find(QAM == pair);
            M(a) = points(I);
        end
        M = M(:);
    case 'QAM16'
        N = floor(length(bits) / 4);
        M = zeros(1, N);
        QAM_I = [0, 1, 3, 2];  % для I
        QAM_Q = [2, 3, 1, 0];  % для Q 
        norm = 1/sqrt(10);
        level = [-3, -1, 1, 3]  * norm;
        
        for a = 1:N
            b0 = bits(4*a - 3);
            b1 = bits(4*a - 2);
            b2 = bits(4*a - 1);
            b3 = bits(4*a);  
            
            I_val = b0*2 + b1;
            I_idx = find(QAM_I == I_val);
            Q_val = b2*2 + b3;
            Q_idx = find(QAM_Q == Q_val);
            
            M(a) = complex(level(I_idx), level(Q_idx));
           end
           M = M(:);
    otherwise
        error('Неподдерживаемый тип созвездия');
    end
end


