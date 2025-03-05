# Docker Compose

## Pre-Requisites

1. Organization wide token with correctly configured permissions to request a registration token for
   the organization:
   <https://docs.github.com/en/rest/actions/self-hosted-runners?apiVersion=2022-11-28#create-a-registration-token-for-an-organization>
2. Installed `docker` using the provided `install-docker.sh` script.

## Installation

1. Ask the admin of your organization to create a Organization wide token with `admin:org`
   permissions.
2. Modify the `docker-compose.yml` file and set the `ORG=<your_organization>` and
   `ACCESS_TOKEN=<your_token>` environment variables.
3. Build the docker image using the provided Dockerfile: `docker build -t github-runner .`
4. Start the container using the provided docker-compose file: `docker compose up -d`.
5. You should see the runner available the `Settings -> Actions -> Runners` section of your GitHub
   repository.

## Troubleshooting

If runners don't appear online (green circle with `idle` label) there are few things that might have gone
wrong:

- The runners failed to register for some reason. Stop the runners with `docker compose down` and
  start them again with `docker compose up` (without `-d` flag to see logs).
- The provided Organization wide token was wrong. You can check for this if you manually run below
  command in the shell (same one is used in the start.sh script):

```bash
curl -X POST -H "Authorization: token ${ACCESS_TOKEN}" -H "Accept: application/vnd.github+json" https://api.github.com/orgs/${ORG}/actions/runners/registration-token
```

## Actions

[Existing Github actions](https://github.com/IRNAS/irnas-workflows-software/tree/main/workflow-templates/zephyr)
have been modified to run on self-hosted runners, otherwise they remain unchanged. Some steps have
been added and/or removed to support the self-hosted runner environment.

These actions can be used on GitHub hosted runners by changing the `runs-on:` property in the
`*.yml` file. This can be done by running the
`sed -i 's/self-hosted/ubuntu-20.04/' .github/workflows/*.yaml` command in the
`/workflow-template/zephyr` directory.
