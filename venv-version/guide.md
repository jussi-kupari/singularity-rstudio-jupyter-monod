# Virtual Environment Singularity Scripts Usage Guide

This guide covers the usage of the Python virtual environment-based Singularity scripts for running R and Python workflows.

## Prerequisites

1. **Container**: Built using the virtual environment Singularity definition file (named `container.sif`)
2. **Scripts**: All script files with execute permissions (`chmod +x *.sh`)
3. **SSH Access**: Ability to SSH to the Singularity execution nodes

## Files Overview

- **`create_container.sh`** - Container builder script
- **`run_python.sh`** - General Python/pip runner
- **`run_jupyter.sh`** - Interactive Jupyter Lab launcher
- **`run_jupyter_condor.sh`** - HTCondor batch job version
- **`submit_jupyter`** - HTCondor submission file

All scripts use the hardcoded container name `container.sif` for simplicity.

## Setup

### 1. Build Your Container

First, create your Singularity container from the virtual environment definition file:

```bash
# Make the builder script executable
chmod +x create_container.sh

# Build container (takes 10-30 minutes) - creates container.sif
./create_container.sh Rpy.def

# Or specify custom output name if needed
./create_container.sh Rpy.def my_custom_name.sif
```

**Build Process:**
- Always creates `container.sif` by default (unless you specify a different name)
- Validates definition file format
- Shows build progress with live output
- Saves full build log to `singularity_build.out`
- Tests container functionality after build
- Provides troubleshooting info if build fails

### 2. Setup Scripts

1. Copy all script files to your project directory
2. Make them executable:
   ```bash
   chmod +x create_container.sh run_python.sh run_jupyter.sh run_jupyter_condor.sh
   ```
3. Your `container.sif` file will be created by the build process

## Basic Python Usage

### Run Python Scripts
```bash
# Run a Python script
./run_python.sh my_script.py

# Run with arguments
./run_python.sh my_script.py arg1 arg2

# Interactive Python shell
./run_python.sh

# Execute Python code directly
./run_python.sh -c "import scanpy; print('Scanpy version:', scanpy.__version__)"
```

### Package Management with pip

```bash
# Install packages from PyPI
./run_python.sh pip install seaborn plotly umap-learn

# Install from GitHub
./run_python.sh pip install git+https://github.com/scverse/scanpy.git

# Install specific versions
./run_python.sh pip install pandas==1.5.0 numpy>=1.20

# Install with extra requirements
./run_python.sh pip install scanpy[leiden,plotting]

# Install from local files
./run_python.sh pip install /path/to/package.whl

# Install in editable mode (for development)
./run_python.sh pip install -e ./my_local_package

# List installed packages
./run_python.sh pip list

# Show package information
./run_python.sh pip show scanpy

# Uninstall packages
./run_python.sh pip uninstall package_name

# Upgrade packages
./run_python.sh pip install --upgrade scanpy
```

## Jupyter Lab Usage

### Interactive Jupyter Lab

```bash
# Start Jupyter Lab (default node: monod10.mbb.ki.se)
./run_jupyter.sh

# Start on specific node
./run_jupyter.sh monod11.mbb.ki.se
```

**Access Steps:**
1. Run the script - it will show connection details
2. In a separate terminal, run the SSH tunnel command displayed
3. Open your browser to the URL shown
4. Use the token provided for authentication

### HTCondor Batch Jobs

```bash
# Submit the job (uses container.sif automatically)
condor_submit submit_jupyter

# Check job status
condor_q

# View connection info after job starts
cat jupyter_connection_info.txt

# Stop the job when done
condor_rm JOB_ID
```

## Directory Structure

The scripts automatically create and use these directories:

```
project_directory/
├── create_container.sh            # Container builder
├── run_python.sh
├── run_jupyter.sh
├── run_jupyter_condor.sh
├── submit_jupyter
├── Rpy.def                        # Singularity definition file
├── container.sif                  # Built container (hardcoded name)
├── singularity_build.out          # Build log (created during build)
├── R_libs/                        # R packages (persistent)
├── user_python_packages/          # User-installed Python packages (persistent)
├── jupyter_connection_info.txt    # Connection details for Jupyter
└── your_data_files.py             # Your scripts and data
```

## Package Installation Details

**Where packages are installed:**
- **Container packages**: Built-in virtual environment (read-only)
- **User packages**: `./user_python_packages/` (persistent, writable)

**Package priority:**
1. User packages in `./user_python_packages/` (highest priority)
2. Container packages in `/project/python_env/` (built-in)
3. System packages (lowest priority)

## R and RStudio Integration

**RStudio Server** (if you have RStudio scripts):
- Works exactly as before
- R packages install to `./R_libs/`
- Python automatically available via `reticulate`

**Using Python from R:**
```r
library(reticulate)
# Python environment is automatically configured

# Import Python modules
scanpy <- import("scanpy")
pd <- import("pandas")

# Use Python code
py_run_string("import scanpy as sc")
```

## Troubleshooting

### Common Issues

**1. Container not found**
```bash
ERROR: Container file 'Rpy.sif' not found!
```
- Solution: Ensure container path is correct
- Use absolute path if needed: `./run_python.sh /full/path/to/Rpy.sif`

**2. SSH connection failed**
```bash
ERROR: Cannot SSH to monod10.mbb.ki.se
```
- Solution: Check SSH keys and network connectivity
- Try a different node: `./run_jupyter.sh Rpy.sif other_node.domain.com`

**3. Virtual environment not found**
```bash
ERROR: Python virtual environment not found in container
```
- Solution: Container was not built with virtual environment definition
- Rebuild container using the virtual environment Singularity definition

**4. Package import errors**
```python
ModuleNotFoundError: No module named 'new_package'
```
- Solution: Check if package installed correctly
- List packages: `./run_python.sh Rpy.sif pip list`
- Check PYTHONPATH includes user packages

### Performance Tips

**1. Use absolute paths for containers in different locations**
```bash
./run_python.sh /shared/containers/Rpy.sif script.py
```

**2. Install frequently used packages once**
```bash
# Create a setup script for common packages
echo "pip install seaborn plotly umap-learn" > setup_packages.py
./run_python.sh Rpy.sif setup_packages.py
```

**3. Use conda packages when available for complex dependencies**
- Consider switching to the conda version for packages with complex native dependencies

## Complete Workflow Example

### From Scratch Setup
```bash
# 1. Get the definition file and scripts (copy from artifacts)
# 2. Build the container
chmod +x create_container.sh
./create_container.sh Rpy.def

# 3. Test the container
./run_python.sh Rpy.sif -c "import scanpy; print('Container ready!')"

# 4. Install additional packages
./run_python.sh Rpy.sif pip install cellxgene plotly

# 5. Start Jupyter for analysis
./run_jupyter.sh Rpy.sif
```

### Single-cell RNA-seq Analysis
```bash
# Install additional packages
./run_python.sh Rpy.sif pip install cellxgene bbknn

# Run analysis script
./run_python.sh Rpy.sif analyze_scrna.py

# Start Jupyter for interactive exploration
./run_jupyter.sh Rpy.sif
```

### Machine Learning Pipeline
```bash
# Install ML packages
./run_python.sh Rpy.sif pip install xgboost lightgbm optuna

# Run training script
./run_python.sh Rpy.sif train_model.py --config config.yaml

# Evaluate results
./run_python.sh Rpy.sif -c "import joblib; model = joblib.load('model.pkl'); print('Model loaded successfully')"
```

### Bioinformatics Workflow
```bash
# Install bioinformatics tools
./run_python.sh Rpy.sif pip install biopython pysam

# Process sequencing data
./run_python.sh Rpy.sif process_sequences.py input.fastq output.bam

# Generate reports in Jupyter
./run_jupyter.sh Rpy.sif
```
