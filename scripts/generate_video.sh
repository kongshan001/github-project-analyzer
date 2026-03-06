#!/bin/bash
# GitHub Project Analyzer - 视频生成模块
# 用法: ./scripts/generate_video.sh <output_dir>

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 解析参数
OUTPUT_DIR="${1:-./output}"

echo -e "${BLUE}════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}  GitHub Project Analyzer - 视频生成${NC}"
echo -e "${BLUE}════════════════════════════════════════════════════════${NC}"

# 检查文件
SCRIPT_FILE="$OUTPUT_DIR/video/script.txt"
SUBTITLES_FILE="$OUTPUT_DIR/video/subtitles.srt"
SLIDESHOW_FILE="$OUTPUT_DIR/video/slideshow.mp4"
VOICEOVER_FILE="$OUTPUT_DIR/video/voiceover.mp3"
OUTPUT_FILE="$OUTPUT_DIR/video/output_with_audio.mp4"

if [ ! -f "$SCRIPT_FILE" ]; then
    echo -e "${RED}错误: 找不到脚本文件 $SCRIPT_FILE${NC}"
    exit 1
fi

# 检查图片
IMAGES=$(ls "$OUTPUT_DIR/images/"*.png 2>/dev/null | head -5)
if [ -z "$IMAGES" ]; then
    echo -e "${YELLOW}警告: 没有找到图片文件${NC}"
fi

echo ""
echo -e "${YELLOW}[1/3] 生成幻灯片视频...${NC}"

# 读取字幕文件来计算时长
if [ -f "$SUBTITLES_FILE" ]; then
    # 计算字幕文件的总时长
    LAST_TIME=$(grep -oP '[0-9][0-9]:[0-9][0-9]:[0-9][0-9],[0-9][0-9]:[0-9][0-9]:[0-9][0-9]' "$SUBTITLES_FILE" | tail -1 | sed 's/.*--> //')
    DURATION_SEC=$(echo "$LAST_TIME" | awk -F'[:,:' '{print ($1*3600 + $2*60 + $3)}')
    DURATION_SEC=$((DURATION_SEC + 2))  # 加 2 秒缓冲
    echo "  预计时长: ${DURATION_SEC} 秒"
else
    DURATION_SEC=180
    echo "  使用默认时长: 180 秒"
fi

# 生成幻灯片视频
if [ -n "$IMAGES" ]; then
    # 为每张图片分配时间
    IMAGE_COUNT=$(echo "$IMAGES" | wc -w)
    TIME_PER_IMAGE=$((DURATION_SEC / IMAGE_COUNT))

    echo "  图片数量: $IMAGE_COUNT"
    echo "  每张图片: ${TIME_PER_IMAGE} 秒"

    # 创建图片列表文件
    CONCAT_FILE="$OUTPUT_DIR/video/concat_list.txt"
    > "$CONCAT_FILE"
    for IMG in $IMAGES; do
        echo "file '$IMG'" >> "$CONCAT_FILE"
        echo "duration ${TIME_PER_IMAGE}" >> "$CONCAT_FILE"
    done

    # 使用 ffmpeg 生成幻灯片
    ffmpeg -y -f "$SLIDESHOW_FILE" -f concat -safe 0 -i "$CONCAT_FILE" -c:v libx264 -pix_fmt yuv420p -r 30 "$SLIDESHOW_FILE" 2>/dev/null

    echo -e "  ${GREEN}✓${NC} 幻灯片视频已生成"
else
    echo -e "${YELLOW}  没有图片，跳过幻灯片生成${NC}"
fi

echo ""
echo -e "${YELLOW}[2/3] 生成配音...${NC}"

# 检查是否有 say 命令 (用于 TTS)
if command -v say &>/dev/null 2>&1; then
    echo "  使用 say 命令生成配音..."
    say -f "$SCRIPT_FILE" -o "$VOICEOVER_FILE" 2>/dev/null || echo "say 命令失败"
fi

# 检查是否有 gtts 啁令
if [ ! -f "$VOICEOVER_FILE" ] && command -v gtts &>/dev/null 2>&1; then
    echo "  使用 gtts 命令生成配音..."
    gtts -f "$SCRIPT_FILE" -o "$VOICEOVER_FILE" 2>/dev/null || echo "gtts 命令失败"
fi

# 如果还是没有配音文件，if [ ! -f "$VOICEOVER_FILE" ]; then
    echo -e "${YELLOW}  警告: 无法生成配音，跳过配音步骤${NC}"
fi

if [ -f "$VOICEOVER_FILE" ]; then
    echo -e "  ${GREEN}✓${NC} 配音已生成"
fi

echo ""
echo -e "${YELLOW}[3/3] 合成最终视频...${NC}"

if [ -f "$SLIDESHOW_FILE" ] && [ -f "$VOICEOVER_FILE" ]; then
    # 合并视频和音频
    ffmpeg -y -i "$SLIDESHOW_FILE" -i "$VOICEOVER_FILE" -c:v copy -c:a aac -map 0:v:0 -map 0:a:0 -shortest "$OUTPUT_FILE" 2>/dev/null
    echo -e "  ${GREEN}✓${NC} 最终视频已生成"
elif [ -f "$SLIDESHOW_FILE" ]; then
    # 只有视频
    cp "$SLIDESHOW_FILE" "$OUTPUT_FILE"
    echo -e "  ${YELLOW}注意: 没有配音，仅复制视频文件${NC}"
else
    echo -e "${RED}错误: 无法生成视频${NC}"
    exit 1
fi

# 输出文件信息
echo ""
echo -e "${BLUE}════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}  视频生成完成!${NC}"
echo -e "${BLUE}════════════════════════════════════════════════════════${NC}"
echo ""
echo "📁 输出文件:"
echo "   $OUTPUT_FILE"
if [ -f "$SUBTITLES_FILE" ]; then
    echo "   $SUBTITLES_FILE (字幕)"
fi
if [ -f "$VOICEOVER_FILE" ]; then
    echo "   $VOICEOVER_FILE (配音)"
fi

# 显示视频时长
if command -v ffprobe &>/dev/null 2>&1; then
    VIDEO_DURATION=$(ffprobe -v error -show_entries format=duration -of "$OUTPUT_FILE" 2>&1 | grep -o '[0-9]*')
    echo ""
    echo "⏱ 视频时长: ${VIDEO_DURATION}"
fi
