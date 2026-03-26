% A receiver, which converts a modulated signal into a demodulated signal
% y_hat - a vector of L real values, representing the received modulated signal 
% t - a vector of L regularly-spaced time instants
% x_hat - a vector of L real values, representing the demodulated signal
% x_hat_title - a string which describes the operation of the receiver
function [x_hat, x_hat_title] = receiver(y_hat, t)

x_hat_title = 'temp';

quantisationLevels = linspace(-3, 3,256); %defines 256 liniar quantisation levles
bitPerSymbol = 8;
sampleFrequency = 3;
carier = 10;

constilation = [ 
    0 %000
    cos((2*pi/7)*1)+1j.*sin((2*pi/7)*1) %001
    cos((2*pi/7)*2)+1j.*sin((2*pi/7)*2) %010
    cos((2*pi/7)*3)+1j.*sin((2*pi/7)*3) %011
    cos((2*pi/7)*4)+1j.*sin((2*pi/7)*4) %100
    cos((2*pi/7)*5)+1j.*sin((2*pi/7)*5) %101
    cos((2*pi/7)*6)+1j.*sin((2*pi/7)*6) %110
    cos((2*pi/7)*7)+1j.*sin((2*pi/7)*7) %111
    ];

%product modulator
I = y_hat .* cos(2*pi*carier*t);
Q = -y_hat .* sin(2*pi*carier*t);

%lpf
I = low_pass_filter(I, t , 8);
Q = low_pass_filter(Q, t , 8);

figure 
plot(t,I,t,Q,t,sin(2*pi*t*10));
xlim([0,10]);
% Sample at symbol instants before demodulating
n_samples = sampleFrequency * t(end) + 1;
n_bits = n_samples * bitPerSymbol;
n_symbols = ceil(n_bits / 3);

I = sample(I, n_symbols);
Q = sample(Q,n_symbols);

modulated_sampled = I + 1j * Q; % Combine I and Q components to form the modulated signal
figure
plot(modulated_sampled,'ro', 'LineStyle','none');
axis equal

bits = genqamdemod(modulated_sampled, constilation);
bits = de2bi(bits, 'left-msb');
bits = reshape(bits.', 1, []);
%bits = bits(1:n_bits);  % trim padding bit
f_s = (length(t)-1)/(t(end)-t(1));

if mod(length(bits),8) ~= 0
    bits = bits(1:end - mod(length(bits), 8));  % trim padding bits to ensure multiple of 8
end
sybols = pcm_decode(bits,bitPerSymbol);

samples = dequantise(sybols,quantisationLevels);
temp = desample(samples,t);
x_hat = (f_s/sampleFrequency)*(low_pass_filter(temp,t,1.5));
