# Docker Compose

## Pre-Requisites

1. Organization wide token with correctly configured permissions to request a registration token for the organization: https://docs.github.com/en/rest/actions/self-hosted-runners?apiVersion=2022-11-28#create-a-registration-token-for-an-organization
2. Installed `docker` using the provided `install-docker.sh` script.

## Installation

1. Ask the admin of your organization to create a Organization wide token with `admin:org` permissions.
2. Modify the `docker-compose.yml` file and set the `ORG=<your_organization>` and `ACCESS_TOKEN=<your_token>` environment variables.
3. Build the docker image using the provided Dockerfile: `docker build -t github-runner .`
4. Create a `.env` file and set the `ORG` and `ACCESS_TOKEN` variables. These are used by the `docker-compose.yml` file.
5. Start the container using the provided docker-compose file: `docker compose up`
6. You should see the runner available the `Settings -> Actions -> Runners` section of your GitHub repository.

## Actions

[Existing Github actions](https://github.com/IRNAS/irnas-workflows-software/tree/main/workflow-templates/zephyr) have been modified to run on self-hosted runners, otherwise they remain unchanged. Some steps have been added and/or removed to support the self-hosted runner environment. 

These actions can be used on GitHub hosted runners by changing the `runs-on:` property in the `*.yml` file. This can be done by running the `sed -i 's/self-hosted/ubuntu-20.04/' .github/workflows/*.yaml` command in the `/workflow-template/zephyr` directory.
