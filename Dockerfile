FROM ubuntu:latest

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update  \
    && apt-get -y --no-install-recommends install  \
        # install any other dependencies you might need
        curl git ca-certificates build-essential autoconf libssl-dev libncurses-dev \
        fonts-wqy-microhei  \
        openssh-server ssh vim
    && rm -rf /var/lib/apt/lists/*

SHELL ["/bin/bash", "-o", "pipefail", "-c"]
ENV MISE_DATA_DIR="/mise" \ 
    MISE_CONFIG_DIR="/mise" \ 
    MISE_CACHE_DIR="/mise/cache" \ 
    MISE_INSTALL_PATH="/usr/local/bin/mise" \ 
    PATH="/mise/shims:$PATH"
# ENV MISE_VERSION="..."
RUN mkdir -p $MISE_CONFIG_DIR && mkdir -p /opt/scripts/mise_post

RUN curl https://mise.run | sh

# 注意：这里主要为了交互式 Shell (docker run -it ...) 的体验
# 配置 mise 全局环境变量和 profile
RUN echo 'export MISE_CONFIG_DIR=/mise' > /etc/profile.d/mise.sh && \
    echo 'export MISE_DATA_DIR=/mise' >> /etc/profile.d/mise.sh && \
    echo 'export PATH="/root/.local/bin:$PATH"' >> /etc/profile.d/mise.sh && \
    echo 'export PATH="/root/.local/share/mise/shims:$PATH"' >> /etc/profile.d/mise.sh && \
    echo 'eval "$(mise activate bash)"' >> /etc/profile.d/mise.sh

# 根据 ENV_LANGS 环境变量自动初始化语言环境
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
CMD ["bash"]
