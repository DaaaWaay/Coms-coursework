
% A transmitter, which converts a message signal into a modulated signal 
% x - a vector of L real values, representing the message signal
% t - a vector of L regularly-spaced time instants
% y - a vector of L real values, representing the modulated signal
% y_title - a string which describes the operation of the transmitter 
function [y, y_title] = transmitter(x, t)
y_title = "temp";

quantisationLevels = linspace(-1.5, 1.5,256); %defines 256 liniar quantisation levles
bitPerSymbol = 8;
sampleFrequency = 3;
carier = 10;

% Describe the operation of the transmitter
%y_title =

% Take 301 samples of the 100 s signal, giving a sample rate of 3 Hz
samples = sample(x,sampleFrequency*t(end)+1);

% Quantise the samples using the defined uniform quantisation levels
symbols = quantise(samples,quantisationLevels);

% PCM encode the symbols using defined bits per symbol
bits = pcm_encode(symbols,bitPerSymbol);

length(bits);
if (mod(length(bits),3)) ~= 0 
    bits = [bits, zeros(1, 3 - (mod(length(bits),3)))]; 
end 
packages = reshape(bits,3, []);
packages = bi2de(packages.','left-msb');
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



y= 600.*((real(y).*cos(2*pi*carier*t) - imag(y).*sin(2*pi*carier*t)));
%y = raised_cosine_filter(y,t,f_symbol)