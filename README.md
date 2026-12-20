# Code for: Bayesian Forecasting of U.S. Recessions Using New Keynesian Models with Heterogeneous Expectations

This repository contains the MATLAB code and data for:

> Elias, Christopher J. (2022). "Bayesian Forecasting of U.S. Recessions Using New Keynesian Models with Heterogeneous Expectations." *Applied Economics Letters*, 30(9), 1218–1221. https://doi.org/10.1080/13504851.2022.2041173

The paper compares Bayesian point forecasts from a small-scale and a medium-scale New Keynesian model during the 2001, 2007 and 2020 U.S. recessions. Each model is estimated under adaptive learning with homogeneous expectations (HO in the paper, `AL` in the code) and with heterogeneous expectations (HE in the paper, `ALH` in the code). The two tables of the paper report the forecast error of the homogeneous model relative to the heterogeneous model.

## Requirements

- MATLAB with the Statistics and Machine Learning Toolbox.
- For the medium-scale model, a computer with at least 16 GB of memory.
- Dynare, only for the two `.mod` files, which are not needed for the tables.

## Contents

There are four code folders, one for each model and expectations type. Each is self-contained, and its scripts are run from inside it.

| Folder | Model | File prefix |
|---|---|---|
| `Small-Scale Model/AL` | Small-scale, homogeneous expectations | `ssnkf_al` |
| `Small-Scale Model/ALH` | Small-scale, heterogeneous expectations | `ssnkf_alh` |
| `Medium-Scale Model/AL` | Medium-scale, homogeneous expectations | `msnkf_al` |
| `Medium-Scale Model/ALH` | Medium-scale, heterogeneous expectations | `msnkf_alh` |

The main files in each folder, where `<prefix>` is the prefix in the table above and `<model>` is `ssnkf` or `msnkf`:

| File | Purpose |
|---|---|
| `<prefix>_main_estimation.m` | Estimation script: Random Walk Metropolis-Hastings draws from the posterior distribution, for one recession. |
| `<prefix>_main_forecast.m` | Forecast script: point forecasts and forecast errors for one recession, from the saved draws. |
| `<prefix>_load_data_set_estimation.m`, `<prefix>_load_data_set_forecast.m` | Load the data, starting values, priors and proposal settings, and the saved draws. |
| `<model>_data_2001.mat`, `<model>_data_2007.mat`, `<model>_data_2020.mat`, `<model>_data.mat` | Quarterly U.S. data up to the business cycle peak before each recession (for estimation), and the full sample 1947Q2–2021Q2 (for the forecast period). |
| `<prefix>_parameters_<year>.csv` | Starting values and prior distributions, one row per parameter. |
| `<prefix>_sigma_hat_<year>.csv` | Covariance matrix of the Metropolis-Hastings proposal distribution. |

The other `.m` files in each folder are functions that the two main scripts call: the model equations and state-space form, the learning algorithm, the Kalman filter, the prior densities and matrix helpers. The two `ALH` folders also hold `ssnkf_main.m` or `msnkf_main.m`, which calculates impulse responses and is not used for the tables.

Outside the code folders:

- `Small-Scale Model/Data/SSNKF Data.xlsx` and `Medium-Scale Model/Data/MSNKF Data.xlsx` hold the raw series from FRED and the calculations that turn them into the model data. No script reads them.
- `Small-Scale Model/Dynare/ssnkf.mod` and `Medium-Scale Model/Dynare/msnkf.mod` are Dynare files for the rational expectations versions of the models.

## How to run

The recession is chosen with `data_set_identifier` near the top of both main scripts: `1` for 2001, `2` for 2007 and `3` for 2020. As stored, the scripts are not all set to the same recession, so set it in every script before each run.

For each folder and each recession:

1. **Estimate.** Set `data_set_identifier` in `<prefix>_main_estimation.m` and run the script. It makes 100,000 Metropolis-Hastings draws.

2. **Save the draws.** The estimation script does not save its results, and the forecast script reads them from a file. After the estimation has finished, and before clearing the workspace, save the draws under the name `<prefix>_mh_draws_<year>.mat`. For example, in `Small-Scale Model/AL` for 2020:

   ```matlab
   save('ssnkf_al_mh_draws_2020.mat','mh_theta','mh_theta_A','mh_theta_B','mh_theta_R_A','mh_theta_R_B','mh_theta_s','mh_theta_P','T');
   ```

   The eight variables are the same in all four folders.

3. **Forecast.** Set the same `data_set_identifier` in `<prefix>_main_forecast.m` and run the script. The forecast errors are in the structure `rsfe`: each field is a 6 × 1 vector with the absolute error of the point forecast at horizons of one to six quarters after the business cycle peak.

Both main scripts start with `clear`, so copy the values of `rsfe` that you need before running the next script. The tables of the paper divide the `rsfe` values from the `AL` folder by those from the `ALH` folder.

The fields of `rsfe` are `obsgry` (output growth), `obspi` (inflation) and `obsR` (interest rate) for the small-scale model, and `dy`, `dc`, `dinve`, `dw` (growth of output, consumption, investment and the real wage), `labobs` (hours worked), `pinfobs` (inflation) and `robs` (interest rate) for the medium-scale model.

**Run time.** A small-scale estimation takes about 20 minutes and a forecast under a minute. A medium-scale estimation takes roughly 3 to 4 hours, uses about 5 GB of memory and gives a draws file of roughly 1.6 GB; a medium-scale forecast takes roughly 40 minutes. For a quick test, set `number_draws` in the estimation script and `m2` in the forecast script to a small number such as 300.

## Notes

- The estimation must be run, and its draws saved by hand, before a forecast can be run. The author's saved draws are not in the repository.
- The Dynare files are not needed for the tables. As stored, they name data files that are not in the repository.
- `nearestSPD.m` (John D'Errico) and `gensys.m`, `qzdiv.m` and `qzswitch.m` (Christopher A. Sims) were written by others.
- The tag `v1.0.0` is the code as it was when the paper was published. No code file has been changed since; the Dynare files and the data workbooks were added.

## Citation and license

If you use this code, please cite the paper above; the details are in `CITATION.cff`. The author's code is released under the MIT License; see `LICENSE`. The license does not cover the four files by other authors named above.
