"""Check the AI for CFD course image before starting the first notebook."""

import argparse
from importlib import import_module
from importlib.metadata import version
from pathlib import Path

import warp as wp

COURSE_IMPORTS = (
    ("numpy", None),
    ("matplotlib", None),
    ("pandas", None),
    ("scipy", None),
    ("pyvista", None),
    ("hydra", None),
    ("ipykernel", None),
    ("tfrecord", None),
    ("torch_geometric", None),
    ("physicsnemo.models.mlp", "FullyConnected"),
    ("physicsnemo.sym.eq.phy_informer", "PhysicsInformer"),
    ("physicsnemo.models.pix2pix", "Pix2PixUnet"),
    ("physicsnemo.models.fno", "FNO"),
    ("physicsnemo.models.meshgraphnet", "MeshGraphNet"),
    ("physicsnemo.models.geotransolver", "GeoTransolver"),
    ("physicsnemo.cfd.evaluation", None),
)


def check_imports():
    """Load the same model entry points used by the course."""
    for module_name, symbol in COURSE_IMPORTS:
        module = import_module(module_name)
        if symbol:
            getattr(module, symbol)
    for package in ("torch", "warp-lang", "nvidia-physicsnemo", "nvidia-physicsnemo-cfd"):
        print(f"{package}: {version(package)}")


@wp.kernel
def fill(values: wp.array(dtype=wp.float32)):
    index = wp.tid()
    values[index] = wp.float32(index + 1)


def check_gpu():
    """Exercise PyTorch and an actual Warp kernel on the first visible GPU."""
    import torch

    if not torch.cuda.is_available():
        raise SystemExit("未检测到 CUDA GPU，请检查宿主机驱动和容器 GPU 配置。")

    values = torch.arange(1, 4, device="cuda")
    result = values.square().sum().item()
    if result != 14:
        raise RuntimeError(f"PyTorch CUDA: expected 14, got {result}")
    print(f"PyTorch CUDA: {torch.cuda.get_device_name(0)}, square sum = {result}")

    wp.init()
    output = wp.zeros(4, dtype=wp.float32, device="cuda:0")
    wp.launch(fill, dim=4, inputs=[output], device="cuda:0")
    result = output.numpy().tolist()
    if result != [1.0, 2.0, 3.0, 4.0]:
        raise RuntimeError(f"Warp CUDA: unexpected output {result}")
    print(f"Warp CUDA: {result}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--imports-only", action="store_true", help="Skip GPU and workspace checks.")
    args = parser.parse_args()
    check_imports()
    if not args.imports_only:
        check_gpu()
        work_dir = Path("/work")
        if not (work_dir / "00_course_start.ipynb").is_file():
            raise SystemExit("/work 下找不到 00_course_start.ipynb，请检查课程目录挂载。")
        if not Path("/work/outputs").is_dir():
            raise SystemExit("请先在宿主机创建 outputs 目录。")
        print("课程目录：/work，Notebook 00 已就绪。")


if __name__ == "__main__":
    main()
