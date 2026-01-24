sudo apt update
sudo apt upgrade -y

echo "Installing colcon and mixin extensions..."
sudo apt install -y python3-colcon-common-extensions
sudo apt install -y python3-colcon-mixin
echo "Adding and updating colcon mixin 'default'..."
colcon mixin add default https://raw.githubusercontent.com/colcon/colcon-mixin-repository/master/index.yaml
colcon mixin update default

echo "Installing vcstool..."
sudo apt install -y python3-vcstool

echo "Creating colcon workspace at ~/ws_moveit2/src..."
mkdir -p ~/ws_moveit2/src

echo "Changing to workspace src directory and cloning tutorials..."
cd ~/ws_moveit2/src
git clone --branch humble https://github.com/ros-planning/moveit2_tutorials

echo "Importing repository list from moveit2_tutorials.repos..."
vcs import < moveit2_tutorials/moveit2_tutorials.repos

echo "Installing ROS package dependencies via rosdep (may take several minutes)..."
sudo apt update && rosdep install -r --from-paths . --ignore-src --rosdistro $ROS_DISTRO -y

echo "Building the colcon workspace (this may take 20+ minutes)..."
cd ~/ws_moveit2
colcon build --mixin release --parallel-workers 1

echo "Sourcing the workspace setup.bash..."
source ~/ws_moveit2/install/setup.bash

echo "MoveIt2 installation script finished."
echo "Optional: Switch to Cyclone DDS with: sudo apt install ros-humble-rmw-cyclonedds-cpp" \
	"and export RMW_IMPLEMENTATION=rmw_cyclonedds_cpp"
