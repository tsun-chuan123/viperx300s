#!/bin/bash

# Build Docker image for ROS2 + ViperX-300S on Jetson
set -e

cd "$(dirname "$0")"

IMAGE_NAME="viperx300s-ros2:jetson-jazzy"
BUILD_CONTEXT=".."
DOCKERFILE="Dockerfile"

echo "=========================================="
echo "Building Docker Image"
echo "=========================================="
echo ""
echo "Image: $IMAGE_NAME"
echo "Context: $BUILD_CONTEXT"
echo "Dockerfile: $DOCKERFILE"
echo ""

# Build the image
docker build \
    --network=host \
    --tag $IMAGE_NAME \
    --file $DOCKERFILE \
    $BUILD_CONTEXT

if [ $? -eq 0 ]; then
    echo ""
    echo "=========================================="
    echo "✅ Build completed successfully!"
    echo "=========================================="
    echo ""
    echo "Image: $IMAGE_NAME"
    echo ""
    echo "Next: Start container with ./run.sh"
    echo ""
else
    echo ""
    echo "❌ Build failed!"
    exit 1
fi
