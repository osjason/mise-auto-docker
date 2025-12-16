#!/bin/bash
set -e

export PATH="/root/.local/bin:$PATH"

function run_target_scripts() {
    local target_dir="$1"
    local env_var_name="$2"
    
    # 1. 获取环境变量的值 (使用间接引用)
    local script_list="${env_var_name}"
    echo ">>> 开始检查脚本任务..."
    # 2. 检查目录是否存在
    if [ ! -d "$target_dir" ]; then
        echo "[skip] 目录不存在: $target_dir"
        return 0  # 退出函数，但不退出整个脚本
    fi
    # 3. 检查目录是否为空
    if [ -z "$(ls -A "$target_dir")" ]; then
        echo "[skip] 目录是空的: $target_dir"
        return 0
    fi
    # 4. 检查环境变量是否有值
    if [ -z "$script_list" ]; then
        echo "[skip] 环境变量 '$env_var_name' 为空或未设置"
        return 0
    fi
    # 5. 遍历并执行
    for script_name in $script_list; do
        local full_path="${target_dir}/${script_name}.sh"
        if [ -f "$full_path" ]; then
            echo "[running] 发现脚本: $script_name.sh"
            
            # 使用子 shell 执行，bash 确保环境隔离, source 当下执行
            source "$full_path"
            
            if [ $? -eq 0 ]; then
                echo "[succ] $script_name.sh 完成"
            else
                echo "[error] $script_name.sh"
            fi
        else
            echo "[ignor] 文件不存在: $script_name.sh (已跳过)"
        fi
    done
    
    echo ">>> 脚本任务检查完毕。"
    return 0
}


# 解析 ENV_LANGS 环境变量，格式如 'node@lts python@3.11 go@1.21'
if [ -n "$ENV_LANGS" ]; then
  echo "[tools]" > /mise/mise.toml
  for lang in $ENV_LANGS; do
    # name=$(echo $lang | cut -d'@' -f1)
    name="${lang%%@*}"
    # version=$(echo $lang | cut -d'@' -f2)
    version="${lang##*@}"
    echo "$name = \"$version\"" >> /mise/mise.toml
  done
  # 全局安装
  source /etc/profile.d/mise.sh
  mise install
fi

echo "mise 安装后，执行后续钩子"
run_target_scripts "/opt/scripts/mise_post" "${SCRIPT_LIST}"

exec "$@"
