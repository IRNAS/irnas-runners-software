# Raspberry Pi JLink Server

The RPi JLink Server is used to flash devices connected to a JLink, which is connected to the RPi
via a USB cable. The purpose of the RPi JLink Server is mainly for hardware in the loop testing and
on-device testing using GitHub Actions. The included `main.py` script launches:

- The `JLinkRemoteServer` executable, which enables remote hosts to flash the device under test
  (DUT)
- The `tcp_serial_redirect.py` script, which redirects DUT output to a TCP server
- The `connection_manager.py`, which is a Flask REST API used to report the status of a resource. A
  resource in this case is the connection to the DUT (serial/RTT and jlink)

## First Time Setup

On the Raspberry Pi you will require the following:

- Installed Python 3.9
- Installed JLinkExe
- Connected any JLink device to the Raspberry Pi via USB

1. Clone this repository to the Raspberry Pi with
   `git clone https://github.com/IRNAS/irnas-runners-software.git`.
2. Connect your device under test (DUT) and power it on.
3. Determine which serial port the device prints logs to. This is usually `/dev/ttyACM*` or
   `/dev/ttyUSB*`. Use `minicom` to open and see the serial output.
4. Run the install script and provide the device: `sudo ./install.sh /dev/ttyXXXX`. SUDO permissions
   are required!

Everything will be set up using UDEV rules and systemctl - this means that the server will start on
every boot.

The [RPi Twister Workflow] will make requests to the `connection_manager.py` API, flash the device
and run tests on it. It will then release the resource, so other runners can use it.

[RPi Twister Workflow]:
  https://github.com/IRNAS/irnas-workflows-software/tree/main/workflow-templates/rpi-twister-hil

### Self Hosted Runner

To launch the self-hosted runner follow the steps described in the
[Docker Compose](../self-hosted-docker-compose/README.md) section. The self-hosted runner will be
available in the `Settings -> Actions -> Runners` section of your GitHub repository.

## Architecture

The overarching system architecture can be observed in the diagram below:

![System Architecture](./images/irnas-runners-architecture.png)

1. The GitHub Action Workflow sends a `http POST` to the `/request-resource/<deviceId>` endpoint.
   The `deviceId` is arbitrary, and has been set to the Runner name. It is used to identify which
   client is requesting/releasing the endpoint. The response of the endpoint dictates the branching
   of the workflow. If the response is `200 OK` the runner has reserved the resource for itself,
   meaning all other runners will have to wait. If the response is `503 Service Unavailable` the
   action runner will try to send the request again periodically, until it either times out, or
   success is received. The `request_resource.sh` script takes care of all that and should be called
   from the Workflow as such:

   ```bash
   ./request_resource.sh <timeout_seconds> <interval_seconds> <request_url>
   ```

2. The `east twister` command is used to build and flash the test firmware. The command includes
   options for remote flashing using the `JLinkRemoteServer`, which happens in step 3. An example
   twister command would look like this:

   ```bash
   east twister -p nrf52840dk_nrf52840 -T tests --device-testing --device-serial-pty="./twister_pty.py --host 192.168.76.247 --port 7777" --west-runner=jlink --west-flash="--tool-opt=ip 192.168.76.247:7778"
   ```

   Let's break the command down:

   ```bash
   east twister \
   -p nrf52840dk_nrf52840 \  # Platform
   -T tests \  # Folder with specified tests
   --device-testing \  # Required to specify on-device testing
   --device-serial-pty "./twister_pty.py --host 192.168.76.247 --port 7777" \  # Launches a pseudo-terminal, which connects to the Raspberry Pi on the specified IP and port. The pseudo-terminal connects to the `tcp_serial_redirect` script running on the RPi.
   --west-runner=jlink \  # Specify runner
   --west-flash="--tool-opt=ip 192.168.76.247:7778" \  # Additional parameters for the west flash command. The `--tool-opt` forwards the specified parameters to the JLink software. The IP and port specified here correspond to the IP and port of the `JLinkRemoteServer`.
   ```

3. JLinkRemoteServer flashes the device and runs tests.
4. The device uses Serial or RTT to communicate the test results. The `tcp_serial_redirect` script
   is used to redirect the serial/rtt output to a HTTP server.
5. The `twister_pty` connects to the IP and port specified by `tcp_serial_redirect` and receives the
   test output for `twister` to gather. The output is gathered in the GitHub Workflow and evaluated.
6. The Workflow sends a `http POST` request to the `/release-resource/<deviceId>` endpoint,
   releasing the resource for other runners to acquire.

### JLinkRemoteServer

The `JLinkRemoteServer` is the core part of this architecture, as it allows for devices to be
flashed remotely. The setup has been configured and verified working with the help of the
[blog post](https://blog.golioth.io/remote-zephyr-development-using-segger-tunnel-and-a-raspberry-pi/).

The server runs on the Raspberry Pi and waits for the command, which is used by the remote host. It
then flashes and optionally runs the code on the target device.
