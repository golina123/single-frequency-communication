%x - задержанный сигнал
% STO - дробная задержка

% x((m(k) + mu(k))*T) = c_2*((m(k) + mu(k))*T)^2 + c_1 * ((m(k) + mu(k))*T) + c_0;
% x(((m(k) + mu(k))*T)) = summ(h_2(i)*x*((m(k) -i )*T))
%x(t) = c_2*t^2 + c_1 * t + c_0, 
%x(kT_i) ~ c_2(kT_i)^2 + c_1 * (k*T_1) + c_0
function q = quadr_interpolation(x, STO, a)
    L = length(x);
    q = zeros(L, 1);
    q(1:2) = x(1:2);
    q(end-2:end) = x(end-2:end);

    for n = 3:L-2 % для отсчётов по времени n*T
       % n - STO; %момент времени для восстановления сигнала
        m  = floor(n);
       %коэффициенты интерполянта
        h_2 = a*(STO^2) - a*STO;
        h_1 = -a*(STO^2) + (a+1)*STO;
        h = -a*(STO^2) - (1-a)*STO + 1;
        h1 = a*(STO^2) - a*STO;
        q(n) = h1*x(m+2) + h_2*x(m+1) + h_1*x(m) + h*x(m-1);
    end
end
