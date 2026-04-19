%=============================  Warmup =====================================
%=============== configuring LDPC encoder and decoder=====================
clc;
close all;
clear all;

% parity check matrix as defnied in Wi-Fi (IEEE® 802.11)
data = load('Parity_Check_Matrix.mat', 'H');
H = logical(data.H); %замена 0/1 на true/ faulse


data_types = {'BPSK', 'QPSK', 'QAM16'};

cfgLDPCEnc = ldpcEncoderConfig(H); % configuring for LDPC encoder
cfgLDPCDec = ldpcDecoderConfig(H); % configuring for LDPC decoder

% using cfgLDPCEnc variable, print out the number of inofrmation, parity
% check bits and the coderate. Выводит кол-во информационных битов в одном
% блоке до кодирования
fprintf('Number of information bits in a block: %d\n', cfgLDPCEnc.NumInformationBits);
fprintf('Number of parity check bits in a block: %d\n', cfgLDPCEnc.NumParityCheckBits);
coderate = cfgLDPCEnc.NumInformationBits / cfgLDPCEnc.BlockLength; %кодовая скорость = число информ. битов / общую длину блока
fprintf('Coderate: %f\n', coderate);

%% simple test to check that encoder and decoder configured correctly
  %случайное тестовое сообщение нужной длины, cfgLDPCEnc.NumInformationBits строк
test_message = boolean(randi([0 1],cfgLDPCEnc.NumInformationBits,1,'int8')); 
                 
encodedData = ldpcEncode(test_message,cfgLDPCEnc); %добавлены проверочные биты
y = encodedData;

% calculate the syndrome
s = H * encodedData;

s = mod(s, 2); %синдром в двоичном виде

if(~any(s))%возвращает true, если есть хотя бы одна 1 в синдроме
    fprintf('No errors!\n');
else
    fprintf('Errors detected during syndrome check!\n');
end

% deliberately distorting one bit of the message(искажение одного ранд. бита)
%numel(encodedData)) - кол-во элементов в кодовом слове
idx = randi(numel(encodedData));
encodedData(idx) = ~encodedData(idx);

% checking the syndrome once again(хотим найти синдромом ошибку)
s =  H * encodedData;
s = mod(s, 2);
if(~any(s))
    fprintf('No errors!\n');
else
    fprintf('Errors detected during syndrome check!\n');
end

%% Получение G через единичные векторы
G = zeros(cfgLDPCEnc.NumInformationBits,  cfgLDPCEnc.BlockLength, 'int8');
for i = 1:cfgLDPCEnc.NumInformationBits
    %вектор с 1 на i месте
    e_i = zeros(cfgLDPCEnc.NumInformationBits, 1, 'int8');
    e_i(i) = 1;
    G(i, :) = ldpcEncode(e_i, cfgLDPCEnc)';
end

%% Получение х из G
x = y(1:cfgLDPCEnc.NumInformationBits);
if isequal(test_message, x)
    fprintf('Find x succes \n');
else
    fprintf('Find x falled \n');
end

%% Part 1 Simple Bit Flipping decoding algorithm
%сравнение некодированной передачи с LDPC кодированием

results_part1 = struct();

maxIterationsBF = 100;
snr_part1 = 0:15;
Npart1 = 100;

for idx = 1:length(data_types)
    typ = data_types{idx};
    fprintf(' %s in Part 1\n', typ);

    % Create BER-SNR plots for uncoded data and
    % for LDPC coded data with your BF decoder
    %массивы для построения графиков вероятности ошибки на бит [BER, количество ошибок, количество бит]
    Bc = zeros(length(snr_part1), 3);  % для кодированной системы
    Bu = zeros(length(snr_part1), 3);  % для некодированной системы
    
    for J = 1:length(snr_part1)
        b1 = comm.ErrorRate;   % счёт BER для код. системы
        b2 = comm.ErrorRate;   % для некод. системы
    
        for I = 1:Npart1
           
            data = randi([0 1], cfgLDPCEnc.NumInformationBits, 1, 'int8'); %поток бит
            encodedData = ldpcEncode(data, cfgLDPCEnc);  %добавлены проверочные биты
    
            signal_with_add = mapper(encodedData, typ);%преобразуем биты в точки созвездия
            if strcmp(typ, 'BPSK')
                signal_with_add = double(signal_with_add);
            end
            rxsig = noized(signal_with_add, snr_part1(J), typ);
         
            hard_dec = demapper(rxsig, typ);
            hard_dec = hard_dec(:);

            word1 = BFDecoder(hard_dec, maxIterationsBF, H);%вывод верного слова
            rx_data = word1(1:cfgLDPCEnc.NumInformationBits);%взяли первые биты по размеру H
            rx_data = rx_data(:);
            
            %поправка на размеры данных при QAM16 модуляции
            if strcmp(typ, 'QAM16')
                min_len = min(length(data), length(rx_data));
                Bc(J, :) = b1(data(1:min_len), int8(rx_data(1:min_len)));
            else
                Bc(J, :) = b1(data, int8(rx_data));
            end
  
            noCoding = mapper(data, typ);%те же данные, но без LDPC кодирования
    
            if strcmp(typ, 'BPSK')
                noCoding = double(noCoding);
            end
            [noCoding_snr, ~] = noized(noCoding, snr_part1(J), typ); %добавили белый шум
            dem_NoCoding = demapper(noCoding_snr, typ);
    
            %поправка на размеры данных при QAM16 модуляции
            if strcmp(typ, 'QAM16')
                min_len = min(length(data), length(dem_NoCoding(:)));
                t = data(1:min_len);
                d = dem_NoCoding(1:min_len);
                Bu(J, :) = b2(t, int8(d(:)));
            else
                Bu(J, :) = b2(data, int8(dem_NoCoding(:)));
            end
        end
    end
    results_part1.(typ).Bc = Bc;
    results_part1.(typ).Bu = Bu;
    results_part1.(typ).snr = snr_part1;
end

%{
figure(1);
hold on;
colors = {'r', 'g', 'b'};
styles = {'-', '--'};
legends = {};

for idx = 1:length(data_types)
    typ = data_types{idx};
    
    snr_curr = results_part1.(typ).snr;
    ber_uncoded = results_part1.(typ).Bu(:, 1);
    ber_coded = results_part1.(typ).Bc(:, 1);
    
    semilogy(snr_curr, ber_uncoded, [colors{idx} styles{1}], 'LineWidth', 1.5);
    semilogy(snr_curr, ber_coded, [colors{idx} styles{2}], 'LineWidth', 1.5);
    
    legends{end+1} = [typ ' Uncoded'];
    legends{end+1} = [typ ' BF'];
end
hold off;
xlabel('SNR (dB)');
ylabel('BER');
legend(legends, 'Location', 'southwest');
title('Red- uncoded, green-  BFDecoder');
grid on;
set(gca, 'YScale', 'log');
ylim([1e-6, 1]);
fprintf('Errors detected during syndrome check! зелёная кривая ниже-кодирование лучше влияет\n');
%}
%% ==== Part 2 comparing Beleif Propagation, Bit Flipping decoders and uncoded system ======
%сравнение трех систем: встроенного декодера MATLAB, BFDecoder,Uncoded 
%Использовать LLR из самостоятельно написанного мягкого демаппера для библиотечных декодеров LDPC

results_part2 = struct();
maxnumiter = 20;
snr = 0:25; 
numframes = 100;


for idx = 1:length(data_types)
    typ = data_types{idx};
    fprintf('%s in Part 2 \n', typ);
    switch typ
        case 'BPSK'
            T = 2;
        case 'QPSK'
            T = 4;
        case 'QAM16'
            T = 16;
        otherwise
            error('Неподдерживаемый тип созвездия');
    end
    
    % check manually on the build-in ber counter
    % it outputs three variables
    berBF = comm.ErrorRate; %для Bit Flipping
    berINc = comm.ErrorRate; %для встроенного coded
    berINn = comm.ErrorRate;  % для встроенного uncoded
    berU = comm.ErrorRate; % для написанная ncoded
    berBP = comm.ErrorRate; % для Belief Propagation
    
    % подсчёт BER
    errBF = zeros(length(snr), numframes, 3);
    errINc = zeros(length(snr), numframes, 3);
    errINn = zeros(length(snr), numframes, 3);
    errNoCode = zeros(length(snr), numframes, 3);
    errBP = zeros(length(snr), numframes, 3);

    % 
    bp_time = zeros(length(snr), numframes);% чтобы сравнить время 
    bp_iter = zeros(length(snr), numframes); % кол-во итераций
    
    tStart = tic; %время начала симуляции
    for ii = 1:length(snr)
        fprintf('\n SNR = %d\n', snr(ii));
        reset(berBP);
        for counter = 1:numframes
            if mod(counter, 100) == 0
                fprintf('  Кадр %d/%d\n', counter, numframes);%результаты прогресса каждых 100 кадров
            end
            data = randi([0 1],cfgLDPCEnc.NumInformationBits,1,'int8'); %случ. послед. данных
            
            % LDPC coding
            encodedData = ldpcEncode(data,cfgLDPCEnc);
            modSignal =  mapper(encodedData, typ);
            
            if strcmp(typ, 'BPSK')
                modSignal = double(modSignal);
            end
 
            [rxsig, ~, noisevar] = noized(modSignal, snr(ii), typ); %добавили белый шум

            
            % Soft Demapping, output llr
            llr =  soft_demapper(rxsig, noisevar, typ);
            llr = llr(:);
            %сравнение написанного LLR с BP
            bp_tic = tic;
            [rxbits_bp, iterat] = ldpcDecode(llr, cfgLDPCDec, maxnumiter);
   
            bp_time(ii, counter) = toc(bp_tic);
            bp_iter(ii, counter) = iterat;

            % BP
            rxbits_bp = rxbits_bp(1:cfgLDPCEnc.NumInformationBits);
            rxbits_bp = rxbits_bp(:);
 

  % Считаем ошибки для BP у информационных битов
            if strcmp(typ, 'QAM16')
                min_len = min(length(data), length(rxbits_bp));
                errBP(ii, counter, :) = berBP(data(1:min_len), int8(rxbits_bp(1:min_len)));
            else
                errBP(ii, counter, :) = berBP(data, int8(rxbits_bp));
            end

            %библиотечный soft демаппер
            lib_llr = qamdemod(rxsig, T, 'OutputType', 'llr', 'NoiseVariance', noisevar);
            lib_llr = lib_llr(:);

            hard_bits_llr = double(llr < 0); %превращает мягкие решения в жесткие
        
          

            dec_bits_llr = BFDecoder(hard_bits_llr, maxIterationsBF, H);
            rxbits_llr = dec_bits_llr(1:cfgLDPCEnc.NumInformationBits);%берём только информационные биты
            rxbits_llr = rxbits_llr(:);
            
            %для BFDecoder
            hard_dec = demapper(rxsig, typ);

   
            dec_bits = BFDecoder(hard_dec', maxIterationsBF, H); %исправленное кодовое слово
            rxbits = dec_bits(1:cfgLDPCEnc.NumInformationBits);%исходное сообщение
            rxbits = rxbits(:);

            %подсчёт ошибок
            if strcmp(typ, 'QAM16')
                min_len = min(length(data), length(rxbits));
                errBF(ii, counter, :) = berBF(data(1:min_len), int8(rxbits(1:min_len)));
            else
                errBF(ii, counter, :) = berBF(data, int8(rxbits));
            end
            
             %встроенный демодулятор для кодированной системы
            zc = qamdemod(rxsig, T); %номера символов
            zc = zc(:);

            bits_per_symbol = log2(T); % QPSK 2 бит/символ
            if bits_per_symbol > 1
                zc = reshape(de2bi(zc, bits_per_symbol)', [], 1);
            end
            %подсчёт ошибок
            min_len = min(length(data), length(zc));
            errINc(ii, counter, :) = berINc(data(1:min_len), int8(zc(1:min_len)));
            
            % no coding system
            noCoding = mapper(data,typ);
            if strcmp(typ, 'BPSK')
                noCoding = double(noCoding);
            end
            [rxNoCoding, ~] = noized(noCoding, snr(ii), typ);%шум + модуляция
    
            %встроенный декодер
            zn = qamdemod( rxNoCoding,T); %для некодированной системы
            zn = zn(:);
            if bits_per_symbol > 1
                zn = reshape(de2bi(zn, bits_per_symbol)', [], 1);
            end
            
            %Hard demapping
            rxBitsNoCoding = demapper(rxNoCoding, typ);
            rxBitsNoCoding = rxBitsNoCoding(:);
            if strcmp(typ, 'QAM16')
                min_len = min(length(data), length(rxBitsNoCoding));
                data_trunc = data(1:min_len);
                bits_trunc = rxBitsNoCoding(1:min_len);
                errNoCode(ii, counter, :) = berU(data_trunc, int8(bits_trunc));
            else
                errNoCode(ii, counter, :) = berU(data, int8(rxBitsNoCoding));
            end
        end
        fprintf(['BFDecoder: SNR = %2d\n   Coded: Error rate = %1.2f, ' ...
            'Number of errors = %d\n'], ...
            snr(ii),mean(errBF(ii, :, 1), 2), mean(errBF(ii, :, 2), 2))
        fprintf(['Noncoded: Error rate = %1.2f, ' ...
            'Number of errors = %d\n'], ...
            mean(errNoCode(ii, :, 1), 2), mean(errNoCode(ii, :, 2), 2))
        fprintf(['Built-in Coded (soft demap): Error rate = %1.2f, ' ...
        'Number of errors = %d\n'], ...
        mean(errINc(ii, :, 1), 2), mean(errINc(ii, :, 2), 2))
    fprintf(['Built-in Uncoded : Error rate = %1.2f, ' ...
        'Number of errors = %d\n'], ...
        mean(errINn(ii, :, 1), 2), mean(errINn(ii, :, 2), 2))
        reset(berBF);
        reset(berINn);
        reset(berU);
        reset(berINc);
        
    end
    berBF.release();
    berINc.release();
    berU.release();
    berINn.release();
    tend = toc(tStart);
    fprintf('Simulation finished after %.2f s\n', tend);

    results_part2.(typ).errBP = errBP;
    results_part2.(typ).bp_time = bp_time;
    results_part2.(typ).bp_iter = bp_iter;
    results_part2.(typ).errBF = errBF;
    results_part2.(typ).errINc = errINc;
    results_part2.(typ).errINn = errINn;
    results_part2.(typ).errNoCode = errNoCode;
    results_part2.(typ).snr = snr;
    results_part2.(typ).coderate = coderate;
end
%%
colors = {'ro', 'go', 'bo'};
plot_types = {'BPSK','QPSK', 'QAM16'};
styles = {'-', '--'};
             % BER and Es/N0
figure(1);
clf;
hold on;
    
for d = 1:length(plot_types)
    typ  = plot_types{d};
    switch typ
        case 'BPSK'
            T = 1;
        case 'QPSK'
            T = 2;
        case 'QAM16'
            T = 4;
        otherwise
            T = 1;
    end

    snr_curr = results_part2.(typ).snr;
    ber_uncoded = mean(results_part2.(typ).errNoCode(:, :, 1), 2);
    ber_bf = mean(results_part2.(typ).errBF(:, :, 1), 2);

    semilogy(snr_curr, ber_uncoded, [colors{d} styles{1}], ...
        'LineWidth', 2, 'DisplayName', [typ ' Uncoded']);
    
    % BitFlipping 
    semilogy(snr_curr, ber_bf, [colors{d} styles{2}], ...
        'LineWidth', 2, 'DisplayName', [typ ' BF']);
end

title('BER vs SNR per symbol','FontSize', 12);
legend('Location', 'southwest');
hold off;
xlabel('Es/N0, dB');
ylabel('BER')
grid on;
set(gca, 'YTickMode', 'auto');
set(gca, 'YTickLabelMode', 'auto');
set(gca, 'FontSize', 12);

figure(2);
clf;
hold on;
grid on;

for d = 1:length(plot_types)
    typ = plot_types{d};
    switch typ
        case 'BPSK'
            T = 1;
        case 'QPSK'
            T = 2;
        case 'QAM16'
            T = 4;
        otherwise
            T = 1;
    end

    snr_ = results_part2.(typ).snr;
    coderate_ = results_part2.(typ).coderate;
    ber_uncoded = mean(results_part2.(typ).errNoCode(:, :, 1), 2);
    ber_bf = mean(results_part2.(typ).errBF(:, :, 1), 2);
     % Расчет Eb/N0
    % код. система
    EbN0_cod = snr_ -  10*log10(T) + 10*log10(coderate_);
    % некод. система
    EbN0_uncod = snr_ - 10*log10(T);

    % Uncoded 
    semilogy(EbN0_uncod, ber_uncoded, [colors{d} styles{1}], ...
        'LineWidth', 2, 'DisplayName', [typ ' Uncoded']);
    
    % BitFlipping 
    semilogy(EbN0_cod, ber_bf, [colors{d} styles{2}], ...
        'LineWidth', 2, 'DisplayName', [typ ' BF']);
end
    %EsN0 = snr
hold off;
xlabel('E_b/N_0 , dB');
ylabel('BER')
title('BER vs SNR per bit','FontSize', 12);
legend('Location', 'southwest');
grid on
set(gca, 'YTickMode', 'auto');
set(gca, 'YTickLabelMode', 'auto');
set(gca, 'FontSize', 12);

figure(3);
clf;
hold on;

colors = {'b', 'r', 'g'};
markers = {'o', 's', '^'};
line_styles = {'-', '--', ':'};

for d = 1:length(plot_types)
    typ = plot_types{d};
    
    snr_curr = results_part2.(typ).snr;
    
    % Данные для трех кривых
    ber_uncoded = mean(results_part2.(typ).errNoCode(:, :, 1), 2);
    ber_bf = mean(results_part2.(typ).errBF(:, :, 1), 2);
    ber_bp = mean(results_part2.(typ).errBP(:, :, 1), 2);  % BP данные
    
    semilogy(snr_curr, ber_uncoded, [colors{d} line_styles{1}], ...
        'LineWidth', 1.5, 'Marker', markers{1}, 'MarkerSize', 4, ...
        'DisplayName', [typ ' Uncoded']);
    semilogy(snr_curr, ber_bf, [colors{d} line_styles{2}], ...
        'LineWidth', 1.5, 'Marker', markers{2}, 'MarkerSize', 4, ...
        'DisplayName', [typ ' BF']);
    semilogy(snr_curr, ber_bp, [colors{d} line_styles{3}], ...
        'LineWidth', 1.5, 'Marker', markers{3}, 'MarkerSize', 4, ...
        'DisplayName', [typ ' BP']);
end

xlabel('SNR (dB)');
ylabel('BER');
title('Сравнение Uncoded, Bit Flipping и Belief Propagation');
legend('Location', 'southwest', 'FontSize', 10);
grid on;
hold off;

figure(1);
set(gca, 'YScale', 'log');
ylim([1e-6, 1]);

figure(2);
set(gca, 'YScale', 'log');
ylim([1e-6, 1]);

figure(3);
set(gca, 'YScale', 'log');
ylim([1e-6, 1]);

% Сохраняем график
saveas(gcf, 'BER_comparison_all.png');

save('BER_SNR_results.mat',  'results_part1', 'results_part2', '-v7.3')

% Replot the results in BER vs Eb/N0 scale
% how the shape of curves has changed?
% what is the gain in dB?

% +20 points: compare results with llr and approximate llr formulas

%% Part 3: Configure new LDPC decoder wih norm-min-sum algorithm instead of belief propagation
% compare the accuracy (BER) and convergence speed (# of iterations) for BP and
% min-sum decoders

