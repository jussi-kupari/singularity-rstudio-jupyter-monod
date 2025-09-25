#!/bin/bash

# Usage function
usage() {
    echo "Usage: $0 [python_command_or_args...]"
    echo ""
    echo "Uses hardcoded container: container.sif"
    echo ""
    echo "Examples:"
    echo "  $0 script.py"
    echo "  $0 -c \"import scanpy; print('hello')\""
    echo "  $0 pip install seaborn"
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

# Create directories for user data (R packages, additional Python packages)
mkdir -p "${PROJECT_DIR}/R_libs"
mkdir -p "${PROJECT_DIR}/user_python_packages"

# Create a temporary script to handle the environment setup
cat > /tmp/python_wrapper_$$.sh << 'SCRIPT_EOF'
#!/bin/bash
# Set up environment variables to use user directories
export R_LIBS_USER='/user_data/R_libs'

# Activate the built-in virtual environment
source /project/python_env/bin/activate

# Add user Python packages to path if they exist
if [ -d '/user_data/user_python_packages' ]; then
    export PYTHONPATH='/user_data/user_python_packages:$PYTHONPATH'
fi

# Change to user data directory
cd /user_data

# Handle different commands
if [ "$1" = "pip" ]; then
    # For pip installs, use --target to install to user directory
    if [ "$2" = "install" ]; then
        shift 2  # Remove 'pip install'
        pip install --target /user_data/user_python_packages "$@"
    else
        # Other pip commands (list, show, etc.) - run normally
        pip "$@"
    fi
else
    # Regular python commands or scripts
    python "$@"
fi
SCRIPT_EOF

chmod +x /tmp/python_wrapper_$$.sh

# Launch container with proper bindings
singularity exec \
    --bind "${PROJECT_DIR}:/user_data" \
    --bind "/tmp/python_wrapper_$$.sh:/tmp/python_wrapper.sh" \
    "$CONTAINER" \
    /tmp/python_wrapper.sh "$@"

# Clean up
rm -f /tmp/python_wrapper_$$.sh
