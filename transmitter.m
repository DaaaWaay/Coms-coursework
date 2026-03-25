
% A transmitter, which converts a message signal into a modulated signal 
% x - a vector of L real values, representing the message signal
% t - a vector of L regularly-spaced time instants
% y - a vector of L real values, representing the modulated signal
% y_title - a string which describes the operation of the transmitter 
function [y, y_title] = transmitter(x, t)

quantisationLevels = linspace(-1.5, 1.5,256); %defines 256 liniar quantisation levles
bitPerSymbol = 8;
sampleFrequency = 3;

% Describe the operation of the transmitter
%y_title =

% Take 301 samples of the 100 s signal, giving a sample rate of 3 Hz
samples = sample(x,sampleFrequency*t(end)+1);

% Quantise the samples using the defined uniform quantisation levels
symbols = quantise(samples,quantisationLevels);

% PCM encode the symbols using defined bits per symbol
bits = pcm_encode(symbols,bitPerSymbol);

length(bits);

%put PCM signal into 3bit packages
if (mod(length(bits),3)) ~= 0
    bits = [bits, zeros(1, 3 - (mod(length(bits),3)))];
end
packages = reshape(bits,3, []);

constilation = [ 
    0,0 ; %000
    cos((2*pi()/7)*1) , sin((2*pi()/7)*1); %001
    cos((2*pi()/7)*2) , sin((2*pi()/7)*2); %010
    cos((2*pi()/7)*3) , sin((2*pi()/7)*3); %011
    cos((2*pi()/7)*4) , sin((2*pi()/7)*4); %100
    cos((2*pi()/7)*5) , sin((2*pi()/7)*5); %101
    cos((2*pi()/7)*6) , sin((2*pi()/7)*6); %110
    cos((2*pi()/7)*7) , sin((2*pi()/7)*7); %111
    ];
constilation