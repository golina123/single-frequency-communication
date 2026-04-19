function [K] = demapper(coords, type)
switch type
    case 'BPSK'  
        K = real(coords) > 0; 
        K = double(K);
      
    case 'QPSK'
        N = length(coords); 
        K = zeros(1, 2 * N);
        
        QAM = [2, 0, 1, 3];
        points = [1+1i, -1+1i, -1-1i, 1-1i]; 
        for i = 1:N
            [~, idx] = min(abs(points - coords(i)));
            v = QAM(idx);
            K(2*i-1) = floor(v / 2);
            K(2*i) = mod(v, 2);
        end
        
    case 'QAM16'
        N = length(coords);
        K = zeros(1, 4 * N);
        norm = 1/sqrt(10);  % нормировка
        level = [-3, -1, 3, 1]*norm;
        points = [];
        % Q: -3->[0,0], -1->[0,1], 1->[1,1], 3->[1,0]
        for I = level
            for Q = level
                points = [points, complex(I, Q)];
            end
        end
       

        I_bit1 = [0, 0, 1, 1];  % первый бит I 
        I_bit2 = [0, 1, 0, 1];  % второй бит I 
        Q_bit1 = [1, 1, 0, 0];  % первый бит Q 
        Q_bit2 = [0, 1, 0, 1];  % второй бит Q 
        
        %все точки
        for i = 1:N
            [~, idx] = min(abs(points - coords(i)));
            
            I_idx = floor((idx-1) / 4) + 1;  
            Q_idx = mod(idx-1, 4) + 1;  
            
            K(4*i-3) = I_bit1(I_idx);
            K(4*i-2) = I_bit2(I_idx);
            K(4*i-1) = Q_bit1(Q_idx);
            K(4*i)   = Q_bit2(Q_idx);
        end
        
    otherwise
        error('Неподдерживаемый тип созвездия');
end
end