#!/bin/bash
source logger.sh

# Wait processes to be running
cd /home/docker/actions-runner && ./run.sh
