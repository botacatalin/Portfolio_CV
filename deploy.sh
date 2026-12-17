#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

trap 'echo "SECURITY SCAN NOT RUN — Deployment stopped before Docker Scout started." >&2' EXIT

if [[ ${1:-} != --after-pull ]]; then
    echo "Security scan required. Updating deployment files..."
    git pull --ff-only
    # Run the freshly pulled script, even when this file changed.
    exec bash ./deploy.sh --after-pull
fi

IMAGE="me:0.0.1"
CANDIDATE="me:candidate"

mkdir -p security-reports
report="security-reports/$(date -u +%Y%m%dT%H%M%SZ)-$$.txt"
echo "Checking Docker Scout availability..." | tee "$report"
if ! help_text=$(docker scout cves --help 2>&1) || [[ $help_text != *--exit-code* ]]; then
    {
        echo "DEPLOYMENT BLOCKED — Docker Scout is missing or incompatible."
        echo "Install or update Docker Scout for the deployment user."
        echo "https://docs.docker.com/scout/install/"
        echo "Verify with: docker scout cves --help"
        echo "Full report: $PWD/$report"
    } | tee -a "$report" >&2
    exit 1
fi

echo "Security scan pending — Docker Scout will run after the build."
docker build --pull --no-cache -t "$CANDIDATE" .
image_id=$(docker image inspect --format '{{.Id}}' "$CANDIDATE")

printf '\n=== Docker Scout security scan ===\nImage: %s\n' "$image_id" | tee -a "$report"
status=0
trap - EXIT
docker scout cves --exit-code "local://$image_id" 2>&1 | tee -a "$report" || status=$?

case "$status" in
    0)
        result="PASSED — No known vulnerabilities reported."
        action="Deployment will continue."
        ;;
    2)
        result="FAILED — Docker Scout found vulnerabilities."
        action="Review the affected packages and fixes in the report before retrying."
        ;;
    *)
        result="ERROR — Docker Scout could not complete the scan (exit $status)."
        action="Check the scanner output above and verify Docker Scout is installed and signed in."
        ;;
esac

{
    printf '\n=== Security scan result ===\n%s\n' "$result"
    if (( status != 0 )); then
        echo "DEPLOYMENT BLOCKED — The current deployment is unchanged."
    fi
    echo "$action"
    echo "Full report: $PWD/$report"
} | tee -a "$report"

if (( status != 0 )); then
    exit "$status"
fi

# Promote only the image that passed the scan.
containers=$(docker ps -aq --filter "ancestor=$IMAGE")
docker tag "$image_id" "$IMAGE"

# Keep the site running until the replacement image is ready.
while IFS= read -r container; do
    if [[ -n "$container" ]]; then
        docker rm -f "$container"
    fi
done <<< "$containers"

docker run -d -p 8006:8006 "$image_id"
echo "Deployment started on port 8006. Security scan passed. Report: $PWD/$report"
