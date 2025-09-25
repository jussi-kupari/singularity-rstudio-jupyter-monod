# Conda/Micromamba Singularity Scripts Usage Guide

This guide covers the usage of the Conda/Micromamba-based Singularity scripts for running R and Python workflows.

## Prerequisites

1. **Container**: Built using the micromamba Singularity definition file (named `container.sif`)
2. **Scripts**: All script files with execute permissions (`chmod +x *.sh`)
3. **SSH Access**: Ability to SSH to the Singularity execution nodes

## Files Overview

- **`create_container.sh`** - Container builder script  
- **`run_conda.sh`** - General Python/conda/pip runner
- **`run_jupyter.sh`** - Interactive Jupyter Lab launcher
- **`run_jupyter_condor.sh`** - HTCondor batch job version
- **`submit_jupyter`** - HTCondor submission file

All scripts use the hardcoded container name `container.sif` for simplicity.

## Setup

### 1. Build Your Container

First, create your Singularity container from the micromamba definition file:

```bash
# Make the builder script executable
chmod +x create_container.sh

# Build container (takes 15-45 minutes) - creates container.sif
./create_container.sh conda_container.def

# Or specify custom output name if needed
./create_container.sh conda_container.def my_custom_name.sif
```

**Build Process:**
- Always creates `container.sif` by default (unless you specify a different name)
- Validates definition file format  
- Shows build progress with live output
- Saves full build log to `singularity_build.out`
- Tests container functionality after build
- Provides troubleshooting info if build fails
- Conda builds typically take longer due to dependency resolution

### 2. Setup Scripts

1. Copy all script files to your project directory
2. Make them executable:
   ```bash
   chmod +x create_container.sh run_conda.sh run_jupyter.sh run_jupyter_condor.sh
   ```
3. Your `container.sif` file will be created by the build process

## Basic Python Usage

### Run Python Scripts
```bash
# Run a Python script
./run_conda.sh my_script.py

# Run with arguments
./run_conda.sh my_script.py arg1 arg2

# Interactive Python shell
./run_conda.sh

# Execute Python code directly
./run_conda.sh -c "import scanpy; print('Scanpy version:', scanpy.__version__)"
```

## Package Management

### Conda Package Management

```bash
# Install packages from conda-forge (default channel)
./run_conda.sh conda install seaborn plotly

# Install from specific channels
./run_conda.sh conda install -c bioconda scanpy
./run_conda.sh conda install -c conda-forge -c bioconda biopython

# Install specific versions
./run_conda.sh conda install pandas=1.5.0 numpy>=1.20

# Install multiple packages
./run_conda.sh conda install seaborn plotly umap-learn -y

# Using micromamba directly (faster)
./run_conda.sh micromamba install -c conda-forge xgboost -y

# List installed packages
./run_conda.sh conda list
./run_conda.sh micromamba list

# Search for packages
./run_conda.sh conda search package_name
./run_conda.sh micromamba search -c bioconda package_name

# Show package information
./run_conda.sh conda info package_name

# Remove packages
./run_conda.sh conda remove package_name -y
```

### Pip Package Management (in Conda Environment)

```bash
# Install packages from PyPI (when not available in conda)
./run_conda.sh pip install cellxgene bbknn

# Install from GitHub
./run_conda.sh pip install git+https://github.com/scverse/scanpy.git

# Install specific versions
./run_conda.sh pip install pandas==1.5.0

# Install from local files
./run_conda.sh pip install /path/to/package.whl

# Install in editable mode
./run_conda.sh pip install -e ./my_local_package

# List pip packages
./run_conda.sh pip list

# Show package information
./run_conda.sh pip show package_name

# Uninstall pip packages
./run_conda.sh pip uninstall package_name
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
├── create_container.sh             # Container builder
├── run_conda.sh
├── run_jupyter.sh
├── run_jupyter_condor.sh
├── submit_jupyter
├── conda_container.def             # Singularity definition file
├── container.sif                   # Built container (hardcoded name)
├── singularity_build.out           # Build log (created during build)
├── R_libs/                # Conda/Micromamba Singularity Scripts Usage Guide

This guide covers the usage of the Conda/Micromamba-based Singularity scripts for running R and Python workflows.

## Prerequisites

1. **Container**: Built using the micromamba Singularity definition file
2. **Scripts**: All four script files with execute permissions (`chmod +x *.sh`)
3. **SSH Access**: Ability to SSH to the Singularity execution nodes

## Files Overview

- **`create_container.sh`** - Container builder script  
- **`run_conda.sh`** - General Python/conda/pip runner
- **`run_jupyter.sh`** - Interactive Jupyter Lab launcher
- **`run_jupyter_condor.sh`** - HTCondor batch job version
- **`submit_jupyter`** - HTCondor submission file

## Setup

### 1. Build Your Container

First, create your Singularity container from the micromamba definition file:

```bash
# Make the builder script executable
chmod +x create_container.sh

# Build container (takes 15-45 minutes)
./create_container.sh conda_container.def

# Or specify custom output name
./create_container.sh conda_container.def my_conda.sif

# Build with definition file in different location
./create_container.sh /path/to/micromamba_definition.def
```

**Build Process:**
- Validates definition file format  
- Shows build progress with live output
- Saves full build log to `singularity_build.out`
- Tests container functionality after build
- Provides troubleshooting info if build fails
- Conda builds typically take longer due to dependency resolution

### 2. Setup Scripts

1. Copy all script files to your project directory
2. Make them executable:
   ```bash
   chmod +x create_container.sh run_conda.sh run_jupyter.sh run_jupyter_condor.sh
   ```
3. Your container file will be created by the build process

## Basic Python Usage

### Run Python Scripts
```bash
# Run a Python script
./run_conda.sh conda_container.sif my_script.py

# Run with arguments
./run_conda.sh conda_container.sif my_script.py arg1 arg2

# Interactive Python shell
./run_conda.sh conda_container.sif

# Execute Python code directly
./run_conda.sh conda_container.sif -c "import scanpy; print('Scanpy version:', scanpy.__version__)"
```

## Package Management

### Conda Package Management

```bash
# Install packages from conda-forge (default channel)
./run_conda.sh conda_container.sif conda install seaborn plotly

# Install from specific channels
./run_conda.sh conda_container.sif conda install -c bioconda scanpy
./run_conda.sh conda_container.sif conda install -c conda-forge -c bioconda biopython

# Install specific versions
./run_conda.sh conda_container.sif conda install pandas=1.5.0 numpy>=1.20

# Install multiple packages
./run_conda.sh conda_container.sif conda install seaborn plotly umap-learn -y

# Using micromamba directly (faster)
./run_conda.sh conda_container.sif micromamba install -c conda-forge xgboost -y

# List installed packages
./run_conda.sh conda_container.sif conda list
./run_conda.sh conda_container.sif micromamba list

# Search for packages
./run_conda.sh conda_container.sif conda search package_name
./run_conda.sh conda_container.sif micromamba search -c bioconda package_name

# Show package information
./run_conda.sh conda_container.sif conda info package_name

# Remove packages
./run_conda.sh conda_container.sif conda remove package_name -y
```

### Pip Package Management (in Conda Environment)

```bash
# Install packages from PyPI (when not available in conda)
./run_conda.sh conda_container.sif pip install cellxgene bbknn

# Install from GitHub
./run_conda.sh conda_container.sif pip install git+https://github.com/scverse/scanpy.git

# Install specific versions
./run_conda.sh conda_container.sif pip install pandas==1.5.0

# Install from local files
./run_conda.sh conda_container.sif pip install /path/to/package.whl

# Install in editable mode
./run_conda.sh conda_container.sif pip install -e ./my_local_package

# List pip packages
./run_conda.sh conda_container.sif pip list

# Show package information
./run_conda.sh conda_container.sif pip show package_name

# Uninstall pip packages
./run_conda.sh conda_container.sif pip uninstall package_name
```

## Jupyter Lab Usage

### Interactive Jupyter Lab

```bash
# Start Jupyter Lab (default node: monod10.mbb.ki.se)
./run_jupyter.sh conda_container.sif

# Start on specific node
./run_jupyter.sh conda_container.sif monod11.mbb.ki.se

# Start with different container
./run_jupyter.sh /path/to/other_container.sif
```

**Access Steps:**
1. Run the script - it will show connection details
2. In a separate terminal, run the SSH tunnel command displayed
3. Open your browser to the URL shown
4. Use the token provided for authentication

### HTCondor Batch Jobs

```bash
# Edit submit_jupyter to set your container
nano submit_jupyter
# Change: arguments = conda_container.sif

# Submit the job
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
├── create_container.sh             # Container builder
├── run_conda.sh
├── run_jupyter.sh
├── run_jupyter_condor.sh
├── submit_jupyter
├── conda_container.def             # Singularity definition file
├── conda_container.sif             # Built container (created by create_container.sh)
├── singularity_build.out           # Build log (created during build)
├── R_libs/                         # R packages (persistent)
├── user_conda_packages/            # User-installed Python packages (persistent)
├── jupyter_connection_info.txt     # Connection details for Jupyter
└── your_data_files.py              # Your scripts and data
```

## Package Installation Strategy

### When to use Conda vs Pip

**Use Conda for:**
- Scientific packages with complex dependencies (numpy, scipy, scikit-learn)
- Packages with native libraries (opencv, gdal, cartopy)
- Packages available in conda-forge or bioconda channels
- Better dependency resolution for complex environments

**Use Pip for:**
- Pure Python packages not available in conda
- Bleeding-edge versions from GitHub
- Development packages in editable mode
- Packages only available on PyPI

### Installation Priority

**Package priority (highest to lowest):**
1. User packages in `./user_conda_packages/` (pip-installed)
2. Conda environment packages (conda-installed)
3. Container packages in `/project/conda/envs/python/` (built-in)
4. System packages (lowest priority)

### Recommended Installation Order

```bash
# 1. First try conda (better dependency resolution)
./run_conda.sh container.sif conda install package_name

# 2. If not available in conda, use pip
./run_conda.sh container.sif pip install package_name

# 3. For development versions, use GitHub
./run_conda.sh container.sif pip install git+https://github.com/user/repo.git
```

## R and RStudio Integration

**RStudio Server** (if you have RStudio scripts):
- Works exactly as before
- R packages install to `./R_libs/`
- Python automatically available via `reticulate`

**Using Python from R:**
```r
library(reticulate)
# Conda environment is automatically configured

# Import Python modules
scanpy <- import("scanpy")
pd <- import("pandas")

# Use Python code
py_run_string("import scanpy as sc")

# Check Python configuration
py_config()
```

## Advanced Usage

### Environment Information

```bash
# Check conda environment info
./run_conda.sh container.sif micromamba info

# List all environments
./run_conda.sh container.sif conda env list

# Check package dependencies
./run_conda.sh container.sif conda list --show-channel-urls
```

### Channel Management

```bash
# Add custom channels for session
./run_conda.sh container.sif conda install -c my_channel -c conda-forge package_name

# Popular bioinformatics channels
./run_conda.sh container.sif conda install -c bioconda -c conda-forge biopython
./run_conda.sh container.sif conda install -c plotly -c conda-forge plotly
```

## Troubleshooting

### Container Build Issues

**1. Build fails with conda/micromamba errors**
```bash
CondaHTTPError: HTTP 000 CONNECTION FAILED
```
- Solution: Check internet connectivity and conda channel accessibility
- Check build log: `grep -i "conda\|mamba\|channel" singularity_build.out`

**2. Build fails with dependency conflicts**
```bash
UnsatisfiableError: The following specifications were found to be incompatible
```
- Solution: Review package versions in definition file
- Simplify package list and install additional packages after build

**3. Micromamba download fails**
```bash
ERROR: Failed to download micromamba
```
- Solution: Check if micromamba download URL is accessible
- Try building with a different micromamba version

**4. Build runs out of disk space (more common with conda)**
```bash
No space left on device
```
- Solution: Conda environments can be large (2-5GB+)
- Ensure 10+ GB free space for conda builds
- Clean conda cache if building repeatedly

**5. Conda environment not found after build**
```bash
ERROR: Micromamba environment not found in container
```
- Solution: Check micromamba installation in build log
- Verify environment creation succeeded during build

### Common Runtime Issues

**1. Container not found**
```bash
ERROR: Container file 'conda_container.sif' not found!
```
- Solution: Ensure container path is correct
- Use absolute path: `./run_conda.sh /full/path/to/container.sif`

**2. Micromamba environment not found**
```bash
ERROR: Micromamba environment not found in container
```
- Solution: Container was not built with micromamba definition
- Rebuild container using the micromamba Singularity definition

**3. Channel not found**
```bash
PackagesNotFoundError: The following packages are not available from current channels
```
- Solution: Try different channels or use pip
```bash
# Try conda-forge
./run_conda.sh container.sif conda install -c conda-forge package_name

# Try bioconda for bioinformatics packages
./run_conda.sh container.sif conda install -c bioconda package_name

# Fall back to pip
./run_conda.sh container.sif pip install package_name
```

**4. Conflicting dependencies**
```bash
UnsatisfiableError: The following specifications were found to be incompatible
```
- Solution: Let conda resolve or use pip for specific packages
```bash
# Let conda try to resolve
./run_conda.sh container.sif conda install package_name --force-reinstall

# Use pip to bypass conda dependency resolution
./run_conda.sh container.sif pip install package_name
```

### Performance Tips

**1. Use micromamba for faster operations**
```bash
# micromamba is faster than conda
./run_conda.sh container.sif micromamba install -c conda-forge package_name -y
```

**2. Batch install packages**
```bash
# Install multiple packages at once for better dependency resolution
./run_conda.sh container.sif conda install numpy pandas scikit-learn matplotlib -y
```

**3. Use mamba-compatible channels**
```bash
# conda-forge is optimized for fast resolution
./run_conda.sh container.sif micromamba install -c conda-forge package_list -y
```

## Complete Workflow Example  

### From Scratch Setup
```bash
# 1. Get the definition file and scripts (copy from artifacts)
# 2. Build the container
chmod +x create_container.sh
./create_container.sh conda_container.def

# 3. Test the container  
./run_conda.sh conda_container.sif -c "import scanpy; print('Container ready!')"

# 4. Install additional packages
./run_conda.sh conda_container.sif conda install plotly -y
./run_conda.sh conda_container.sif pip install cellxgene

# 5. Start Jupyter for analysis
./run_jupyter.sh conda_container.sif
```

### Bioinformatics Pipeline
```bash
# Install bioinformatics packages
./run_conda.sh container.sif conda install -c bioconda biopython pysam bedtools -y
./run_conda.sh container.sif pip install scanpy cellxgene

# Run analysis
./run_conda.sh container.sif analyze_genomics.py

# Interactive exploration
./run_jupyter.sh container.sif
```

### Geospatial Analysis
```bash
# Install geospatial packages (complex dependencies - use conda)
./run_conda.sh container.sif conda install -c conda-forge geopandas cartopy rasterio -y

# Add visualization tools
./run_conda.sh container.sif conda install -c conda-forge folium plotly -y

# Run geospatial analysis
./run_conda.sh container.sif geospatial_analysis.py
```

### Machine Learning with GPU
```bash
# Install ML packages with GPU support
./run_conda.sh container.sif conda install -c conda-forge pytorch torchvision cudatoolkit -y
./run_conda.sh container.sif conda install -c conda-forge xgboost-gpu lightgbm -y

# Add experiment tracking
./run_conda.sh container.sif pip install wandb mlflow

# Train models
./run_conda.sh container.sif train_gpu_model.py
```

### Multi-omics Analysis
```bash
# Install single-cell packages
./run_conda.sh container.sif conda install -c conda-forge -c bioconda scanpy anndata -y
./run_conda.sh container.sif pip install scvi-tools cellrank

# Add proteomics tools
./run_conda.sh container.sif conda install -c bioconda pyteomics -y

# Run integrated analysis
./run_conda.sh container.sif multi_omics_pipeline.py
```
