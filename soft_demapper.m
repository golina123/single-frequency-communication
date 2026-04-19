function soft_dem = soft_demapper(signal, noise_var, type)
%   noise_var это дисперсия шума
% y = x + n
switch type
    case 'BPSK'  
        % 0 -> -1,  1 -> 1
        soft_dem  = (-4*real(signal)) / noise_var;
        soft_dem = real(soft_dem);
    case 'QPSK'
        N = length(signal);
        LLR_re = zeros(1, N);
        LLR_im = zeros(1, N);
        norm = 1/sqrt(2);
        M0 = [1 + 1i, -1 + 1i] * norm; % 10 00 Q>0
        M1 = [1 - 1i, -1-1i] * norm; % 11 01 младшие  биты одинаковы
        S0 = [-1 + 1i, -1-1i] * norm; %00 01 I < 0
        S1 = [1 - 1i,  1 + 1i ] * norm; % 11 10 старшие биты одинаковы
        
         %points = [1+1i, -1+1i, -1-1i, 1-1i]  * norm ; 
        %         10      00     01    11

        for i = 1:N
            LLR_re(i) = summar(S0, S1, signal(i), noise_var);
            LLR_im (i) = summar(M0, M1, signal(i), noise_var);

        end
         % чередуем I и Q биты
        soft_dem = zeros(1, 2*N);
        soft_dem(1:2:end) = LLR_re;
        soft_dem(2:2:end) = LLR_im ;
        soft_dem = real(soft_dem);
    case 'QAM16'
        star = zeros(1, 16);
        N = length(signal);
        soft_dem = zeros(1, 4*N);
        LLR = zeros(4, N);
        norm = 1/sqrt(10);  % (1^2+3^2+1^2+3^2)/4 * 2 = 10
        I = [-3, -1, 1, 3] * norm;  
        Q = [-3, -1, 1, 3] * norm;

        % Генерируем все 16 точек
        idx = 1;
        for i = 1:4
            for q = 1:4
                star(idx) = I(i) + 1i*Q(q);
                idx = idx + 1;
            end
        end

        re = real(star);
        im = imag(star);
      
        % Определяем пары масок для каждого бита Q = imag, I = real
        % 00 = -3, 01 = -1, 11 = 1, 10 = 3 первая 1, значит число в полож.
        %  действ. полуплоскости 
        % 00 = -3i, 01 = -i, 11 = i, 10 = 3i первая 1, значит число в
        % отрицательной полуплоскости
        bit_masks = {
            (re > 0), (re < 0);           % знак I (0: I>0, 1: I<0)
            (abs(re) == norm), (abs(re) == 3*norm);    %(1: |I|=1, 0: |I|=3)  
            (im < 0), (im > 0);   %знак Q(0: Q<0, 1: Q>0)
            (abs(im) == norm), (abs(im) == 3*norm)  % (1: |Q|=1, 0: |Q|=3) 
        };
        
            % Вычисляем LLR для всех битов
        for b = 1:4
            S0 = star(bit_masks{b, 1});
            S1 = star(bit_masks{b, 2});
            for i = 1:N
                LLR(b, i) = summar16(S0, S1, signal(i), noise_var);
            end
        end
        
         % чередуем I и Q биты
        soft_dem(1:4:end) = LLR(1, :);
        soft_dem(2:4:end) = LLR(2, :);
        soft_dem(3:4:end) = LLR(3, :);
        soft_dem(4:4:end) = LLR(4, :);
        soft_dem = real(soft_dem);
    otherwise
        error('Неподдерживаемый тип модуляции');
end
end

function L = summar(s0, s1, x, noise_var)
    rs0 = zeros(1,length(s0));    
    rs1 = zeros(1,length(s1));
    for k = 1:length(s0)
        rs0(k) = abs(x - s0(k))^2;
        rs1(k) = abs(x - s1(k))^2;
    end
    L = (sum(rs1) - sum(rs0))/noise_var;
end

function L = summar16(s0, s1, x, noise_var)
    
    min_dist0 = min(abs(x - s0).^2);
    min_dist1 = min(abs(x - s1).^2);
    L = (min_dist0 - min_dist1) /2/ noise_var;
end
