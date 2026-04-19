function [noised_Es, noised_Eb, pow_Es] = noized(signal, snr_dB, type)
    signal = double(signal(:));    
    S = length(signal);
    Es = mean(abs(signal).^2);
    switch type
            case 'BPSK'
                T = 1;
            case 'QPSK'
                T = 2;
            case 'QAM16'
                T = 4;
            otherwise
                T = 1;
        end
    % Мощность шума для Es/N0
    pow_Es = Es / (10^(snr_dB/10));
    % Мощность шума для  Eb/N0 
    pow_Eb = (Es / T) / (10^(snr_dB/10));
    % комплексный шум
    noise_Es = sqrt(pow_Es/2) * (randn(S, 1) + 1i*randn(S, 1));
    noised_Es = signal + noise_Es; % Зашумление сигнала
    noise_Eb = sqrt(pow_Eb/2) * (randn(S, 1) + 1i*randn(S, 1));
    noised_Eb = signal + noise_Eb;
end