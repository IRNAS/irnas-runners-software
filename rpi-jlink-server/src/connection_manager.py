"""A simple connection manager to handle resource requests and releases.

A resource is considered busy if it is currently being used by a client.
A resource is considered available if it is not being used by a client and the resource is not busy.

A resource in our case is the access to the JLinkRemoteServer running the Twister tests.

The client must send a POST request to the server to request the resource:
`curl -X POST http://<server-ip>:7779/request-resource/<deviceId>`

The client must send a POST request to the server to release the resource:
`curl -X POST http://<server-ip>:7779/release-resource/<deviceId`

This endpoint will be called from the GitHub actions workflow to flash the board, run the tests and gather the results.
"""

import time
from threading import Thread

from flask import Flask


class ConnectionManager:
    def __init__(self):
        self.resource_busy = (
            False  # A lock to signal if the resource is available or not
        )
        self.resource_busy_time = None  # Set the time to automatically release the resource on a failure after a set amount of time
        self.resource_timeout = 300  # Time in seconds
        self.source = ""  # The caller

        self.auto_release_thread = Thread(
            target=self.auto_release_on_timeout, daemon=True
        )
        self.auto_release_thread.start()

    def set_resource_busy(self, state: bool):
        """Set the state to either True or False."""
        self.resource_busy = state

    def request_resource(self, source):
        if self.source == "":
            if not self.resource_busy:
                self.set_resource_busy(True)
                self.source = source

                # Set the time
                self.resource_busy_time = time.time()
                return "Resource acquired", 200
        else:
            return "Resource busy", 503

    def release_resource(self, source):
        if not self.resource_busy:
            return "Resource not busy", 200
        elif self.source == source:
            self.set_resource_busy(False)
            self.source = ""

            # Reset the resource busy time
            self.resource_busy_time = None
            return "Resource released", 200
        else:
            return "Resource busy", 503

    def auto_release_on_timeout(self):
        """Method to take care of automatic resource release in case of a timeout."""
        while True:
            if self.resource_busy_time is not None:
                if time.time() - self.resource_busy_time > self.resource_timeout:
                    self.source = ""
                    self.resource_busy_time = None
                    self.set_resource_busy(False)
                    print("Timeout reached! Resource automatically released!")


conn_manager = ConnectionManager()

app = Flask(__name__)


@app.route("/request-resource/<source>", methods=["POST"])
def request_resource(source):
    response, code = conn_manager.request_resource(source)
    return {"response": response}, code


@app.route("/release-resource/<source>", methods=["POST"])
def release_resource(source):
    # Only the current holder can release the resource
    response, code = conn_manager.release_resource(source)
    return {"response": response}, code
