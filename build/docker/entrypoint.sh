#!/usr/bin/env bash
set -euo pipefail

DIST_DIR="${DIST_DIR:-/skyfire/dist}"
CONF_DIR="${CONF_DIR:-/skyfire/dist/etc}"
LOGS_DIR="${LOGS_DIR:-/skyfire/logs}"

# Set default values for database environment variables
SF_DB_HOST="${SF_DB_HOST:-}"
SF_DB_PORT="${SF_DB_PORT:-}"
SF_DB_USER="${SF_DB_USER:-}"
SF_DB_PASSWORD="${SF_DB_PASSWORD:-}"
SF_DB_AUTH="${SF_DB_AUTH:-}"
SF_DB_CHARS="${SF_DB_CHARS:-}"
SF_DB_WORLD="${SF_DB_WORLD:-}"

if ! touch "$CONF_DIR/.write-test" || ! touch "$LOGS_DIR/.write-test"; then
    cat <<EOF
===== WARNING =====
The current user doesn't have write permissions for
the configuration dir ($CONF_DIR) or logs dir ($LOGS_DIR).
It's likely that services will fail due to this.

This is usually caused by cloning the repository as root,
so the files are owned by root (uid 0).

To resolve this, you can set the ownership of the
configuration directory with the command on the host machine.
Note that if the files are owned as root, the ownership must
be changed as root (hence sudo).

$ sudo chown -R $(id -u):$(id -g) /path/to$CONF_DIR /path/to$LOGS_DIR

Alternatively, you can set the DOCKER_USER environment
variable (on the host machine) to "root", though this
isn't recommended.

$ DOCKER_USER=root docker-compose up -d
====================
EOF
fi

[[ -f "$CONF_DIR/.write-test" ]] && rm -f "$CONF_DIR/.write-test"
[[ -f "$LOGS_DIR/.write-test" ]] && rm -f "$LOGS_DIR/.write-test"

# Copy all default config files to env/dist/etc if they don't already exist
# -r == recursive
# -n == no clobber (don't overwrite)
# -v == be verbose

cp -rnv /skyfire/ref/etc/* "$CONF_DIR"

CONF="$CONF_DIR/$SKYFIRE_COMPONENT.conf"
CONF_DIST="/skyfire/ref/etc/$SKYFIRE_COMPONENT.conf.dist"

# Copy the "dist" file to the "conf" if the conf doesn't already exist
if [[ -f "$CONF_DIST" ]]; then
    cp -vn "$CONF_DIST" "$CONF"
else
    touch "$CONF"
fi

echo "Starting $SKYFIRE_COMPONENT..."

#!/bin/bash

# 检查是否设置了数据库环境变量
if [ ! -z "$SF_DB_HOST" ] || [ ! -z "$SF_DB_PORT" ] || [ ! -z "$SF_DB_USER" ] || [ ! -z "$SF_DB_PASSWORD" ]; then
    # 构建命令行参数
    CMD_ARGS="--no_use_config_database_info"
    
    if [ ! -z "$SF_DB_HOST" ]; then
        CMD_ARGS="$CMD_ARGS --db_host $SF_DB_HOST"
    fi
    
    if [ ! -z "$SF_DB_PORT" ]; then
        CMD_ARGS="$CMD_ARGS --db_port $SF_DB_PORT"
    fi
    
    if [ ! -z "$SF_DB_USER" ]; then
        CMD_ARGS="$CMD_ARGS --db_user $SF_DB_USER"
    fi
    
    if [ ! -z "$SF_DB_PASSWORD" ]; then
        CMD_ARGS="$CMD_ARGS --db_password $SF_DB_PASSWORD"
    fi
    
    if [ ! -z "$SF_DB_AUTH" ]; then
        CMD_ARGS="$CMD_ARGS --db_auth $SF_DB_AUTH"
    fi
    
    if [ ! -z "$SF_DB_CHARS" ]; then
        CMD_ARGS="$CMD_ARGS --db_chars $SF_DB_CHARS"
    fi
    
    if [ ! -z "$SF_DB_WORLD" ]; then
        CMD_ARGS="$CMD_ARGS --db_world $SF_DB_WORLD"
    fi
    # 执行命令，将构建的参数传递给主程序
    exec $1 $CMD_ARGS ${@:2}
else
    # 如果没有设置环境变量，直接执行原始命令
    exec "$@"
fi