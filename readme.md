# AI for CFD · PhysicsNeMo 实战

面向 CFD 工程实践的中文 Notebook 课程。以圆柱尾流和稳态方腔流为例，从 Warp 数值求解出发，完成代理模型训练、基准评测、不确定性量化、主动学习和推理部署。

[课程导航](00_course_start.ipynb) · [课程简介](COURSE_BRIEF.md) · [教学大纲](AI_for_CFD_course_extend.md)

[快速开始](#快速开始) · [镜像选择](#镜像选择) · [访问 JupyterLab](#访问-jupyterlab) · [数据与实验产物](#数据与实验产物) · [维护与排障](#维护与排障)

## 快速开始

在带 **NVIDIA GPU 的 Linux 主机**上运行。需要兼容 PhysicsNeMo 26.11 的 NVIDIA 驱动、NVIDIA Container Toolkit、Docker Engine 和 **Docker Compose 2.30+**。使用有 Docker 权限的普通用户。 [NVIDIA Container Toolkit 安装指南](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html)

在 GPU 主机上检查环境，并获取课程源码。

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

克隆私有仓库需要有访问权限的 GitHub 账号。已有课程文件时，直接进入课程目录，例如 `cd ~/workspace/cfdCourse/courseExtend`。后续 GPU 主机命令均从该目录运行。

## 镜像选择

以 `docker version` 输出的 **Docker 服务端平台**为准。选定一条路径准备镜像。

| GPU 主机 | Docker 平台 | 起步方式 |
|---|---|---|
| x86_64 | `linux/amd64` | [从 NGC 基础镜像构建](#从源码构建镜像) |
| ARM64（如 DGX Spark） | `linux/arm64` | [拉取已发布的课程镜像](#拉取课程镜像) |
| 离线主机 | `linux/amd64` 或 `linux/arm64` | [加载授课方提供的同架构镜像包](#加载离线镜像包) |

> [!IMPORTANT]
> Docker Hub 目前提供 ARM64 课程成品。x86_64 主机可从支持 AMD64 的 PhysicsNeMo 26.11 基础镜像构建，或使用授课方提供的 AMD64 成品。 [Docker Hub 课程镜像](https://hub.docker.com/r/jkres/ai-for-cfd-course/tags) · [NVIDIA NGC 基础镜像](https://catalog.ngc.nvidia.com/orgs/nvidia/physicsnemo/containers/physicsnemo/26.11)

### 从源码构建镜像

在目标架构的联网 GPU 主机上执行。基础镜像的摘要同时包含 AMD64 和 ARM64 两个平台。Dockerfile 安装课程依赖并固定 PhysicsNeMo-CFD 的版本。基础镜像下载约 15 GB，此外需预留镜像解包、构建缓存和数据空间。

```bash
COURSE_PLATFORM="$(docker version --format '{{.Server.Os}}/{{.Server.Arch}}')"
export PHYSICSNEMO_IMAGE='nvcr.io/nvidia/physicsnemo/physicsnemo@sha256:14cd835f78ab04918182898422acde73ec08ab50c958596aa206fac849872712'
export COURSE_UID="$(id -u)" COURSE_GID="$(id -g)"

docker pull --platform "$COURSE_PLATFORM" "$PHYSICSNEMO_IMAGE" &&
  docker compose build course
```

确认下面的输出与主机平台一致。x86_64 主机应显示 `linux/amd64`。随后进入 [JupyterLab 启动步骤](#访问-jupyterlab)。

```bash
docker image inspect ai-for-cfd-course:26.11-r1 --format '{{.Os}}/{{.Architecture}}'
```

### 拉取课程镜像

在 ARM64 主机执行。通过摘要固定公开镜像，再为 Compose 添加课程本地标签。

```bash
COURSE_REF='docker.io/jkres/ai-for-cfd-course@sha256:eceb1a4b6560447e3be7fc9ee6aa8d060d2788516237cb58cf4ae397b189e7e3'
docker pull --platform linux/arm64 "$COURSE_REF" &&
  docker image tag "$COURSE_REF" ai-for-cfd-course:26.11-r1
```

如果授课方给出了 AMD64 课程成品，在 x86_64 主机执行下面的命令并输入所提供的完整镜像引用。拉取后进入 [JupyterLab 启动步骤](#访问-jupyterlab)。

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

脚本校验平台和文件，加载镜像、执行 GPU 自检并启动服务。远程连接时，在自己的电脑上先运行脚本打印的 SSH 转发命令，再打开带 token 的链接，即可[运行第 00 讲](#运行第-00-讲)。

## 访问 JupyterLab

### 在 GPU 主机上启动

完成联网拉取或构建后，在 GPU 主机运行容器自检。自检通过后启动服务。

```bash
export COURSE_UID="$(id -u)" COURSE_GID="$(id -g)"
mkdir -p data checkpoints outputs

docker compose run --rm --no-deps --pull never -T course python -s /opt/cfd-course/course_env_check.py &&
  docker compose up -d --no-build --pull never course
```

获取当前会话的 token。如果列表为空，等服务就绪后重试。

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

打开 [00｜课程环境与导航](00_course_start.ipynb)，选择 **AI for CFD (Python 3)** 内核，执行 **Run → Run All Cells**。确认基础依赖、PyTorch CPU/CUDA、Warp CUDA、PhysicsNeMo 模型与评测 API 均通过检查。再进入 [01｜圆柱尾流诊断](01_cylinder_wake.ipynb)。

## 数据与实验产物

| 路径 | 内容 |
|---|---|
| `data/` | 第 01 讲首次运行时缓存 CylinderFlow 样本。离线时，将授课方提供的 `lesson01_train000.npz` 放入 `data/cylinder_flow/`。 |
| `checkpoints/` | 授课方发放的权重。各讲自行训练的 checkpoint 写入对应的实验输出目录。 |
| `outputs/<Notebook 文件名去掉 .ipynb>/` | 各讲生成的图、数据包、指标、权重与报告。 |

课程目录挂载到容器的 `/work`。GitHub 仓库提供 Notebook、文档和环境配置，数据、发放权重及镜像归档由授课方另行提供，也可按课程步骤准备。

第 04 讲的默认预览用于检查数据布局。训练或评测前，按照附录生成所需数据包。 [第 04 讲｜尾流训练数据构建](04_cfd_data_preparation.ipynb)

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

使用 `docker compose down` 停止课程服务，挂载目录中的文件会保留。维护者可在目标架构的联网 GPU 主机运行 `bash package_course_image.sh`，构建、自检并导出镜像归档、校验和及清单。按 AMD64 和 ARM64 分目录发放。 [NVIDIA 容器许可](https://developer.download.nvidia.com/licenses/NVIDIA_Deep_Learning_Container_License.pdf)
