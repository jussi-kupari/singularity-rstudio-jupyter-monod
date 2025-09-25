#!/bin/bash

# Usage function
usage() {
    echo "Usage: $0 [command_and_args...]"
    echo ""
    echo "Uses hardcoded container: container.sif"
    echo ""
    echo "Examples:"
    echo "  $0 script.py"
    echo "  $0 conda install seaborn"
    echo "  $0 pip install git+https://github.com/user/repo.git"
    echo "  $0  # Interactive Python shell"
    exit 1
}

CONTAINER="container.sif"

# Check if container exists
if [ ! -f "$CONTAINER" ]; then
    echo "ERROR: Container file '$CONTAINER' not found!"
    echo "Please ensure container.sif is in the current directory."
    exit 1
fi

# Get the directory where this script is located (project root)
PROJECT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

# Create directories for user data
mkdir -p "${PROJECT_DIR}/R_libs"
mkdir -p "${PROJECT_DIR}/user_conda_packages"

# Create a temporary script to handle the environment setup
cat > /tmp/conda_wrapper_$$.sh << 'SCRIPT_EOF'
#!/bin/bash
# Set up environment variables
export R_LIBS_USER='/user_data/R_libs'

# Activate the built-in micromamba environment
export MAMBA_ROOT_PREFIX="/project/conda"
eval "$(/usr/local/bin/micromamba shell hook --shell bash)"
micromamba activate /project/conda/envs/python

# Add user conda packages to path if they exist
if [ -d '/user_data/user_conda_packages' ]; then
    export PYTHONPATH='/user_data/user_conda_packages:$PYTHONPATH'
fi

# Change to user data directory
cd /user_data

# Handle different commands
if [ "$1" = "conda" ] || [ "$1" = "micromamba" ]; then
    # Conda/micromamba commands
    if [ "$2" = "install" ]; then
        # For installs, add default channel if none specified
        shift 2  # Remove 'conda/micromamba install'
        if [[ "$*" != *"-c "* ]]; then
            micromamba install -c conda-forge "$@" -y
        else
            micromamba install "$@" -y
        fi
    else
        # Other conda commands
        shift 1  # Remove 'conda/micromamba'
        micromamba "$@"
    fi
elif [ "$1" = "pip" ]; then
    # Pip commands in conda environment
    if [ "$2" = "install" ]; then
        shift 2  # Remove 'pip install'
        pip install --target /user_data/user_conda_packages "$@"
    else
        pip "$@"
    fi
else
    # Regular python commands or scripts
    python "$@"
fi
SCRIPT_EOF

chmod +x /tmp/conda_wrapper_$$.sh

# Launch container with proper bindings
singularity exec \
    --bind "${PROJECT_DIR}:/user_data" \
    --bind "/tmp/conda_wrapper_$$.sh:/tmp/conda_wrapper.sh" \
    "$CONTAINER" \
    /tmp/conda_wrapper.sh "$@"

# Clean up
rm -f /tmp/conda_wrapper_$$.sh
