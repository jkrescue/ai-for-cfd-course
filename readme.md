# AI for CFD｜PhysicsNeMo 实战

[课程简介](COURSE_BRIEF.md) · [课程讲义](AI_for_CFD_course_extend.md) · [Notebook 导航](00_course_start.ipynb)

## 1. 准备主机和课程文件

在带 NVIDIA GPU 的 **Linux 主机**上运行，准备兼容 PhysicsNeMo 26.11 的 NVIDIA 驱动、NVIDIA Container Toolkit、Docker Engine 和 **Docker Compose 2.30+**。以下命令以能运行 Docker 的普通用户执行。 [NVIDIA Container Toolkit 安装指南](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html)

```bash
nvidia-smi
docker compose version
docker version --format '{{.Server.Os}}/{{.Server.Arch}}'

mkdir -p ~/workspace/cfdCourse
cd ~/workspace/cfdCourse
git clone https://github.com/jkrescue/ai-for-cfd-course.git courseExtend
cd courseExtend
```

仓库访问受限时，先用有权限的 GitHub 账号登录。已取得课程文件的学员可直接进入课程目录，例如 `cd ~/workspace/cfdCourse/courseExtend`。后续命令均在该目录执行。

## 2. 按主机架构准备镜像

| Docker 主机平台 | 可用方式 |
|---|---|
| `linux/arm64`（如 DGX Spark） | 从 Docker Hub 拉取课程成品、自行构建，或加载同架构离线包。 |
| `linux/amd64`（x86_64） | 从 NVIDIA NGC 拉取 AMD64 基础镜像，在 x86_64 主机自行构建。授课方若提供 AMD64 成品地址，也可直接拉取。 |

Docker Hub 当前公开的课程成品为 **ARM64**。NGC 的 PhysicsNeMo 26.11 基础镜像提供 ARM64 和 AMD64 两种平台。AMD64 用户应构建或加载 AMD64 课程镜像，并在目标 GPU 主机执行自检。 [Docker Hub 课程镜像](https://hub.docker.com/r/jkres/ai-for-cfd-course/tags) · [NGC 基础镜像](https://catalog.ngc.nvidia.com/orgs/nvidia/physicsnemo/containers/physicsnemo/26.11)

### A. 拉取课程成品

ARM64 主机可直接拉取已发布的版本。摘要固定镜像内容，本地标签供 Compose 使用。

```bash
COURSE_REF='docker.io/jkres/ai-for-cfd-course@sha256:eceb1a4b6560447e3be7fc9ee6aa8d060d2788516237cb58cf4ae397b189e7e3'
docker pull --platform linux/arm64 "$COURSE_REF"
docker image tag "$COURSE_REF" ai-for-cfd-course:26.11-r1
```

若授课方提供 **AMD64 课程成品**的完整镜像地址，可在 AMD64 主机执行以下命令，然后进入第 3 步。

```bash
read -r -p '请输入授课方提供的 AMD64 课程镜像地址: ' COURSE_REF
docker pull --platform linux/amd64 "$COURSE_REF"
docker image tag "$COURSE_REF" ai-for-cfd-course:26.11-r1
```

### B. 在 x86_64 或 ARM64 主机自行构建

在准备运行课程的主机上拉取 NGC 基础镜像并执行构建。下面的基础镜像摘要包含两个平台，Docker 根据当前服务端架构选择对应镜像。Dockerfile 会安装课程依赖，并固定 PhysicsNeMo-CFD 版本。基础镜像约 15 GB，请为镜像解包、构建缓存和课程数据预留空间。

```bash
COURSE_PLATFORM="$(docker version --format '{{.Server.Os}}/{{.Server.Arch}}')"
export PHYSICSNEMO_IMAGE='nvcr.io/nvidia/physicsnemo/physicsnemo@sha256:14cd835f78ab04918182898422acde73ec08ab50c958596aa206fac849872712'
export COURSE_UID="$(id -u)" COURSE_GID="$(id -g)"
docker pull --platform "$COURSE_PLATFORM" "$PHYSICSNEMO_IMAGE"
docker compose build course
```

在 x86_64 主机上，`COURSE_PLATFORM` 应为 `linux/amd64`。确认本地课程镜像的平台与主机匹配，再进入第 3 步。

```bash
docker image inspect ai-for-cfd-course:26.11-r1 --format '{{.Os}}/{{.Architecture}}'
```

### C. 加载离线镜像包

从授课方取得同架构的三份文件，将它们与 `compose.yaml` 放在同一目录。

- `ai-for-cfd-course-26.11-r1.tar.gz`
- `ai-for-cfd-course-26.11-r1.tar.gz.sha256`
- `ai-for-cfd-course-26.11-r1.tar.gz.manifest.txt`

```bash
bash load_course_image.sh
```

脚本会校验架构和文件、加载镜像、执行 GPU 自检并启动 JupyterLab。远程连接时，先在自己电脑的新终端执行脚本打印的 SSH 转发命令，再点击带 token 的链接。脚本已完成第 3 步的启动操作。

## 3. 自检、启动并打开 JupyterLab

通过 **A 或 B** 准备镜像后，在课程目录执行以下命令。自检通过后再启动。

```bash
export COURSE_UID="$(id -u)" COURSE_GID="$(id -g)"
mkdir -p data checkpoints outputs
docker compose run --rm --no-deps --pull never -T course python -s /opt/cfd-course/course_env_check.py
docker compose up -d --no-build --pull never course
docker compose exec -T course jupyter server list
```

如果列表为空，等 JupyterLab 就绪后再次执行最后一条命令。使用输出链接中的 token。

- **浏览器在 GPU 主机上**。访问 `http://127.0.0.1:8888/lab?token=你的token`。
- **浏览器在自己的电脑上**。在电脑的新终端执行下面的转发命令，保持终端打开，然后访问 `http://127.0.0.1:18888/lab?token=你的token`。把 `user@gpu-host` 换成平时登录 GPU 主机的 SSH 地址。

```bash
ssh -o ExitOnForwardFailure=yes -N -L 18888:127.0.0.1:8888 user@gpu-host
```

8888 被占用时，在启动前设置 `export COURSE_PORT=8890`，并把访问或转发命令中的**主机端口** 8888 改为 8890。只关闭浏览器后，可通过 `docker compose exec -T course jupyter server list` 获取现有会话链接。

## 4. 开始课程

打开 [00｜课程环境与导航](00_course_start.ipynb)，选择 **AI for CFD (Python 3)** 内核，执行 **Run → Run All Cells**。检查表应显示基础依赖、PyTorch CPU/CUDA、Warp CUDA、PhysicsNeMo 模型入口和官方评测入口全部通过。再进入 [01｜圆柱尾流诊断](01_cylinder_wake.ipynb)。

- 首次运行第 01 讲会从官方 CylinderFlow 来源准备样本。离线时，将授课方提供的 `lesson01_train000.npz` 放到 `data/cylinder_flow/`。
- 第 04 讲的默认预览用于检查数据布局。按[第 04 讲附录](04_cfd_data_preparation.ipynb)准备训练包，05–06 使用 `subset`，07–08 和 10–13 使用 `extended_native`，09 使用 `extended`。
- Notebook 和课程数据通过宿主机目录挂载到 `/work`。各讲生成的图、指标和 checkpoint 写入 `outputs/<Notebook 文件名去掉 .ipynb>/`。可自行添加数据，也可使用授课方提供的数据包或权重。

## 会话管理与离线分发

```bash
docker compose ps course
docker compose logs --tail=40 course
docker compose down
```

停止服务后课程目录中的文件会保留。维护者可在目标架构的联网 GPU 主机运行 `bash package_course_image.sh`，由脚本构建、自检并导出离线镜像、校验和及清单。按 AMD64 和 ARM64 分目录发放。 [NVIDIA 容器许可](https://developer.download.nvidia.com/licenses/NVIDIA_Deep_Learning_Container_License.pdf)
