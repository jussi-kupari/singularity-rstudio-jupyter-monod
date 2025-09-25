#!/bin/bash

# Usage function
usage() {
    echo "Usage: $0 [singularity_node]"
    echo ""
    echo "Uses hardcoded container: container.sif"
    echo ""
    echo "This script is meant to be called by HTCondor job submission."
    echo "For interactive use, use run_jupyter.sh instead."
    exit 1
}

CONTAINER="container.sif"
SINGULARITY_NODE="${1:-monod10.mbb.ki.se}"

# Configuration for HTCondor job
PROJECT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PORT=$(shuf -i 8000-9000 -n 1)
CUSTOM_TOKEN=$(openssl rand -hex 32)

# Write connection info to file
cat > "${PROJECT_DIR}/jupyter_connection_info.txt" << EOF
Jupyter Lab Connection Information (Condor Job - Micromamba)
==========================================================
Date: $(date)
Container: ${CONTAINER}
Node: ${SINGULARITY_NODE}
Port: ${PORT}
Token: ${CUSTOM_TOKEN}
Job ID: ${CLUSTER}.${PROCESS}

SSH Tunnel Command:
ssh -N -L ${PORT}:${SINGULARITY_NODE}:${PORT} $(whoami)@monod.mbb.ki.se

Browser URL:
http://localhost:${PORT}/?token=${CUSTOM_TOKEN}

Instructions:
1. Run the SSH tunnel command in a separate terminal
2. Open the browser URL
3. The job will keep running until manually removed with 'condor_rm ${CLUSTER}'

Job will keep running until manually stopped.
==================================
EOF

echo "Starting Jupyter Lab with container: ${CONTAINER}"
echo "Connection details written to: ${PROJECT_DIR}/jupyter_connection_info.txt"

# SSH to Singularity node and run Jupyter Lab
ssh -o StrictHostKeyChecking=no ${SINGULARITY_NODE} "
    echo 'Connected to ${SINGULARITY_NODE}';
    cd '${PROJECT_DIR}' || exit 1;
    mkdir -p R_libs user_conda_packages;
    echo 'Starting Jupyter Lab with Micromamba environment...';
    
    # Create wrapper script for Jupyter
    cat > /tmp/jupyter_conda_condor_wrapper_\$\$.sh << 'JUPYTER_EOF'
#!/bin/bash
export R_LIBS_USER='/user_data/R_libs'
export MAMBA_ROOT_PREFIX='/project/conda'
eval \"\$(/usr/local/bin/micromamba shell hook --shell bash)\"
micromamba activate /project/conda/envs/python
if [ -d '/user_data/user_conda_packages' ]; then
    export PYTHONPATH='/user_data/user_conda_packages:\$PYTHONPATH'
fi
cd /user_data
jupyter-lab --ip=0.0.0.0 --port=${PORT} --no-browser --allow-root --NotebookApp.token='${CUSTOM_TOKEN}'
JUPYTER_EOF
    
    chmod +x /tmp/jupyter_conda_condor_wrapper_\$\$.sh;
    
    singularity exec \
        --bind '${PROJECT_DIR}:/user_data' \
        --bind '/tmp/jupyter_conda_condor_wrapper_'\$\$'.sh:/tmp/jupyter_wrapper.sh' \
        '${CONTAINER}' \
        /tmp/jupyter_wrapper.sh;
    
    rm -f /tmp/jupyter_conda_condor_wrapper_\$\$.sh;
"
echo "Jupyter Lab session ended at $(date)"
