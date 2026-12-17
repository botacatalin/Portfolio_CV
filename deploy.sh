#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

if [[ ${1:-} != --after-pull ]]; then
    git pull --ff-only
    # Run the freshly pulled script, even when this file changed.
    exec bash ./deploy.sh --after-pull
fi

IMAGE="me:0.0.1"
CANDIDATE="me:deploy-$$"

# Keep the live tag intact if the scan fails so retries find the old containers.
containers=$(docker ps -aq --filter "ancestor=$IMAGE")
docker build --pull --no-cache -t "$CANDIDATE" .
trap 'docker image rm "$CANDIDATE" >/dev/null || true' EXIT

echo "Scanning $CANDIDATE with Trivy..."
# Stream the image to Trivy without granting access to the Docker socket.
docker save "$CANDIDATE" | docker run --rm -i \
    -v trivy-cache:/root/.cache/trivy \
    --entrypoint /bin/sh aquasec/trivy:0.77.0 -ec '
        cat > /tmp/image.tar
        exec trivy image --input /tmp/image.tar --severity HIGH,CRITICAL --exit-code 1
    '
docker tag "$CANDIDATE" "$IMAGE"

# Keep the site running until the replacement image is ready.
while IFS= read -r container; do
    if [[ -n "$container" ]]; then
        docker rm -f "$container"
    fi
done <<< "$containers"

docker run -d -p 8006:8006 "$IMAGE"
echo "Deployment started on port 8006."
