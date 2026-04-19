function q = linear_interpolation(x, STO)
    
    L = length(x);    
    q = zeros(L, 1);
    q(1) = x(1);
    for n = 2:L-1
        h_1 = STO;
        h_0 = 1 - STO;
        m = floor(n - STO);
        q(m) = h_1*x(m+1) + h_0*x(m);
    end
    q(end-1:end) = x(end-1:end);
end