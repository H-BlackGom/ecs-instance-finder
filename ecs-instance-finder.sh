#!/bin/bash

# ECS 인스턴스 파인더 스크립트

# 전역 변수 및 설정
AWS_CONFIG_FILE="$HOME/.aws/config"
MAX_RETRIES=3
RETRY_DELAY=2 # seconds

# 함수 정의

# 필수 도구 설치 여부 확인
check_prerequisites() {
    local missing_tools=()

    # fzf
    if ! command -v fzf &> /dev/null; then
        missing_tools+=("fzf")
    fi

    # aws-vault
    if ! command -v aws-vault &> /dev/null; then
        missing_tools+=("aws-vault")
    fi

    # jq
    if ! command -v jq &> /dev/null; then
        missing_tools+=("jq")
    fi

    # aws cli
    if ! command -v aws &> /dev/null; then
        missing_tools+=("aws cli")
    fi

    # xclip 또는 pbcopy
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        if ! command -v xclip &> /dev/null; then
            missing_tools+=("xclip")
        fi
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        if ! command -v pbcopy &> /dev/null; then
            # pbcopy is usually available on macOS, but check just in case
            missing_tools+=("pbcopy")
        fi
    else
        echo "🚫 지원되지 않는 운영체제입니다. 클립보드 복사 기능을 사용할 수 없습니다."
    fi

    if [ ${#missing_tools[@]} -gt 0 ]; then
        echo "❌ 다음 필수 도구가 설치되어 있지 않습니다: ${missing_tools[*]}"
        echo "💡 도구를 설치한 후 다시 시도해 주세요."
        exit 1
    fi
}

# AWS API 호출 재시도 로직
retry_command() {
    local cmd="$@"
    local n=0
    until [ "$n" -ge "$MAX_RETRIES" ]; do
        output=$(eval "$cmd" 2>&1)
        if [ $? -eq 0 ]; then
            echo "$output"
            return 0
        fi
        n=$((n+1))
        echo "⚠️ 명령어 실패 (재시도 $n/$MAX_RETRIES): $cmd" >&2
        sleep "$RETRY_DELAY"
    done
    echo "❌ 명령어 $cmd 가 $MAX_RETRIES 번 시도 후에도 실패했습니다." >&2
    echo "$output" >&2 # 마지막 실패 출력
    return 1
}

# AWS 프로필 목록 가져오기 및 유효성 검사
get_aws_profiles() {
    if [ ! -f "$AWS_CONFIG_FILE" ]; then
        echo "❌ AWS 설정 파일 ($AWS_CONFIG_FILE)을 찾을 수 없습니다."
        echo "💡 AWS CLI를 설정하거나 파일을 생성한 후 다시 시도해 주세요."
        exit 1
    fi

    local profiles=$(grep -E '^\[profile ' "$AWS_CONFIG_FILE" | sed -e 's/^\[profile //g' -e 's/]//g' | sort -u)

    if [ -z "$profiles" ]; then
        echo "❌ AWS 설정 파일 ($AWS_CONFIG_FILE)에서 유효한 프로필을 찾을 수 없습니다."
        echo "💡 프로필을 설정한 후 다시 시도해 주세요."
        exit 1
    fi
    echo "$profiles"
}

# AWS 프로필 선택
select_profile() {
    local profiles="$1"
    echo "✨ AWS 프로필을 선택하세요:"
    local selected_profile=$(echo "$profiles" | fzf --prompt="프로필 선택 > ")

    if [ -z "$selected_profile" ]; then
        echo "❌ 프로필이 선택되지 않았습니다. 스크립트를 종료합니다."
        exit 1
    fi
    echo "$selected_profile"
}

# ECS 클러스터 목록 가져오기
get_ecs_clusters() {
    echo "🔍 ECS 클러스터 목록을 가져오는 중..."
    local clusters_json=$(retry_command aws ecs list-clusters --query 'clusterArns[]' | jq -r '.[]')

    if [ -z "$clusters_json" ]; then
        echo "❌ ECS 클러스터를 찾을 수 없습니다."
        exit 1
    fi

    local cluster_names=""
    for arn in $clusters_json; do
        cluster_name=$(echo "$arn" | awk -F'/' '{print $NF}')
        cluster_names+="$cluster_name\n"
    done
    echo -e "$cluster_names" | sort -u
}

# ECS 클러스터 선택
select_ecs_cluster() {
    local clusters="$1"
    echo "✨ ECS 클러스터를 선택하세요:"
    local selected_cluster=$(echo "$clusters" | fzf --prompt="클러스터 선택 > ")

    if [ -z "$selected_cluster" ]; then
        echo "❌ 클러스터가 선택되지 않았습니다. 스크립트를 종료합니다."
        exit 1
    fi
    echo "$selected_cluster"
}

# 메인 로직
if [ -z "$AWS_VAULT_PROFILE" ]; then
    check_prerequisites
    profiles=$(get_aws_profiles)
    selected_profile=$(select_profile "$profiles")
    echo "🚀 $selected_profile 프로필로 AWS 세션을 시작합니다..."
    exec aws-vault exec "$selected_profile" -- "$0" "$@"
fi

# aws-vault 세션 내에서 실행될 로직
echo "✅ AWS 세션이 $AWS_VAULT_PROFILE 프로필로 시작되었습니다."

clusters=$(get_ecs_clusters)
selected_cluster=$(select_ecs_cluster "$clusters")
echo "✅ 선택된 클러스터: $selected_cluster"

# ... (추후 추가될 내용)