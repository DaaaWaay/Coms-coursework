
% A transmitter, which converts a message signal into a modulated signal 
% x - a vector of L real values, representing the message signal
% t - a vector of L regularly-spaced time instants
% y - a vector of L real values, representing the modulated signal
% y_title - a string which describes the operation of the transmitter 
function [y, y_title] = transmitter(x,t)

%sampleRange = 3.7;
quantisationLevels = linspace(-3.68, 3.68,3^6); %defines x non linear quantisation levles
%quantisationLevels = sampleRange * sign(linearLevels) .* abs(linearLevels).^3;
tritsPerSymbol = 6;
sampleFrequency = 2.5;
carier = 10;
%min(x)
%max(x)
y_title ="temp";
% Describe the operation of the transmitter
% Take 301 samples of the 100 s signal, giving a sample rate of 3 Hz
samples = sample(x,sampleFrequency*t(end)+1);

% Quantise the samples using the defined uniform quantisation levels
symbols = quantise(samples,quantisationLevels);
temp1 = dequantise(symbols,quantisationLevels);
% PCM encode the symbols using defined bits per symbol
trits = trit_pcm_encode(symbols,tritsPerSymbol);

%length(trits)
if (mod(length(trits),2)) ~= 0 
    trits = [trits, zeros(1, 2 - (mod(length(trits),2)))]; 
end 
packages = reshape(trits, 2, []);
packages = packages(1,:)*3 + packages(2,:);
[xc,yc] = meshgrid(-1:1, -1:1);
constilation = xc(:) + 1j*yc(:);
constilation = constilation / sqrt(mean(abs(constilation).^2));

%modulate the signal onto 9 qam
modulatedSignal = genqammod(packages, constilation);
figure
scatter(real(modulatedSignal),imag(modulatedSignal));
%   test = qamdemod(modulatedSignal, 8)

% Convert from discrete in time to continuous in time
y = desample(modulatedSignal, t);
%y = modulatedSignal

% Calculate the symbol rate
number_of_samples = length(modulatedSignal);
f_symbol = (number_of_samples-1)/t(end);

y = raised_cosine_filter(y,t, f_symbol);

y = real(y).*cos(2*pi*carier*t) - imag(y).*sin(2*pi*carier*t);

% Scale to use the full allowable passband amplitude budget (limit = 5)
f_s_tx  = (length(t)-1)/(t(end)-t(1));
f_tx    = (0:length(t)-1) * f_s_tx / length(t);
y_dft   = 2*abs(fft(y)) / length(y);
inband  = y_dft(f_tx >= 5 & f_tx <= 15);
y = y * (4.9 / max(inband));
%y = raised_cosine_filter(y,t,f_symbol)%y = raised_cosine_filter(y,t,f_symbol)
end

% PCM encode a sequence of symbols, in order to generate a sequence of bits
% symbols - a vector of K integers, in the range 0 to M-1
% bits_per_symbol - the number of bits per symbol, given by log2(M)
% bits - a vector of K*bits_per_symbol bits
function trits = trit_pcm_encode(symbols, trits_per_symbol)

% Create some memory to store the bits
trits = zeros(trits_per_symbol,length(symbols));

% For each symbol, generate the corresponding sequence of bits
for symbol_index = 1:length(symbols)
    trits(:,symbol_index) = dec2base(symbols(symbol_index), 3,trits_per_symbol)-'0';
end

% Arrange the bits into a long vector
trits = reshape(trits,1,numel(trits));
end