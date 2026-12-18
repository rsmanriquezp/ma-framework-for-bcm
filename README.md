# Neurophysiological Muscle Activation for Vocal Fold Models

MATLAB implementation of the neurophysiological muscle activation scheme proposed in Manríquez et al. (2019) [1], developed at the Voice Production Laboratory (VPLab), Universidad Técnica Federico Santa María, Chile.

The framework generates time-varying laryngeal muscle activation signals by modelling motor unit recruitment, variations in firing rates and interspike intervals, and the summation of muscle twitches. These signals can be used to control biomechanical models of the vocal folds, including the Body-Cover Model (BCM) [2] through the muscle activation rules described in [3].

## Repository contents

| File / folder | Description |
| --- | --- |
| `+MA/` | Stochastic and deterministic activation models for the cricothyroid (CT), thyroarytenoid (TA), lateral cricoarytenoid (LCA) and posterior cricoarytenoid (PCA) muscles. |
| `BasicExample.m` | Basic example of generating a muscle activation signal. |
| `BasicPlots.m` | Illustrations of muscle twitches, wave summation and activation at different firing rates. |
| `FireRatePlot.m` | Analysis of muscle activation and variability as a function of firing rate. |
| `MAwithBCM.m` | Example of coupling the muscle activation framework with the Body-Cover Model of the vocal folds. |

## Getting started

Download or clone this repository and open its root directory in MATLAB. Keep the `+MA` package folder intact.

To run a standalone muscle activation example:

```matlab
BasicExample
```

The activation functions can also be called directly. For example, to generate a CT muscle activation signal:

```matlab
fs = 10000;   % Sampling frequency [Hz]
f = 80;       % Desired firing rate [Hz]
T = 5;        % Simulation duration [s]

a_CT = MA.MA_CT(fs, f, T);
```

Run `BasicPlots` for additional examples, or `FireRatePlot` to analyse activation statistics across firing rates. The latter performs repeated simulations and may take considerable time with its default settings.

## Coupling with the Body-Cover Model

The external Body-Cover Model and muscle-to-mechanical parameter rules are not distributed with this repository. They can be obtained from the [VPLab-USM/LaDIVA repository](https://github.com/VPLab-USM/LaDIVA), which contains the required `@BodyCoverModel` and `@MuscleActivation` class folders.

1. Download or clone the external repository.
2. Add the directory containing both class folders to the MATLAB path.
3. Return to the root directory of this repository and run the coupled simulation:

```matlab
addpath('/path/to/LaDIVA')
MAwithBCM
```

Replace the example path with the actual local path to LaDIVA. Use compatible versions of the two external classes. The example generates CT and TA activation signals, updates the biomechanical parameters of the BCM at each simulation step, and plots vocal fold mass displacements and glottal area. Simulation parameters, including firing rates and subglottal pressure, can be adjusted within `MAwithBCM.m`.

## References

If you use the muscle activation framework in your research, please cite [1]. When using the coupled BCM implementation, please also cite [2] and [3] and acknowledge the external implementation.

1. Manríquez, R., Peterson, S. D., Prado, P., Orio, P., Galindo, G. E., & Zañartu, M. (2019). Neurophysiological Muscle Activation Scheme for Controlling Vocal Fold Models. *IEEE Transactions on Neural Systems and Rehabilitation Engineering, 27*(5), 1043–1052. [DOI: 10.1109/TNSRE.2019.2906030](https://doi.org/10.1109/TNSRE.2019.2906030).
2. Story, B. H., & Titze, I. R. (1995). Voice simulation with a body-cover model of the vocal folds. *The Journal of the Acoustical Society of America, 97*(2), 1249–1260. [DOI: 10.1121/1.412234](https://doi.org/10.1121/1.412234).
3. Titze, I. R., & Story, B. H. (2002). Rules for controlling low-dimensional vocal fold models with muscle activation. *The Journal of the Acoustical Society of America, 112*(3), 1064–1076. [DOI: 10.1121/1.1496080](https://doi.org/10.1121/1.1496080).

## Acknowledgements

The external BCM and muscle activation rules were implemented by Gabriel Alzamendi, based on earlier work by Matías Zañartu and Gabriel Galindo.
