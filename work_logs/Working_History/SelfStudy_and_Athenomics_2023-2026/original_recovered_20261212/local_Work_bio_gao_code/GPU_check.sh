# 有无显卡
lspci | grep -i nvidia
# 显卡有无驱动
lsmod | grep nvidia

# 有无显卡
ubuntu-drivers devices
# == /sys/devices/pci0000:00/0000:00:01.4/0000:0b:00.0 ==
# modalias : pci:v000010DEd00001C02sv00001043sd000085EDbc03sc00i00
# vendor   : NVIDIA Corporation
# model    : GP106 [GeForce GTX 1060 3GB]
# driver   : nvidia-driver-535-server - distro non-free
# driver   : nvidia-driver-545 - distro non-free
# driver   : nvidia-driver-535 - distro non-free recommended <<====================
# ...
# driver   : nvidia-driver-450-server - distro non-free
# ...
# driver   : xserver-xorg-video-nouveau - distro free builtin

sudo apt install nvidia-driver-535 dkms