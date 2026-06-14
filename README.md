# Ralph 风格 Android 环境搭建（macOS）

用 **Ralph 技术**（Geoffrey Huntley 的 "Ralph Wiggum as a software engineer"）在 macOS 上自动搭建/校验 Android 开发环境，直到 `Healtconsultant` 项目能成功构建。

本目录为**独立可分发包**，包含运行所需的全部脚本与指令，不依赖其他目录。

## 目录结构

```
ralph-android-mac-setup/
├── PROMPT.md      # 每轮喂给 AI 的固定指令
├── ralph.sh       # 循环驱动器
├── README.md      # 本说明
└── .ralph/        # 运行时生成（进度日志 + DONE 哨兵）
    ├── progress.md
    └── DONE
```

## 原理

不写复杂的安装逻辑，而是：

1. 准备一段固定的 `PROMPT.md` 指令
2. 用 `for` 循环反复把这段指令喂给 `cursor-agent`
3. AI 每轮只做一小步（检查 → 安装/修复 → 记录进度）
4. 进度持久化到 `.ralph/progress.md`（磁盘即记忆）
5. 构建成功后 AI 创建 `.ralph/DONE` 哨兵文件，循环退出

## 前置条件

- macOS（Apple Silicon 或 Intel 均可）
- 工作区根目录下有 `Healtconsultant/` Android 项目
- 已安装 [Cursor CLI](https://docs.cursor.com/cli)（`cursor-agent` 命令可用）
- 已登录 Cursor 账号（或设置 `CURSOR_API_KEY` 环境变量）

## 快速开始

```bash
# 从工作区根目录运行，最多 10 轮
bash ralph-android-mac-setup/ralph.sh 10
```

可选环境变量：

```bash
# 指定模型（默认 auto；可用模型见 cursor-agent --list-models）
RALPH_MODEL=composer-2.5-fast bash ralph-android-mac-setup/ralph.sh 10

# 轮间等待秒数（默认 2）
RALPH_SLEEP=5 bash ralph-android-mac-setup/ralph.sh 10
```

## 检查清单（AI 按序执行）

1. Homebrew
2. JDK 17 + `JAVA_HOME`
3. Android SDK 目录
4. cmdline-tools（`sdkmanager`）
5. SDK 许可证
6. platform-tools（`adb`）
7. `platforms;android-35`
8. `build-tools;34.0.0`
9. `Healtconsultant/local.properties` 中的 `sdk.dir`
10. `./gradlew :app:assembleDebug` 构建验证

## 安全须知

- `ralph.sh` 使用 `cursor-agent -p --force --trust`，AI **会真实执行** shell 命令（安装 Homebrew 包、SDK 组件等）
- 建议首次试跑时设置较小的轮数：`bash ralph-android-mac-setup/ralph.sh 3`
- 随时 `Ctrl-C` 可中断循环
- 若希望限制 AI 的文件写入范围，可在 `ralph.sh` 中为 `cursor-agent` 添加 `--sandbox enabled`
- 默认 `MAX_ITERS=15` 防止无限循环消耗 token

## 查看进度与重置

```bash
# 查看 AI 记录的进度
cat ralph-android-mac-setup/.ralph/progress.md

# 检查是否已收敛
test -f ralph-android-mac-setup/.ralph/DONE && echo "环境就绪" || echo "尚未完成"

# 重新跑一遍
rm -rf ralph-android-mac-setup/.ralph
bash ralph-android-mac-setup/ralph.sh 10
```

## 与本项目的关系

- 目标项目：[Healtconsultant/](../Healtconsultant/)（Kotlin + Jetpack Compose，compileSdk 35）
- 本包放在独立目录，不污染 Android 工程源码
- 仅可能修改 `Healtconsultant/local.properties`（设置 `sdk.dir`）
