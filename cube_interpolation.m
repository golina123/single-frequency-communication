%x - задержанный сигнал
% STO - дробная задержка

% x((m(k) + mu(k))*T) = c_2*((m(k) + mu(k))*T)^2 + c_1 * ((m(k) + mu(k))*T) + c_0;
% x(((m(k) + mu(k))*T)) = summ(h_2(i)*x*((m(k) -i )*T))
%x(t) = c_2*t^2 + c_1 * t + c_0, 
%x(kT_i) ~ c_2(kT_i)^2 + c_1 * (k*T_1) + c_0
function x = cube_interpolation(y, STO)
    l = length(y);
    x = zeros(l, 1);

    x(1:2) = y(1:2);
    x(end-2:end) = y(end-2:end);
    for n = 3:l - 2
        m = floor(n - STO);
        h_2 = (STO^3)/6 - STO/6;
        h_1 = -((STO^3)/2 - (STO^2)/2 - STO);
        h = (STO^3)/2 - (STO^2) - STO/2 + 1;
        h1 = -((STO^3)/6 - (STO^2)/2 + STO/3);

        x(m) = h1*y(m+2) + h_2*y(m+1) + h_1*y(m) + h*y(m-1);
    end
end
