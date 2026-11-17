# GitHub Actions runners as systemd services

Compared to the
[self-hosted runners that are managed by Docker compose](../self-hosted-docker-compose/README.md),
the GitHub Actions runners can also be managed as systemd services.

The main usecase for this is that such self-hosted runners can be used to run workflows that require
a Docker container to be started. That way the Docker-in-Docker (DinD) situations are avoided.

The systemd service runners are managed by the `runner_orchestrator` script. The script supports
starting and stopping an arbitrary amount of runners. It can also show their status and logs.

## Pre-Requisites

1. Organization wide token with correctly configured permissions to request a registration token for
   the organization:
   <https://docs.github.com/en/rest/actions/self-hosted-runners?apiVersion=2022-11-28#create-a-registration-token-for-an-organization>

   If needed you can test the token by running the following command:

   ```bash
   export ORG=<your_organization>
   export ACCESS_TOKEN=<your_token>
   curl -X POST -H "Authorization: token ${ACCESS_TOKEN}" -H "Accept: application/vnd.github+json" https://api.github.com/orgs/${ORG}/actions/runners/registration-token
   ```

2. Runners are configured with a label `self-hosted-systemd`. The workflows that want to run on such
   runners need to have the `runs-on: self-hosted-systemd` property set.

## Usage

1. Run the `./runner_orchestrator help` to learn what commands are available.
2. You will need to run `./runner_orchestrator start <args>` to start the runners.
3. Run `./runner_orchestrator stop <ORG> <ACCESS_TOKEN>` to stop the runners, delete their folders
   and unregister them from the organization. Without the arguments the runners stay listed on
   GitHub as offline. If a runner fails to stop, the others are still removed; run `stop` again
   after fixing the cause.

## Troubleshooting

If runners don't appear online (green circle with `idle` label) there are few things that might went
wrong:

- The runners failed to register for some reason. Use `./runner_orchestrator status` or
  `./runner_orchestrator logs`to check the status and logs of the runner services.
