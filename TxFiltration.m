% Фильтрация
%> @file Filtration.m
% =========================================================================
%> @brief Фильтрация
%> @param sig входной сигнал сигнал
%> @param coeff коэффиценты фильтра
%> @param sps число выборок на символ
%> @return filtsig отфильтрованный сигнал 
% =========================================================================
function filtsig = TxFiltration(sig, coeff, sps)
    l = length(sig);
    icrease_coef = zeros(1, sps * l);
    icrease_coef(1:sps:end) = sig; % теперь между отсч. сигнала по sps-1 нулей

    t = (0 : 1 : sps*l/2); % normalized time
    n = length(t);
    L = length(icrease_coef) + length(coeff) - 1;
    conv = zeros(1, L);
    
    %свёртка
    %x(t) = summ_m(a_m * g_t(t - mTs))
    %coeff - фильтрб icrease_coef - сигнал
    for i = 1:L
        summ = 0;
        for j = 1:length(icrease_coef)
            idx = i - j + 1;
            if idx >= 1 && idx <= length(coeff)
                summ = summ + coeff(idx)* icrease_coef(j);
            end
        end
        conv(i) = summ;
    end
    filtsig= conv(1:length(icrease_coef));
    %delay = (numel(coeff) - 1) / sps;
    % TODO perform RX filtration

    %filtsig = conv(1:end-delay);
end 