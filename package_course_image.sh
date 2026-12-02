#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "$0")"
export COURSE_UID="$(id -u)" COURSE_GID="$(id -g)"
if [[ "$COURSE_UID" == 0 ]]; then
    echo "使用拥有课程目录的普通用户运行此脚本。" >&2
    exit 1
fi

base_image="${PHYSICSNEMO_IMAGE:-nvcr.io/nvidia/physicsnemo/physicsnemo:26.11}"
image_tag="ai-for-cfd-course:26.11-r1"
archive="ai-for-cfd-course-26.11-r1.tar.gz"

if [[ -e "$archive" || -e "$archive.sha256" || -e "$archive.manifest.txt" ]]; then
    echo "当前目录已有同版本发布包，请先移走旧文件再重新打包。" >&2
    exit 1
fi

# Build from the exact base image just pulled, then exercise the GPU runtime.
docker pull "$base_image"
export PHYSICSNEMO_IMAGE="$(docker image inspect --format '{{index .RepoDigests 0}}' "$base_image")"
mkdir -p data checkpoints outputs

echo "构建课程镜像（构建阶段无需挂载 GPU）……"
docker compose build course

echo "在运行容器中检查 NVIDIA 驱动和 GPU……"
if ! docker compose run --rm --no-deps --pull never -T course nvidia-smi; then
    echo "课程容器无法访问 NVIDIA GPU。请检查宿主机驱动和 NVIDIA Container Toolkit。" >&2
    exit 1
fi

echo "检查课程模型、PyTorch CUDA、Warp 与官方 Benchmark 入口……"
docker compose run --rm --no-deps --pull never -T course python -s /opt/cfd-course/course_env_check.py
docker compose run --rm --no-deps --pull never -T course \
    python -s /opt/physicsnemo-cfd/workflows/benchmarking/main.py --help > /dev/null

# A failed export must not leave a file that looks like a complete release.
bundle_tmp="$(mktemp -d .course-image.XXXXXXXX)"
trap 'rm -rf -- "$bundle_tmp"' EXIT
docker image save "$image_tag" | gzip -1 > "$bundle_tmp/$archive"
(
    cd -- "$bundle_tmp"
    sha256sum "$archive" > "$archive.sha256"
)
{
    printf 'image=%s\nbase=%s\n' "$image_tag" "$PHYSICSNEMO_IMAGE"
    docker image inspect --format 'image_id={{.Id}}{{println}}platform={{.Os}}/{{.Architecture}}{{println}}physicsnemo_cfd={{index .Config.Labels "io.course.physicsnemo-cfd.revision"}}' "$image_tag"
} > "$bundle_tmp/$archive.manifest.txt"
mv -- "$bundle_tmp/$archive" "$bundle_tmp/$archive.sha256" "$bundle_tmp/$archive.manifest.txt" .
printf '已导出 %s、校验和及镜像清单。\n' "$archive"
