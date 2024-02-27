#!/usr/bin/bash

##
## Create systemctl service for rpi-jlink-server
##

# Input params
# SERVICE_FILE_LOCATION="./"
SERVICE_FILE_LOCATION="/etc/systemd/system/"
SERVICE_NAME="rpi-jlink-server-twister-test-runner"
DESCRIPTION="Client for running HIL test via a remote JLink server"

# other service file params
WORK_DIR="$(pwd)"
PROG="main.py"
USER="$(whoami)"

# full file path
SERVICE_FILE="$SERVICE_FILE_LOCATION$SERVICE_NAME.service"
echo "Service file: $SERVICE_FILE"

# Check in service is already installed/running - if yes, remove it
if [ -f $SERVICE_FILE ]; then
    echo "Service already installed, stopping and removing"
    sudo systemctl stop $SERVICE_NAME
    sudo systemctl disable $SERVICE_NAME
    sudo rm $SERVICE_FILE
fi

# Create service file
echo "Creating service file"

sudo cat > $SERVICE_FILE <<EOF
[Unit]
Description=$DESCRIPTION
After=network.target

[Service]
Type=simple
User=$USER
WorkingDirectory=$WORK_DIR
ExecStart=$WORK_DIR/$PROG
Restart=always

[Install]
WantedBy=multi-user.target
EOF

# Start service
echo "Starting service"
sudo systemctl daemon-reload
sudo systemctl enable $SERVICE_NAME
sudo systemctl start $SERVICE_NAME

echo "Done, service installed and running. The service is called: $SERVICE_NAME"

