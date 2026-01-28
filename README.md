# Git Overview - 本地Git提交记录可视化工具

一款轻量级桌面端应用，用于可视化展示本地Git项目的提交记录，帮助开发者更直观地了解项目的开发活跃度和贡献情况。

## 实现的功能

### 核心功能
1. **项目选择功能**
   - 文件夹选择对话框，支持浏览本地文件系统
   - Git仓库自动检测
   - 仓库切换功能
   - 最近访问仓库记录

2. **提交日历功能**
   - GitHub风格的日历视图
   - 根据提交次数显示不同深度的颜色
   - 默认显示最近一年的提交记录
   - 悬停提示显示提交次数

3. **详情查看功能**
   - 点击日期显示该日期的所有提交记录
   - 按提交人分组展示
   - 显示commit的哈希值、提交信息、时间、修改文件数等
   - 可展开查看修改的文件列表

4. **筛选功能**
   - 时间范围筛选
   - 提交人筛选
   - 搜索提交信息中的关键词

## 技术架构
- **前端框架**：Flutter 3.10+
- **状态管理**：Provider
- **文件选择**：file_selector
- **Git命令执行**：process_run
- **本地存储**：shared_preferences
- **UI组件**：自定义组件 + Material 3

## 项目结构
```
lib/
├── models/          # 数据模型
├── services/        # 服务层（Git操作、存储等）
├── views/           # 页面视图
├── widgets/         # 可复用组件
├── utils/           # 工具函数
├── constants/       # 常量定义
└── main.dart        # 应用入口
```

## 如何运行
1. **开发模式运行**
   - macOS: `flutter run -d macos`
   - Windows: `flutter run -d windows` (需要在Windows主机上运行)

2. **构建发布版本**
   - macOS: `flutter build macos`
   - Windows: `flutter build windows` (需要在Windows主机上运行)

## 应用特点
- **直观的可视化**：GitHub风格的提交日历，一目了然
- **详细的提交信息**：按提交人分组，展示完整的commit详情
- **强大的筛选功能**：支持多维度筛选，快速定位需要的提交记录
- **良好的用户体验**：响应式设计，支持窗口大小调整
- **跨平台支持**：同时支持macOS和Windows平台

## 开发说明
- 应用使用Flutter的桌面支持来构建跨平台桌面应用
- 使用process_run库执行Git命令获取提交历史
- 使用file_selector库实现跨平台的文件夹选择
- 使用shared_preferences库存储最近访问的仓库信息
- 使用Provider进行状态管理

## 系统要求
- macOS 10.14+
- Windows 10+
- Flutter 3.10+
- Git 2.0+