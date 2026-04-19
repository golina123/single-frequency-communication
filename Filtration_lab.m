% Фильтрация.
% =========================================================================
%> Подготовка рабочего места
% =========================================================================
clear all; %> Отчистка workspace
close all; %> Закрытие рисунков
clc;       %> Отчистка Command Window

%%
% =========================================================================
%> Задача 1: Написать функцию, которая генерирует коэффиценты (импульсную 
%> характеристику)для фильтра приподнятый косинус.
%> Построить импульсную и частотную характеристику фильтра.
% =========================================================================
%> Длина фильтра в символах (число боковых лепестков sinc, сумма с двух сторон)
span = 20;
%> Число отсчётов на символ
sps  = 4;
%> Коэффицент сглаживания (alfa)
rolloff = 0.3;
% =====================================================================
%> @todo прописать функцию
impuls = RCcoeff (span, sps, rolloff);

%> @todo построить импульсную и частотную характеристику фильтра
figure(1);
hold on;

subplot(1,2,1);
t_x = (0 : 1/sps : span);

stem(t_x, impuls, 'LineWidth', 1.5);
xlabel('Время', 'FontSize', 12);
ylabel('Амплитуда', 'FontSize', 12);
title(sprintf('Имп. хар-ка приподнятого cos \n (a = %.1f, span = %d, sps = %d)', rolloff, span, sps), 'FontSize', 11);
grid on;
xlim([-1, span]);
hold off;

subplot(1,2,2);
hold on;
N_fft = 4096;
H_freq = fftshift(fft(impuls, N_fft)); 
f_x = (-0.5 : 1/N_fft : 0.5 - 1/N_fft) * sps;

plot(f_x, 20*log10(abs(H_freq) + eps), 'LineWidth', 1.5);
xlabel('Частота, f (символы/сек)', 'FontSize', 12);
ylabel('Амплитуда, дБ', 'FontSize', 12);
title(sprintf('АЧХ ф. приподнятый cos \n (a = %.1f, span = %d, sps = %d)', rolloff, span, sps), 'FontSize', 11);
grid on;
xlim([-sps/2, sps/2]);  % отображаем до частоты Найквиста
hold off;


% Сохраняем график
saveas(gcf, 'Имп. хар. и АЧХ приподнятого косинуса.png');

% =========================================================================
%> Проверка 1.
%> Сравнение со стандартной функцией
% =========================================================================
txfilter1 = comm.RaisedCosineTransmitFilter('RolloffFactor', rolloff, ...
                                           'FilterSpanInSymbols',span,...
                                           'OutputSamplesPerSymbol', sps, 'Shape', 'Normal');
check1 = coeffs(txfilter1);

if sum(abs(check1.Numerator-impuls))< 0.001 % Проверка совпадения форм 
                                              % Импульсных характеристик 
                                              % с заданной точностью
    ans = 'Проверка задачи 1 пройдена успешно'
else 
    err = 'Ошибка в задаче 1. Проверьте коэффиценты'
    ans = sum(abs(check1.Numerator-impuls))
end

%%
% =========================================================================
%> Задача 2: Написать функцию, которая генерирует коэффиценты (импульсную 
%> характеристику) для фильтра корень из приподнятого косинуса.
%> Построить импульсную и частотную характеристику фильтра.
%> Построить импульсную характеристику для корня, без корня и соответсвующий sinc 
%> на одном графике
% =========================================================================
%> Длина фильтра в символах (число боковых лепестков sinc, сумма с двух сторон)
span = 20;
%> Число выборок на символ
sps  = 2;
%> Коэффицент сглаживания (alfa)
rolloff = 0.2;
% =====================================================================
%> @todo прописать функцию
impuls2 = RCcoeff (span, sps, rolloff);
sqimpuls = sqRCcoeff (span, sps, rolloff);
%> @todo построить импульсную и частотную характеристику фильтра
figure(2);
hold on;

subplot(1,2,1);
sqt_x = (0 : 1/sps : span);

stem(sqt_x, sqimpuls, 'LineWidth', 1.5);
xlabel('Время', 'FontSize', 12);
ylabel('Амплитуда', 'FontSize', 12);
title(sprintf('Имп. хар. корня из \n приподнятого cos \n (a = %.1f, span = %d, sps = %d)', rolloff, span, sps), 'FontSize', 11);
grid on;
xlim([-1, span]);
hold off;

subplot(1,2,2);
hold on;
sqN_fft = 4096;
sqH_freq = fftshift(fft(sqimpuls, sqN_fft)); 
sqf_x = (-0.5 : 1/sqN_fft : 0.5 - 1/sqN_fft) * sps;

plot(sqf_x, 20*log10(abs(sqH_freq) + eps), 'LineWidth', 1.5);
xlabel('Частота, f (символы/сек)', 'FontSize', 12);
ylabel('Амплитуда, дБ', 'FontSize', 12);
title(sprintf('АЧХ ф. корень из \n приподнятого cos \n (a = %.1f, span = %d, sps = %d)', rolloff, span, sps), 'FontSize', 11);
grid on;
xlim([-sps/2, sps/2]);  % отображаем до частоты Найквиста
hold off;

 % Сохраняем график
saveas(gcf, ' Имп. хар. и АЧХ корня из приподнятого косинуса.png');  
% =========================================================================
%> Проверка 2.
%> Сравнение со стандартной функцией
% =========================================================================
txfilter2 = comm.RaisedCosineTransmitFilter('RolloffFactor', rolloff, ...
                                            'FilterSpanInSymbols',span,...
                                            'OutputSamplesPerSymbol', sps,...
                                            'Shape', 'Square root');
check2 = coeffs(txfilter2);


if sum(abs(check2.Numerator-sqimpuls))< 0.1 % Проверка совпадения форм 
                                          % Импульсных характеристик 
                                          % с заданной точностью
    ans = 'Проверка задачи 2 пройдена успешно'
else 
    err = 'Ошибка в задаче 2. Проверьте коэффиценты'
    ans = sum(abs(check2.Numerator-sqimpuls))
end

figure(3);
hold on;
t_axis = (0 : 1/sps : span);
stem(t_axis, sqimpuls, 'g', 'LineWidth', 2, 'DisplayName', 'Корень из RC');
stem(t_axis, impuls2, 'r', 'LineWidth', 1.2, 'DisplayName', 'RC фильтр');
sinc_vals = sin(pi*t_axis) ./ (pi*t_axis);
sinc_vals(t_axis == 0) = 1; 
sinc_vals = sinc_vals / sqrt(sum(sinc_vals.^2));
stem(t_axis, sinc_vals, 'y', 'LineWidth', 1.6, 'DisplayName', 'sinc');
xlabel('Время', 'FontSize', 12);
ylabel('Амплитуда', 'FontSize', 12);
title(sprintf('Сравнение фильтров (a=%.1f, span=%d, sps=%d)', rolloff, span, sps));
legend show; 
grid on;
xlim([-1, span/2]);
hold off;

% Сохраняем график
saveas(gcf, 'Сравнение фильтров.png');
%%
% =========================================================================
%> Задание 3. 
%> Напишите функцию фильтрации, которая работает в двух режимах: с
%> увеличением количества выборок на символ и без (повторная фильтрация)
%> @warning используется функция mapping из прошлых работ
% =========================================================================

span = 20;  
sps  = 4;    
rolloff = 0.2;

txfilter = comm.RaisedCosineTransmitFilter('RolloffFactor', rolloff, ...
                                            'FilterSpanInSymbols',span,...
                                            'OutputSamplesPerSymbol', sps,...
                                            'Shape', 'Square root');
sqimpuls = sqRCcoeff(span, sps, rolloff);

bits = randi([0 1], 1, 1000); % генерация бит
sig = mapper(bits, 'QPSK');       % USE YOUR MAPPER!!!
%sig = qammod(bits, 4);
filtsign = TxFiltration(sig, sqimpuls, sps);
% =====================================================================
%> Проверка 3.1
%> Проверяем корректность работы ф-ии с передескретизацией со станднартной функцией.
% =====================================================================
check3 = txfilter(sig).';

if sum(abs(check3-filtsign))< 0.1 % Проверка совпадения форм 
                                  % Импульсных характеристик 
                                  % с заданной точностью
    ans = 'Проверка задачи 3.1 пройдена успешно'
else 
    err = 'Ошибка в задаче 3.1. Проверьте фильтр'
    ans = sum(abs(check3-filtsign));
end


%%
% =====================================================================
%> Проверка 3.2
%> Проверяем корректность работы ф-ии без передескретизации со стандартной функцией.
% =====================================================================

filtsign2 = RxFiltration(filtsign, sqimpuls, sps, sps);
rxfilter = comm.RaisedCosineReceiveFilter('RolloffFactor', rolloff, ...
                                          'FilterSpanInSymbols',span,...
                                          'InputSamplesPerSymbol', sps,...
                                          'DecimationFactor', sps);
check4 = rxfilter(filtsign.').';
reset(rxfilter) % <----------- IMPORTANT!!! NEED TO RESET INTERNAL STATE OF LIBRARY FILTER FOR CORRECT DEBUGGING
if sum(abs(check4-filtsign2))< 0.1 % Проверка совпадения форм 
                                   % Импульсных характеристик 
                                   % с заданной точностью
                                  
    ans = 'Проверка задачи 3.2 пройдена успешно'
else 
    err = 'Ошибка в задаче 3.2. Проверьте фильтр'
    ans = sum(abs(check4-filtsign2))
end

%% TODO
% Собираем вместе фильтр передатчика и приёмника, считаем BER
%bits-mapper-TX_f-snr-Rx_f-demapper-bits
sps_0 = 4;
span_0 = 20;
rolloff_0 = 0.2;
snr_0= 0:20;
n0 = 10000;

sqimpuls_0 = sqRCcoeff(span_0, sps_0, rolloff_0);
data_types={'BPSK', 'QPSK', 'QAM16'};

bits_0 = randi([0 1], 1, n0); % генерация бит

BER = zeros(length(data_types), length(snr_0));

delay = (numel(sqimpuls_0) - 1) / sps_0;
fprintf('Delay: %.1f samples\n', delay);

for idx = 1:length(data_types)
    typ = data_types{idx};
    fprintf('=== %s === \n', typ);

    %маппинг + фильтрация на передатчике
    sig_0 = mapper(bits_0, typ); 
    filtsign_Tx = TxFiltration(sig_0, sqimpuls_0, sps_0);

    for snr_idx = 1:length(snr_0)
        b0 = comm.ErrorRate;
      
          % Добавление шума + фильтр приёмника + демодуляция
        filtsign_noised = noized(filtsign_Tx, snr_0(snr_idx), typ);
        filtsign_Rx = RxFiltration(filtsign_noised, sqimpuls_0, sps_0, sps_0);
        bits_dem = demapper(filtsign_Rx, typ);

        bits_dem = bits_dem(:);
        bits_in = bits_0(:);
        
        %учёт сдвига
         if strcmp(typ, 'BPSK')
            %1 бит/ символ
            if delay > 0
                bits_dem = bits_dem(delay+1:end);
                bits_in = bits_in(1:end-delay);
            end
        elseif strcmp(typ, 'QPSK')
            % 2 бита/символ
            shift_bits = delay * 2;  
            if shift_bits > 0
                bits_dem = bits_dem(shift_bits+1:end);
                bits_in = bits_in(1:end-shift_bits);
            end
        elseif strcmp(typ, 'QAM16')
            % 4 бита/символ
            shift_bits = delay * 4; 
            if shift_bits > 0
                bits_dem = bits_dem(shift_bits+1:end);
                bits_in = bits_in(1:end-shift_bits);
            end
        end

        err = b0(int8(bits_in), int8(bits_dem));
        BER(idx, snr_idx) = err(1);
        fprintf('SNR = %d dB, BER = %e\n', snr_0(snr_idx), BER(idx, snr_idx));
    end
end

figure(4);
colors = {'b', 'r', 'g'};
for idx = 1:length(data_types)
    semilogy(snr_0, BER(idx, :), [colors{idx} '-o'], 'LineWidth', 1.5);
    hold on;
end
xlabel('SNR, дБ');
ylabel('BER');
title('BER для различных видов модуляции');
legend(data_types);
grid on;
% Сохраняем данные для графиков
saveas(gcf, 'Ber_filter.png');

%% Доделывание

%Для QPSK или 16-QAM построить на одном графике кривые BER vs Eb/N0, 
% BER vs Es/N0 для системы без фильтрации (эквивалентно sps=1 на фильтре
% приёмника и передатчика) и для системы с фильтрацией при sps=2, sps = 4.
%Как sps влияет на пересчёт между SNR, Es/N0 и Eb/N0?

sps_val = [1, 2, 4];
span_1 = 20;
rolloff_1 = 0.2;
snr_1= 0:20;
n1 = 10000;
%'QAM16', k = 4;   'QPSK', k = 2
Data_type= 'QPSK';
k = 2;

bits_1 = randi([0 1], 1, n1); % генерация бит
sig_1 = mapper(bits_1, Data_type); %маппинг
Es = mean(abs(sig_1).^2);
Eb = Es / k;

BER_1 = zeros(3 * length(sps_val), length(snr_1)); % 1-3 строки - snr, 4-6 - es, 7-9 - eb

sqimpuls_1 =sqRCcoeff(span_1, sps_val(1), rolloff_1);
sqimpuls_2 = sqRCcoeff(span_1, sps_val(2), rolloff_1);
sqimpuls_4 = sqRCcoeff(span_1, sps_val(3), rolloff_1);

sqimpuls_val = {sqimpuls_1, sqimpuls_2, sqimpuls_4};


for idx = 1:length(sps_val)
     
    SPS = sps_val(idx);
    fprintf('\n === sps = %d ===\n', SPS);

    delay = (numel(sqimpuls_val{idx}) - 1) / sps_val(idx);
    fprintf('Delay: %.1f samples\n', delay);


    %фильтрация на передатчике
    
    filtsign_Tx_1 = TxFiltration(sig_1, sqimpuls_val{idx}, SPS);

    for snr_idx = 1:length(snr_1)
        b1 = comm.ErrorRate;
      
          % Добавление шума + фильтр приёмника + демодуляция
        filtsign_noised_1 = noized(filtsign_Tx_1, snr_1(snr_idx), Data_type);
        filtsign_Rx_1 = RxFiltration(filtsign_noised_1, sqimpuls_val{idx}, SPS, SPS);
        bits_dem_1 = demapper(filtsign_Rx_1, Data_type);

        bits_dem_1 = bits_dem_1(:);
        bits_in_1 = bits_1(:);
        
        %учёт сдвига
    
        % 2 бита/символ
        shift_bits_1 = delay * k;  
        if shift_bits_1 > 0
            bits_dem_1 = bits_dem_1(shift_bits_1+1:end);
            bits_in_1 = bits_in_1(1:end-shift_bits_1);
        end

        err_1 = b1(int8(bits_in_1), int8(bits_dem_1));
        BER_1(idx, snr_idx) = err_1(1);

        EsN0_dB = snr_1(snr_idx)+ 10*log10(SPS);
        EbN0_dB = EsN0_dB - 10*log10(k);

        BER_1(idx + 3, snr_idx) = err_1(1);
        BER_1(idx+6, snr_idx) = err_1(1);
        fprintf('SNR = %d dB, Es/N0 = %5.2f dB, Eb/N0 = %5.2f dB, BER_1 = %e\n', snr_1(snr_idx), EsN0_dB, EbN0_dB, BER_1(idx, snr_idx));
    end
end
for idx = 1:length(sps_val)
    figure;
    colors = {'b', 'r', 'g'};
    semilogy(snr_1, BER_1(idx, :), [colors{1} '-o'], 'LineWidth', 4);
    hold on;
    EsN0_dB_arr = snr_1 + 10*log10(sps_val(idx));
    EbN0_dB_arr = EsN0_dB_arr - 10*log10(k);
    semilogy(EsN0_dB_arr, BER_1(idx,:), [colors{2} '-o'], 'LineWidth', 1.5);
    semilogy(EbN0_dB_arr, BER_1(idx,:), [colors{3} '-o'], 'LineWidth', 1.5);
    xlabel('Отношение сигнал/шум, дБ');
    ylabel('BER_1');
    title(sprintf('BER для %s, sps = %d', Data_type, sps_val(idx)));
    legend('BER vs SNR', 'BER vs E_s/N_0', 'BER vs E_b/N_0', 'Location', 'southwest');
    grid on;
    saveas(gcf, sprintf('BER_%s_sps_%d.png', Data_type, sps_val(idx)));
end
%fprintf('\n====sps = %d===CONVERT = %f============ \n', sps_val(idx), ...
%convertSNR(EbN0_dB_arr(1), "ebno", BitsPerSymbol=k, SamplesPerSymbol=sps_val(idx)));

%Es/N0 = Eb/N0 + 10log(k)    k = bit/sym
%SNR = Es/N0 - 10log(sps)    sps - делит sym на несколько отсчётов
%Es/N0 = SNR + 10log(sps)

 fprintf('Es/N0 совпадает с SNR при  sps = 1, k = 2, т.к.  Es/N0 = SNR + 10log(sps) = SNR');
 fprintf('Eb/N0 совпадает с SNR при  sps = 2, k = 2, т.к.  Eb/N0 = Es/N0 - 10log(k) =  SNR + 10log(sps) - 10log(k) = SNR');
 fprintf('При  sps = 4, k = 2,   все три кривые различны');
   


save('filters_1_results.mat', 'impuls', 't_x', 'f_x', 'H_freq', 'span', 'sps', 'rolloff');
save('filters_2_results.mat', 'sqimpuls', 'impuls2', 'sqt_x', 'sqf_x', 'sqH_freq', 'sinc_vals', 't_axis');
save('filters_3_results.mat', 'filtsign', 'check3', 'filtsign2', 'check4');
save('filters_BER_results.mat', 'snr_0', 'data_types', 'BER', 'sps_0', 'span_0', 'rolloff_0', 'n0');
save('filters_SNR_Es_Eb.mat', 'snr_1', 'sps_val', 'BER_1', 'span_1', 'rolloff_1', 'n1');