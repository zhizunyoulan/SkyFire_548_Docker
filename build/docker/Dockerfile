ARG UBUNTU_VERSION=24.04 # lts

# This target lays out the general directory skeleton for Skyfire,
# This target isn't intended to be directly used
FROM ubuntu:$UBUNTU_VERSION AS skeleton

# Note: ARG instructions defined after FROM are available in this build stage.
# Placing ARG TZ here (after FROM) ensures it is accessible for configuring the timezone below.
# Etc/UTC
ARG TZ=Asia/Shanghai
ARG DOCKER=1
ARG DEBIAN_FRONTEND=noninteractive

ENV CONF_DIR=/skyfire/dist/etc
ENV DIST_DIR=/skyfire/dist

COPY docker/requirements/* /tmp/

RUN mkdir -pv \
        /skyfire/dist/etc \
        /skyfire/ref/etc  \
        /skyfire/data  \
        /skyfire/logs  \
        /skyfire/build 

# Configure Timezone
RUN apt-get update                                                       \
    && apt-get install -y --no-install-recommends tzdata ca-certificates \
    && ln -snf "/usr/share/zoneinfo/$TZ" /etc/localtime                  \
    && echo "$TZ" > /etc/timezone                                          \
    && dpkg-reconfigure --frontend noninteractive tzdata                 \
    && rm -rf /var/lib/apt/lists/*



# Install base dependencies for skyfire
RUN apt-get update  \
    && apt-get install -y --no-install-recommends   \
          libreadline-dev bzip2                         \
          mysql-client libmysqlclient-dev               \
          # openssl 3.2.2 编译需要
          build-essential checkinstall zlib1g-dev       \ 
          libace-dev                                    \
    && rm -rf /var/lib/apt/lists/*

# 编译 ACE 和 openssl 3.2.2
RUN cd /tmp && \
    tar -xzf ACE-8.0.1.tar.gz &&                          \
    tar -xzf openssl-3.2.2.tar.gz &&                      \
          cd ACE_wrappers &&                              \
          export ACE_ROOT=/tmp/ACE_wrappers      &&       \
          touch ace/config.h && \
          echo '#include "ace/config-linux.h"' > ace/config.h  && \
          touch include/makeinclude/platform_macros.GNU  && \
          echo 'include $(ACE_ROOT)/include/makeinclude/platform_linux.GNU' > include/makeinclude/platform_macros.GNU && \
          echo 'INSTALL_PREFIX = /usr/local' >> include/makeinclude/platform_macros.GNU && \
          export LD_LIBRARY_PATH=$ACE_ROOT/lib:$LD_LIBRARY_PATH && \
          cd ace && \
          make -j$(($(nproc) + 1)) && \
          make install && \
          cd /tmp/openssl-3.2.2 && \
          ./config --prefix=/usr/local/ssl --openssldir=/usr/local/ssl shared zlib && \
          make -j$(($(nproc) + 1)) && \
          make install && \
          echo '/usr/local/ssl/lib' | tee /etc/ld.so.conf.d/openssl-3.2.2.conf && \
          ldconfig && \
          export PATH=/usr/local/ssl/bin:$PATH && \
          export LD_LIBRARY_PATH=/usr/local/ssl/lib:$LD_LIBRARY_PATH && \
          rm -rf /tmp/*

          
WORKDIR /skyfire


# This target builds the docker image
# This target can be useful to inspect the explicit outputs from the build,
FROM skeleton AS build

ARG CSCRIPTS="static"
ARG CMODULES="static"
ARG CSCRIPTS_DEFAULT_LINKAGE="static"
ARG CWITH_WARNINGS="ON"
ARG CMAKE_EXTRA_OPTIONS=""
ARG GIT_DISCOVERY_ACROSS_FILESYSTEM=1

ARG CCACHE_DIR="/ccache"
ARG CCACHE_MAXSIZE="1000MB"
ARG CCACHE_SLOPPINESS="pch_defines,time_macros,include_file_mtime"
ARG CCACHE_COMPRESS=""
ARG CCACHE_COMPRESSLEVEL="9"
ARG CCACHE_COMPILERCHECK="content"
ARG CCACHE_LOGFILE=""

ARG CACHEBUST=1

COPY CMakeLists.txt PreLoad.cmake revision.h.in.cmake  /skyfire/
COPY cmake /skyfire/cmake
COPY contrib /skyfire/contrib
COPY dep /skyfire/dep
COPY src /skyfire/src
COPY sql /skyfire/sql

RUN apt-get update                                       &&     \
    apt-get install -y --no-install-recommends                  \
        g++ make cmake git wget                                 \
        libssl-dev libbz2-dev                                   \
        libmysql++-dev                                  &&      \
    apt-get install -y software-properties-common       &&      \
    add-apt-repository universe                         &&      \
    apt-get update                                      &&      \
    apt-get install -y gcc-14 g++-14                    &&      \
    rm -rf /var/lib/apt/lists/*


WORKDIR /skyfire/build

RUN  rm -rf /skyfire/build/* \
    && cmake ../ \
          -DTOOLS_BUILD=1                   \
          -DSCRIPTS="$CSCRIPTS"                           \
          -DMODULES="$CMODULES"                           \
          -DWITH_WARNINGS="$CWITH_WARNINGS"               \
          -DACE_LIBRARY=/usr/local/lib/libACE.so.8.0.1    \
	     -DACE_INCLUDE_DIR=/usr/local/include            \
       	-DOPENSSL_LIBRARIES=/usr/local/ssl/lib          \
          -DOPENSSL_INCLUDE_DIR=/usr/local/ssl/include    \
          -DCMAKE_CXX_COMPILER="/usr/bin/g++-14"          \
          -DCMAKE_C_COMPILER="/usr/bin/gcc-14"            \
          -DCONF_DIR="$CONF_DIR"                          \
    && make -j$(($(nproc) + 1)) \
    && make install

#############################
# Base runtime for services #
#############################

FROM skeleton AS runtime

ARG USER_ID=1000
ARG GROUP_ID=1000
ARG DOCKER_USER=ubuntu

ENV SKYFIRE_COMPONENT=undefined
ENV DIST_DIR=/skyfire/dist

RUN chown -R "$DOCKER_USER:$DOCKER_USER" /skyfire

COPY --chown=$USER_ID:$GROUP_ID \
     --chmod=755 \
     docker/entrypoint.sh /skyfire/entrypoint.sh


USER $DOCKER_USER

VOLUME /skyfire/logs

WORKDIR /skyfire/logs


ENTRYPOINT ["/usr/bin/env", "bash", "/skyfire/entrypoint.sh"]



###############
# Auth Server #
###############

FROM runtime AS authserver
LABEL description="SkyFire Auth Server"

ENV SKYFIRE_COMPONENT=authserver

COPY --chown=$USER_ID:$GROUP_ID \
     --from=build \
     /skyfire/dist/etc/authserver.conf.dist /skyfire/ref/etc/authserver.conf.dist

COPY --chown=$USER_ID:$GROUP_ID \
     --from=build \
     /usr/local/bin/authserver /skyfire/dist/bin/authserver

COPY --chown=$USER_ID:$GROUP_ID \
     --from=build \
     /skyfire/dist/etc/authserverd.service.dist /etc/systemd/system/authserverd.service

VOLUME $CONF_DIR

CMD ["/skyfire/dist/bin/authserver"]

################
# World Server #
################

FROM runtime AS worldserver

LABEL description="SkyFire World Server"

ENV SKYFIRE_COMPONENT=worldserver


COPY --chown=$USER_ID:$GROUP_ID \
     --from=build \
     /skyfire/dist/etc/worldserver.conf.dist /skyfire/ref/etc/worldserver.conf.dist

COPY --chown=$USER_ID:$GROUP_ID \
     --from=build \
     /usr/local/bin/worldserver /skyfire/dist/bin/worldserver

COPY --chown=$USER_ID:$GROUP_ID \
     --from=build \
     /skyfire/dist/etc/worldserverd.service.dist /etc/systemd/system/worldserverd.service

VOLUME $CONF_DIR

VOLUME /skyfire/data



CMD ["/skyfire/dist/bin/worldserver"]