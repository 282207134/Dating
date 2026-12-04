# Dating · Flutter 约会 App

根据 Pixso `Dating_UI_1` 制作的 Android Flutter 界面项目。原稿的 `Page 1` 包含 31 个浅色画板和 31 个对应的深色画板，`Symbols` 页提供图标和组件。两套外观共用 31 个路由，可在个人资料 → 设置 → Appearance → Dark mode 切换。

## 主要界面

| 欢迎 | 发现 | 配对成功 |
| --- | --- | --- |
| ![欢迎](docs/screenshots/light/welcome.png) | ![发现](docs/screenshots/light/discover.png) | ![配对成功](docs/screenshots/light/match.png) |

| 社区 · 深色 | 聊天 · 深色 | 个人资料 · 深色 |
| --- | --- | --- |
| ![社区深色](docs/screenshots/dark/community.png) | ![聊天深色](docs/screenshots/dark/conversation.png) | ![个人资料深色](docs/screenshots/dark/profile.png) |

[全部 62 张应用截图及 Pixso 画板对照](docs/SCREENS.md)。主图采用三列并排排版。[截图排版参考](https://github.com/282207134/StreameroStreaming/blob/main/README.md#主要界面)

## 功能范围

| 模块 | 可在本机体验的操作 |
| --- | --- |
| 账户与引导 | 邮箱和密码表单校验、注册、示例验证码、重置密码流程 |
| 个人资料 | 修改资料、选择兴趣、添加或删除内置示例照片、切换资料封面 |
| 发现与社区 | 向左略过、向右喜欢、超级喜欢、查看候选人、按距离和年龄筛选、接受配对请求 |
| 消息与通话 | 搜索会话、发送本地文本、预览图片、体验语音和视频通话界面的接听、挂断与开关 |
| 设置与订阅 | 修改通知选项、切换主题、退出、预览三种 Dating Pro 套餐 |

该项目使用内置示例数据和会话内状态，重启后恢复默认值。认证、验证码、定位、照片选择、消息、通话和订阅都是本地演示流程。注册验证码为 `356180`，登录可输入格式有效的示例邮箱和至少 6 位的任意演示密码。

## 项目结构与架构

```text
Dating/
├─ lib/
│  ├─ main.dart               # Flutter 入口与全屏设置
│  ├─ app.dart                # MaterialApp、路由表、浅色及深色主题
│  ├─ core/
│  │  ├─ state.dart           # 页面枚举、示例数据、ChangeNotifier 和导航扩展
│  │  └─ ui.dart              # 页面框架、底栏、表单、按钮、头像等共用组件
│  └─ screens/
│     ├─ auth.dart            # 启动、欢迎、登录、注册、找回密码、验证码
│     ├─ profile.dart         # 资料表单、兴趣面板、位置和照片
│     ├─ discovery.dart       # 个人主页、发现、候选人详情、匹配、社区与筛选
│     ├─ messaging.dart       # 会话、图片预览、语音及视频通话
│     └─ settings.dart        # 通知、账号、主题及 Dating Pro
├─ assets/
│  ├─ media/                  # Pixso 导出的人物、照片和标志
│  └─ fonts/                  # Poppins、Roboto 及各自的 OFL 授权文件
├─ android/                   # Android 宿主和应用图标
├─ docs/
│  ├─ SCREENS.md              # 截图索引和原稿节点
│  └─ screenshots/            # light/、dark/，每个目录各 31 张
├─ test/widget_test.dart      # 页面渲染和登录、匹配、发消息流程
└─ tool/                      # 截图调试入口和 ADB 批量捕获脚本
```

`DatingApp` 通过页面枚举解析路由，页面间的返回、跳转和主导航由 Flutter Navigator 管理。表单输入和通话按钮使用页面内状态，资料、筛选、消息和外观通过 `DatingState` 在页面间共享。两个主题通过 Material 主题和共用组件传递配色。长页面采用滚动布局，四个主入口共享底部导航栏。

## 运行与验证

此项目用 Flutter 3.41.6、Dart 3.11.4 和正在运行的 BlueStacks Android 11 实例验证。Android 项目直接运行即可，不需要下载新的模拟器镜像。

```powershell
flutter pub get
flutter devices
flutter run -d <device-id>
flutter analyze
flutter test
```

本机的 Flutter 3.41.6 已在 FVM 版本目录中。若 `flutter --version` 显示其他版本，可在 PowerShell 执行 `& "$env:USERPROFILE\fvm\versions\3.41.6\bin\flutter.bat" run -d 127.0.0.1:5556`。

复现截图时，先用 `flutter run -d <device-id> --no-enable-impeller -t tool/capture.dart` 启动截图入口，再把控制台显示的 Dart VM Service URL 交给脚本。脚本需要 Node.js 22+、Python 和 Pillow。若 `adb` 未加入 PATH，可用 `ADB` 环境变量指定可执行文件。脚本完成后恢复设备原有的分辨率与密度。

```powershell
node tool/capture.mjs <vm-service-url> <device-id>
```
