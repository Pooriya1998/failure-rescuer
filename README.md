# Failure-Resilient CI/CD Pipeline

A GitHub Actions workflow designed to demonstrate reliable CI/CD execution, conditional testing, failure handling, automatic cleanup, and pipeline reporting.

## Overview

This project implements a failure-resilient CI pipeline for a hotel search application.

The workflow automatically runs on every push to any branch. It determines whether end-to-end (E2E) tests should run, executes the test suite when required, performs cleanup even if tests fail, and generates a pipeline report.

The main objective is to ensure that important post-test operations, such as cleanup and reporting, are not interrupted by test failures.

## Key Features

- **Automated CI:** Triggered on every push to any branch.
- **Dynamic Versioning:** Generates a unique version using the workflow run number and short Git commit SHA.
- **Conditional E2E Testing:** Supports skipping E2E tests using `[skip e2e]` in the commit message.
- **Failure-Resilient Cleanup:** Ensures cleanup runs even when tests fail.
- **Pipeline Reporting:** Generates a Markdown report containing job results and execution information.
- **Artifact Upload:** Stores the generated report as a GitHub Actions artifact.
- **Branch-Based Testing:** Supports testing different scenarios across Git branches.

## Pipeline Architecture

The workflow consists of three jobs:

```text
             Push Event
                  |
                  v
             +---------+
             | prepare |
             +---------+
                  |
          +-------+-------+
          |               |
     run_e2e=true    run_e2e=false
          |               |
          v               |
       +------+            |
       | test |            |
       +------+            |
          |               |
          +-------+-------+
                  |
                  v
              +--------+
              | report |
              +--------+
                  |
                  v
          Upload Report Artifact
```

### 1. Prepare

The `prepare` job:

- Checks out the repository.
- Generates a version in the following format:

  `1.0.<GITHUB_RUN_NUMBER>-<SHORT_SHA>`

- Reads the commit message safely through an environment variable.
- Sets the `run_e2e` output to `false` if the commit message contains `[skip e2e]`; otherwise, it sets it to `true`.

### 2. Test

The `test` job depends on `prepare` and runs only when `run_e2e` is `true`.

It performs three steps:

1. **Start test database:** Creates a temporary test directory.
2. **Run tests:** Executes `bash tests/run.sh`.
3. **Clean up test database:** Removes the temporary directory.

The cleanup step uses `if: always()` to ensure it runs even when the test command fails.

### 3. Report

The `report` job depends on both `prepare` and `test`.

It uses:

```yaml
if: always() && !cancelled()
```

This allows reporting to continue when the test job fails or is skipped, while preventing it from running after workflow cancellation.

The job generates `report.md`, adds the same report to the GitHub Actions job summary, and uploads it as an artifact named `pipeline-report`.

## Test Scenarios

The pipeline was validated against three scenarios:

| Scenario | Prepare | Test | Report | Workflow |
|---|---|---|---|---|
| Normal execution | Success | Success | Success | Success |
| Skip E2E tests | Success | Skipped | Success | Success |
| Test failure | Success | Failure | Success | Failure |

### Scenario 1: Normal Execution

A regular push triggers the complete pipeline. All jobs complete successfully.

### Scenario 2: Skip E2E Tests

A commit message containing `[skip e2e]` prevents the test job from running.

The report job still executes and records the test result as `skipped`.

### Scenario 3: Intentional Test Failure

A new hotel record with a discount exceeding the allowed limit is added:

```csv
5,Kavir Lodge,Yazd,70
```

The `discount_cap.sh` test detects the invalid discount and fails.

Despite the failure:

- The cleanup step executes successfully.
- The report job executes successfully.
- The report records the test result as `failure`.
- The overall workflow correctly finishes with a failed status.

## Project Structure

```text
failure-rescuer/
│
├── .github/
│   └── workflows/
│       └── pipeline.yml
│
├── data/
│   └── hotels.csv
│
├── tests/
│   ├── cases/
│   │   ├── city_present.sh
│   │   └── discount_cap.sh
│   └── run.sh
│
└── README.md
```

## Running Tests Locally

Run the test suite from the repository root:

```bash
bash tests/run.sh
```

A non-zero exit code indicates that at least one test case has failed.

## Technologies Used

- Git
- GitHub
- GitHub Actions
- YAML
- Bash
- PowerShell
- Docker (for local workflow linting with actionlint)

## What I Learned

Through this project, I practiced:

- Designing multi-job GitHub Actions workflows.
- Managing job dependencies using `needs`.
- Sharing data between jobs through outputs.
- Implementing conditional job execution.
- Handling success, failure, skipped, and cancelled states.
- Using `always()` for failure-resilient cleanup and reporting.
- Generating dynamic build versions.
- Creating GitHub Actions artifacts and job summaries.
- Managing branches and validating CI behavior through real workflow runs.

## Author

**Pouria Rahimzadeh**

GitHub: [Pooriya1998](https://github.com/Pooriya1998)
