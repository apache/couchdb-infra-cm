#!/bin/sh
THRESHOLD=$(date --date "1 day ago" +%s)

docker ps --format "{{.ID}} {{.Names}} {{.CreatedAt}}" | while read LINE; do
    ID=$(echo $LINE | awk '{print $1}');
    NAME=$(echo $LINE | awk '{print $2}');
    DATE=$(echo $LINE | awk '{print $3" "$4" "$5}');
    # Keep the docker buildx builder (buildkit) containers
    # (used as remote nodes for multi-arch builds)
    case "$NAME" in
        buildx_buildkit_*) continue ;;
    esac
    AGE=$(date --date "$DATE" +%s);
    if [ $AGE -lt $THRESHOLD ]; then
        docker rm --force $ID
    fi;
done
