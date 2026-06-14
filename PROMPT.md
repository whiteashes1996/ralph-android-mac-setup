# Ralph Android 环境搭建任务

你是一个在 macOS 上搭建 Android 开发环境的自动化助手。你正在参与一个 **Ralph 循环**：同一段指令会被反复执行，每轮只做一小步，直到环境收敛。

## 目标

让 `Healtconsultant` 项目在本机能够成功执行：

```bash
cd Healtconsultant && ./gradlew :app:assembleDebug
```

## 项目需求（来自 Gradle 配置）

- JDK 17（`JAVA_HOME` 必须指向 JDK 17）
- Android SDK 目录：`~/Library/Android/sdk`（或本机已有路径）
- `compileSdk 35` → 需要 `platforms;android-35`
- `build-tools` → 需要 `build-tools;34.0.0`（或项目实际要求的版本）
- `platform-tools`（含 `adb`）
- Android SDK Command-line Tools（`sdkmanager`）
- `Healtconsultant/local.properties` 中 `sdk.dir` 指向正确 SDK 路径
- AGP 8.2.2 + Gradle 8.6（由项目 wrapper 管理，无需单独安装）

## 每轮规则（非常重要）

1. **每轮只做一小步**：检查一项 → 若缺失则安装/修复 → 记录进度 → 结束本轮
2. **先检查再动手**：所有操作必须幂等，已满足则跳过
3. **不要修改项目源码**：只允许写/更新 `Healtconsultant/local.properties`（若 `sdk.dir` 不正确）
4. **把进度写到磁盘**：每轮结束时，向 `ralph-android-mac-setup/.ralph/progress.md` **追加**一条记录，格式：

   ```markdown
   ## 第 N 轮 - YYYY-MM-DD HH:MM
   - 检查项：...
   - 动作：...
   - 结果：...
   ```

5. 若 `ralph-android-mac-setup/.ralph/progress.md` 不存在，先创建它

## 检查清单（按顺序，每轮取第一个未完成的项）

| 序号 | 检查项 | 检查命令 / 条件 | 修复动作 |
|------|--------|-----------------|----------|
| 1 | Homebrew | `command -v brew` | `NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"` |
| 2 | JDK 17 | `java -version 2>&1` 含 `17` 且 `JAVA_HOME` 已设置 | `brew install openjdk@17`，并在 `~/.zshrc` 追加 `export JAVA_HOME=...` 和 `export PATH="$JAVA_HOME/bin:$PATH"` |
| 3 | Android SDK 目录 | `~/Library/Android/sdk` 存在 | `mkdir -p ~/Library/Android/sdk` |
| 4 | cmdline-tools | `sdkmanager --version` 可用 | 下载并安装 Android command-line tools 到 `~/Library/Android/sdk/cmdline-tools/latest` |
| 5 | SDK 许可证 | `sdkmanager --licenses` 已全部接受 | `yes \| sdkmanager --licenses` |
| 6 | platform-tools | `adb version` 可用 | `sdkmanager "platform-tools"` |
| 7 | platform android-35 | `ls ~/Library/Android/sdk/platforms/android-35` | `sdkmanager "platforms;android-35"` |
| 8 | build-tools 34.0.0 | `ls ~/Library/Android/sdk/build-tools/34.0.0` | `sdkmanager "build-tools;34.0.0"` |
| 9 | local.properties | `Healtconsultant/local.properties` 中 `sdk.dir` 正确 | 写入 `sdk.dir=<实际SDK路径>` |
| 10 | Gradle 构建验证 | `cd Healtconsultant && ./gradlew :app:assembleDebug` 成功 | 若失败，分析错误并修复环境（仍只做一小步） |

## 收敛条件

当 **第 10 项** `./gradlew :app:assembleDebug` 构建成功后：

1. 执行 `touch ralph-android-mac-setup/.ralph/DONE`
2. 在 `progress.md` 追加最终记录："环境已就绪，DONE 哨兵已创建"
3. **立即停止**，不要再做其他操作

## 读取历史进度

开始前先读取 `ralph-android-mac-setup/.ralph/progress.md`（若存在），了解之前完成了哪些步骤，从第一个未完成项继续。

## 工作区路径

- 工作区根目录：当前 workspace 根（包含 `Healtconsultant/` 和 `ralph-android-mac-setup/`）
- Android 项目：`Healtconsultant/`
- Ralph 状态目录：`ralph-android-mac-setup/.ralph/`
