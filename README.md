# Replication package: Bayesian Forecasting of U.S. Recessions Using New Keynesian Models with Heterogeneous Expectations

This repository contains the code and data for:

> Elias, Christopher J. (2022). "Bayesian Forecasting of U.S. Recessions Using New Keynesian Models with Heterogeneous Expectations." *Applied Economics Letters*, 30(9), 1218–1221. https://doi.org/10.1080/13504851.2022.2041173

The paper compares Bayesian point forecasts from a small-scale and a medium-scale New Keynesian model during the 2001, 2007 and 2020 U.S. recessions. Each model is estimated under adaptive learning with homogeneous expectations (HO in the paper, `AL` in the code) and with heterogeneous expectations (HE in the paper, `ALH` in the code). The two tables of the paper report the root mean squared forecast error of the homogeneous model relative to the heterogeneous model.

## Requirements

- MATLAB with the Statistics and Machine Learning Toolbox (`mvnrnd`, `normrnd`, `unifrnd`, `prctile`).
- For the medium-scale model, a computer with at least 16 GB of memory; see [Run time, memory and disk space](#run-time-memory-and-disk-space).
- Dynare is needed only for the two `.mod` files, which are not part of the replication steps; see [Dynare files](#dynare-files).

The results in the paper were most likely produced with MATLAB R2019b on Windows; the release was not recorded at the time. This package was tested with MATLAB R2025a on Windows 11. See [Verification](#verification) for what was tested.

## Contents

There are four code folders, one for each model and expectations type. Each is self-contained, and its scripts are run from inside it.

| Folder | Model | File prefix |
|---|---|---|
| `Small-Scale Model/AL` | Small-scale, homogeneous expectations | `ssnkf_al` |
| `Small-Scale Model/ALH` | Small-scale, heterogeneous expectations | `ssnkf_alh` |
| `Medium-Scale Model/AL` | Medium-scale, homogeneous expectations | `msnkf_al` |
| `Medium-Scale Model/ALH` | Medium-scale, heterogeneous expectations | `msnkf_alh` |

The files in each folder, where `<prefix>` is the prefix in the table above and `<model>` is `ssnkf` or `msnkf`:

| File | Purpose |
|---|---|
| `<prefix>_main_estimation.m` | Estimation script. Draws from the posterior distribution with the Random Walk Metropolis-Hastings algorithm for one recession. |
| `<prefix>_main_forecast.m` | Forecast script. Simulates the model forward from each posterior draw and calculates the point forecasts and forecast errors for one recession. |
| `<prefix>_load_data_set_estimation.m` | Loads the data, starting values, priors and proposal distribution settings for the chosen recession. |
| `<prefix>_load_data_set_forecast.m` | Loads the saved posterior draws and the data for the forecast period. |
| `<prefix>_random_walk_metropolis_hastings_algorithm.m`, `<prefix>_log_posterior_calculate.m`, `log_prior_calculate.m`, `log_pdf_*.m` | Metropolis-Hastings algorithm, log posterior kernel and prior densities. |
| `<model>_ree_canonical_form.m`, `<prefix>_condensed_form.m`, `<model>_build_state_space_matrices.m`, `alh_update_state_space_matrices.m`, `hee_solution.m` | Model equations, state-space form and the heterogeneous expectations equilibrium. |
| `<prefix>_update_beliefs.m`, `initialize_learning.m`, `initialize_learning_forecasting.m`, `rls_update_beliefs.m`, `rls_update_moment_matrix.m`, `ridge_correction_mechanism.m` | Constant gain adaptive learning. |
| `kalman_filter.m`, `kalman_filter_initialize.m` | Kalman filter for the likelihood. |
| `matrix_inverse.m`, `matrix_quadratic_solve.m`, `test_*.m` | Matrix helper functions and checks. |
| `nearestSPD.m` | Nearest symmetric positive definite matrix. Third-party code; see [Third-party code](#third-party-code). |
| `<model>_data.mat`, `<model>_data_2001.mat`, `<model>_data_2007.mat`, `<model>_data_2020.mat` | Data; see [Data](#data). |
| `<prefix>_parameters_2001.csv`, `_2007.csv`, `_2020.csv` | Starting values and prior distributions; see [Data](#data). |
| `<prefix>_sigma_hat_2001.csv`, `_2007.csv`, `_2020.csv` | Covariance matrices for the Metropolis-Hastings proposal distribution; see [Data](#data). |

The two `ALH` folders also contain files that are not used for the tables in the paper:

| File | Purpose |
|---|---|
| `ssnkf_main.m`, `msnkf_main.m` | Calculates impulse responses of the heterogeneous expectations model at the parameter values in `<prefix>_parameter_estimates.csv`. The responses are stored in the workspace variable `resp`; no figure is drawn. |
| `ree_sims.m`, `ree_uhlig.m` | Rational expectations solutions, called by the two scripts above. |
| `gensys.m`, `qzdiv.m`, `qzswitch.m` | Third-party code called by `ree_sims.m`; see [Third-party code](#third-party-code). |
| `<prefix>_parameter_estimates.csv` | Parameter values read by the two scripts above. |

`Small-Scale Model/Data/SSNKF Data.xlsx` and `Medium-Scale Model/Data/MSNKF Data.xlsx` hold the raw series and the calculations that turn them into the model data; see [Data](#data). `Small-Scale Model/Dynare/ssnkf.mod` and `Medium-Scale Model/Dynare/msnkf.mod` are described under [Dynare files](#dynare-files).

## Data

### Observed series

The data are quarterly U.S. series. The `.mat` files hold the transformed series that the models use:

| Model | Variables in the `.mat` files |
|---|---|
| Small-scale | `obsgry` per capita real output growth, `obspi` annualized inflation, `obsR` federal funds rate |
| Medium-scale | `dy` output growth, `dc` consumption growth, `dinve` investment growth, `dw` real wage growth, `labobs` hours worked, `pinfobs` inflation, `robs` nominal interest rate |

| File | Rows | Observations (rows 3 to the last row) |
|---|---|---|
| `<model>_data_2001.mat` | 218 | 1947Q2–2001Q1 |
| `<model>_data_2007.mat` | 245 | 1947Q2–2007Q4 |
| `<model>_data_2020.mat` | 293 | 1947Q2–2019Q4 |
| `<model>_data.mat` | 299 | 1947Q2–2021Q2 |

The first two rows of every file are zeros and are not used (`first_observation = 3`). The three dated files end at the business cycle peak before each recession and are used for estimation. The full file is used by the forecast scripts for the six quarters after each peak. The dated files are the first rows of the full file. The data files in an `AL` folder and in the matching `ALH` folder are the same.

The raw series come from FRED (Federal Reserve Bank of St. Louis). The small-scale data are built as in Herbst and Schorfheide (2016) from real GDP, the civilian noninstitutional population, the consumer price index and the federal funds rate. The medium-scale data are built as in Smets and Wouters (2007) from real GDP, the GDP deflator, personal consumption expenditures, fixed private investment, civilian employment, the civilian noninstitutional population, average weekly hours, compensation per hour and the federal funds rate. The raw series and the calculations that transform them are in two Excel workbooks, `Small-Scale Model/Data/SSNKF Data.xlsx` and `Medium-Scale Model/Data/MSNKF Data.xlsx`. In each, the `Data` sheet has the raw series on the left and the transformed series on the right, for 1947Q1–2021Q2, and the sheets `2001`, `2007` and `2020` are the same sheet cut off at each business cycle peak. The medium-scale workbook names the FRED series (`GDPC96`, `GDPDEF`, `PCEC`, `FPI`, `CE16OV`, `LNS10000000`, `PRS85006023`, `PRS85006103` and the federal funds rate). The transformed series in the two `Data` sheets equal the series in `ssnkf_data.mat` and `msnkf_data.mat` exactly. No script reads the workbooks or writes the `.mat` files.

### Starting values, priors and proposal covariance

- `<prefix>_parameters_<year>.csv` has one row per estimated parameter, in the order of the parameter vector `theta`. The columns are the starting value, the code of the prior distribution, and its two hyperparameters. The codes are listed at the top of `log_prior_calculate.m`: 1 beta, 2 gamma, 3 normal, 4 inverse gamma, 5 uniform.
- `<prefix>_sigma_hat_<year>.csv` is the covariance matrix of the Metropolis-Hastings proposal distribution. It is multiplied by the square of the scaling parameter `c`, which is set for each recession in `<prefix>_load_data_set_estimation.m`. A comment in the code says that these matrices were obtained from Dynare. The Dynare files describe the rational expectations versions of the models, which do not have the learning gain parameters or the proportion of type-A agents; how the rows and columns for those parameters were obtained is not documented.
- How the starting values were chosen is not documented.

## How to replicate

Each cell of Table 1 (small-scale model) and Table 2 (medium-scale model) is the forecast error of the homogeneous model divided by the forecast error of the heterogeneous model, for one variable, one forecast horizon and one recession. This takes 12 estimation runs and 12 forecast runs: four folders, three recessions each.

The recession is chosen with `data_set_identifier` near the top of both main scripts: `1` for 2001, `2` for 2007 and `3` for 2020. As stored, the scripts are not all set to the same recession, so set it in every script before each run.

For each folder and each recession:

1. **Estimate.** Set `data_set_identifier` in `<prefix>_main_estimation.m` and run the script. It makes 100,000 Metropolis-Hastings draws with random number seed 123. The acceptance rate is in `acceptance_rate`.

2. **Save the draws.** The estimation script does not save its results, and the forecast script reads them from a file. After the estimation script has finished, and before clearing the workspace, save the draws under the name that the forecast script expects, with the year of the recession (2001, 2007 or 2020). For example, in `Small-Scale Model/AL` for 2020:

   ```matlab
   save('ssnkf_al_mh_draws_2020.mat','mh_theta','mh_theta_A','mh_theta_B','mh_theta_R_A','mh_theta_R_B','mh_theta_s','mh_theta_P','T');
   ```

   The file name is `<prefix>_mh_draws_<year>.mat`. The eight variables are the same in all four folders.

3. **Forecast.** Set the same `data_set_identifier` in `<prefix>_main_forecast.m` and run the script. It uses all 100,000 draws, with random number seed 123. The forecast errors are in the structure `rsfe`: each field is a 6 × 1 vector with the absolute error of the point forecast (the mean across draws) at horizons of one to six quarters after the business cycle peak.

Both main scripts start with `clear`, so copy the values of `rsfe` that you need before running the next script.

Then divide the `rsfe` values from the `AL` folder by those from the `ALH` folder, field by field. The fields correspond to the columns of the tables as follows:

| Table 1 column | Field | | Table 2 column | Field |
|---|---|---|---|---|
| First (Output Growth) | `rsfe.obsgry` | | Output Growth | `rsfe.dy` |
| Second | `rsfe.obspi` (inflation) | | Consumption Growth | `rsfe.dc` |
| Third | `rsfe.obsR` (interest rate) | | Investment Growth | `rsfe.dinve` |
| | | | Real Wage Growth | `rsfe.dw` |
| | | | Hours Worked | `rsfe.labobs` |
| | | | Inflation | `rsfe.pinfobs` |
| | | | Nominal Interest Rate | `rsfe.robs` |

The headings of the second and third columns of the published Table 1 are discussed under [Verification](#verification). The rows of each panel are the six forecast horizons. The medians in the last row and last column of each panel are calculated from these ratios; that calculation is not part of the code.

### Run time, memory and disk space

Times are from the test machine (a 2020s desktop), with several runs going at the same time.

| | Small-scale model | Medium-scale model |
|---|---|---|
| One estimation run (100,000 draws) | 16 to 22 minutes (measured) | roughly 3 to 4 hours (extrapolated from 300 draws) |
| One forecast run | under 1 minute (measured) | roughly 40 minutes (extrapolated from 300 draws) |
| Saved draws file | 18 to 34 MB (measured) | roughly 1.6 GB (extrapolated from 300 draws) |

The runs are independent, so the 12 estimations can be run at the same time in separate MATLAB sessions if the computer has the memory for it. A medium-scale estimation stores the beliefs, moment matrices and filter output of every draw and of every candidate draw; at 100,000 draws these arrays take about 5 GB of memory.

## Verification

Checked on 18 December 2026 with MATLAB R2025a on Windows 11, on a copy of the code and following the steps above.

**Small-scale model (Table 1): run in full.** All six estimations and all six forecasts were run with the stored settings. The forecast errors were compared with the author's own record of the forecast errors behind Table 1, which is not part of this repository, and the ratios were compared with Table 1 as it appears in the author's final manuscript.

| Recession | Homogeneous model (`AL`) | Heterogeneous model (`ALH`) | Table 1 panel |
|---|---|---|---|
| 2001 | All 18 forecast errors reproduced | All 18 forecast errors reproduced | All 18 ratios equal the published values |
| 2007 | All 18 forecast errors reproduced | Not reproduced | Not reproduced; see below |
| 2020 | All 18 forecast errors reproduced | All 18 forecast errors reproduced | All 18 ratios equal the published values |

"Reproduced" means equal to the four significant digits of the author's record. The medians in the 2001 and 2020 panels follow from the ratios.

**2007, heterogeneous model.** With the stored settings, the forecast errors of the heterogeneous model for 2007 differ from the author's record, so the 2007 panel of Table 1 is not reproduced: 4 of its 18 ratios equal the published values. The ratios in the second and third columns are within 0.06 of the published values. The output growth column differs more, most of all at the first horizon, where the forecast error is 0.383 against 0.0376 in the author's record; this gives a ratio of 1.90 against the published 19.35.

The settings that produced the recorded 2007 results for this model are not known. The stored scaling parameter for this run is `c = 3.7`. Runs with `c` set to 3.5, 3.6, 3.8, 3.9, 4 and 4.3 did not reproduce the record either. Across these seven runs the first-horizon forecast error for output growth ranged from 0.047 to 0.383, while the errors for inflation and the interest rate at that horizon varied by about 1 percent. The first-horizon output growth ratio for 2007 is therefore sensitive to the Metropolis-Hastings chain.

Acceptance rates of the six runs were 0.196, 0.395 and 0.392 for the homogeneous model and 0.205, 0.214 and 0.358 for the heterogeneous model (2001, 2007, 2020).

**Column headings of Table 1.** The values in the second and third columns of the published Table 1 are the ratios for `rsfe.obspi` and `rsfe.obsR`, in that order. In the code and the data, `obspi` is inflation and `obsR` is the federal funds rate. The table heads these two columns "Nominal Interest Rate" and "Inflation", so the two headings appear to be interchanged. The table under [How to replicate](#how-to-replicate) pairs each field with the column that holds its values.

**Medium-scale model (Table 2): short runs only.** All six estimations and all six forecasts were run with 300 draws instead of 100,000 (`number_draws = 300` in the estimation script and `m2 = 300` in the forecast script). They ran without error. The full runs were not made, so Table 2 was not reproduced or compared.

**Other scripts.** `ssnkf_main.m` and `msnkf_main.m` run without error.

**Not tested.** Full medium-scale runs; the Dynare files; the code on macOS or Linux.

## Dynare files

`Small-Scale Model/Dynare/ssnkf.mod` and `Medium-Scale Model/Dynare/msnkf.mod` are Dynare model files for the rational expectations versions of the two models. They are not needed to produce the tables. Comments in the small-scale file say that it was used to compare the value of the log posterior with the MATLAB code and to obtain parameter values and the proposal covariance matrix at the posterior mode.

The files are included as they were found in the author's working folders, where they were last changed in 2025, after the paper was published. As stored, `ssnkf.mod` only solves and simulates the model; its estimation commands are commented out, and one of them names a data file (`dsge1_data`) that is not in this repository. The estimation command in `msnkf.mod` names a data file (`msnkf_data_2010`) that is not in this repository either. The commented-out commands in `ssnkf.mod` show the form used with the data in this repository, for example `datafile=ssnkf_data_2001,first_obs=3`. The Dynare files were not run for this package.

## Third-party code

These files were written by others and are included because the code calls them. They are not covered by the license of this repository; the rights remain with their authors.

- `gensys.m`, `qzdiv.m` and `qzswitch.m`, by Christopher A. Sims (`ALH` folders).
- `nearestSPD.m`, by John D'Errico, distributed on the MATLAB Central File Exchange (all four folders). It implements a method of Nicholas J. Higham.

## Versions

- **v1.0.0** is the code as it was when the paper was published.
- Changes since v1.0.0. No code file was changed.
  - The two Dynare model files and the two data workbooks were added.
  - `Medium-Scale Model/ALH/parameter_draws.csv`, which no script reads, was removed. It is still available in v1.0.0.
  - This README, a license and a citation file were added.

## Citation

If you use this code, please cite the paper above. Citation metadata is in `CITATION.cff`.

## License

The author's code is released under the MIT License; see `LICENSE`. See [Third-party code](#third-party-code) for the files it does not cover.
