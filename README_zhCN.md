# SkyFire 部署指南

## 版本信息
- **SkyFire 仓库版本日期**：2026年1月23日
- **数据库版本**：24.001（2025年8月7日发布）

## 部署方式简述

SkyFire 采用 Docker 容器化部署方式，通过 Docker Compose 管理多个服务容器，包括数据库、认证服务器和世界服务器。部署过程分为构建 Docker 镜像和运行容器两个主要步骤。

## 1. 准备工作

### 1.1 环境要求
- Docker 及 Docker Compose 已安装
- 足够的磁盘空间用于构建镜像和存储数据

### 1.2 获取 SkyFire 源码
从 [SkyFire 官方网站](https://github.com/ProjectSkyfire/SkyFire_548) 下载最新源码。

## 2. 构建 Docker 镜像

### 2.1 准备构建环境
1. 将 `build` 目录中的内容复制到 SkyFire 源码根目录
2. 编辑 `.env` 文件，修改以下配置：
   - `DOCKER_IMAGE_TAG`：设置要构建的 Docker 镜像版本号

### 2.2 构建镜像
在源码根目录执行以下命令：
```bash
docker compose build
```

该命令会构建 `worldserver` 和 `authserver` 镜像。

### 2.3 提取客户端数据（可选）
如果需要提取客户端的 data 数据：
1. 运行 `sf-builder` 容器，绑定宿主机上的 WoW 目录：
   ```bash
   docker run -v /path/to/your/wow/directory:/wow sf-builder
   ```
2. 使用容器内已编译好的提取程序进行提取，提取程序位于：
   ```
   /usr/local/bin
   ```

## 3. 准备数据库

1. 编辑 `run/.env` 文件，配置数据库连接信息
2. 在 `run` 目录执行：
   ```bash
   docker compose up -d sf-database
   ```
3. 使用从官方下载的 SQL 文件初始化数据库


## 4. 部署运行

在 `run` 目录执行以下命令：
```bash
docker compose up -d
```

该命令会创建并运行 `worldserver` 和 `authserver` 容器。

## 5. 客户端补丁

使用 `tools` 目录下的已编译 exe 文件给 `wow.exe` 打补丁。

## 6. 参考文档

- [SkyFire 官方文档](https://github.com/ProjectSkyfire/SkyFire_548)
- 根目录下的 `Installation.md` 文件（SkyFire 官方文档）

## 7. 已知问题

- 猎人的召唤宠物技能，图标放到动作条上后，点击无效，只能在技能页面点击
- 解散猎人的宠物然后捕捉新的宠物，旧的宠物就消失了，召唤不出来了

## 8. 注意事项

- 构建过程可能需要较长时间，取决于系统性能
- 首次运行时，数据库初始化会花费一些时间
- 定期备份数据库以防止数据丢失
- 遵循官方更新指南，及时更新镜像和数据库
- 如果是在 Linux 运行，注意提前准备运行时需要的 etc 目录和 logs 目录，现在 run 目录中已经有了，且将这两个目录的所有权给到 id 为 1000 的用户，否则，Docker 自己创建的目录所有权是 root 的，容器内运行用户是 id 为 1000 的用户，无法读取配置文件和写入日志，会无法启动。

---

以上就是 SkyFire 的完整部署指南，希望对您有所帮助！