# 使用 visudo 编辑特定文件，它会在保存时检查语法
sudo visudo -f /etc/sudoers.d/gao
在编辑器中，将内容修改为标准的格式：

修改前： gao ALL=(ALL:ALL) ALL:ALL

修改后： gao ALL=(ALL:ALL) ALL