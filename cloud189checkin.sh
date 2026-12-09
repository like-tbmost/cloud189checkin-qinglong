#!/bin/sh
# 天翼云盘每日签到 —— 青龙面板启动脚本
# 由 like-tbmost 整理，基于 wes-lin/Cloud189Checkin（见文末版权说明）

# 随机延时 300 秒内运行（可选：去掉下面 3 行行首的 # 即可启用，避免固定整点请求）
# sleeptime=$((RANDOM % 300 + 1))
# echo "随机延时 ${sleeptime} 秒"
# sleep $sleeptime

# 以脚本自身所在目录为项目根目录（不依赖固定路径，放到任意目录都能运行）
SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
cd "$SCRIPT_DIR" || exit 1

# 首次部署需先安装依赖：npm install
# 若 node_modules 不存在则自动安装一次
if [ ! -d node_modules ]; then
  echo "未检测到 node_modules，正在安装依赖..."
  npm install || exit 1
fi

npm start
