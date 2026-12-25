# AI for CFD · PhysicsNeMo 实战

以圆柱尾流、稳态方腔流和汽车外流为例，学习 Warp 数值求解和 CFD 代理模型的训练、评测、区间校准、主动学习与部署。

[课程导航](00_course_start.ipynb) · [课程简介](COURSE_BRIEF.md) · [教学大纲](AI_for_CFD_course_extend.md) · [课程配图](FIGURES.md)

[快速开始](#快速开始) · [镜像选择](#镜像选择) · [访问 JupyterLab](#访问-jupyterlab) · [数据与实验产物](#数据与实验产物) · [维护与排障](#维护与排障)

[![NVIDIA PhysicsNeMo 26.11](https://img.shields.io/badge/PhysicsNeMo-26.11-335511?style=flat-square&logo=nvidia&logoColor=white)](https://docs.nvidia.com/physicsnemo/26.11/)
[![PyTorch](https://img.shields.io/badge/PyTorch-9C2D19?style=flat-square&logo=pytorch&logoColor=white)](https://pytorch.org/)
[![Docker Compose](https://img.shields.io/badge/Docker%20Compose-115585?style=flat-square&logo=docker&logoColor=white)](https://docs.docker.com/compose/)
[![JupyterLab](https://img.shields.io/badge/JupyterLab-9B4313?style=flat-square&logo=jupyter&logoColor=white)](https://jupyterlab.readthedocs.io/)

## 08B · 三维虚拟风洞｜10 分钟

[下载离线风洞 HTML](https://github.com/jkrescue/ai-for-cfd-course/raw/refs/heads/main/08b_wind_tunnel.html) · [打开 08B Notebook](08b_wind_tunnel.ipynb)

**Mac 或 PC**　保存 HTML 后双击，用浏览器打开即可。GitHub 网页预览只显示静态内容。下载后无需联网、GPU 或 Aero Studio 账号。

**课程内体验**　在 JupyterLab 的 [00 课程导航](00_course_start.ipynb) 选择 08B，选中第一个代码单元，按 Shift + Enter。风洞会显示在单元下方。讲义已内置示例图和说明。

![虚拟风洞中的汽车表面物理场与交互工具](assets/figures/08b/wind-tunnel.png)

1. 选择车型和模型，拖动旋转、滚轮缩放，打开多视图观察车顶和侧面。
2. 切换压力与壁面剪切应力，用 Probe 点击车头和车顶，记录预测值、CFD 参考值与绝对误差。
3. 用 Slice 选择 X、Y 或 Z 轴，移动切面并翻转保留侧。截线取自车身表面，无法读取车外空间的速度场。
4. 打开 Compare，拖动分隔线对照预测和 CFD。切换到误差场，判断差异最大的区域是否与高压区重合。

三辆车使用固定来流下预计算的结果。表面采样值经插值映射到简化网格，适合观察趋势。切换车型不会启动新推理。

### 08A · 从汽车几何到表面压力｜35 分钟

[打开 08A Notebook](08a_drivaerml.ipynb) · [查看样本与推理脚本](assets/drivaerml197/)

在共同留出样本 197 上对照 AB-UPT、GeoTransolver 和 Transolver。保留 `rerun_gpu=False`，用随仓库提供的数组复算误差并绘图。定量评测请使用这里的原始采样值。可选 GPU 推理需另备代码、网格和权重。

数据来自 Neil Ashton 等人的 [DrivAerML](https://huggingface.co/datasets/neashton/drivaerml)。课程对几何和场数据做了抽样、简化及插值，衍生数据沿用 [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/)。模型见 [AB-UPT](https://huggingface.co/mistralai/AB-UPT)、[GeoTransolver](https://huggingface.co/nvidia/geotransolver_drivaerml) 和 [Transolver](https://huggingface.co/nvidia/transolver_drivaerml)。仓库不包含权重，使用时请遵循各模型许可。

## 快速开始

使用带 **NVIDIA GPU 的 Linux 主机**和有 Docker 权限的普通用户。需要兼容 PhysicsNeMo 26.11 的 NVIDIA 驱动、NVIDIA Container Toolkit、Docker Engine 和 **Compose 2.30+**。 [NVIDIA Container Toolkit 安装指南](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html)

在 GPU 主机上检查环境。

```bash
nvidia-smi
docker compose version
docker version --format '{{.Server.Os}}/{{.Server.Arch}}'
```

```bash
mkdir -p ~/workspace/cfdCourse
cd ~/workspace/cfdCourse
git clone https://github.com/jkrescue/ai-for-cfd-course.git courseExtend
cd courseExtend
```

克隆需要私有仓库访问权限。下载时保留完整目录，以便 Notebook 读取 `assets/figures/` 中的配图。已有文件可直接进入课程目录，例如 `cd ~/workspace/cfdCourse/courseExtend`。

## 镜像选择

按 `docker version` 返回的服务端平台选择镜像。

| GPU 主机 | Docker 平台 | 起步方式 |
|---|---|---|
| x86_64 | `linux/amd64` | [从 NGC 基础镜像构建](#从源码构建镜像) |
| ARM64（如 DGX Spark） | `linux/arm64` | [拉取已发布的课程镜像](#拉取课程镜像) |
| 离线主机 | `linux/amd64` 或 `linux/arm64` | [加载授课方提供的同架构镜像包](#加载离线镜像包) |

> [!IMPORTANT]
> Docker Hub 目前只提供 ARM64 课程镜像。NGC 基础镜像同时支持 AMD64 和 ARM64。 [Docker Hub 课程镜像](https://hub.docker.com/r/jkres/ai-for-cfd-course/tags) · [NVIDIA NGC 基础镜像](https://catalog.ngc.nvidia.com/orgs/nvidia/physicsnemo/containers/physicsnemo/26.11)

### 从源码构建镜像

在目标 GPU 主机的课程目录执行。下列摘要固定 NGC 基础镜像，Dockerfile 固定 PhysicsNeMo-CFD 版本。基础镜像约 15 GB，另需解包、缓存和数据空间。

```bash
COURSE_PLATFORM="$(docker version --format '{{.Server.Os}}/{{.Server.Arch}}')"
export PHYSICSNEMO_IMAGE='nvcr.io/nvidia/physicsnemo/physicsnemo@sha256:14cd835f78ab04918182898422acde73ec08ab50c958596aa206fac849872712'
export COURSE_UID="$(id -u)" COURSE_GID="$(id -g)"

docker pull --platform "$COURSE_PLATFORM" "$PHYSICSNEMO_IMAGE" &&
  docker compose build course
```

核对输出与主机架构一致，x86_64 应显示 `linux/amd64`。

```bash
docker image inspect ai-for-cfd-course:26.11-r1 --format '{{.Os}}/{{.Architecture}}'
```

### 拉取课程镜像

ARM64 主机按摘要拉取，再添加 Compose 使用的本地标签。

```bash
COURSE_REF='docker.io/jkres/ai-for-cfd-course@sha256:eceb1a4b6560447e3be7fc9ee6aa8d060d2788516237cb58cf4ae397b189e7e3'
docker pull --platform linux/arm64 "$COURSE_REF" &&
  docker image tag "$COURSE_REF" ai-for-cfd-course:26.11-r1
```

如果授课方提供 AMD64 成品，在 x86_64 主机输入对应镜像地址。

```bash
read -r -p '输入 AMD64 课程镜像地址: ' COURSE_REF
docker pull --platform linux/amd64 "$COURSE_REF" &&
  docker image tag "$COURSE_REF" ai-for-cfd-course:26.11-r1
```

### 加载离线镜像包

将授课方提供的同架构文件放在 `compose.yaml` 旁。

| 文件 | 用途 |
|---|---|
| `ai-for-cfd-course-26.11-r1.tar.gz` | 课程镜像归档 |
| `ai-for-cfd-course-26.11-r1.tar.gz.sha256` | 文件完整性校验 |
| `ai-for-cfd-course-26.11-r1.tar.gz.manifest.txt` | 镜像 ID 与平台信息 |

```bash
bash load_course_image.sh
```

脚本负责校验、加载、自检和启动。远程用户在本机执行脚本打印的 SSH 命令，再打开带 token 的链接，[运行第 00 讲](#运行第-00-讲)。

## 访问 JupyterLab

### 在 GPU 主机上启动

拉取或构建镜像后，在课程目录执行自检和启动命令。

```bash
export COURSE_UID="$(id -u)" COURSE_GID="$(id -g)"
mkdir -p data checkpoints outputs

docker compose run --rm --no-deps --pull never -T course python -s /opt/cfd-course/course_env_check.py &&
  docker compose up -d --no-build --pull never course
```

获取会话 token。列表为空时稍后重试。

```bash
docker compose exec -T course jupyter server list
```

### 在浏览器中连接

- **浏览器在 GPU 主机上**。打开 `http://127.0.0.1:8888/lab?token=TOKEN`，将 `TOKEN` 替换为上一步的值。
- **浏览器在自己的电脑上**。在本机新终端运行下面的命令，将 `user@gpu-host` 替换为实际 SSH 地址。保持终端打开，然后访问 `http://127.0.0.1:18888/lab?token=TOKEN`。

```bash
ssh -o ExitOnForwardFailure=yes -N -L 18888:127.0.0.1:8888 user@gpu-host
```

### 运行第 00 讲

打开 [00｜课程环境与导航](00_course_start.ipynb)，选择 **AI for CFD (Python 3)** 内核并执行 **Run → Run All Cells**。各项检查通过后进入 [01｜圆柱尾流诊断](01_cylinder_wake.ipynb)。

## 数据与实验产物

| 路径 | 内容 |
|---|---|
| `data/` | 第 01 讲首次运行时缓存 CylinderFlow 样本。离线时，将授课方提供的 `lesson01_train000.npz` 放入 `data/cylinder_flow/`。 |
| `checkpoints/` | 授课方发放的权重。各讲自行训练的 checkpoint 写入对应的实验输出目录。 |
| `outputs/<Notebook 文件名去掉 .ipynb>/` | 各讲生成的图、数据包、指标、权重与报告。 |

课程目录挂载到容器的 `/work`。数据、权重和镜像归档可按课程步骤生成或向授课方获取。

第 04 讲默认生成预览。请按附录准备训练和评测所需的数据包。 [第 04 讲｜尾流训练数据构建](04_cfd_data_preparation.ipynb)

| 数据包 | 使用讲次 |
|---|---|
| `subset` | 第 05–06 讲 |
| `extended_native` | 第 07–08、10–13 讲 |
| `extended` | 第 09 讲 |

## 维护与排障

在新终端中先设置 `COURSE_UID` 和 `COURSE_GID`，再运行 Compose 命令。

```bash
export COURSE_UID="$(id -u)" COURSE_GID="$(id -g)"
docker compose ps course
docker compose logs --tail=40 course
```

| 情况 | 处理方式 |
|---|---|
| 关闭网页后找不到链接 | 运行 `docker compose exec -T course jupyter server list` 取回当前 token。远程访问时，确认 SSH 转发仍在运行。 |
| 主机的 8888 端口已占用 | 启动前设置 `export COURSE_PORT=8890`。本机直连使用 8890。远程转发将目标写为 `127.0.0.1:8890`，本地浏览器仍可使用 18888。 |
| CUDA 或模型导入检查失败 | 核对课程内核、镜像平台和 NVIDIA Container Toolkit，再运行容器自检。 |

用 `docker compose down` 停止服务。维护者可在目标架构的联网主机运行 `bash package_course_image.sh` 构建、自检并导出三份离线文件。请按 AMD64 和 ARM64 分目录发放。 [NVIDIA 容器许可](https://developer.download.nvidia.com/licenses/NVIDIA_Deep_Learning_Container_License.pdf)
