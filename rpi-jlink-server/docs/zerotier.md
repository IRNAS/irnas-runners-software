# ZeroTier One VPN

The ZeroTierOne VPN is used to connect all of the Raspberry Pi's to a virtual network. The host
machine running the Docker Github Action Runners will also be connected to this network.

## Creating a ZeroTier One Network

To create a ZeroTier One network you will need to create an account on the
[ZeroTier One website](https://my.zerotier.com/). Once you have created an account you will need to
create a network. Once you have created a network you will need to copy the network ID. You will
need this ID to configure the ZeroTier One network on your device.

You can read more about this in the
[Getting Started](https://docs.zerotier.com/getting-started/getting-started/) section of the
ZeroTier Documentation.

## Installation

To install ZeroTier One, run the following command:

```bash
# Install ZeroTier One
echo "Installing ZeroTier One"
curl -s https://install.zerotier.com | sudo bash
echo "ZeroTier One installed"
echo "Follow the steps in the docs/zerotier.md to configure ZeroTier One"
```

## Joining a device

Once you have created your network, scroll down to the `Members` section. There you will find a
code, which the devices will use to join the network.

Connect to your device via SSH and run the following command:

```bash
sudo zerotier-cli join <code>
```

You should see the following output:

```bash
200 join OK
```

After a few seconds you should see the device appear in the `Members` section of the ZeroTier One
website. You will have to provide a short name and check the `Auth?` checkbox. This will allow the
device to connect to the network.
