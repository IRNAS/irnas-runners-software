#!/bin/bash

ORG=$ORG
ACCESS_TOKEN=$ACCESS_TOKEN

REG_TOKEN=$(curl \
    -X POST \
    -H "Authorization: token ${ACCESS_TOKEN}" \
    -H "Accept: application/vnd.github+json" https://api.github.com/orgs/${ORG}/actions/runners/registration-token | \
    jq .token --raw-output)

RANDOM_ID=$(head /dev/urandom | tr -dc a-z0-9 | head -c 6 ; echo '')

cd /home/docker/actions-runner

./config.sh --unintended --url https://github.com/${REPO} --token ${REG_TOKEN} --name self-hosted-${RANDOM_ID} --disableupdate

cleanup() {
    echo "Removing runner..."
    ./config.sh remove --unattended --token ${REG_TOKEN}
}

trap 'cleanup; exit 130' INT
trap 'cleanup; exit 143' TERM

./run.sh & wait $!
