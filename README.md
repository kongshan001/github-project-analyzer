# GitHub Project Analyzer

一键式开源项目分析工具，将 GitHub 项目转化为多模态内容资产。

## 工作流程

```
GitHub URL → 数据采集 → 深度分析 → 文档生成 → 可视化图表 → 视频内容
```

## 功能特性

- 🔍 **数据采集** - 自动采集仓库元数据、README、文件树、Issues 等
- 🧠 **深度分析** - AI 驱动的需求背景、架构、竞品、最佳实践分析
- 📄 **文档生成** - 生成完整的 Markdown 调研报告
- 🎨 **可视化图表** - Mermaid 架构图、平台图、时间线
- 🎬 **视频内容** - FFmpeg 合成视频 + TTS 配音 + SRT 字幕

## 环境部署

### 系统要求

- Node.js 18+ (推荐使用 nvm 管理)
- macOS / Linux

### 安装依赖

```bash
# 1. 安装 Node.js (如未安装)
nvm install 22
nvm use 22

# 2. 安装系统依赖 (macOS)
brew install jq ffmpeg gh

# 3. 安装 Mermaid CLI
npm install -g @mermaid-js/mermaid-cli

# 4. 验证 gh CLI 认证
gh auth status
# 如未认证，运行: gh auth login
```

### 依赖版本参考

| 工具 | 版本 | 用途 |
|------|------|------|
| Node.js | v22+ | JavaScript 运行时 |
| jq | 1.7+ | JSON 处理 |
| ffmpeg | 8.0+ | 视频合成 |
| gh | 2.40+ | GitHub API |
| mmdc | 11.x | Mermaid 图表渲染 |

## 使用方法

### 1. 数据采集

```bash
# 克隆仓库
git clone https://github.com/kongshan001/github-project-analyzer.git
cd github-project-analyzer

# 采集 GitHub 项目数据
./scripts/collector.sh https://github.com/owner/repo ./output
```

采集的数据保存在 `output/data/` 目录：
- `repo_metadata.json` - 仓库元数据（Stars、语言、许可证等）
- `readme.md` - README 内容
- `contributors.txt` - 贡献者列表
- `issues.json` - Issues 摘要

### 2. 生成可视化图表

```bash
cd output/images

# 渲染 Mermaid 图表为 PNG
mmdc -i architecture.mmd -o architecture.png -t dark -b transparent
mmdc -i platforms.mmd -o platforms.png -t dark -b transparent
```

### 3. 生成视频

```bash
cd output/video

# 方式一：使用脚本自动生成
./scripts/generate_video.sh ../..

# 方式二：手动生成
# 生成配音 (macOS)
say -f script.txt -o voiceover.aiff
ffmpeg -y -i voiceover.aiff -acodec libmp3lame -ar 44100 -ac 2 voiceover.mp3

# 生成幻灯片视频
ffmpeg -y -loop 1 -t 69 -i ../images/architecture.png \
  -vf "scale=1184:568" -c:v libx264 -pix_fmt yuv420p -r 30 video_arch.mp4

ffmpeg -y -loop 1 -t 69 -i ../images/platforms.png \
  -vf "scale=984:280" -c:v libx264 -pix_fmt yuv420p -r 30 video_plat.mp4

# 拼接视频
echo "file 'video_arch.mp4'" > concat_list.txt
echo "file 'video_plat.mp4'" >> concat_list.txt
ffmpeg -y -f concat -safe 0 -i concat_list.txt -c copy slideshow.mp4

# 合并音视频
ffmpeg -y -i slideshow.mp4 -i voiceover.mp3 \
  -c:v copy -c:a aac -map 0:v:0 -map 1:a:0 -shortest output_with_audio.mp4
```

## 输出目录结构

```
output/
├── data/                      # 原始数据
│   ├── repo_metadata.json     # 仓库元数据
│   ├── readme.md              # README 内容
│   ├── contributors.txt       # 贡献者列表
│   └── issues.json            # Issues 摘要
│
├── docs/                      # 分析报告
│   └── full_report.md         # 完整调研报告
│
├── images/                    # 可视化图表
│   ├── architecture.mmd       # 架构图源文件
│   ├── architecture.png       # 架构图图片
│   ├── platforms.mmd          # 平台图源文件
│   └── platforms.png          # 平台图图片
│
└── video/                     # 视频内容
    ├── script.txt             # 视频脚本/配音文案
    ├── subtitles.srt          # SRT 字幕文件
    ├── voiceover.mp3          # AI 配音 (2分18秒)
    ├── slideshow.mp4          # 图片轮播视频
    └── output_with_audio.mp4  # 完整视频 (含配音)
```

## 演示项目

已分析 **vercel/next.js** (138K+ stars)：

### 视频内容

- **时长**：2分18秒
- **大小**：2.7MB
- **内容**：OpenClaw 项目深度解析
  - 项目介绍与核心特点
  - 跨平台支持（20+ 平台）
  - 多 Agent 路由架构
  - 工具生态与 Skills 系统
  - 技术架构详解
  - 适用场景分析
  - 快速开始指南

### 输出文件

- [完整报告](output/docs/full_report.md)
- [架构图](output/images/architecture.png)
- [平台图](output/images/platforms.png)
- [视频脚本](output/video/script.txt)
- [字幕文件](output/video/subtitles.srt)
- [最终视频](output/video/output_with_audio.mp4)

## 技术栈

| 模块 | 工具 | 用途 |
|------|------|------|
| 数据采集 | gh CLI | GitHub API 调用 |
| 数据处理 | jq | JSON 解析处理 |
| AI 分析 | LLM | 深度分析报告 |
| 图表生成 | Mermaid + mmdc | 架构可视化 |
| 视频合成 | FFmpeg | 视频编码处理 |
| 配音生成 | macOS say / gTTS | 文字转语音 |

## 常见问题

### ffmpeg 报错 "height not divisible by 2"

H264 编码要求视频尺寸为偶数，使用 `-vf` 参数调整：
```bash
ffmpeg -i image.png -vf "scale=1184:568" output.mp4
```

### 大型仓库 file_tree.txt 返回 404

GitHub API 对大型仓库的递归文件树有限制，可使用非递归模式或分页获取。

### gh auth 认证失败

```bash
gh auth login
# 选择 GitHub.com → HTTPS → Yes (login with browser)
```

## 许可证

MIT License

---

*一键分析，多模态输出* 🚀
