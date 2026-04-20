% A receiver, which converts a modulated signal into a demodulated signal
% y_hat - a vector of L real values, representing the received modulated signal 
% t - a vector of L regularly-spaced time instants
% x_hat - a vector of L real values, representing the demodulated signal
% x_hat_title - a string which describes the operation of the receiver
function [x_hat, x_hat_title] = receiver(y_hat, t)

x_hat_title = 'temp';
%sampleRange = 3.7;
quantisationLevels = linspace(-3.68, 3.68,3^6); %defines x non linear quantisation levles
%quantisationLevels = sampleRange * sign(linearLevels) .* abs(linearLevels).^3;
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
trits = dec2base(rx_packages, 3, 2) - '0';
trits = reshape(trits.', 1, []);

%bits = bits(1:n_bits);  % trim padding bit
f_s = (length(t)-1)/(t(end)-t(1));

if mod(length(trits),tritsPerSymbol) ~= 0
    trits = trits(1:end - mod(length(trits), tritsPerSymbol));
end
sybols = trit_pcm_decode(trits,tritsPerSymbol);

samples = dequantise(sybols,quantisationLevels);
timeStamp = linspace(0,t(end),length(samples));
x_hat = samples * sinc((t - timeStamp.')*sampleFrequency);

%temp = desample(samples,t);
%temp = sinc_interpolate(samples, t, sampleFrequency);

%temp = low_pass_filter(temp,t,1.4);
%x_hat = low_pass_filter(temp,t,1.4);

%x_hat = (f_s/sampleFrequency)*(low_pass_filter(x_hat,t,1.4));
%x_hat = (low_pass_filter(x_hat,t,1.4));
end

% PCM decode a sequence of bits, in order to generate a sequence of symbols
% bits - a vector of K*bits_per_symbol bits
% bits_per_symbol - the number of bits per symbol, given by log2(M)
% symbols - a vector of K integers, in the range 0 to M-1
function symbols = trit_pcm_decode(trits, trits_per_symbol)

% Create memory to store our symbols
symbols = zeros(1,length(trits)/trits_per_symbol);

powers = 3.^(trits_per_symbol-1:-1:0);

% Arrange the bits into groups comprising bits_per_symbol numer of bits
trits = reshape(trits, trits_per_symbol, length(symbols));

% For each symbol, decode the corresponding bits
for symbol_index = 1:length(symbols)
    symbols(symbol_index) = sum(trits(:,symbol_index)' .* powers);
end
    
end