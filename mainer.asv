noiseLevel = linspace(0, 5000, 20);
seedVal = linspace(0,1000,20);
SNR = zeros(size(noiseLevel));

for i = 1:length(noiseLevel)
    %SNR(i) = main(noiseLevel(i));
    for a = 1:length(seedVal)
        SNRtmp(a) = main(noiseLevel(i),seedVal(a));
        SNR(i) = mean(SNRtmp);
    end
end

% Plot SNR vs noise level
figure;
plot(noiseLevel, SNR, 'LineWidth', 2);
grid on;

xlabel('Noise Level');
ylabel('SNR');
title('SNR vs Noise Level');