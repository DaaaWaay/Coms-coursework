% PCM encode a sequence of symbols, in order to generate a sequence of bits
% symbols - a vector of K integers, in the range 0 to M-1
% bits_per_symbol - the number of bits per symbol, given by log2(M)
% bits - a vector of K*bits_per_symbol bits
function trits = pcm_encode(symbols, trits_per_symbol)

% Create some memory to store the bits
trits = zeros(trits_per_symbol,length(symbols));

% For each symbol, generate the corresponding sequence of bits
for symbol_index = 1:length(symbols);
    trits(:,symbol_index) = dec2base(symbols(symbol_index), 3,trits_per_symbol)-'0';
end

% Arrange the bits into a long vector
trits = reshape(trits,1,numel(trits));