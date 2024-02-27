#!/usr/bin/bash

##
## Set up udev rules for the DUT
##

if [ $# -ne 1 ]
then
    echo "One argument required - the path to the device - For example: \"/dev/ttyACM1\""
    exit 1
fi

DEV=$1

# Parse ID of the device
ID=$(udevadm info -a $DEV | grep -i "ATTRS{serial}==\"[^\.]*\"" | sed -Enr 's/ATTRS\{serial\}==\"([^\.]*)\"/\1/p' | tr -d ' ')

# if ID is empty, device does not exist
if [ -z "$ID" ]; then
    echo "Device not found"
    exit 1
fi

# Prepare UDEV rule first part. This is the same for all supported devices.
RULE1="KERNEL==\"tty*\", SUBSYSTEM==\"tty\", SUBSYSTEMS==\"usb\", ATTRS{serial}==\""$ID"\", ENV{DUT_DEVICE}=\""$ID"\""

# Figure out if device is a Nordic DK or a UART-USB dongle.
if udevadm info -a $DEV | grep -q "iad_bFirstInterface"; then
    # DK
    echo "Detected Nordic DK"
    RULE2="ENV{DUT_DEVICE}==\""$ID"\", ATTRS{iad_bFirstInterface}==\"00\", SYMLINK+=\"DUT\""
elif udevadm info -a $DEV | grep -q "cp210x"; then
    # Dongle
    echo "Detected USB-UART dongle"
    RULE2="ENV{DUT_DEVICE}==\""$ID"\", DRIVERS==\"cp210x\", SYMLINK+=\"DUT\""
else
    echo "Unknown device!! Unable to set up UDEV rules"
    exit 1
fi

# Check if udev rule file exists
RULE_FILE="/etc/udev/rules.d/99-dut.rules"

if [ -f $RULE_FILE ]; then
    echo "UDEV rule file already exists, deleting it"
    rm $RULE_FILE
fi

echo "Creating new UDEV rule file"
touch $RULE_FILE
echo $RULE1 >> $RULE_FILE
echo $RULE2 >> $RULE_FILE

# Reload udev rules
sudo udevadm control --reload-rules
sudo udevadm trigger

# Print the file
echo "UDEV rule file content:"

echo "-----------------"
cat $RULE_FILE
echo "-----------------"
echo ""
echo "The device "$DEV" is now also avaiable as /dev/DUT"

