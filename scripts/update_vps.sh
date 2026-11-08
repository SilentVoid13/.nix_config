#!/usr/bin/env bash
# Pull new images and recreate containers for every running docker compose
# project on the VPS
# Dokploy's own swarm services (dokploy, its postgres/redis, traefik) are left alone: update those from the dokploy UI.
#
# Usage: update_vps.sh [--dry-run]   (host overridable with VPS_HOST)
set -euo pipefail

host="${VPS_HOST:-root@vps}"
dry_run=0
[[ "${1:-}" == "--dry-run" ]] && dry_run=1

read -r -d '' remote <<'EOF' || true
set -euo pipefail
run() { echo "+ $*"; [[ "$DRY_RUN" == 1 ]] || "$@"; }

projects=$(docker ps --format '{{.Label "com.docker.compose.project"}}' | sort -u | sed '/^$/d')
[[ -n "$projects" ]] || { echo "no compose projects running"; exit 0; }

for project in $projects; do
    cid=$(docker ps -q --filter "label=com.docker.compose.project=$project" | head -n1)
    dir=$(docker inspect -f '{{index .Config.Labels "com.docker.compose.project.working_dir"}}' "$cid")
    files=$(docker inspect -f '{{index .Config.Labels "com.docker.compose.project.config_files"}}' "$cid")

    compose=(docker compose -p "$project" --project-directory "$dir")
    IFS=, read -ra file_list <<< "$files"
    for f in "${file_list[@]}"; do compose+=(-f "$f"); done

    echo "==> $project ($dir)"
    run "${compose[@]}" pull --ignore-buildable </dev/null
    run "${compose[@]}" build --pull </dev/null
    run "${compose[@]}" up -d </dev/null
done

run docker image prune -f </dev/null
EOF

ssh -o ClearAllForwardings=yes "$host" "DRY_RUN=$dry_run bash -c $(printf '%q' "$remote")"
