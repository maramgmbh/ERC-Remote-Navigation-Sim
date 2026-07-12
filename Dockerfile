FROM osrf/ros:jazzy-desktop

# Upgrade packages and install some tools
RUN apt-get update && apt-get -y upgrade && apt-get install -y \
    python3-rosdep \
    python3-colcon-common-extensions \
  && rm -rf /var/lib/apt/lists/*

# Clone the source code
WORKDIR /sim_ws
COPY src ./src

# Install dependencies
RUN apt-get update \
  && rosdep update \
  && rosdep install --from-paths src -iy \
  && rm -rf /var/lib/apt/lists/*

# Build the workspace
RUN . /opt/ros/jazzy/setup.sh \
  && colcon build --merge-install

# Make the entrypoint source our workspace (which in turn chains up to
# /opt/ros/jazzy) instead of the bare distro underlay
RUN sed -i 's|source "/opt/ros/$ROS_DISTRO/setup.bash"|source "/sim_ws/install/setup.bash"|' \
    /ros_entrypoint.sh

# Run launch file
CMD ["ros2", "launch", "leo_erc_gazebo", "leo_marsyard.launch.py"]
