% MAwithBCM
% Couple the muscle activation framework to a three-mass Body-Cover Model
% (BCM) of the vocal folds.
%
% Muscle activation framework: Rodrigo Manriquez.
% External BCM and muscle-to-mechanical parameter rules: Gabriel Alzamendi
% (based on earlier work by Matias Zanartu and Gabriel Galindo).
%
% Requirements:
%   1. The +MA package in this project.
%   2. Compatible external @BodyCoverModel and @MuscleActivation classes.
%      Add their parent directory to the MATLAB path before running.
%      These external classes are not distributed with this project.

clearvars; close all; clc;

%% Check external dependencies
if isempty(which('BodyCoverModel')) || isempty(which('MuscleActivation'))
    error(['The external BodyCoverModel and MuscleActivation classes are required. ' ...
           'Add the directory containing both @class folders to the MATLAB path.']);
end

%% Simulation parameters
fs = 50e3;       % Sampling frequency [Hz]
Ps = 800;        % Subglottal pressure [Pa]
Pe = 0;          % Supraglottal pressure [Pa]
Tsim = 0.8;      % Simulation duration [s]
N_Sim = floor(Tsim*fs);

t = (0:N_Sim-1)/fs;       % Muscle activation sample times [s]
t_BCM = (1:N_Sim)/fs;     % Times after each BCM simulation step [s]

rng(0, 'twister');        % Fixed seed for reproducible activation signals

%% Body-Cover Model initialization
VFObj = BodyCoverModel('male');
VFObj.setDrivingForceSolver('new');
VFObj.setSimulationParameter(fs);

%% Muscle activation
f_CT = 50;       % Desired CT firing rate [Hz]
f_TA = 50;       % Desired TA firing rate [Hz]
a_LC = 0.5;      % Constant lateral cricoarytenoid activation [-]

a_CT = MA.MA_CT(fs, f_CT, Tsim);
a_TA = MA.MA_TA(fs, f_TA, Tsim);

%% Coupled simulation
VFObj.InitModel;

% Store upper, lower and body mass displacements, and projected glottal area.
x_aux = zeros(N_Sim, 3);
ag_aux = zeros(1, N_Sim);

for i = 1:N_Sim
    % Update the mechanical parameters using the current muscle activations.
    MuscleActivation.Rule2BodyCoverParameters(VFObj, a_CT(i), a_TA(i), a_LC);

    % Advance the BCM by one sampling interval.
    VFObj.Simulate(Ps, Pe);

    x_aux(i, :) = VFObj.xData(1:3).';
    ag_aux(i) = VFObj.ag;
end

%% Muscle activation signals
figure('Color', 'w'); hold on; grid on;
plot(t, a_CT, 'LineWidth', 1.5);
plot(t, a_TA, 'LineWidth', 1.5);
xlabel('Time [s]'); ylabel('Muscle activation [-]');
legend('CT', 'TA', 'Location', 'best');

%% Vocal fold mass displacements
figure('Color', 'w');
plot(t_BCM, x_aux);
grid on;
xlabel('Time [s]'); ylabel('Mass displacement [m]');
legend('Upper cover', 'Lower cover', 'Body', 'Location', 'best');

%% Projected glottal area
figure('Color', 'w');
plot(t_BCM, ag_aux); grid on;
xlabel('Time [s]'); ylabel('Glottal area [m^2]');
