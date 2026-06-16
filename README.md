<div align="center">
  <h1 align="center">💡 创意库 · IdeaBase</h1>
  <p align="center">
    <strong>灵感收集 · 创意管理 · 瀑布流展示</strong>
  </p>
  <p align="center">
    一个用 Flutter 构建的创意灵感管理应用——随时随地捕捉你的灵感火花。
  </p>
  <p align="center">
    <a href="#-功能特性">功能特性</a> ·
    <a href="#-快速开始">快速开始</a> ·
    <a href="#-项目结构">项目结构</a> ·
    <a href="#-技术栈">技术栈</a> ·
    <a href="#-开发路线">开发路线</a>
  </p>
</div>

<br/>

---

## ✨ 功能特性

### 🏠 灵感瀑布流
- **双列瀑布流** 展示所有灵感，浏览体验流畅
- **分类筛选** — 10 个分类标签（设计/技术/文字/视觉/商业/艺术/音乐/教育/生活/科学）
- **排序切换** — 按创建时间、点赞数、收藏数排序
- **搜索直达** — 首页快速搜索入口

### 📄 灵感详情
- 完整展示灵感内容、标签、分类
- 点赞、收藏、评论数展示
- 支持图片/封面/视频链接
- 编辑灵感内容

### 🔍 全文搜索
- 搜索标题、描述和标签
- 实时过滤，即打即搜
- 搜索结果高亮展示

### 📤 上传灵感
- **四步引导式上传**：标题 → 内容 → 分类标签 → 图片
- 分类选择 + 自定义标签
- 支持图片上传预览
- 编辑已有灵感

### 👤 个人主页
- 管理我的所有灵感
- 查看收藏的灵感
- 查看最近浏览记录
- 支持删除和归档
- 深色/浅色主题一键切换

### 🎨 视觉体验
- **深色/浅色双主题**，自由切换
- **弹簧交互动画**，手感流畅
- **渐变创意背景**，视觉吸引力
- 分类颜色标签系统

---

## 🚀 快速开始

### 前置要求

| 工具 | 版本要求 |
|------|----------|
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

# Release 版本
flutter build apk --release
```

APK 输出路径：`build/app/outputs/flutter-apk/app-debug.apk`

---

## 📁 项目结构

```
lib/
├── main.dart                          # 应用入口，主题配置
├── models/
│   └── idea.dart                      # 灵感数据模型 + 模拟数据
├── repositories/
│   └── idea_repository.dart           # 数据仓库（Provider 状态管理）
├── screens/
│   ├── splash_screen.dart             # 闪屏页
│   ├── home_screen.dart               # 首页（瀑布流 + 分类过滤）
│   ├── idea_detail_screen.dart        # 灵感详情页
│   ├── search_screen.dart             # 全文搜索页
│   ├── upload_screen.dart             # 上传/编辑灵感页
│   └── profile_screen.dart            # 个人主页
├── widgets/
│   ├── staggered_idea_card.dart       # 瀑布流卡片组件
│   ├── animated_fab.dart              # 浮动按钮动画
│   ├── creative_background.dart       # 渐变创意背景
│   └── pressable.dart                 # 按压反馈封装
├── navigation/
│   └── app_navigation.dart            # 底部导航栏
├── theme/
│   ├── app_colors.dart                # 颜色系统
│   ├── app_typography.dart            # 字体排版
│   └── app_theme.dart                 # 主题配置（深色/浅色）
└── animations/
    ├── spring_animation.dart          # 弹簧动画
    └── app_motion.dart                # 运动动画封装
```

---

## 🛠 技术栈

| 技术 | 用途 |
|------|------|
| **Flutter** | 跨平台 UI 框架 |
| **Dart** | 开发语言 |
| **Provider** | 状态管理 |
| **flutter_staggered_grid_view** | 瀑布流布局 |
| **google_fonts** | 字体排版 |
| **cached_network_image** | 图片缓存 |
| **shimmer** | 骨架屏加载占位 |
| **video_player** | 视频播放 |
| **share_plus** | 分享功能 |
| **intl** | 国际化/日期格式化 |

---

## 🧪 示例数据

项目内置了 **10 条精选示例灵感**（涵盖所有分类），启动即可体验完整功能：

> AI 个人知识图谱构建器 · 每天一句话日记 · 颜色转声音实验 ·
> 城市苔藓地图 · 匿名职业反馈平台 · 五感调色盘 ·
> 情绪化学实验 · 瞬间重播 · 慢阅读社交 · 月亮邮局

---

## 🗺 开发路线

### ✅ 已完成

- 项目脚手架搭建
- 深色/浅色双主题
- 灵感瀑布流展示 + 分类标签筛选
- 灵感详情页
- 四步引导式上传灵感
- 全文搜索
- 个人主页（管理/收藏/浏览记录）
- 弹簧交互动画
- 编辑与删除灵感
- APK 编译通过

### 📌 规划中

- [ ] 后端 API 接入（数据持久化）
- [ ] 本地 SQLite 离线存储
- [ ] 用户登录注册
- [ ] 点赞/收藏/评论互动
- [ ] 图片选择器（相册/相机）
- [ ] 推送通知
- [ ] iOS 版本构建
- [ ] 云端同步
- [ ] 多语言支持

---

## 📄 开源协议

本项目基于 **MIT License** 开源。

---

<div align="center">
  <sub>Built with ❤️ using Flutter</sub>
  <br/>
  <sub>© 2026 Garyff1 · <a href="https://github.com/Garyff1/IdeaBase">GitHub</a></sub>
</div>
