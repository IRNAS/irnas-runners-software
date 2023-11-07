#!/usr/bin/env python3
# A script used by twister to run the pseudoterminal
# The script opens a telnet connection to the specified IP and PORT and prints the output to the terminal

import asyncio
import argparse
import telnetlib3

parser = argparse.ArgumentParser(description="Read telnet output")
parser.add_argument("--host", help="Host to connect to")
parser.add_argument("--port", help="Port to connect to")
args = parser.parse_args()

HOST = args.host
PORT = args.port

async def read_telnet_output():
    reader = None
    writer = None

    try:
        # Connect to the telnet host
        reader, writer = await telnetlib3.open_connection(HOST, PORT)

        if reader and writer:
            print(f"Connected to {HOST}:{PORT}")
        
        if reader:
            # Read the output until the connection is closed
            async for line in reader:
                print(line)
        
    except ConnectionRefusedError:
        print(f"Connection refused: Unable to connect to {HOST}:{PORT}")
        
    except Exception as e:
        print(f"An error occurred: {str(e)}")
        
    finally:
        if writer:
            writer.close()

# Run the event loop and call the function to start reading the telnet output
asyncio.run(read_telnet_output())
