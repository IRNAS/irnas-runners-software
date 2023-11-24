# Docker Compose

## Pre-Requisites

1. Organization wide token with correctly configured permissions: https://docs.github.com/en/rest/actions/self-hosted-runners?apiVersion=2022-11-28#create-a-registration-token-for-an-organization
2. Installed `docker` using the provided `install-docker.sh` script.

## Installation

1. Create a read-only github token with the `repo` scope and `read:org` permissions.
2. Modify the `docker-compose.yml` file and set the `REPO=<your_organization>` and `ACCESS_TOKEN=<your_token>` environment variables.
3. Build the docker image using the provided Dockerfile: `docker build -t github-runner .`
4. Start the container using the provided docker-compose file: `docker compose up`
5. You should see the runner available the `Settings -> Actions -> Runners` section of your GitHub repository.