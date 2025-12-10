# Tests Directory

This directory contains unit and integration tests for the workflow.

## Structure

- **unit/**: Tests for individual rules and functions
- **integration/**: End-to-end workflow tests

## Running Tests

### Unit Tests
```bash
cd workflow
snakemake --profile ../.tests/unit
```

### Integration Tests
```bash
cd workflow
snakemake --profile ../.tests/integration
```

## Adding Tests

When adding tests:
1. Create appropriate test file in `unit/` or `integration/`
2. Use test data from workflow (small BAM files)
3. Validate outputs against expected results
4. Document test purpose and expectations

## Test Naming Convention

- Unit tests: `test_<rulename>.py`
- Integration tests: `test_workflow_<feature>.py`
