#!/bin/sh

set -o pipefail

PUBLICCODE_YML_PATH="$1"
COMMENT_ON_PR="$2"
NO_NETWORK="$3"
NO_EXTERNAL_CHECKS="$4"

EXTRA_ARGS=""

if [ "$NO_NETWORK" == "true" ]; then
    EXTRA_ARGS="$EXTRA_ARGS --no-network"
fi

if [ "$NO_EXTERNAL_CHECKS" == "true" ]; then
    EXTRA_ARGS="$EXTRA_ARGS --no-external-checks"
fi

VALIDATION_OUTPUT="$(mktemp)"

if [ "$COMMENT_ON_PR" == "true" ]; then
    publiccode-parser $EXTRA_ARGS "$PUBLICCODE_YML_PATH" | tee "$VALIDATION_OUTPUT" | reviewdog -efm="%f:%l:%c: %t%*[^:]: %m" -reporter=github-pr-review -tee
else
    publiccode-parser $EXTRA_ARGS "$PUBLICCODE_YML_PATH" | tee "$VALIDATION_OUTPUT"
fi
STATUS=$?

if [ -n "$GITHUB_OUTPUT" ]; then
    # The text quotes the validated file, so use a delimiter it can't guess.
    DELIMITER="EOF_$(cat /proc/sys/kernel/random/uuid)"
    {
        echo "validation<<$DELIMITER"
        cat "$VALIDATION_OUTPUT"
        echo "$DELIMITER"
    } >> "$GITHUB_OUTPUT"
fi

exit "$STATUS"
