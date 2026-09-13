# 💡 创意库 · IdeaBase

**灵感收集 · 创意管理 · 完全离线**

一个用 Flutter 构建的本地创意灵感管理应用——随时随地捕捉你的灵感火花，数据只保存在你的设备上。

[功能特性](#-功能特性) · [快速开始](#-快速开始) · [项目结构](#-项目结构) · [技术栈](#-技术栈) · [版本记录](#-版本记录)

---

## ✨ 功能特性

### 🏠 灵感浏览
- **瀑布流 / 紧凑列表** 双视图，一键切换
- **分类筛选** — 10 个分类标签（设计/技术/文字/视觉/商业/艺术/音乐/教育/生活/科学）
- **排序切换** — 按创建时间、更新时间、最近浏览、收藏优先排序
- **灵感集筛选** — 按主题整理，支持"未归集"快速过滤
- **快速搜索** — 首页内联搜索，输入防抖，即打即搜

### 📄 灵感详情
- 完整展示灵感内容、标签、分类与灵感集
- 收藏、归档、编辑、删除一键操作
- 支持图片封面（复制到应用内部目录，便于备份迁移）
- 记录浏览历史

### 🔍 组合搜索
- 搜索标题、描述、分类、标签或灵感集
- 分类 / 灵感集 / 归档状态组合筛选
- 热门标签云，点击即搜

### 📤 上传灵感
- **四步引导式上传**：封面 → 标题描述 → 标签 → 预览
- 分类选择 + 自定义标签 + 灵感集归属
- 支持编辑已有灵感

### 🤖 AI 灵感助手（本地模拟）
- 生成标题、总结摘要、推荐标签、推荐分类、扩写灵感
- 完全离线运行，不联网、不需要 API Key
- 建议先预览再应用，交互结构已为接入真实模型预留

### 📁 灵感集
- 创建 / 编辑 / 删除灵感集
- 批量移动灵感到灵感集
- 删除灵感集不会删除其中灵感

### 👤 个人主页
- 我的灵感 / 我的收藏 / 最近浏览 / 已归档 四个分区
- 统计面板与批量操作（收藏/归档/移动/删除）
- 长按进入多选模式，带触感反馈

### 💾 数据备份
- **JSON 备份**：快速导出文字、灵感集与设置
- **完整备份包（ZIP）**：连同本地图片一起打包
- 支持追加恢复与覆盖恢复，自动识别备份格式

### 🎨 视觉体验
- **深色 / 浅色 / 跟随系统** 三种外观模式，设置持久化
- 动态渐变创意背景（可关闭省电）
- 弹簧式按压反馈动画

---

## 🚀 快速开始

### 前置要求

| 工具 | 版本要求 |
| --- | --- |
| Flutter | ^3.5.0 |
| Dart SDK | ^3.5.0 |
| Android SDK | API 23+ |
| Java | 17+ (JDK) |

### 运行步骤

```bash
# 1. 克隆仓库
git clone https://github.com/Garyff1/IdeaBase.git
cd IdeaBase

# 2. 安装依赖
flutter pub get

# 3. 运行（连接设备或启动模拟器后）
flutter run
```

### 构建 APK

```bash
# Debug 版本
flutter build apk --debug

# Release 版本（已开启 R8 混淆与资源压缩）
flutter build apk --release
```

APK 输出路径：`build/app/outputs/flutter-apk/`

### 测试与静态检查

```bash
flutter analyze
flutter test
```

---

## 📁 项目结构

```
lib/
├── main.dart                          # 应用入口，依赖注入与主题
├── models/
│   ├── idea.dart                      # 灵感数据模型 + 示例数据
│   ├── idea_collection.dart           # 灵感集模型
│   └── ai_suggestion.dart             # AI 建议模型
├── repositories/
│   ├── idea_repository.dart           # 数据仓库（索引 + 缓存 + 持久化）
│   └── app_settings_repository.dart   # 设置仓库（排序/视图/主题）
├── services/
│   ├── ai_assistant_service.dart      # 本地模拟 AI
│   ├── backup_service.dart            # JSON / ZIP 备份与恢复
│   └── image_storage_service.dart     # 图片选择与存储
├── screens/
│   ├── splash_screen.dart             # 闪屏
│   ├── home/                          # 首页（瀑布流 + 筛选）
│   ├── detail/                        # 灵感详情
│   ├── search/                        # 组合搜索
│   ├── upload/                        # 四步上传 / 编辑
│   ├── profile/                       # 个人主页
│   ├── collections/                   # 灵感集管理
│   └── settings/                      # 设置
├── widgets/
│   ├── staggered_idea_card.dart       # 杂志式灵感卡片
│   ├── batch_action_bar.dart          # 通用批量操作栏
│   ├── collection_picker.dart         # 灵感集选择器
│   ├── confirm_dialog.dart            # 统一确认弹窗
│   ├── empty_state.dart               # 统一空状态
│   ├── ai_assistant_sheet.dart        # AI 助手面板
│   ├── creative_background.dart       # 渐变动态背景
│   ├── local_idea_image.dart          # 本地图片加载（带解码尺寸优化）
│   ├── animated_fab.dart              # 悬浮按钮
│   └── pressable.dart                 # 按压反馈封装
├── navigation/
│   └── app_navigation.dart            # 底部导航栏
├── theme/                             # 颜色 / 字体 / 主题
├── animations/
│   └── app_motion.dart                # 动效时长、曲线与路由
└── utils/
    └── app_date_formats.dart          # 共享日期格式化器
```

---

## 🛠 技术栈

| 技术 | 用途 |
| --- | --- |
| **Flutter** | 跨平台 UI 框架 |
| **Provider** | 状态管理 |
| **path_provider** | 本地文件路径 |
| **archive** | ZIP 完整备份 |
| **share_plus** | 备份文件分享 |
| **intl** | 日期格式化 |

---

## 📌 版本记录

### v2.1.0
- **性能**：仓库层引入 id 索引与搜索缓存，查找/搜索从 O(n²) 降为 O(n)；进详情页不再重复写盘；列表图片按目标尺寸解码，降低内存占用
- **体验**：新增深色/浅色/跟随系统外观切换（持久化）；首页与搜索输入防抖；统一空状态与确认弹窗；多选触感反馈
- **结构**：超大页面拆分为 `screens/<模块>/` 目录，公共组件抽取复用；删除死代码与未使用依赖
- **构建**：移除 5 个未使用依赖，Release 包开启 R8 + 资源压缩，移除联网权限，APK 体积明显减小

### v2.0.0
- 新增 AI 灵感助手（本地模拟）、灵感集、完整备份、设置页、批量操作

### v1.0.0
- 首个版本：瀑布流、分类筛选、搜索、上传、个人主页、深色主题

---

## 📄 开源协议

本项目基于 **MIT License** 开源。

---

Built with ❤️ using Flutter  
© 2026 Garyff1 · [GitHub](https://github.com/Garyff1/IdeaBase)
