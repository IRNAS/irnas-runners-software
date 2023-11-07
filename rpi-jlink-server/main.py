#!/usr/bin/env python
# Launch programs needed for the RPi to act as a JLink Server.
# This enables twister to flash the board connected to the RPi, run tests and gather the results.

import time
import argparse
import subprocess

parser = argparse.ArgumentParser("RPi Remote JLink Server")
parser.add_argument(
    "--jlink-port", help="Port for the JLinkRemoteServer to listen on", default=7778
)
parser.add_argument(
    "--device-serial",
    help="Serial port of the connected device",
    default="/dev/ttyACM1",
)
parser.add_argument("--baud", help="Baud rate of the connected device", default=115200)
args = parser.parse_args()

JLINK_PORT = args.jlink_port
DEVICE_SERIAL = args.device_serial
DEVICE_BAUD = args.baud

p1 = subprocess.Popen(f"JLinkRemoteServer -Port {JLINK_PORT}".split(" "))
p2 = subprocess.Popen(
    f"./src/tcp_serial_redirect.py {DEVICE_SERIAL} {DEVICE_BAUD}".split(" ")
)
p3 = subprocess.Popen(
    f"flask --app ./src/connection_manager run --host=0.0.0.0 --port=7779".split(" ")
)

while True:
    time.sleep(1)
