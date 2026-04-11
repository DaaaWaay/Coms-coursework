% A receiver, which converts a modulated signal into a demodulated signal
% y_hat - a vector of L real values, representing the received modulated signal 
% t - a vector of L regularly-spaced time instants
% x_hat - a vector of L real values, representing the demodulated signal
% x_hat_title - a string which describes the operation of the receiver
function [x_hat, x_hat_title] = receiver(y_hat, t)

x_hat_title = 'temp';

quantisationLevels = linspace(-3, 3,3^6); %defines x liniar quantisation levles
tritsPerSymbol = 6;
sampleFrequency = 2.5;
carier = 10;

[xc,yc] = meshgrid(-1:1, -1:1);
constilation = xc(:) + 1j*yc(:);

%product modulator
I = y_hat .* cos(2*pi*carier*t);
Q = -y_hat .* sin(2*pi*carier*t);

%lpf
I = low_pass_filter(I, t , 4.5);
Q = low_pass_filter(Q, t , 4.5);

figure 
plot(t,I,t,Q,t,sin(2*pi*t*10));
xlim([0,10]);
% Sample at symbol instants before demodulating
n_samples = sampleFrequency * t(end) + 1;
n_trits = n_samples * tritsPerSymbol;
n_symbols = ceil(n_trits / 2);

I = sample(I, n_symbols);
Q = sample(Q, n_symbols);

modulated_sampled = I + 1j * Q; 
modulated_sampled = modulated_sampled / sqrt(mean(abs(modulated_sampled).^2));

plot(modulated_sampled,'ro', 'LineStyle','none');
axis equal

rx_packages = genqamdemod(modulated_sampled, constilation);
trits_matrix = dec2base(rx_packages, 3, 2) - '0'; 
trits = zeros(1, 2*size(trits_matrix,1));

trits(1:2:end) = trits_matrix(:,1);
trits(2:2:end) = trits_matrix(:,2);
trits;
%bits = bits(1:n_bits);  % trim padding bit
f_s = (length(t)-1)/(t(end)-t(1));

if mod(length(trits),tritsPerSymbol) ~= 0
    trits = trits(1:end - mod(length(trits), tritsPerSymbol));
end
sybols = pcm_decode(trits,tritsPerSymbol);

samples = dequantise(sybols,quantisationLevels);
temp = desample(samples,t);
temp = low_pass_filter(temp,t,1.2);
temp = low_pass_filter(temp,t,1.2);
temp = low_pass_filter(temp,t,1.2);
temp = low_pass_filter(temp,t,1.2);
x_hat = (f_s/sampleFrequency)*(low_pass_filter(temp,t,1.2));
