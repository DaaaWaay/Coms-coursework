
function [y, y_title] = transmitter(x,t)

tritDepth = 7;
quantisationLevels = linspace(-3.68, 3.68,3^tritDepth); %defines x non linear quantisation levles
tritsPerSymbol = tritDepth;
sampleFrequency = 2.5;
carier = 10;

y_title ="temp";
% Describe the operation of the transmitter
% Take 301 samples of the 100 s signal, giving a sample rate of 3 Hz
samples = sample(x,sampleFrequency*t(end)+1);

% Quantise the samples using the defined uniform quantisation levels
symbols = quantise(samples,quantisationLevels);
temp1 = dequantise(symbols,quantisationLevels);

% PCM encode the symbols using defined trits per symbol
trits = trit_pcm_encode(symbols,tritsPerSymbol);

%puts trits into packets of 2
if (mod(length(trits),2)) ~= 0 
    trits = [trits, zeros(1, 2 - (mod(length(trits),2)))]; 
end 
packages = reshape(trits, 2, []);
packages = packages(1,:)*3 + packages(2,:);

%defines qam constelation
[xc,yc] = meshgrid(-1:1, -1:1);
constilation = xc(:) + 1j*yc(:);
constilation = constilation / sqrt(mean(abs(constilation).^2));

% Modulate the signal onto 9 qam
modulatedSignal = genqammod(packages, constilation);

figure
scatter(real(modulatedSignal),imag(modulatedSignal));

% Convert from discrete in time to continuous in time
y = desample(modulatedSignal, t);

% Calculate the symbol rate
number_of_samples = length(modulatedSignal);
f_symbol = (number_of_samples-1)/t(end);

% Filter
y = raised_cosine_filter(y,t, f_symbol);

% modulates
y = real(y).*cos(2*pi*carier*t) - imag(y).*sin(2*pi*carier*t);

% Scale to max power
f = 0:1000/length(t):500; % Frequency axis
y_dft = 2*abs(fft(y))/length(y);
y_dft = y_dft(1:length(f));
y = y * (4.9 / max(y_dft));
end


function trits = trit_pcm_encode(symbols, trits_per_symbol)

% Create some memory to store the Trits
trits = zeros(trits_per_symbol,length(symbols));

% For each symbol, generate the corresponding sequence of Trits
for symbol_index = 1:length(symbols)
    trits(:,symbol_index) = dec2base(symbols(symbol_index), 3,trits_per_symbol)-'0';
end

% Arrange the Trits into a long vector
trits = reshape(trits,1,numel(trits));
end