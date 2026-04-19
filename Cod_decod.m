N0 = randi(500, 1, 1);

if N0 < 2
    N0 = 2;
end

A = (randi(2, 1, N0  ) - 1); %рандомный поток бит (случайной длины < 200)

SNR = 10;

%% QPSK (4QAM)
A4 = A;
if mod(length(A), 2) ~= 0
    A4 = A(1:end-1);
end
B = mapper(A4, 'QPSK');
N = floor(length(A4)/2); 
points4 = [1+1i, -1+1i, -1-1i, 1-1i];
               %зашумим
Noise = sqrt(1/(10^(SNR/10))/2) *(randn(1, length(B)) + 1i*randn(1, length(B)));
B = B + Noise; 

      %находим коорд. точки, расст. до кот. наименьшее                       
H = zeros(1, N);
for i = 1:N
    H(i) = position(points4, B(i));
end
                                   %демаппер
C = demapper(H, 'QPSK');
                                  %вычисляем ошибку
min_len = min(length(A4), length(C));
A4 = A4(1:min_len);
C = C(1:min_len);
        
err_b = sum(A4 ~= C);
bits = length(A4);
BER = err_b / bits;
fprintf('\nBER 4QAM: %f', BER);

figure(1);
subplot(1, 2, 1)
plot(real(B), imag(B), 'bo', 'LineWidth', 1);
hold on;
plot([-1, -1, 1, 1], [-1, 1, -1, 1], 'rx', 'MarkerSize', 10, 'LineWidth', 2);
xlabel('real');
xlim([-2.4, 2.4]);
ylabel('imag');
ylim([-2.4, 2.4]);
title('4QAM mapper + Noise');
grid on;

subplot(1, 2, 2)
plot(real(H), imag(H), 'go','LineWidth', 3);
hold on;
plot([-1, -1, 1, 1], [-1, 1, -1, 1], 'rx', 'MarkerSize', 10, 'LineWidth', 2);
xlabel('real');
xlim([-1.8, 1.8]);
ylabel('imag');
ylim([-1.8, 1.8]);
title('4QAM demapper');
grid on;
hold off;

%% BPSK (+-1)
A2 = A; 
points2 = [1, -1]
B2 = mapper(A2, 'BPSK');
Noise2 = sqrt(1/(10^(SNR/10))) * randn(1, length(B2)); 
B2 = B2 + Noise2;         
                      %находим точку, расстояние до которой наименьшее
H2 = zeros(1,length(B2));
for i = 1:length(B2)
    H2(i) = position(points2, B2(i));
end

C2 = demapper(H2, 'BPSK');

                         %вычисляем ошибку
min_len2 = min(length(A2), length(C2));
A2 = A2(1:min_len2);
C2 = C2(1:min_len2);

err_b2 = sum(A2 ~= C2);
bits2 = length(A2);
BER2 = err_b2 / bits2;
fprintf('\nBER BPSK: %f', BER2);

figure (2);
subplot(1, 2, 1);
plot(real(B2), imag(B2), 'bo', 'LineWidth', 1);
hold on;
plot([-1, 1], [0, 0], 'rx', 'LineWidth', 3);
xlabel('real(D)');
xlim([-3.1, 3.1]);
ylabel('imag(D)');
title('BPSK mapper');
grid on;

subplot(1, 2, 2);
plot(real(H2), imag(H2), 'go', 'LineWidth', 3);
hold on;
plot([-1, 1], [0, 0], 'rx', 'LineWidth', 3);
xlabel('real');
xlim([-1.1, 1.1]);
ylabel('imag');
title('BPSK demapper');
grid on;
hold off;
%% 16QAM 
A16 = A;
if mod(length(A), 4) ~= 0
    A16 = A(1:end - mod(length(A), 4));
end

points16 = [];
for Q = [-3, -1, 1, 3]
    for I = [-3, -1, 1, 3]
        points16 = [points16, complex(I, Q)];
    end
end

B16 = mapper(A16, 'QAM16');
n = length(B16); 

F16 = zeros(1, n);
j = 1;

Noise = sqrt(1/(10^(SNR/10))/2) *(randn(1, length(B16)) + 1i*randn(1, length(B16)));
B16 = B16 + Noise; 

H16 = zeros(1, n);
for i = 1:n
    H16(i) = position(points16, B16(i));
end
                        %сопоставляем каждым 4 битам точку
                              %находим точку, расстояние до которой наименьшее
dem16 = demapper(H16, 'QAM16');

                       %вычисляем ошибку
min_len16 = min(length(A16), length(dem16));
A16 = A16(1:min_len16);
dem16 = dem16(1:min_len16); 

err_b16 = sum(A16 ~= dem16);
bits16 = length(A16);
BER16 = err_b16 / bits16;
fprintf('\nBER 16QAM: %f', BER16);

figure(3);
subplot(1, 2, 1)
plot(real(B16), imag(B16), 'bo', 'LineWidth', 1);
hold on;
for I = [-3, -1, 1, 3]
    for Q = [-3, -1, 1, 3]
        plot(I, Q, 'rx', 'MarkerSize', 10, 'LineWidth', 2);
    end
end
xlabel('real');
xlim([-4.1, 4.1]);
ylabel('imag');
ylim([-4.1, 4.1]);
title('16QAM mapper');
grid on;

subplot(1, 2, 2)
plot(real(H16), imag(H16), 'go','LineWidth', 3);
hold on;
for I = [-3, -1, 1, 3]
    for Q = [-3, -1, 1, 3]
        plot(I, Q, 'rx', 'MarkerSize', 10, 'LineWidth', 2);
    end
end

xlabel('real');
xlim([-3.3, 3.3]);
ylabel('imag');
ylim([-3.3, 3.3]);
title('16QAM demapper');
grid on;

%% Функции

       %определяет коорд.этал. точки, к которой данная точка ближе всего
function[point] = position(P, q)
    min_d = sqrt((real(P(1)) - real(q))^2 + (imag(P(1)) - imag(q))^2);
    pos = 1;
    for i = 1 : length(P)
       l = (real(P(i)) - real(q))^2 + (imag(P(i)) - imag(q))^2;
       l = sqrt(l);
       if l < min_d
           min_d = l;
           pos = i;
       end
    end
    point = P(pos);
end


