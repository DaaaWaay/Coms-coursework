% A receiver, which converts a modulated signal into a demodulated signal
% y_hat - a vector of L real values, representing the received modulated signal 
% t - a vector of L regularly-spaced time instants
% x_hat - a vector of L real values, representing the demodulated signal
% x_hat_title - a string which describes the operation of the receiver
function [x_hat, x_hat_title] = receiver(y_hat, t)

x_hat_title = 'temp';

quantisationLevels = linspace(-1.5, 1.5,256); %defines 256 liniar quantisation levles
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
constalationx = y_hat .* cos(2*pi*carier*t);
constalationy = y_hat .* sin(2*pi*carier*t);

%lpf
constalationx = low_pass_filter(constalationx, t , 1.2);
constalationx = low_pass_filter(constalationx, t , 1.2);

figure
scatter(constalationx,constalationy);

modulated = constalationx + 1j * constalationy;

demodulated = genqamdemod(modulated, constilation);
bits = de2bi(demodulated, 'left-msb')
bits = reshape(bits, 1, []);

if mod(length(bits),8) ~= 0
    bits = [bits, zeros(1, 8 - (mod(length(bits),8)))];
end
sybols = pcm_decode(bits,bitPerSymbol);

samples = dequantise(sybols,quantisationLevels);
temp = desample(samples,t);
temp = 20*(low_pass_filter(temp,t,1.5));
temp = (low_pass_filter(temp,t,1.5));
x_hat = (low_pass_filter(temp,t,1.5));