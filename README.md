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

## 快速开始

### 安装依赖

```bash
# Node.js 依赖
npm install -g @mermaid-js/mermaid-cli

# 系统依赖 (Ubuntu/Debian)
apt-get install ffmpeg jq

# 验证 gh CLI 已认证
gh auth status
```

### 使用方法

```bash
# 克隆仓库
git clone https://github.com/kongshan001/github-project-analyzer.git
cd github-project-analyzer

# 数据采集
./scripts/collector.sh https://github.com/owner/repo ./output

# 生成图表
cd output/images
mmdc -i architecture.mmd -o architecture.png -t dark -b transparent

# 生成视频
ffmpeg -loop 1 -t 18 -i architecture.png -c:v libx264 video.mp4
```

### 在 OpenClaw 中使用

直接说：
```
"分析 https://github.com/vercel/next.js"
"调研 https://github.com/facebook/react 并生成视频"
```

## 输出示例

```
output/
├── data/                    # 原始数据
│   ├── repo_metadata.json   # 仓库元数据
│   ├── readme.md            # README 内容
│   ├── file_tree.txt        # 文件树
│   └── issues.json          # Issues 摘要
│
├── docs/                    # 分析报告
│   └── full_report.md       # 完整调研报告
│
├── images/                  # 可视化图表
│   ├── architecture.png     # 架构图
│   └── platforms.png        # 平台集成图
│
└── video/                   # 视频内容
    ├── slideshow.mp4        # 图片轮播
    ├── voiceover.mp3        # AI 配音
    ├── output_with_audio.mp4 # 完整视频
    └── subtitles.srt        # 字幕文件
```

## 演示项目

已分析 **openclaw/openclaw** (257K stars)：
- [完整报告](output/docs/full_report.md)
- [架构图](output/images/architecture.png)
- [视频](output/video/output_with_audio.mp4)

## 技术栈

| 模块 | 工具 | 用途 |
|------|------|------|
| 数据采集 | gh CLI | GitHub API |
| 数据处理 | jq | JSON 处理 |
| AI 分析 | OpenClaw + LLM | 深度分析 |
| 图表生成 | Mermaid + mmdc | 可视化 |
| 视频合成 | FFmpeg | 视频处理 |
| 配音生成 | OpenClaw TTS | 语音合成 |

## 许可证

MIT License

---

*一键分析，多模态输出* 🚀
