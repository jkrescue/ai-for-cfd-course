# 课程配图

[课程首页](readme.md) · [课程导航](00_course_start.ipynb)

按讲次查看 Notebook 正文中的示意图和参考图。运行代码生成的实验图保存在对应 Notebook 的输出单元中。

## 01｜圆柱尾流诊断

[打开 Notebook](01_cylinder_wake.ipynb)

![圆柱绕流、尾流区和固定探针的位置](assets/figures/01/cylinder-wake-and-probes.png)

![等长时间窗下衰减瞬态与持续振荡的概念波形](assets/figures/01/transient-and-sustained-oscillations.png)

## 02｜Warp · 压力投影与流场推进

[打开 Notebook](02_warp_solver.ipynb)

![圆柱通道的边界条件和压力投影流程](assets/figures/02/channel-and-pressure-projection.png)

![交错网格中速度分量的位置和单元散度的手算示例](assets/figures/02/staggered-grid-divergence.png)

![烟源、外力、压力投影与半拉格朗日对流的单步推进示意图](assets/figures/02/stable-fluids-time-step.png)

## 02A｜Warp Tape · 扩散系数反演

[打开 Notebook](02a_warp_differential.ipynb)

![正向推进提取探针预测并计算损失，反向把梯度传回扩散系数](assets/figures/02a/warp-inverse-workflow.png)

## 03｜PINN · 稳态方腔流求解

[打开 Notebook](03_cavity_pinn.ipynb)

![顶盖驱动方腔与 PINN 训练流程示意图](assets/figures/03/cavity-pinn-workflow.png)

![Re=100 顶盖驱动方腔的流线与速度幅值](assets/figures/03/peclet-cavity-streamlines.png)

图中只展示本讲的 $Re=100$ 工况。先找腔内的大回流区，再看底角的弱小涡。第 5 节用同一工况的中心线速度做定量对照。[Peclet Examples，图 1](https://computational-chemical-engineering.github.io/peclet-examples/examples/lid-driven-cavity/index.html#fig-streamlines) [Peclet Examples · MIT](https://github.com/computational-chemical-engineering/peclet-examples/blob/main/LICENSE)

![蓝色圆点用于计算方程残差，橙色方块用于计算壁面速度误差](assets/figures/03/interior-and-wall-sampling.png)

![两组训练使用不同的边界权重，验证使用同一未加权评分](assets/figures/03/boundary-weight-comparison.png)

## 04｜尾流训练数据构建

[打开 Notebook](04_cfd_data_preparation.ipynb)

![圆柱尾流的原生三角网格和规则网格两种表示](assets/figures/04/native-and-regular-mesh.png)

![三角形内新位置的速度是三个顶点速度的加权平均](assets/figures/04/barycentric-interpolation.png)

![先划出不同用途的独立轨迹，再在轨迹内部切窗，归一化仅使用训练组](assets/figures/04/trajectory-splitting.png)

## 05｜U-Net · 尾流时序预测

[打开 Notebook](05_wake_convolution.ipynb)

![U-Net 的降采样、上采样和同分辨率跳跃连接](assets/figures/05/unet-encoder-decoder.png)

*图源与授权 · [Astono 等，MRI 分割研究图 1](https://doi.org/10.3390/app10072601) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) · 缩放*

## 06｜FNO · 尾流频域建模

[打开 Notebook](06_wake_fourier.ipynb)

![FNO 层的谱变换支路和局部线性支路](assets/figures/06/fno-spectral-layer.png)

*图源与授权 · [NeuralOperator 官方 FNO 指南](https://neuraloperator.github.io/dev/theory_guide/fno.html) · [MIT](https://github.com/neuraloperator/neuraloperator/blob/main/LICENSE) · 缩放并转为 PNG*

## 07｜MeshGraphNet · 原生网格流场预测

[打开 Notebook](07_wake_mesh_messages.ipynb)

![NVIDIA 示例在原生三角网格上的水平速度预测和参考解](assets/figures/07/meshgraphnet-cylinder-example.png)

*图源与授权 · [NVIDIA PhysicsNeMo 圆柱涡脱落实例](https://github.com/NVIDIA/physicsnemo/tree/main/examples/cfd/vortex_shedding_mgn) · [Apache 2.0](https://github.com/NVIDIA/physicsnemo/blob/main/LICENSE.txt) · 从原 GIF 取中间一帧*

## 08｜GeoTransolver · 几何感知流速预测

[打开 Notebook](08_wake_geometry_attention.ipynb)

![GeoTransolver 论文的切片、自注意力和几何上下文投影](assets/figures/08/geotransolver-architecture.png)

*图源与授权 · [Adams 等，GeoTransolver 论文图 1](https://arxiv.org/html/2512.20399v3#S3.F1) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) · 缩放并对白底合成*

## 09｜PhysicsNeMo-CFD · 基准评测

[打开 Notebook](09_wake_benchmark.ipynb)

![NACA 0012 在 10 度攻角下的三种 CFD 解和实验压力系数](assets/figures/09/naca0012-comparison.png)

*图源与授权 · [NASA Langley 湍流建模资源，NACA 0012 SST-Vm 对照](https://tmbwg.github.io/turbmodels/naca0012_val_sstv.html) · 转为 PNG*

## 10｜尾流预测区间校准

[打开 Notebook](10_wake_uncertainty.ipynb)

![MAPIE 官方示例中的点预测、预测区间与带噪观测](assets/figures/10/mapie-prediction-interval.png)

*图源与授权 · [MAPIE 官方分割保形预测示例](https://mapie.readthedocs.io/en/v1.1.0/examples_regression/1-quickstart/plot_toy_model.html) · [BSD 3-Clause](https://github.com/scikit-learn-contrib/MAPIE/blob/master/LICENSE)*

## 11｜主动学习 · CFD 工况选样

[打开 Notebook](11_wake_active_learning.ipynb)

![委员会选样官方示例中的回归结果与候选效用](assets/figures/11/committee-empirical-variance.png)

*图源与授权 · [scikit-activeml 官方委员会回归选样示例](https://scikit-activeml.github.io/development/generated/sphinx_gallery_examples/2-pool-regression/plot-QueryByCommittee-Query-by-Committee_%28QBC%29_with_Empirical_Variance.html) · [BSD 3-Clause](https://scikit-activeml.github.io/latest/licenses.html#scikit-activeml) · 截取第 1 次查询后的画面*

## 12｜MeshGraphNet · 命令行推理部署

[打开 Notebook](12_wake_deployment.ipynb)

![Docker 的只读镜像层和容器可写层](assets/figures/12/docker-image-and-container.png)

*图源与授权 · [Docker 官方文档，Storage drivers](https://docs.docker.com/engine/storage/drivers/) · [Apache 2.0](https://github.com/docker/docs/blob/main/LICENSE) · 转为 PNG*

## 13｜结课项目 · 代理模型验收

[打开 Notebook](13_wake_capstone.ipynb)

![Terra 卫星观测到的瓜达卢佩岛下游云涡街](assets/figures/13/nasa-guadalupe-vortex-street.png)

*图源与授权 · [NASA Earth Observatory，Joshua Stevens 使用 Terra MODIS 数据制作](https://www.nasa.gov/image-article/slice-of-glory/) · [NASA 媒体使用说明](https://www.nasa.gov/nasa-brand-center/images-and-media/) · 转为 PNG*

## [08A｜从汽车几何到表面压力](08a_drivaerml.ipynb)

图 1–5 由 assets/drivaerml197 内的 run_197 数组和 Notebook 绘图代码生成。依次为参考场双视图、压力误差、剪切向量误差、加权误差和区域诊断。

## [08B｜AI 虚拟风洞](08b_wind_tunnel.ipynb)

三维视窗、固定探针、表面剖切和四视图均来自课程自带的预计算数据。
