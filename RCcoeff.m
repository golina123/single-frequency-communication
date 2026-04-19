% Генерация коэффицентов (импульсной характеристики) для фильтра 
% приподнятого косинуса
%> @file RCcoeff.m
% =========================================================================
%> @brief Генерация коэффицентов (импульсной характеристики)для фильтра 
%> приподнятого косинуса
%> @param span Длина фильтра в символах (количество боковых лепестков sinc, 
%> сумма с двух сторон) - кол-во целых периодов - симметричен
%> @param sps Число выборок на символ - период
%> @param rolloff Коэффицент сглаживания (alfa)
%> @return coeff Коэффиценты для фильтра приподнятый косинус
% =========================================================================
function coeff = RCcoeff (span, sps, rolloff)
    filterOrder = span*sps;% Импульсная характеристика содержит span*sps+1 отсчёт
    delay = filterOrder/2; % с одной стороны от 0
    Ts = 1; %один период
    t = (0 : Ts/sps : span/2); %TODO % normalized time
    n = length(t);
    coeff = zeros(1, n);% коэффициенты импульсной характеристики содержит span*sps+1 отсчёт
    
    % calculate denominator and find non-zero indices
    denom = 1-(2*rolloff*t/Ts).^2; 

    idx1 = find(denom ~=0 & t ~= 0);%индексы с ненулевым знаменателем

    coeff(idx1) = sin(pi * t(idx1) / Ts) ./ (pi * t(idx1)/Ts)...
        .* cos(pi * rolloff * t(idx1)/ Ts) ./ (1-(2*rolloff * t(idx1) / Ts).^2);
 
    coeff(1) = 1;
    % find zero indices
    idx2 = find(denom == 0 & t ~= 0);
  
    % fill in zero indices
    coeff(idx2) = (rolloff / 2) * sin(pi / (2 * rolloff)) * cos(pi / (2 * rolloff));

    pos_half = coeff;
    neg_half = fliplr(coeff(2:end));
    coeff = [neg_half, pos_half];
    
    % normalize coefficients!
    coeff = coeff/sqrt(sum(coeff.^2));
end