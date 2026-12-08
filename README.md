# 固定资产盘点管理系统

针对现有企业的IT运维/行政/采购的一些资产盘点

这份 README 写给第一次在 **Windows 电脑**部署月月盘的人。仓库提供启动配置、中文界面样式、首页视图和图标；程序本体会在启动时从官方 Docker 镜像下载。**从本仓库部署得到的是一套空白系统**，不会带回原电脑里的资产、员工、照片或历史盘点记录。迁移旧数据请看下方“备份与恢复”。

## 1. 需要安装什么

| 项目 | 用途 | 是否必需 |
| --- | --- | --- |
| Windows 10/11、至少 8 GB 内存、已开启硬件虚拟化 | 运行 Docker Desktop 的 WSL 2 后端 | 必需，具体版本以 [Docker 官方要求](https://docs.docker.com/desktop/setup/install/windows-install/)为准 |
| [WSL 2](https://learn.microsoft.com/windows/wsl/install) | Docker 运行 Linux 容器 | 必需 |
| [Docker Desktop](https://docs.docker.com/desktop/setup/install/windows-install/) | 运行应用和数据库容器，内含 Docker Compose | 必需 |
| 浏览器 | 打开系统和首次设置页面 | 必需 |

无需单独安装 PHP、Composer、Python 或 MariaDB。首次下载镜像与初始化配置需要联网。Docker 官方说明，超过 250 名员工或年营收超过 1000 万美元的企业使用 Docker Desktop 需付费订阅；企业使用前请确认许可证。也可以在 Linux 服务器上部署 Docker Engine；本文的命令按 Windows Docker Desktop 编写。[许可说明见 Docker 官方安装页](https://docs.docker.com/desktop/setup/install/windows-install/)。

### 安装 WSL 2 和 Docker Desktop

1. 在 Windows 开始菜单搜索“PowerShell”，右键选择“以管理员身份运行”，执行 `wsl --install`。按提示重启电脑；如果公司电脑禁止安装或提示虚拟化未开启，请联系 IT。已有 WSL 的电脑可用 `wsl --version` 查看版本。
2. 从上方 Docker 官方链接下载安装 Docker Desktop，选择 **WSL 2 / Linux containers**，启动后等待 Docker Engine 正在运行。首次启动可能要求接受许可或更新 WSL。
3. 重新打开一个普通 PowerShell，分别执行 `docker version` 和 `docker compose version`。两条命令都能显示版本，才继续；如果提示找不到 `docker`，先确认 Docker Desktop 已正确安装并重新打开终端。
4. 如果 C 盘空间紧张，可在 Docker Desktop 的 **Settings → Resources → Advanced → Disk image location** 将容器磁盘移至 D 盘；项目文件也可放在 D 盘。不要直接手动移动 Docker 的虚拟磁盘文件。[Docker 的 WSL 存储说明](https://docs.docker.com/desktop/features/wsl/)。

## 2. 获取项目文件

如果已经拿到项目 ZIP，直接解压；如果从 GitHub 获取，在仓库页点击 **Code → Download ZIP**。解压后，确保 `README.md` 和 `deployment` 文件夹都位于 `D:\yueyuepan` 下。然后打开普通 PowerShell：

```powershell
Set-Location D:\yueyuepan\deployment
```

项目可放在其他盘符；相应替换文中的 `D:\yueyuepan` 路径。确认当前文件夹内能看到 `docker-compose.yml` 和 `setup-local.ps1`，再继续。

## 3. 生成本机配置

在放有 `docker-compose.yml` 的 `deployment` 文件夹运行：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\setup-local.ps1
```

脚本从 [官方 v8.8.6 环境模板](https://github.com/grokability/snipe-it/blob/v8.8.6/.env.docker)生成 `deployment\.env`，为这台电脑随机生成应用密钥和数据库密码，并创建 `storage` 文件夹。已有 `.env` 时脚本会停止，不会覆盖旧密钥。**不要把 `.env` 上传 GitHub、发到聊天或复制别人的 `.env`。**

- 仅本机访问：使用默认命令，地址为 `http://localhost:8000`。
- 同一内网的手机也要访问：先用 `ipconfig` 找到电脑的 IPv4 地址，再执行例如 `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\setup-local.ps1 -HostName 192.168.1.20`。IP 仅为示例，必须替换成实际地址，并尽量设置固定内网 IP。
- 8000 端口已被占用：初始化时增加 `-Port 8001`，以后访问地址和防火墙端口也用 8001。

如果脚本因网络原因下载模板失败，确认能够打开官方模板链接后重试。请勿手写或复用旧安装的 `APP_KEY`、`DB_PASSWORD`。

## 4. 启动和首次登录

仍在 `deployment` 文件夹，执行：

```powershell
docker compose config --quiet
docker compose pull
docker compose up -d
docker compose ps -a
```

首次拉取镜像需要几分钟。`ps -a` 应看到 `app` 和 `db` 运行；排查时运行 `docker compose logs --tail=100 app` 或 `docker compose logs --tail=100 db`。打开第 3 步设置的地址。首次进入会显示预检和初始化页面，按页面提示建表并创建**自己的管理员账号和强密码**；本仓库不提供预设账号。[官方首次设置说明](https://snipe-it.readme.io/docs/pre-flight-setup)。

登录后进入 **管理员设置 → 品牌设置**：

1. 将系统名称设为“月月盘”，保存。
2. 用文本编辑器打开 `deployment\snipeit-ui.css`，全选复制内容，粘贴到“自定义 CSS”文本框，保存。不要添加 `<style>` 标签。[品牌与自定义 CSS 说明](https://snipe-it.readme.io/docs/branding)。
3. 在同一品牌设置页上传 `deployment\yueyue-favicon.ico` 作为浏览器图标。

首页浏览器标签标题的修改已由 Compose 自动挂载 `dashboard.blade.php`。升级程序时要先比较此文件与新版官方首页模板。

## 5. 开始录入和日常使用

建议先用 **一件测试资产和一位测试使用人**熟悉流程，再批量导入。菜单翻译可能随版本略有差异。[官方入门流程](https://snipe-it.readme.io/docs/getting-started)。

1. **建基础资料：**在管理员设置中先建资产分类（例如 IT 设备、行政家具、办公用品），再建资产型号、状态标签、部门和办公地点。分类用于整理台账；不要仅靠分类当作严格的数据权限隔离。
2. **新增资产：**进入“资产 → 列出全部 → 新建”，填写唯一资产编号、资产名称、型号、状态、购买日期和购买价格，保存。照片可在资产详情中上传。型号不存在时，先去“管理员设置 → 资产型号”新建并关联分类。
3. **建使用人：**进入“组织成员 / 用户 → 列出全部 → 新建”，填写姓名和唯一用户名。仅作为领用人、不需要登录系统的员工，无需开启登录权限。
4. **领用与归还：**打开资产详情，点“领用 / Checkout”，选择使用人；归还时点“归还 / Checkin”。操作会留在资产历史记录中。
5. **月度实物盘点：**在资产列表或盘点入口按资产编号逐件核对，使用“批量扫码盘点 / Bulk Audit”记录结果；对未找到、位置不符和损坏资产记录异常，再导出结果核对。盘点人和复核人是同一人时，也要在核对后再完成记录。[官方资产操作概览](https://snipe-it.readme.io/docs/overview)。
6. **打印与扫码：**资产记录保存后生成标签并打印；手机与电脑处于可互通的同一内网时可打开系统。普通 HTTP 内网地址的浏览器相机权限可能受限，稳定使用手机实时扫码需配置可信 HTTPS。
7. **从 Excel 导入：**先在“管理员设置 → 备份”做一次备份，再将 Excel 另存为 CSV。在系统“导入”页上传 CSV、选择资产/用户类型、逐列映射并检查预览，确认无误后导入。资产编号应唯一；购买价格只填数字，日期用 `YYYY-MM-DD`。先用少量记录试导，再处理全量表。[官方导入说明](https://snipe-it.readme.io/docs/importing)、[资产字段说明](https://snipe-it.readme.io/docs/importing-assets)。

## 6. 日常管理、备份与恢复

在 `deployment` 文件夹运行：

| 要做的事 | 命令或位置 |
| --- | --- |
| 查看运行状态 | `docker compose ps -a` |
| 查看应用最近日志 | `docker compose logs --tail=100 app` |
| 停止系统 | `docker compose stop` |
| 再次启动 | `docker compose up -d` |
| 修改 `.env` 后生效 | `docker compose up -d`，让 Compose 重建容器；仅 `restart` 不会读取新环境变量 |
| 手动备份 | 系统内“管理员设置 → 备份”，生成并下载备份 ZIP |

官方备份 ZIP 包含数据库及上传的图片、附件。将备份 ZIP 和本机 `.env` **分别**保存到受控的备份位置；GitHub 仓库不保存它们。恢复旧系统时，先在新系统准备对应版本和配置，再使用系统内的备份恢复功能；恢复会使用户退出，且不会替换 `.env`。[官方备份与恢复说明](https://snipe-it.readme.io/docs/backups)。

**不要运行 `docker compose down -v`**：`-v` 会删除数据库卷和其中的数据。普通 `docker compose down` 不会删除卷，但会停止并移除容器。[官方 Docker 维护说明](https://snipe-it.readme.io/docs/docker)。

## 7. 常见问题

- **Docker 命令连接失败：**先启动 Docker Desktop，确认使用 Linux containers；仍失败就检查 WSL 版本、虚拟化和 Docker Engine 状态。
- **8000 端口冲突：**在初始化时改 `-Port`；若已生成 `.env`，同时修改其中 `APP_PORT` 和 `APP_URL`，然后运行 `docker compose up -d`。
- **换电脑后资产为空：**本仓库只有代码，需用原电脑的系统备份 ZIP 恢复业务数据。
- **手机打不开：**检查 `.env` 的 `APP_URL` 是否使用电脑实际内网 IP、手机是否在可互通网络、电脑是否开机、Windows 防火墙是否允许所用端口。更新 `.env` 后重新运行 `docker compose up -d`。
- **界面样式没有变化：**CSS 需要在后台“品牌设置 → 自定义 CSS”更新并保存；只修改本地 CSS 文件不会自动更改正在运行系统中的设置。
- **版本升级：**先备份数据，固定镜像版本，阅读上游更新说明；升级后比较 `dashboard.blade.php` 与官方新模板，确认兼容再继续挂载。不要随意改为 `latest`。

## 来源与许可证

应用基于 [Snipe-IT v8.8.6](https://github.com/grokability/snipe-it/tree/v8.8.6)；`deployment/dashboard.blade.php` 基于上游视图修改。上游项目由 Grokability, Inc. 维护，适用 [AGPL-3.0 许可证](LICENSE)。对外提供服务或分发修改版本前，请核对上游许可证要求。
