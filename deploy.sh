#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

if [[ ${1:-} != --after-pull ]]; then
    git pull --ff-only
    # Run the freshly pulled script, even when this file changed.
    exec bash ./deploy.sh --after-pull
fi

IMAGE="me:0.0.1"

# Capture the old containers before the build moves the image tag.
containers=$(docker ps -aq --filter "ancestor=$IMAGE")
docker build --pull --no-cache -t "$IMAGE" .

# Keep the site running until the replacement image is ready.
while IFS= read -r container; do
    if [[ -n "$container" ]]; then
        docker rm -f "$container"
    fi
done <<< "$containers"

docker run -d -p 8006:8006 "$IMAGE"
echo "Deployment started on port 8006."
