#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

IMAGE="me:0.0.1"

git pull --ff-only

# Capture the current containers before the build moves the image tag.
containers=$(docker ps -aq --filter "ancestor=$IMAGE")
docker build -t "$IMAGE" .

# Keep the site running until the replacement image is ready.
while IFS= read -r container; do
    if [[ -n "$container" ]]; then
        docker rm -f "$container"
    fi
done <<< "$containers"

docker run -d -p 8006:8006 "$IMAGE"
