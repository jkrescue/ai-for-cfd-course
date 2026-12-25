# AI for CFD 课程简介

本课程基于 NVIDIA PhysicsNeMo 与 Warp，面向具备基础流体力学、Python 和 PyTorch 背景的学员。课程以二维圆柱绕流为主线，用稳态顶盖驱动方腔学习 PINN，再回到圆柱尾流，围绕同一预测任务组织数据、训练模型、评测和部署。学员需要回答一个工程问题：给定初始流场和网格，代理模型能在多长的预测时域内使用，哪些结果需要 CFD 复核？

## 基础课程

课程包含 00–13 和选修 02A、08A、08B，共 17 份 Notebook。

| 讲次 | 学员完成的任务 |
|---|---|
| [00｜课程环境与导航](00_course_start.ipynb) | 在 JupyterLab 检查课程内核、PhysicsNeMo 与官方评测入口，并验证 PyTorch 和 Warp 的 GPU 计算。 |
| [01｜圆柱尾流诊断](01_cylinder_wake.ipynb) | 读取一条 CylinderFlow 轨迹，绘制速度场、涡量和探针信号。结合数据时长和尺度判断能否估计涡脱落频率及斯特劳哈尔数。 |
| [02｜Warp · 压力投影与流场推进](02_warp_solver.ipynb) | 校验交错网格散度和压力投影，再用 Warp 官方 Stable Fluids kernel 做二维烟流时间推进，对比启用与跳过投影的结果。 |
| [02A｜Warp Tape · 扩散系数反演](02a_warp_differential.ipynb) | 对一维对流–扩散求解器用 Warp Tape 求导，以有限差分核对梯度，再从探针浓度反演扩散系数。 |
| [03｜PINN · 稳态方腔流求解](03_cavity_pinn.ipynb) | 用 `FullyConnected` 和 `PhysicsInformer` 训练两组边界权重不同的模型，对照方程残差、壁面误差和 Ghia 中心线速度。提供短训、长训、暖启动和续跑入口。本地已有短训曲线与 checkpoint。 |
| [04｜尾流训练数据构建](04_cfd_data_preparation.ipynb) | 把同一轨迹变成规则网格张量和原生网格图，检查掩膜、节点类型和插值误差。默认单轨预览可检查字段与形状，六轨教学子集按完整轨迹划分训练、验证、校准、候选池和测试，再用训练数据计算归一化统计。 |

## 模型训练、评测与部署

主线为 00–13 共 14 讲，每讲约 30–40 分钟，编排预算约 8 小时 20 分钟。02A 与 08A 各另计约 35 分钟，08B 约 10 分钟。课堂完成短实验与结果判读，完整训练和大数据准备安排在课前或课后。

| 讲次 | 教学内容与预期产出 |
|---|---|
| [05｜U-Net · 尾流时序预测](05_wake_convolution.ipynb) · [06｜FNO · 尾流频域建模](06_wake_fourier.ipynb) | 用规则网格上的十帧历史预测下一帧，再滚动评估未来 1、10、20 步。 |
| [07｜MeshGraphNet · 原生网格流场预测](07_wake_mesh_messages.ipynb) · [08｜GeoTransolver · 几何感知流速预测](08_wake_geometry_attention.ipynb) | 直接使用原生节点，用 MeshGraphNet 和 GeoTransolver 分别训练与滚动预测。 |
| [08A｜从汽车几何到表面压力](08a_drivaerml.ipynb) | 用 DrivAerML 共同留出样本对比三套预训练权重，复算压力与剪切应力误差，检查车头局部表现。 |
| [08B｜AI 虚拟风洞](08b_wind_tunnel.ipynb) | 在三维汽车表面旋转、缩放、取点和剖切，切换物理量并对照 CFD。 |
| [09｜PhysicsNeMo-CFD · 基准评测](09_wake_benchmark.ipynb) | 用 PhysicsNeMo-CFD 核对速度 L2，在共同原生采样点上比较模型和持续性基线。 |
| [10｜尾流预测区间校准](10_wake_uncertainty.ipynb) · [11｜主动学习 · CFD 工况选样](11_wake_active_learning.ipynb) | 校准探针预测区间，以相同的增量标注预算比较不确定性和随机选样。 |
| [12｜MeshGraphNet · 命令行推理部署](12_wake_deployment.ipynb) · [13｜结课项目 · 代理模型验收](13_wake_capstone.ipynb) | 导出推理包，在结课留出轨迹上检查误差、覆盖、延迟和 CFD 复核条件。 |

## 环境与交付

课程使用 PhysicsNeMo 26.11 NGC 镜像、Docker Compose 和 JupyterLab。运行主机需要兼容的 NVIDIA GPU 驱动、Docker Engine、NVIDIA Container Toolkit 和 Docker Compose 2.30+。现有 `linux/arm64` 离线归档约 17 GB，可用 `bash load_course_image.sh` 启动。x86-64 GPU 主机可按 README 使用仓库内的 Dockerfile 和 Compose 配置构建对应环境。多人授课时，每位学员使用独立目录或隔离会话。

课程目录已包含 Notebook、启动与构建配置及课程大纲。数据、权重和结果通过挂载目录保存，各讲的运行产物写入 `outputs/<Notebook 文件名>/`。短训权重、官方评测报告、区间校准和命令行推理包随对应实验产物提供。课堂耗时、精度阈值和可用预测时域以目标环境试讲及留出工况验证为准。

[启动和构建说明](readme.md) · [完整课程大纲](AI_for_CFD_course_extend.md)
