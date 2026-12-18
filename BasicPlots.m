% BasicPlots
% Illustrations of twitch contraction, wave summation and muscle activation
% used in Manriquez et al. (2019).
% Run from the MATLAB project folder containing the +MA package.

clearvars; close all; clc;

%% Wave summation (Fung's illustration)
fs = 10000;             % Sampling frequency [Hz]
Tsim = 0.4;             % Simulation duration [s]
N = round(Tsim*fs);
t = (0:N-1)/fs;
firingRates = [10 25 40 60 100];  % [Hz]

% The slow twitch is scaled to a peak amplitude of one.
tauSlow = 0.035;        % Slow twitch contraction time [s]
pSlow = tauSlow*MA.alpha_twitch(tauSlow, fs, 0.5);

figure('Color', 'w', 'Position', [100 100 600 400]); hold on; grid on;
for f = firingRates
    T = 1/f;
    Nspikes = round(1.1*Tsim/T);
    impulseTimes = cumsum(T*ones(1, Nspikes));
    spikeIndices = round(impulseTimes*fs);

    % Include an initial impulse; ignore impulses beyond the plotted interval.
    delta = zeros(1, N);
    delta(spikeIndices(spikeIndices >= 1 & spikeIndices <= N)) = 1;
    delta(1) = 1;

    contraction = conv(pSlow, delta);
    plot(t*1000, contraction(1:N), 'k');
end

xlim([0 Tsim*1000]); ylim([0 11]);
set(gca, 'XTick', 0:100:400, 'YTick', [], 'FontSize', 18);
xlabel('Time [ms]', 'FontSize', 24);
ylabel('Force of contraction', 'FontSize', 24);

labelHeights = [1.3 2.9 4.2 6.1 9.9];
for i = 1:numel(firingRates)
    text(260, labelHeights(i), sprintf('%d Hz', firingRates(i)), 'FontSize', 15);
end

%% Slow and fast muscle twitches
fs = 10000;
Tsim = 1;
t = (0:round(Tsim*fs)-1)/fs;

pSlow = MA.alpha_twitch(0.035, fs, Tsim);  % Slow twitch: 35 ms
pFast = MA.alpha_twitch(0.015, fs, Tsim);  % Fast twitch: 15 ms

figure('Color', 'w', 'Position', [100 100 600 400]); hold on; grid on;
plot(t*1000, pSlow, 'k', 'LineWidth', 2);
plot(t*1000, pFast, '--k', 'LineWidth', 2);
xlim([0 500]);
set(gca, 'XTick', 0:100:500, 'FontSize', 18);
xlabel('Time [ms]', 'FontSize', 24);
ylabel('Fiber contraction', 'FontSize', 24);
legend('Slow twitch', 'Fast twitch', 'Location', 'best');

%% CT muscle activation at different firing rates
fs = 10000;
Tsim = 5;
t = (0:round(Tsim*fs)-1)/fs;
firingRates = [10 25 40 60 100];  % [Hz]

rng(0, 'twister');  % Fixed seed for reproducible activation signals

figure('Color', 'w', 'Position', [100 100 600 400]); hold on; grid on;
for f = firingRates
    p_CT = MA.MA_CT(fs, f, Tsim);
    plot(t, p_CT, 'k', 'LineWidth', 2);
end

xlabel('Time [s]', 'FontSize', 24);
ylabel('Muscle activation', 'FontSize', 24);
xlim([0 1]); ylim([0 0.6]);
set(gca, 'FontSize', 18);

% Annotation positions retained from the original illustration.
labelHeights = [0.027 0.07 0.15 0.27 0.54];
for i = 1:numel(firingRates)
    text(0.8, labelHeights(i), sprintf('%d Hz', firingRates(i)), 'FontSize', 12);
end
