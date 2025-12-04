#!/bin/bash
set -e

MODEL_DIR="/app/model"
REPO="doda25-team11/model-service"

MODEL_VERSION_TAG="${MODEL_VERSION_TAG:?MODEL_VERSION_TAG environment variable must be set}"

mkdir -p "$MODEL_DIR"

if [ -f "$MODEL_DIR/model.joblib" ] && [ -f "$MODEL_DIR/preprocessor.joblib" ]; then
  echo "Using cached model in $MODEL_DIR (tag: $MODEL_VERSION_TAG)."
else
  echo "No complete model found in cache. Downloading version '$MODEL_VERSION_TAG'..."

  API_URL="https://api.github.com/repos/$REPO/releases/tags/$MODEL_VERSION_TAG"
  JSON=$(curl -fsSL "$API_URL")

  MODEL_URL=$(echo "$JSON"   | grep "browser_download_url" | grep "model.joblib"        | cut -d '"' -f 4)
  PREPROC_URL=$(echo "$JSON" | grep "browser_download_url" | grep "preprocessor.joblib" | cut -d '"' -f 4)

  if [ -z "${MODEL_URL:-}" ] || [ -z "${PREPROC_URL:-}" ]; then
    echo "ERROR: Could not find model or preprocessor assets for tag '$MODEL_VERSION_TAG'." >&2
    exit 1
  fi

  echo "Downloading model.joblib..."
  curl -fsSL "$MODEL_URL" -o "$MODEL_DIR/model.joblib"

  echo "Downloading preprocessor.joblib..."
  curl -fsSL "$PREPROC_URL" -o "$MODEL_DIR/preprocessor.joblib"

  echo "Model download complete."
fi

exec python /app/src/serve_model.py