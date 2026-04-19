function filtsig = RxFiltration(sig, coeff, sps, decim_factor)
   
    %decim_factor - коэфф. прореживания
    
    % TODO perform RX filtration

    l_sig = length(sig);
    l_coeff = length(coeff);
    L = l_sig + l_coeff - 1;
    conv = zeros(1, L);
    
    %свёртка
    %x(t) = summ_m(a_m * g_t(t - mTs)) сигнал на выходе передатчика:
    %x'(t)=x(t) + z(t) = summ_m(a_m * g_t(t - mTs)) + z(t) - сигнал на
    %стороне приёмника: имп. хар-ка фильтра передатчика = g_t(t)
    %свёртка y(t) = x'(t)*g_r(t)- Принятый сигнал сворач. с имп. хар-кой нек. фильтра
    
    for i = 1:L
        summ= 0;
        for j = 1:l_sig
            idx = i - j + 1;
            if idx >= 1 && idx <= l_coeff
                %y(i) = summ_j(x'(j) * g_r(i-j+1))
                summ = summ + sig(j)* coeff(l_coeff - idx + 1); %обратный фильтр для свёртки
            end
        end
        conv(i) = summ;
    end

    filtsig = conv(1:decim_factor:end);
    delay = (numel(coeff) - 1) / sps;
    % TODO perform RX filtration

    filtsig = filtsig(1:end-delay); % compensate for the filter's delay

end