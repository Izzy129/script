#!/bin/bash
set -e

# Check for root (or sudo)
if [ "$(id -u)" -ne 0 ]; then
  echo "Please run this script as root or using sudo." >&2
  exit 1
fi

echo "======================================"
echo " Rice Robotics Club: ROS2 + Gazebo Setup"
echo "======================================"

STEP=1

echo "[$STEP] Setting up locale (UTF‑8)…"
sudo apt update && sudo apt install -y locales
sudo locale-gen en_US en_US.UTF-8
sudo update-locale LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8
export LANG=en_US.UTF-8
((STEP++))

echo "[$STEP] Enabling 'universe' repository…"
sudo apt install -y software-properties-common
sudo add-apt-repository universe
((STEP++))

echo "[$STEP] Installing curl and configuring ROS 2 apt source…"
sudo apt update && sudo apt install -y curl
export ROS_APT_SOURCE_VERSION=$(curl -s https://api.github.com/repos/ros-infrastructure/ros-apt-source/releases/latest \
  | grep -F "tag_name" | awk -F\" '{print $4}')
curl -L -o /tmp/ros2-apt-source.deb \
  "https://github.com/ros-infrastructure/ros-apt-source/releases/download/${ROS_APT_SOURCE_VERSION}/ros2-apt-source_${ROS_APT_SOURCE_VERSION}.$(. /etc/os-release && echo $VERSION_CODENAME)_all.deb"
sudo dpkg -i /tmp/ros2-apt-source.deb
((STEP++))

echo "[$STEP] Updating package lists after adding ROS repo…"
sudo apt update
((STEP++))

echo "[$STEP] Upgrading existing packages…"
sudo apt upgrade -y
((STEP++))

echo "[$STEP] Installing ROS2 Humble Desktop…"
sudo apt install -y ros-humble-desktop
((STEP++))

echo "[$STEP] Appending ROS environment setup to ~/.bashrc…"

if [ -n "$SUDO_USER" ]; then
    BASHRC="/home/$SUDO_USER/.bashrc"
else
    BASHRC="$HOME/.bashrc"
fi

if ! grep -q "Rice Robotics Club stuff" "$BASHRC"; then
  cat <<'EOF' >> "$BASHRC"

# begin Rice Robotics Club stuff
# ros stuff
source /opt/ros/humble/setup.bash
export ROS_DOMAIN_ID=0
export ROS_DISTRO=humble
# end Rice Robotics Club stuff
EOF
fi
((STEP++))

echo "[$STEP] Installing Gazebo Fortress integration for ROS2..."
sudo apt install -y ros-humble-ros-gz
((STEP++))

echo "======================================"
echo " Installation complete!"
echo " Please restart your terminal or run: source ~/.bashrc"
echo "======================================"

exit 0
