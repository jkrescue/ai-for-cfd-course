#!/usr/bin/env bash
set -euo pipefail

script_path=${BASH_SOURCE[0]}
if [[ "$script_path" == */* ]]; then
    cd -- "${script_path%/*}"
fi

fail() {
    printf '%s\n' "$1" >&2
    exit 1
}

archive=ai-for-cfd-course-26.11-r1.tar.gz
image_tag=ai-for-cfd-course:26.11-r1
manifest="$archive.manifest.txt"

COURSE_UID=$(id -u)
COURSE_GID=$(id -g)
export COURSE_UID COURSE_GID
[[ "$COURSE_UID" != 0 ]] || fail '请用普通用户运行此脚本。'

expected_platform=$(sed -n 's/^platform=//p' "$manifest")
expected_id=$(sed -n 's/^image_id=//p' "$manifest")
[[ "$expected_id" =~ ^sha256:[0-9a-f]{64}$ ]] || fail '镜像清单缺少有效的镜像 ID。'
target_platform=$(docker version --format '{{.Server.Os}}/{{.Server.Arch}}')
[[ "$target_platform" == "$expected_platform" ]] || fail "镜像平台为 $expected_platform，目标 Docker 为 $target_platform。"
sha256sum -c "$archive.sha256"

if ! loaded_id=$(docker image inspect --format '{{.Id}}' "$image_tag" 2>/dev/null); then
    docker image load --input "$archive"
    loaded_id=$(docker image inspect --format '{{.Id}}' "$image_tag")
fi
[[ "$loaded_id" == "$expected_id" ]] || fail "镜像 $image_tag 的 ID 与清单不一致。若本机已有同名镜像，请先换标签。"

mkdir -p data checkpoints outputs
docker compose run --rm --no-deps --pull never course python -s /opt/cfd-course/course_env_check.py
docker compose up -d --no-build --pull never course

# Read the running server's token without relying on startup log formatting.
token_probe='
from urllib.parse import quote
from jupyter_server.serverapp import list_running_servers

for server in list_running_servers():
    if server.get("port") == 8888 and server.get("token"):
        print(quote(server["token"], safe=""))
        break
'

echo '正在等待 JupyterLab 就绪……'
token=
for ((attempt = 0; attempt < 30; attempt++)); do
    if token=$(docker compose exec -T course python -s -c "$token_probe" 2>/dev/null) && [[ -n "$token" ]]; then
        break
    fi
    token=
    sleep 1
done
[[ -n "$token" ]] || fail '未取得 JupyterLab 登录链接。请在 GPU 主机运行 docker compose logs --tail=40 course 查看启动状态。'

host_port=${COURSE_PORT:-8888}
read -r _ _ ssh_host ssh_port <<< "${SSH_CONNECTION:-}"
ssh_host=${COURSE_SSH_HOST:-$ssh_host}
browser_port=$host_port
if [[ -n "$ssh_host" ]]; then
    browser_port=${COURSE_LOCAL_PORT:-18888}
    ssh_user=$(id -un)
    printf '\n在你电脑的新终端运行以下命令，保持该终端打开：\n'
    printf 'ssh -o ExitOnForwardFailure=yes -N -p %q -L %q %q\n' \
        "${ssh_port:-22}" "127.0.0.1:$browser_port:127.0.0.1:$host_port" "$ssh_user@$ssh_host"
fi
printf '\n点击链接打开第 00 讲：\nhttp://127.0.0.1:%s/lab/tree/00_course_start.ipynb?token=%s\n' \
    "$browser_port" "$token"
