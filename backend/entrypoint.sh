#!/bin/bash
set -e

MODEL_DIR="/app/model"
REPO="doda25-team11/model-service"

mkdir -p "$MODEL_DIR"

if [ ! -f "$MODEL_DIR/model.joblib" ]; then
    if [ -z "$MODEL_VERSION_TAG" ] || [ "$MODEL_VERSION_TAG" == "latest" ]; then
        echo "No model found. Fetching LATEST release..."
        API_URL="https://api.github.com/repos/$REPO/releases/latest"
    else
        echo "No model found. Fetching release tag: $MODEL_VERSION_TAG..."
        API_URL="https://api.github.com/repos/$REPO/releases/tags/$MODEL_VERSION_TAG"
    fi

    JSON=$(curl -s "$API_URL")
    
    MODEL_URL=$(echo "$JSON" | grep "browser_download_url" | grep "model.joblib" | cut -d '"' -f 4)
    PREPROC_URL=$(echo "$JSON" | grep "browser_download_url" | grep "preprocessor.joblib" | cut -d '"' -f 4)

    echo "Downloading model.joblib..."
    curl -L "$MODEL_URL" -o "$MODEL_DIR/model.joblib"

    echo "Downloading preprocessor.joblib..."
    curl -L "$PREPROC_URL" -o "$MODEL_DIR/preprocessor.joblib"

    echo "Model download complete."
else
    echo "Model already present in volume. Skipping download."
fi

exec python /app/src/serve_model.py
