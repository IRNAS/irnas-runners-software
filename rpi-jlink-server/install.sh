#!/usr/bin/bash

##
## Set up everything required for PRI JLink server
##

if [ $# -ne 1 ]; then
    echo 'One argument required - the path to the device where test output is printed. For example: "/dev/ttyACM1"'
    exit 1
fi

DEVICE=$1

# Check system architecture
ARCHITECTURE=$(uname -m)
echo "System architecture detected: $ARCHITECTURE"

# Install nrfjprog
if [ "$ARCHITECTURE" == "armv7l" ]; then
    wget https://www.nordicsemi.com/-/media/Software-and-other-downloads/Desktop-software/nRF-command-line-tools/sw/Versions-10-x-x/10-24-2/nrf-command-line-tools_10.24.2_armhf.deb
    sudo dpkg -i nrf-command-line-tools_10.24.2_armhf.deb
    rm nrf-command-line-tools_10.24.2_armhf.deb
    # Install J-LINK
    wget --post-data "accept_license_agreement=accepted" https://www.segger.com/downloads/jlink/JLink_Linux_V794e_arm.deb
    sudo dpkg -i JLink_Linux_V794e_arm.deb
    rm JLink_Linux_V794e_arm.deb
fi

if [ "$ARCHITECTURE" == "aarch64" ]; then
    wget https://www.nordicsemi.com/-/media/Software-and-other-downloads/Desktop-software/nRF-command-line-tools/sw/Versions-10-x-x/10-24-2/nrf-command-line-tools_10.24.2_arm64.deb
    sudo dpkg -i nrf-command-line-tools_10.24.2_arm64.deb
    rm nrf-command-line-tools_10.24.2_arm64.deb
    # Install 64 bit JLink
    wget --post-data "accept_license_agreement=accepted" https://www.segger.com/downloads/jlink/JLink_Linux_V794e_arm64.deb
    sudo dpkg -i JLink_Linux_V794e_arm64.deb
    rm JLink_Linux_V794e_arm64.deb
fi

# Install ZeroTier One
echo "Installing ZeroTier One"
curl -s https://install.zerotier.com | sudo bash
echo "ZeroTier One installed"
echo "Follow the steps in the docs/zerotier.md to configure ZeroTier One"

# Install python requirements
echo "Installing python requirements"
pip3 install -r requirements.txt || exit 1

# set up udev rules for the connected device
./udev.sh "${DEVICE}" || exit 1

# Set up service
./service.sh || exit 1

# finish
echo "Set up complete"
