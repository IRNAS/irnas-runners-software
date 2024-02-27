#!/usr/bin/bash

##
## Set up everything required for PRI JLink server
##

if [ $# -ne 1 ]
then
    echo "One argument required - the path to the device where test output is printed. For example: \"/dev/ttyACM1\""
    exit 1
fi

DEVICE=$1

# Install J-LINK
wget --post-data "accept_license_agreement=accepted" https://www.segger.com/downloads/jlink/JLink_Linux_V766d_arm64.deb
sudo dpkg -i JLink_Linux_V766d_arm64.deb
rm JLink_Linux_V766d_arm64.deb

# install nrf command line tools
wget https://nsscprodmedia.blob.core.windows.net/prod/software-and-other-downloads/desktop-software/nrf-command-line-tools/sw/versions-10-x-x/10-24-0/nrf-command-line-tools_10.24.0_arm64.deb
sudo dpkg -i nrf-command-line-tools_10.24.0_arm64.deb
rm nrf-command-line-tools_10.24.0_arm64.deb

# Install ZeroTier One
echo "Installing ZeroTier One"
curl -s https://install.zerotier.com | sudo bash
echo "ZeroTier One installed"
echo "Follow the steps in the docs/zerotier.md to configure ZeroTier One"

# Install python requirements
echo "Installing python requirements"
pip3 install -r requirements.txt || exit 1

# set up udev rules for the connected device
./udev.sh $DEVICE || exit 1

# Set up service
./service.sh || exit 1

# finish
echo "Set up complete"

