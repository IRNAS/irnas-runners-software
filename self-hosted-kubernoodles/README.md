# Kubernoodles Research

<!-- prettier-ignore -->
> [!NOTE]
> The following document has been written with the help of a
> [blog](https://some-natalie.dev/blog/kubernoodles-pt-1/) published by the creator of
> [kobernoodles](https://github.com/some-natalie/kubernoodles).

## Pre-Requisites

1. Installed `docker` using the `install-docker.sh` script.
2. Installed [minikube](https://minikube.sigs.k8s.io/docs/start/), a local Kubernetes. To install
   and start the cluster run the following commands:

   ```bash
   # Installation of minikube
   curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube_latest_amd64.deb
   sudo dpkg -i minikube_latest_amd64.deb

   # Installation of kubectl
   curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
   sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
   # Test the installation
   kubectl version --client

   # Running minikube
   minikube start
   kubectl get po -A
   ```

3. Installed `Helm 3`, a [kubernetes package manager](https://helm.sh/docs/intro/install/).

   ```bash
   curl -fsSL -o get_helm.sh https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3
   chmod 700 get_helm.sh
   ./get_helm.sh
   ```

4. Installed `Cilium CLI`, a open source software for transparently securing the network
   connectivity between application services deployed using Linux container management platforms
   like Docker and Kubernetes.

   ```bash
   CILIUM_CLI_VERSION=$(curl -s https://raw.githubusercontent.com/cilium/cilium-cli/main/stable.txt)
   CLI_ARCH=amd64
   if [ "$(uname -m)" = "aarch64" ]; then CLI_ARCH=arm64; fi
   curl -L --fail --remote-name-all https://github.com/cilium/cilium-cli/releases/download/${CILIUM_CLI_VERSION}/cilium-linux-${CLI_ARCH}.tar.gz{,.sha256sum}
   sha256sum --check cilium-linux-${CLI_ARCH}.tar.gz.sha256sum
   sudo tar xzvfC cilium-linux-${CLI_ARCH}.tar.gz /usr/local/bin
   rm cilium-linux-${CLI_ARCH}.tar.gz{,.sha256sum}
   ```

5. Install `cilium` and `hubble` into the Kubernetes cluster.

   ```bash
   # Add the cilium helm repo
   helm repo add cilium https://helm.cilium.io/
   helm repo update

   # Install cilium and hubble into our cluster
   helm install cilium cilium/cilium \
       --version 1.14.2 \
       --namespace kube-system \
       --set aksbyocni.enabled=true \
       --set nodeinit.enabled=true \
       --set hubble.ui.enabled=true \
       --set hubble.relay.enabled=true
   ```

6. Install the [actions-runner-controller](https://github.com/actions/actions-runner-controller)
   into the Kubernetes cluster.

   ```bash
   NAMESPACE="arc-systems"
   helm install arc \
       --namespace "${NAMESPACE}" \
       --create-namespace \
       oci://ghcr.io/actions/actions-runner-controller-charts/gha-runner-scale-set-controller
   ```

7. Build the docker image and upload it to the docker registry.

   ```bash
   # Login to the docker hub, you need to have a docker hub account
   docker login -u <username>

   # Build the docker image
   docker build -f Dockerfile.helm -t <username>/github-runner .

   # Push the docker image to the docker hub
   docker push <username>/github-runner
   ```

8. Modify the `values.yaml` [file](https://helm.sh/docs/chart_template_guide/values_files/) to set
   the `REPO` and `ACCESS_TOKEN` environment variables.

9. Create a custom kubernetes cluster namespace: `kubectl create namespace self-hosted-runners`.

10. Deploy the
    [runner scale set](https://docs.github.com/en/actions/hosting-your-own-runners/managing-self-hosted-runners-with-actions-runner-controller/deploying-runner-scale-sets-with-actions-runner-controller)
    to the Kubernetes cluster.

    ```bash
    INSTALLATION_NAME="arc-runner-set"
    NAMESPACE="self-hosted-runners"
    GITHUB_CONFIG_URL="<org/repo_url>"  # You can set the values here also
    GITHUB_PAT="<your_github_token>"  # Set the github token from outside the file
    helm install "${INSTALLATION_NAME}" \
        --namespace "${NAMESPACE}" \
        --create-namespace \
        --set githubConfigUrl="${GITHUB_CONFIG_URL}" \
        --set githubConfigSecret.github_token="${GITHUB_PAT}" \
        oci://ghcr.io/actions/actions-runner-controller-charts/gha-runner-scale-set \
        -f values.yaml
    ```

11. You should see the scale runner set appear in the `Settings -> Actions -> Runners` section of
    your GitHub repository. The set will always contain a minimum of 1 runners, as specified in the
    `values.yaml` file. The set will scale up to 10 runners on demand. Each of the runners will be
    automatically registered with your GitHub repository and removed once the GitHub Action
    execution completes.
