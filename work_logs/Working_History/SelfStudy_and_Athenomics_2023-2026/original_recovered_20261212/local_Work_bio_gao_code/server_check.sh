#!/bin/bash

# 定义颜色
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

echo -e "${YELLOW}================ 服务器系统报告 ==================${NC}"

# 1. CPU 信息
echo -e "${GREEN}[CPU 性能与数量]${NC}"
CPU_MODEL=$(grep "model name" /proc/cpuinfo | head -n 1 | cut -d':' -f2 | sed 's/^ //')
CPU_CORES=$(nproc)
CPU_MHZ=$(grep "cpu MHz" /proc/cpuinfo | head -n 1 | cut -d':' -f2 | sed 's/^ //')
echo -e "型号: $CPU_MODEL"
echo -e "核心数量: ${CYAN}$CPU_CORES${NC} 线程"
echo -e "实时频率: $CPU_MHZ MHz"


# 2. 内存信息
echo -e "\n${GREEN}[内存使用情况]${NC}"
free -h | awk 'NR==1{printf "%-10s %-10s %-10s %-10s\n", "类型", "总量", "已用", "剩余"} \
               NR==2{printf "%-10s %-10s %-10s %-10s\n", "内存:", $2, $3, $4}'

# 3. 显卡 (GPU) 信息 # 显卡有问题，故单独分析


echo -e "\n${GREEN}[显卡极其显存]${NC}"
if command -v nvidia-smi &> /dev/null; then
    # 如果是 NVIDIA 显卡
    nvidia-smi --query-gpu=name,memory.total,memory.used,memory.free --format=csv,noheader | awk -F', ' \
    '{print "型号: " $1 "\n总显存: " $2 "\n已用: " $3 "\n剩余: " $4}'
else
    # 非 NVIDIA 显卡或未装驱动
    GPU_INFO=$(lspci | grep -i vga | cut -d':' -f3)
    if [ -z "$GPU_INFO" ]; then
        echo "未检测到独立显卡"
    else
        echo "显卡设备: $GPU_INFO (需安装驱动查看详细信息)"
    fi
fi

# 4. 硬盘空间
echo -e "\n${GREEN}[硬盘空间 (根目录)]${NC}"
df -h  

# 5. 用户统计
echo -e "\n${GREEN}[用户统计]${NC}"
TOTAL_USERS=$(wc -l < /etc/passwd)
LOGGED_USERS=$(who | cut -d' ' -f1 | sort -u | wc -l)
echo -e "系统中注册用户总数: ${CYAN}$TOTAL_USERS${NC}"
echo -e "当前在线用户人数: ${CYAN}$LOGGED_USERS${NC}"
echo -e "当前在线用户名: $(who | cut -d' ' -f1 | sort -u | tr '\n' ' ')"

echo -e "${YELLOW}==================================================${NC}"