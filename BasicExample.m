% BasicExample
% Generate a cricothyroid (CT) muscle activation signal at a fixed firing rate.
% Run from the MATLAB project folder containing the +MA package.

clearvars; close all; clc;

%% Simulation parameters
fs = 10000;    % Sampling frequency [Hz]
Tsim = 5;      % Simulation duration [s]
f = 80;        % Desired firing rate [Hz]
t = (0:round(Tsim*fs)-1)/fs;

rng(0, 'twister');  % Fixed seed for a reproducible example

%% Muscle activation
x_CT = MA.MA_CT(fs, f, Tsim);

%% Plot
figure('Color', 'w');
plot(t, x_CT, 'k', 'LineWidth', 2);
xlabel('Time [s]', 'FontSize', 24);
ylabel('Muscle activation', 'FontSize', 24);
xlim([0 1]); ylim([0 0.6]);
set(gca, 'FontSize', 18);
