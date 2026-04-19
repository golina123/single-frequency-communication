% Генерация коэффицентов (импульсной характеристики)для фильтра корень 
% из приподнятого косинуса
%> @file sqRCcoeff.m
% =========================================================================
%> @brief Генерация коэффицентов (импульсной характеристики)для фильтра корень 
%> из приподнятого косинуса
%> @param span Длина фильтра в символах (количество боковых лепестков sinc, 
%> сумма с двух сторон)
%> @param sps Число выборок на символ
%> @param rolloff Коэффицент сглаживания (alfa)
%> @return coeff коэффиценты для фильтра корень из приподнятого косинуса
% =========================================================================
function coeff = sqRCcoeff (span, sps, rolloff)
    filterOrder = span*sps;
    delay = filterOrder/2;
    Ts = 1; %один период
    t = (-span/2 : Ts/sps : span/2);
    n = length(t);

    coeff = zeros(1, filterOrder+1);

    denom = 1-(4*rolloff*t/Ts).^2; 

    % find non-zero denominator indices
    idx = find(denom ~=0 & t ~= 0);%индексы с ненулевым знаменателем
    s1 = sin(pi * t(idx) * (1-rolloff) / Ts);
    c1 = cos(pi * (1 + rolloff)* t(idx)/Ts );
    a1 = 4 * rolloff * t(idx) / Ts;
    coeff(idx) = (s1 + a1 .* c1) ./ (pi * t(idx) ./ Ts) ./ denom(idx);

    % define point for t = 0;
    idx1 = find(t == 0);
    coeff(idx1) = (1 + rolloff * (4/pi -1)) / Ts;

    % define points for denominator zeros
    idx2 = find(denom == 0 & t ~= 0);%индексы с нулевым знаменателем
    coeff(idx2) = rolloff *((1 + 2/pi) * sin(pi/4/rolloff)  + (1 - 2/pi) * cos(pi/4/rolloff))/Ts/sqrt(2);

    % normalize coefficients
    coeff = coeff/sqrt(sum(coeff.^2));
end