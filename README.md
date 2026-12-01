# ensayosaact

## Description

The `ensayosaact` package allows users to query clinical trial information from the AACT (Aggregate Analysis of ClinicalTrials.gov) database using R and PostgreSQL.

The package provides functions to explore clinical trials by condition and summarize information about study phases, enrollment, and intervention types.

## Functions

### `resumen_ensayos_aact()`

Returns a summary of clinical trials for a specified condition, grouped by study phase. The output includes:

- Study phase
- Number of distinct clinical trials
- Average enrollment

Example:

```r
resumen_ensayos_aact("Melanoma")
```

### `intervenciones_ensayos_aact()`

Returns the number of clinical trials associated with each intervention type for a specified condition.

Example:

```r
intervenciones_ensayos_aact("Melanoma")
```

## Installation

You can install the package from GitHub using `remotes`:

```r
remotes::install_github("daniroble/ensayosaact")
```

## Requirements

To use the package, you need:

- R
- An AACT account
- AACT database credentials configured in your `.Renviron` file

Configure the following environment variables in `.Renviron`:

```text
AACT_USER=your_aact_username
AACT_PASSWORD=your_aact_password
```

Restart R after configuring your credentials.

## Data source

The package queries the AACT database, which provides access to data from ClinicalTrials.gov.

## Example workflow

```r
# Summary of clinical trials for melanoma
melanoma_summary <- resumen_ensayos_aact("Melanoma")

# View results
print(melanoma_summary)

# Intervention types for melanoma
melanoma_interventions <- intervenciones_ensayos_aact("Melanoma")

# View results
print(melanoma_interventions)
```

## Author

Package developed as an academic project.
