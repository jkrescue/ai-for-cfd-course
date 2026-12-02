ARG PHYSICSNEMO_IMAGE=nvcr.io/nvidia/physicsnemo/physicsnemo:26.11
FROM ${PHYSICSNEMO_IMAGE}

ARG PHYSICSNEMO_IMAGE
ARG PHYSICSNEMO_CFD_REF=921f14dc2ac14c04aabffaba3290deb792379dd8
LABEL org.opencontainers.image.title="AI for CFD course" \
      org.opencontainers.image.base.name="${PHYSICSNEMO_IMAGE}" \
      io.course.physicsnemo-cfd.revision="${PHYSICSNEMO_CFD_REF}"

USER root

# Keep the official benchmark sources and Hydra configuration available.
RUN git init /opt/physicsnemo-cfd \
    && git -C /opt/physicsnemo-cfd fetch --depth=1 https://github.com/NVIDIA/physicsnemo-cfd.git "${PHYSICSNEMO_CFD_REF}" \
    && git -C /opt/physicsnemo-cfd checkout --detach FETCH_HEAD

# Keep the CUDA-facing packages supplied by the NVIDIA base image.
RUN mkdir -p /opt/cfd-course \
    && python -m pip list --format=freeze | grep -Ei "^(torch|nvidia-physicsnemo|warp-lang|numpy)==" > /opt/cfd-course/core-constraints.txt \
    && python -m pip install --no-cache-dir -c /opt/cfd-course/core-constraints.txt \
       "sympy>=1.14,<2" "tfrecord==1.14.6" "pandas>=2.2,<4" /opt/physicsnemo-cfd

COPY course_env_check.py /opt/cfd-course/course_env_check.py
# Build without access to the host GPU driver; smoke-test the models after startup.
RUN python -m jupyter lab --version \
    && python -m ipykernel install --prefix=/usr/local --name python3 --display-name "AI for CFD (Python 3)"

# Compose maps the host UID at runtime so the same image works across hosts.
RUN (getent group 1000 >/dev/null || groupadd -g 1000 course-student) \
    && (getent passwd 1000 >/dev/null || useradd -m -u 1000 -g 1000 course-student)

USER 1000:1000
WORKDIR /work
EXPOSE 8888
CMD ["python", "-m", "jupyter", "lab", "--ip=0.0.0.0", "--port=8888", "--no-browser", "--ServerApp.root_dir=/work"]
