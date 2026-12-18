% FireRatePlot
% Analyse the relationship between motor-unit firing rate and muscle activation.
% The first analysis uses the full TA and CT muscle activation models.
% The final section examines individual groups of motor units (GMUs) using
% the original simplified TA model.
%
% The default settings reproduce the original simulation protocol, which
% involves many stochastic simulations and can take considerable time.
% Reduce the number of trials or firing rates for a quick preliminary run.
% No precomputed data files are required.

clearvars; close all; clc;

%% Mean activation and variability across firing rates
fs = 30000;           % Sampling frequency [Hz]
Tsim = 3;             % Simulation duration [s]
fv = 10:10:300;       % Desired firing rates [Hz]
nTrials = 40;         % Independent realizations per firing rate
N = round(fs*Tsim);
analysisIdx = round(0.2*N):N;  % Exclude the initial transient (original convention)

rng(0, 'twister');

% Each column corresponds to one firing rate; each row is one realization.
taTrialMean = zeros(nTrials, numel(fv));
ctTrialMean = zeros(nTrials, numel(fv));
taTrialStd = zeros(nTrials, numel(fv));
ctTrialStd = zeros(nTrials, numel(fv));
taTrialCV = zeros(nTrials, numel(fv));
ctTrialCV = zeros(nTrials, numel(fv));

for k = 1:numel(fv)
    f = fv(k);
    fprintf('TA/CT: firing rate %g Hz (%d/%d)\n', f, k, numel(fv));

    for i = 1:nTrials
        p_TA = MA.MA_TA(fs, f, Tsim);
        p_CT = MA.MA_CT(fs, f, Tsim);

        % Temporal statistics for each realization after the initial transient.
        taTrialMean(i, k) = mean(p_TA(analysisIdx));
        ctTrialMean(i, k) = mean(p_CT(analysisIdx));
        taTrialStd(i, k) = std(p_TA(analysisIdx));
        ctTrialStd(i, k) = std(p_CT(analysisIdx));

        % Temporal coefficient of variation (CV = standard deviation / mean).
        taTrialCV(i, k) = taTrialStd(i, k)/taTrialMean(i, k);
        ctTrialCV(i, k) = ctTrialStd(i, k)/ctTrialMean(i, k);
    end
end

% Aggregate statistics across realizations at each firing rate.
TAmean = struct('mean', mean(taTrialMean, 1), 'std', std(taTrialMean, 0, 1));
CTmean = struct('mean', mean(ctTrialMean, 1), 'std', std(ctTrialMean, 0, 1));
TAstd = struct('mean', mean(taTrialStd, 1), 'std', std(taTrialStd, 0, 1));
CTstd = struct('mean', mean(ctTrialStd, 1), 'std', std(ctTrialStd, 0, 1));
TACV = struct('mean', mean(taTrialCV, 1), 'std', std(taTrialCV, 0, 1));
CTCV = struct('mean', mean(ctTrialCV, 1), 'std', std(ctTrialCV, 0, 1));

% CV of the mean activation across realizations (distinct from temporal CV).
TAmean.CV = TAmean.std./TAmean.mean;
CTmean.CV = CTmean.std./CTmean.mean;

%% Mean activation and CV of the mean
% TA muscle
figure('Color', 'w', 'Position', [100 100 700 500]);
yyaxis left;  plot(fv, TAmean.mean, 'k');    ylabel('Mean muscle activation', 'FontSize', 24); ylim([0 1.1]);
yyaxis right; plot(fv, TAmean.CV, '--k');    ylabel('CV of the mean', 'FontSize', 24); ylim([0 0.25]);
ax = gca; ax.YAxis(1).Color = 'k'; ax.YAxis(2).Color = 'k';
set(ax, 'FontSize', 18); grid on;
xlabel('Firing rate [Hz]', 'FontSize', 24); xlim([0 250]);
title('TA muscle');

% CT muscle
figure('Color', 'w', 'Position', [100 100 700 500]);
yyaxis left;  plot(fv, CTmean.mean, 'k');    ylabel('Mean muscle activation', 'FontSize', 22); ylim([0 1.1]);
yyaxis right; plot(fv, CTmean.CV, '--k');    ylabel('CV of the mean', 'FontSize', 22); ylim([0 0.25]);
ax = gca; ax.YAxis(1).Color = 'k'; ax.YAxis(2).Color = 'k';
set(ax, 'FontSize', 18); grid on;
xlabel('Firing rate [Hz]', 'FontSize', 22); xlim([0 250]);
title('CT muscle');

% CT mean activation, with variability of both muscles.
figure('Color', 'w', 'Position', [100 100 700 500]);
yyaxis left;
hMean = plot(fv, CTmean.mean, 'k'); ylabel('Mean muscle activation', 'FontSize', 22); ylim([0 1.1]);
yyaxis right;
hCT = plot(fv, CTmean.CV, '--k'); hold on;
hTA = plot(fv, TAmean.CV, ':k'); ylabel('CV of the mean', 'FontSize', 22); ylim([0 0.25]);
ax = gca; ax.YAxis(1).Color = 'k'; ax.YAxis(2).Color = 'k';
set(ax, 'FontSize', 22); grid on;
xlabel('Firing rate [Hz]', 'FontSize', 22); xlim([0 250]);
legend([hMean hCT hTA], 'CT mean', 'CT CV', 'TA CV', 'Location', 'best');

%% Temporal CV across realizations
figure('Color', 'w', 'Position', [100 100 700 500]); hold on; grid on;
plot(fv, TACV.mean, 'k', 'LineWidth', 1);
plot(fv, CTCV.mean, '--k', 'LineWidth', 1);
ylabel('Average CV', 'FontSize', 22);
xlabel('Firing rate [Hz]', 'FontSize', 22);
set(gca, 'FontSize', 22); xlim([0 250]);
legend('TA', 'CT', 'Location', 'best');

figure('Color', 'w'); hold on; grid on;
plot(fv, TACV.std, 'k', 'LineWidth', 1);
plot(fv, CTCV.std, '--k', 'LineWidth', 1);
ylabel('SD of CV', 'FontSize', 22);
xlabel('Firing rate [Hz]', 'FontSize', 22);
set(gca, 'FontSize', 22); xlim([0 250]);
legend('TA', 'CT', 'Location', 'best');

figure('Color', 'w'); hold on; grid on;
plot(fv, TAmean.CV, 'k', 'LineWidth', 2);
plot(fv, CTmean.CV, '--k', 'LineWidth', 2);
xlabel('Firing rate [Hz]', 'FontSize', 22);
ylabel('CV of mean activation [-]', 'FontSize', 22);
legend('TA', 'CT', 'FontSize', 14, 'Location', 'best');

%% Muscle activation versus firing rate per GMU (simplified TA model)
% This exploratory analysis uses two representative twitch trains per GMU,
% rather than simulating each motor unit as in MA.MA_TA. It retains the
% original slow/fast weights and normalization factor for that approximation.

gmuFs = 10000;               % Sampling frequency [Hz]
gmuTsim = 2;                 % Simulation duration [s]
gmuFv = 10:10:300;           % Desired firing rates [Hz]
gmuTrials = 40;              % Independent realizations per firing rate
Nmax = 10;                   % Maximum number of GMUs
gmuN = round(gmuTsim*gmuFs);
gmuAnalysisIdx = round(0.2*gmuN):gmuN;

ns = 350*0.35;
nf = 350*0.65;
normalizationFactor = 3.1544e4;

% Alpha twitches (Martensson & Skoglund, 1964; simplified).
ps = MA.alpha_twitch(0.035, gmuFs, 0.5);  % Slow twitch
pf = MA.alpha_twitch(0.015, gmuFs, 0.5);  % Fast twitch

% CV of interspike intervals (Moritz, 2005).
CVisi = @(F) (10 + 20*exp(-F/50))/100;

gmuTotalTrialMean = zeros(gmuTrials, numel(gmuFv));
gmuFirstTrialMean = nan(gmuTrials, numel(gmuFv));
gmuLastTrialMean = nan(gmuTrials, numel(gmuFv));

rng(0, 'twister');

for k = 1:numel(gmuFv)
    fmax = gmuFv(k);
    Na = min(Nmax, round(fmax/5));  % Number of recruited GMUs (rule of five)
    fprintf('GMU analysis: firing rate %g Hz (%d/%d)\n', fmax, k, numel(gmuFv));

    for i = 1:gmuTrials
        % Reset the summed contraction for each independent realization.
        pT = zeros(1, gmuN);

        for j = 1:Na
            Fj = fmax - 5*(j-1) + 2*randn;
            f = min(Fj, 150);  % Maximum firing rate [Hz]

            pGMU = zeros(1, gmuN);
            if f > 0
                T = 1/f;
                Nspikes = round(1.1*gmuTsim/T);

                % Generate spike times with independent slow/fast ISI jitter.
                sig = CVisi(f)*T;
                impulseTimesSlow = cumsum(T*ones(1, Nspikes) + sig*randn(1, Nspikes));
                impulseTimesFast = cumsum(T*ones(1, Nspikes) + sig*randn(1, Nspikes));

                spikesSlow = round(impulseTimesSlow*gmuFs);
                spikesFast = round(impulseTimesFast*gmuFs);
                spikesSlow(spikesSlow <= 0) = 1;
                spikesFast(spikesFast <= 0) = 1;

                deltaSlow = zeros(1, gmuN);
                deltaFast = zeros(1, gmuN);
                deltaSlow(spikesSlow(spikesSlow <= gmuN)) = 1;
                deltaFast(spikesFast(spikesFast <= gmuN)) = 1;

                % Convolve the spike trains with their respective twitches.
                psT = conv(ps, deltaSlow);
                pfT = conv(pf, deltaFast);
                pGMU = ns*psT(1:gmuN) + nf*pfT(1:gmuN);
            end

            pT = pT + pGMU;

            % Track individual GMUs independently of the aggregate signal.
            if j == 1
                gmuFirstTrialMean(i, k) = mean(pGMU(gmuAnalysisIdx));
            elseif j == Nmax
                gmuLastTrialMean(i, k) = mean(pGMU(gmuAnalysisIdx));
            end
        end

        p_TA_GMU = pT/normalizationFactor;
        gmuTotalTrialMean(i, k) = mean(p_TA_GMU(gmuAnalysisIdx));
    end
end

gmuTotalMean = mean(gmuTotalTrialMean, 1);
gmuFirstMean = mean(gmuFirstTrialMean, 1);
gmuLastMean = mean(gmuLastTrialMean, 1);  % NaN where GMU 10 is not recruited

% Total normalized activation.
figure('Color', 'w', 'Position', [100 100 700 500]); hold on; grid on;
plot(gmuFv, gmuTotalMean, 'k');
xlabel('Firing rate [Hz]', 'FontSize', 22);
ylabel('Mean muscle activation [-]', 'FontSize', 22);
xlim([0 250]); ylim([0 1.1]);

% Individual GMU contractions in their original, unnormalized units.
figure('Color', 'w', 'Position', [100 100 700 500]); hold on; grid on;
plot(gmuFv, gmuFirstMean, 'k');
plot(gmuFv, gmuLastMean, '--k');
xlabel('Firing rate [Hz]', 'FontSize', 22);
ylabel('Mean GMU contraction [a.u.]', 'FontSize', 22);
xlim([0 250]);
legend('GMU 1', 'GMU 10', 'Location', 'best');
