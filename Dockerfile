# syntax=docker/dockerfile:1

# Upstream currently documents this CUDA image for SGLang-Omni.
#
# It contains the expensive/prebuilt CUDA, SGLang, UCX, FlashInfer, etc.
# environment, but upstream intentionally does NOT bake the sglang-omni
# Python package itself permanently into the image.
#
# Override this build arg with a digest-pinned image when desired.
ARG SGLANG_OMNI_BASE_IMAGE=hongccc/sglang-omni:dev

FROM ${SGLANG_OMNI_BASE_IMAGE}


# Current stable SGLang-Omni release documented upstream.
ARG SGLANG_OMNI_VERSION=0.1.3


# Install SGLang-Omni at IMAGE BUILD TIME.
#
# The upstream base image already contains uv and the heavyweight runtime
# dependencies. Upstream itself documents installing the release into this
# environment after pulling the Docker image.
#
# Installing here means the running container does NOT need to:
#
#   git clone sglang-omni
#   git pull main
#   pip install -e ...
#
RUN uv pip install \
      --system \
      --break-system-packages \
      --prerelease=allow \
      "sglang-omni==${SGLANG_OMNI_VERSION}" \
    && command -v sgl-omni \
    && python3 -c \
      'import sglang_omni; print("sglang-omni:", sglang_omni.__version__)'


# The inherited upstream entrypoint explicitly checks this.
#
# With 0, it skips its normal runtime GitHub clone/pull/install behavior
# and proceeds directly to NVIDIA's normal container entrypoint.
ENV SGLANG_OMNI_AUTO_CLONE=0
