# Install J-LINK on 32 bit systems
if [ "$ARCHITECTURE" == "armv7l" ]; then
    wget --post-data "accept_license_agreement=accepted" https://www.segger.com/downloads/jlink/JLink_Linux_V766d_arm.deb
    sudo dpkg -i JLink_Linux_V766d_arm.deb
    rm JLink_Linux_V766d_arm.deb
fi

# Install J-LINK on 64 bit systems
if [ "$ARCHITECTURE" == "aarch64" ]; then
    wget --post-data "accept_license_agreement=accepted" https://www.segger.com/downloads/jlink/JLink_Linux_V766d_arm64.deb
    sudo dpkg -i JLink_Linux_V766d_arm64.deb
    rm JLink_Linux_V766d_arm64.deb
fi

# Install ZeroTier One
echo "Installing ZeroTier One"
curl -s https://install.zerotier.com | sudo bash
echo "ZeroTier One installed"
echo "Follow the steps in the docs/zerotier.md to configure ZeroTier One"

# Install python requirements
echo "Installing python requirements"
pip3 install -r requirements.txt

# Set up service
./service.sh


