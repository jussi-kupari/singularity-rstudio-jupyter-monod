#!/bin/bash

# Usage function
usage() {
    echo "Usage: $0 [singularity_node]"
    echo ""
    echo "Uses hardcoded container: container.sif"
    echo ""
    echo "Examples:"
    echo "  $0"
    echo "  $0 monod10.mbb.ki.se"
    echo ""
    echo "If singularity_node is not specified, defaults to monod10.mbb.ki.se"
    exit 1
}

CONTAINER="container.sif"
SINGULARITY_NODE="${1:-monod10.mbb.ki.se}"  # Default to monod10.mbb.ki.se if not provided

# Check if container exists
if [ ! -f "$CONTAINER" ]; then
    echo "ERROR: Container file '$CONTAINER' not found!"
    echo "Please ensure container.sif is in the current directory."
    exit 1
fi

# Configuration
PROJECT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PORT=$(shuf -i 8000-9000 -n 1)
CUSTOM_TOKEN=$(openssl rand -hex 32)

echo "=== Jupyter Lab Launcher (Interactive) - Micromamba ==="
echo "Current node: $(hostname)"
echo "Singularity node: ${SINGULARITY_NODE}"
echo "Container: ${CONTAINER}"
echo "Project directory: ${PROJECT_DIR}"
echo "Port: ${PORT}"
echo "Token: ${CUSTOM_TOKEN}"

# Create directories
mkdir -p "${PROJECT_DIR}/R_libs"
mkdir -p "${PROJECT_DIR}/user_conda_packages"

# Test SSH connection
echo "Testing SSH connection to ${SINGULARITY_NODE}..."
if ! ssh -o ConnectTimeout=10 -o StrictHostKeyChecking=no ${SINGULARITY_NODE} "echo 'SSH connection successful'"; then
    echo "ERROR: Cannot SSH to ${SINGULARITY_NODE}"
    exit 1
fi

# Test if Singularity is available on target node
echo "Testing Singularity on ${SINGULARITY_NODE}..."
if ! ssh -o StrictHostKeyChecking=no ${SINGULARITY_NODE} "command -v singularity >/dev/null 2>&1"; then
    echo "ERROR: Singularity not found on ${SINGULARITY_NODE}"
    exit 1
fi

# Test if container exists on remote node
echo "Testing container access..."
if ! ssh -o StrictHostKeyChecking=no ${SINGULARITY_NODE} "test -f '${CONTAINER}'"; then
    echo "ERROR: Container not found at ${CONTAINER} on ${SINGULARITY_NODE}"
    exit 1
fi

# Test if conda environment exists in container
echo "Testing Micromamba environment..."
if ! ssh -o StrictHostKeyChecking=no ${SINGULARITY_NODE} "singularity exec '${CONTAINER}' test -d '/project/conda/envs/python'"; then
    echo "ERROR: Micromamba environment not found in container"
    exit 1
fi

echo ""
echo "All tests passed. Starting Jupyter Lab with Micromamba..."
echo ""
echo "To access Jupyter Lab:"
echo "1. Set up SSH tunnel: ssh -N -L ${PORT}:${SINGULARITY_NODE}:${PORT} $(whoami)@monod.mbb.ki.se"
echo "2. Open browser to: http://localhost:${PORT}"
echo "3. Use this token for authentication: ${CUSTOM_TOKEN}"
echo "   Or use direct URL: http://localhost:${PORT}/?token=${CUSTOM_TOKEN}"
echo ""
echo "Press Ctrl+C to stop the server"
echo ""

# Write connection info to file
cat > "${PROJECT_DIR}/jupyter_connection_info.txt" << EOF
Jupyter Lab Connection Information (Micromamba)
==============================================
Date: $(date)
Container: ${CONTAINER}
Node: ${SINGULARITY_NODE}
Port: ${PORT}
Token: ${CUSTOM_TOKEN}

SSH Tunnel Command:
ssh -N -L ${PORT}:${SINGULARITY_NODE}:${PORT} $(whoami)@monod.mbb.ki.se

Browser URL:
http://localhost:${PORT}/?token=${CUSTOM_TOKEN}
EOF

# SSH to Singularity node and run Jupyter Lab
ssh -o StrictHostKeyChecking=no ${SINGULARITY_NODE} "
    echo 'Connected to ${SINGULARITY_NODE}';
    cd '${PROJECT_DIR}' || exit 1;
    mkdir -p R_libs user_conda_packages;
    echo 'Starting Jupyter Lab with Micromamba environment...';
    
    # Create wrapper script for Jupyter
    cat > /tmp/jupyter_conda_wrapper_\$\$.sh << 'JUPYTER_EOF'
#!/bin/bash
export R_LIBS_USER='/user_data/R_libs'
export MAMBA_ROOT_PREFIX='/project/conda'
eval \"\$(/usr/local/bin/micromamba shell hook --shell bash)\"
micromamba activate /project/conda/envs/python
if [ -d '/user_data/user_conda_packages' ]; then
    export PYTHONPATH='/user_data/user_conda_packages:\$PYTHONPATH'
fi
cd /user_data
jupyter-lab --ip=0.0.0.0 --port=${PORT} --no-browser --allow-root --NotebookApp.token='${CUSTOM_TOKEN}' --NotebookApp.password=''
JUPYTER_EOF
    
    chmod +x /tmp/jupyter_conda_wrapper_\$\$.sh;
    
    singularity exec \
        --bind '${PROJECT_DIR}:/user_data' \
        --bind '/tmp/jupyter_conda_wrapper_'\$\$'.sh:/tmp/jupyter_wrapper.sh' \
        '${CONTAINER}' \
        /tmp/jupyter_wrapper.sh;
    
    rm -f /tmp/jupyter_conda_wrapper_\$\$.sh;
"
echo "Jupyter Lab session ended at $(date)"
