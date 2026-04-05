
% A transmitter, which converts a message signal into a modulated signal 
% x - a vector of L real values, representing the message signal
% t - a vector of L regularly-spaced time instants
% y - a vector of L real values, representing the modulated signal
% y_title - a string which describes the operation of the transmitter 
function [y, y_title] = transmitter(x, t)

quantisationLevels = linspace(-3, 3,3^6); %defines x liniar quantisation levles
tripsPerSymbol = 8;
sampleFrequency = 3;
carier = 10;

y_title ="temp"
% Describe the operation of the transmitter
% Take 301 samples of the 100 s signal, giving a sample rate of 3 Hz
samples = sample(x,sampleFrequency*t(end)+1)

% Quantise the samples using the defined uniform quantisation levels
symbols = quantise(samples,quantisationLevels)

% PCM encode the symbols using defined bits per symbol
trips = pcm_encode(symbols,tripsPerSymbol)

length(trips);
if (mod(length(trips),2)) ~= 0 
    trips = [trips, zeros(1, 2 - (mod(length(trips),2)))]; 
end 
packages = reshape(trips,2, []);
packages = bi2de(packages.','left-msb');
%gray_idx = [0, 1, 3, 2, 6, 7, 5, 4];
%constilation = cos((2*pi/8)*gray_idx.') + 1j.*sin((2*pi/8)*gray_idx.');

%modulate the signal onto 8 qam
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