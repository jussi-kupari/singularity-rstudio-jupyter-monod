#!/bin/bash

# Usage function
usage() {
    echo "Usage: $0 <definition_file.def> [output_container.sif]"
    echo ""
    echo "Creates a Singularity container from a definition file using --fakeroot"
    echo ""
    echo "Examples:"
    echo "  $0 Rpy.def                    # Creates Rpy.sif"
    echo "  $0 Rpy.def my_container.sif   # Creates my_container.sif"
    echo "  $0 /path/to/definition.def    # Creates definition.sif"
    echo ""
    echo "Build output will be saved to: singularity_build.out"
    exit 1
}

# Check if definition file argument is provided
if [ $# -eq 0 ]; then
    usage
fi

DEFINITION_FILE="$1"

# Check if definition file exists
if [ ! -f "$DEFINITION_FILE" ]; then
    echo "ERROR: Definition file '$DEFINITION_FILE' not found!"
    exit 1
fi

# Determine output container name
if [ $# -eq 2 ]; then
    CONTAINER_NAME="$2"
else
    # If no output name provided, use "container.sif"
    CONTAINER_NAME="container.sif"
fi

# Get absolute paths for better error reporting
DEFINITION_FILE_ABS=$(realpath "$DEFINITION_FILE")
CONTAINER_NAME_ABS=$(realpath "$CONTAINER_NAME")

echo "=== Singularity Container Builder (Virtual Environment) ==="
echo "Definition file: $DEFINITION_FILE_ABS"
echo "Output container: $CONTAINER_NAME_ABS"
echo "Build log: $(pwd)/singularity_build.out"
echo ""

# Check if output container already exists
if [ -f "$CONTAINER_NAME" ]; then
    echo "WARNING: Container '$CONTAINER_NAME' already exists!"
    echo -n "Do you want to overwrite it? [y/N]: "
    read -r response
    if [[ ! "$response" =~ ^[Yy]$ ]]; then
        echo "Build cancelled."
        exit 0
    fi
    echo "Removing existing container..."
    rm -f "$CONTAINER_NAME"
fi

# Check if singularity is available
if ! command -v singularity >/dev/null 2>&1; then
    echo "ERROR: Singularity not found in PATH!"
    echo "Please install Singularity or load the appropriate module."
    exit 1
fi

# Check singularity version
SINGULARITY_VERSION=$(singularity version 2>/dev/null || singularity --version 2>/dev/null)
echo "Singularity version: $SINGULARITY_VERSION"
echo ""

# Validate definition file format
echo "Validating definition file..."
if ! grep -q "^Bootstrap:" "$DEFINITION_FILE"; then
    echo "ERROR: Definition file appears to be invalid (missing Bootstrap line)"
    exit 1
fi

echo "Definition file looks valid."
echo ""

# Show definition file summary
echo "=== Definition File Summary ==="
echo "Bootstrap: $(grep '^Bootstrap:' "$DEFINITION_FILE" | cut -d: -f2- | xargs)"
echo "From: $(grep '^From:' "$DEFINITION_FILE" | cut -d: -f2- | xargs)"
if grep -q "%post" "$DEFINITION_FILE"; then
    echo "Post-installation steps: Yes"
else
    echo "Post-installation steps: No"
fi
echo ""

# Start the build
echo "=== Starting Container Build ==="
echo "This may take 10-30 minutes depending on your system and network speed..."
echo "Build output is being saved to: singularity_build.out"
echo ""

# Record build start time
BUILD_START=$(date)
BUILD_START_TIMESTAMP=$(date +%s)

# Build the container
echo "Running: singularity build --fakeroot $CONTAINER_NAME $DEFINITION_FILE"
echo ""

if singularity build --fakeroot "$CONTAINER_NAME" "$DEFINITION_FILE" 2>&1 | tee singularity_build.out; then
    # Build succeeded
    BUILD_END=$(date)
    BUILD_END_TIMESTAMP=$(date +%s)
    BUILD_DURATION=$((BUILD_END_TIMESTAMP - BUILD_START_TIMESTAMP))
    
    echo ""
    echo "=== Build Completed Successfully! ==="
    echo "Container: $CONTAINER_NAME_ABS"
    echo "Size: $(du -h "$CONTAINER_NAME" | cut -f1)"
    echo "Started: $BUILD_START"
    echo "Finished: $BUILD_END"
    echo "Duration: $(printf '%02d:%02d:%02d' $((BUILD_DURATION/3600)) $((BUILD_DURATION%3600/60)) $((BUILD_DURATION%60)))"
    echo ""
    
    # Test the container
    echo "=== Testing Container ==="
    echo "Testing basic container functionality..."
    
    if singularity exec "$CONTAINER_NAME" echo "Container test: OK"; then
        echo "✓ Container execution test passed"
    else
        echo "✗ Container execution test failed"
    fi
    
    # Test virtual environment
    echo "Testing Python virtual environment..."
    if singularity exec "$CONTAINER_NAME" test -f /project/python_env/bin/activate; then
        echo "✓ Virtual environment found"
        
        # Test Python and packages
        if singularity exec "$CONTAINER_NAME" bash -c "source /project/python_env/bin/activate && python -c 'import scanpy; print(\"Scanpy version:\", scanpy.__version__)'"; then
            echo "✓ Python and scanpy working"
        else
            echo "✗ Python environment test failed"
        fi
    else
        echo "✗ Virtual environment not found"
    fi
    
    # Test R
    echo "Testing R environment..."
    if singularity exec "$CONTAINER_NAME" R --version >/dev/null 2>&1; then
        echo "✓ R is available"
        
        # Test reticulate configuration
        if singularity exec "$CONTAINER_NAME" test -f /project/.Rprofile; then
            echo "✓ R profile for reticulate configuration found"
        else
            echo "✗ R profile not found"
        fi
    else
        echo "✗ R not available"
    fi
    
    echo ""
    echo "=== Next Steps ==="
    echo "1. Test the container with your scripts:"
    echo "   ./run_python.sh $CONTAINER_NAME -c \"import scanpy; print('Hello from container!')\""
    echo ""
    echo "2. Start Jupyter Lab:"
    echo "   ./run_jupyter.sh $CONTAINER_NAME"
    echo ""
    echo "3. Install additional packages:"
    echo "   ./run_python.sh $CONTAINER_NAME pip install package_name"
    echo ""
    
else
    # Build failed
    BUILD_END=$(date)
    
    echo ""
    echo "=== Build Failed! ==="
    echo "Started: $BUILD_START"
    echo "Failed: $BUILD_END"
    echo ""
    echo "Check the build log for errors:"
    echo "  cat singularity_build.out"
    echo ""
    echo "Common issues and solutions:"
    echo "1. Network issues: Check internet connectivity"
    echo "2. Permission issues: Ensure you have write permissions"
    echo "3. Disk space: Check available disk space (df -h)"
    echo "4. Definition file errors: Validate definition file syntax"
    echo ""
    echo "For detailed troubleshooting, check the build log:"
    echo "  grep -i error singularity_build.out"
    
    exit 1
fi
