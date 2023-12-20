# Base
# This version is a must, twister otherwise fails (some Python library
# depends on a specific version of libffi that is not present in the
# toolchain provided by nordic's toolchain manager).
FROM ubuntu:20.04

# Set the github runner version
ARG RUNNER_VERSION="2.311.0"

# Update the base packages and add a non-sudo user
RUN apt-get update -y && apt-get upgrade -y && useradd -m docker

# Install python and the packages the your code depends on along with jq so we can parse JSON
# Add additional packages as necessary
ARG DEBIAN_FRONTEND=noninteractive

# Install packages reqired to add LLVM repositories
RUN apt-get install -y --no-install-recommends \
    sudo wget software-properties-common

# Add LLVM repositories
RUN wget -qO- https://apt.llvm.org/llvm-snapshot.gpg.key | sudo tee /etc/apt/trusted.gpg.d/apt.llvm.org.asc
RUN sudo add-apt-repository "deb http://apt.llvm.org/focal/ llvm-toolchain-focal-16 main"
RUN sudo apt-get update

RUN apt-get install -y --no-install-recommends \
    curl jq build-essential libssl-dev libffi-dev python3 python3-venv python3-dev python3-pip lsb-release git gcc-multilib lcov \
    udev libxrender1 libxcb-render-util0 libxcb-shape0 libxcb-randr0 libxcb-xfixes0 libxcb-sync1 libxcb-shm0 libxcb-icccm4 libxcb-keysyms1 libxcb-image0 \
    libxkbcommon0 libxkbcommon-x11-0 libfontconfig1 libfreetype6 libxext6 libx11-xcb1 libsm6 libice6 libglib2.0-0 \
    clang-16 clang-tidy-16 cppcheck \  
    && apt-get clean \
    && apt-get -y autoremove \
    && rm -rf /var/lib/apt/lists/*

# Create simlink for clang-16 and clang-tidy-16, othwerise Codechecker fails
RUN ln -s /usr/bin/clang-tidy-16 /usr/bin/clang-tidy
RUN ln -s /usr/bin/clang-16 /usr/bin/clang

# cd into the user directory, download and unzip the github actions runner
RUN cd /home/docker && mkdir actions-runner && cd actions-runner \
    && curl -O -L https://github.com/actions/runner/releases/download/v${RUNNER_VERSION}/actions-runner-linux-x64-${RUNNER_VERSION}.tar.gz \
    && tar xzf ./actions-runner-linux-x64-${RUNNER_VERSION}.tar.gz 

# Install JLinkExe - Required to run remote Twister tests - version 766d is tested and confirmed to work
RUN wget --post-data "accept_license_agreement=accepted" https://www.segger.com/downloads/jlink/JLink_Linux_V766d_x86_64.deb \
    && dpkg -i --force-overwrite JLink_Linux_V766d_x86_64.deb \
    && rm JLink_Linux_V766d_x86_64.deb

# Install some additional dependencies
RUN chown -R docker ~docker && /home/docker/actions-runner/bin/installdependencies.sh

# Copy over the start.sh script
COPY start.sh start.sh

# Make the script executable
RUN chmod +x start.sh

# Create the directory for east storage
RUN mkdir -p /home/docker/.local/share/east
RUN chown docker:docker /home/docker/.local/share/east

# Since the config and run script for actions are not allowed to be run by root,
# set the user to "docker" so all subsequent commands are run as the docker user
USER docker

# Set the entrypoint to the start.sh script
ENTRYPOINT ["./start.sh"]
