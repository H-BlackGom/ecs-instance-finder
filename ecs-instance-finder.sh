#!/bin/bash
set -euo pipefail
# set -x # Debugging output enabled

# ECS 인스턴스 파인더 스크립트

# 전역 변수 및 설정
AWS_CONFIG_FILE="$HOME/.aws/config"
MAX_RETRIES=3
RETRY_DELAY=2 # seconds

# 함수 정의

# 필수 핵심 도구 설치 여부 확인
check_core_dependencies() {
    local missing_tools=()

    # fzf
    if ! command -v fzf &> /dev/null; then
        missing_tools+=("fzf")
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
        if ! command -v pbcopy &> /dev/null;
         then
            # pbcopy is usually available on macOS, but check just in case
            missing_tools+=("pbcopy")
        fi
    else
        echo "🚫 지원되지 않는 운영체제입니다. 클립보드 복사 기능을 사용할 수 없습니다." >&2
    fi

    if [ ${#missing_tools[@]} -gt 0 ]; then
        echo "❌ 다음 필수 도구가 설치되어 있지 않습니다: ${missing_tools[*]}" >&2
        echo "💡 도구를 설치한 후 다시 시도해 주세요." >&2
        exit 1
    fi
}

# 인증 도구 감지
detect_auth_tools() {
    local vault_found=false
    local assume_found=false

    if command -v aws-vault &> /dev/null; then
        vault_found=true
    fi

    if command -v assume &> /dev/null; then
        assume_found=true
    fi

    if $vault_found && $assume_found; then
        echo "both"
    elif $vault_found; then
        echo "vault"
    elif $assume_found; then
        echo "assume"
    else
        echo "none"
    fi
}

# AWS API 호출 재시도 로직
retry_command() {
    local cmd="$@"
    local n=0
    local stdout_output=""
    local stderr_output=""
    until [ "$n" -ge "$MAX_RETRIES" ]; do
        # Temporarily disable set -x for the command execution
        # Capture stdout to stdout_output, stderr to stderr_output
        local temp_stderr=$(mktemp)
        stdout_output=$( (set +x; eval "$cmd") 2>"$temp_stderr" )
        local exit_code=$?
        stderr_output=$(cat "$temp_stderr")
        rm "$temp_stderr"

        if [ "$exit_code" -eq 0 ]; then
            echo "$stdout_output"
            return 0
        fi
        n=$((n+1))
        # Silent retry, do not print "⚠️ 명령어 실패..."
        sleep "$RETRY_DELAY"
    done
    echo "❌ 명령어 $cmd 가 $MAX_RETRIES 번 시도 후에도 실패했습니다." >&2
    echo "$stderr_output" >&2 # 마지막 실패 출력
    return 1
}

# AWS 프로필 목록 가져오기 및 유효성 검사
get_aws_profiles() {
    if [ ! -f "$AWS_CONFIG_FILE" ]; then
        echo "❌ AWS 설정 파일 ($AWS_CONFIG_FILE)을 찾을 수 없습니다." >&2
        echo "💡 AWS CLI를 설정하거나 파일을 생성한 후 다시 시도해 주세요." >&2
        exit 1
    fi

    local profiles=$(grep -E '^\s*\[profile ' "$AWS_CONFIG_FILE" | sed -e 's/^\s*\[profile //g' -e 's/]//g' | sort -u)

    if [ -z "$profiles" ]; then
        echo "❌ AWS 설정 파일 ($AWS_CONFIG_FILE)에서 유효한 프로필을 찾을 수 없습니다." >&2
        echo "💡 프로필을 설정한 후 다시 시도해 주세요." >&2
        exit 1
    fi
    echo "$profiles"
}

# AWS 프로필 선택
select_profile() {
    local profiles="$1"
    echo "✨ AWS 프로필을 선택하세요:" >&2
    local selected_profile=$(echo "$profiles" | fzf --prompt="프로필 선택 > ")

    if [ -z "$selected_profile" ]; then
        echo "❌ 프로필이 선택되지 않았습니다. 스크립트를 종료합니다." >&2
        echo "" # Return empty string instead of exiting
        return 0 # Exit the function successfully, but with an empty output
    fi
    echo "$selected_profile"
}

# ECS 클러스터 목록 가져오기
get_ecs_clusters() {
    local clusters_json=$(retry_command aws ecs list-clusters --query 'clusterArns[]' | jq -r '.[]')

    if [ -z "$clusters_json" ]; then
        echo "❌ ECS 클러스터를 찾을 수 없습니다." >&2
        exit 1
    fi

    local cluster_names=""
    for arn in $clusters_json; do
        cluster_name=$(echo "$arn" | awk -F'/' '{print $NF}')
        cluster_names+="$cluster_name\n"
    done
    echo -e "$cluster_names" | grep -v '^\s*$' | sort -u
}

# ECS 클러스터 선택
select_ecs_cluster() {
    local clusters="$1"
    echo "✨ ECS 클러스터를 선택하세요:" >&2
    local selected_cluster=$(echo "$clusters" | fzf --prompt="클러스터 선택 > ")

    if [ -z "$selected_cluster" ]; then
        echo "❌ 클러스터가 선택되지 않았습니다. 스크립트를 종료합니다." >&2
        echo "" # Return empty string instead of exiting
        return 0 # Exit the function successfully, but with an empty output
    fi
    echo "$selected_cluster"
}

# ECS 서비스 이름 입력
get_ecs_service_name() {
    local service_name=""
    while true; do
        echo -n "✨ ECS 서비스 이름을 입력하세요: " >&2
        read -r service_name

        service_name=$(echo "$service_name" | LC_ALL=C sed 's/[^a-zA-Z0-9_-]//g')

        if [ -z "$service_name" ]; then
            echo "❌ 서비스 이름이 잘못되었습니다. 다시 입력해주세요." >&2
        else
            break
        fi
    done
    echo "$service_name"
}

# ECS 태스크 목록 가져오기 및 선택
select_ecs_task() {
    local cluster_name="$1"
    local service_name_for_task_selection="$2" # Use a distinct name for the local variable

    local tasks_json=""
    local task_details=""
    local selected_task_arn=""

    while true; do
        tasks_json=$(retry_command aws ecs list-tasks --cluster "$cluster_name" --service-name "$service_name_for_task_selection" --desired-status RUNNING --query 'taskArns[]' | jq -r '.[]')

        if [ -z "$tasks_json" ]; then
            echo "❌ 서비스 이름 '$service_name_for_task_selection' 에 해당하는 'RUNNING' 상태의 EC2 태스크를 찾을 수 없습니다. 서비스 이름을 다시 입력해주세요." >&2
            service_name_for_task_selection=$(get_ecs_service_name) # Get a new service name and update the local variable
            continue # Continue the loop to try again with the new service name
        fi

        task_details=""
        for task_arn in $tasks_json; do
            local task_info=$(retry_command aws ecs describe-tasks --cluster "$cluster_name" --tasks "$task_arn" --query 'tasks[0]' | jq -r '{taskDefinitionArn, lastStatus, launchType, containerInstanceArn}')
            local task_def_arn=$(echo "$task_info" | jq -r '.taskDefinitionArn')
            local task_def_name=$(echo "$task_def_arn" | awk -F'/' '{print $NF}' | awk -F':' '{print $1}')
            local last_status=$(echo "$task_info" | jq -r '.lastStatus')
            local launch_type=$(echo "$task_info" | jq -r '.launchType')

            # Fargate 태스크 제외
            if [ "$launch_type" == "EC2" ]; then
                task_details+="$task_arn | TaskDef: $task_def_name | Status: $last_status\n"
            fi
        done

        if [ -z "$task_details" ]; then
            echo "❌ 서비스 이름 '$service_name_for_task_selection' 에 해당하는 'RUNNING' 상태의 EC2 태스크를 찾을 수 없습니다. 서비스 이름을 다시 입력해주세요." >&2
            service_name_for_task_selection=$(get_ecs_service_name) # Get a new service name and update the local variable
            continue # Continue the loop to try again with the new service name
        fi

        echo "✨ EC2 태스크를 선택하세요 (TaskDef, Status 정보 포함):" >&2
        local selected_task_line=$(echo -e "$task_details" | fzf --prompt="태스크 선택 > ")

        if [ -z "$selected_task_line" ]; then
            echo "❌ 태스크가 선택되지 않았습니다. 스크립트를 종료합니다." >&2
            echo "" # Return empty string instead of exiting
            return 0 # Exit the function successfully, but with an empty output
        fi

        # Extract the ARN, ensuring no leading/trailing whitespace or extra characters
        selected_task_arn=$(echo "$selected_task_line" | awk -F'|' '{print $1}' | xargs) # Use awk with pipe delimiter and xargs to trim whitespace

        if [ -z "$selected_task_arn" ]; then
            echo "❌ 선택된 태스크에서 유효한 ARN을 추출할 수 없습니다. 스크립트를 종료합니다." >&2
            echo "" # Return empty string instead of exiting
            return 0 # Exit the function successfully, but with an empty output
        fi
        break # Break the loop if a valid task is selected
    done
    echo "$selected_task_arn"
}

# 선택된 태스크의 EC2 인스턴스 ID 추출
get_ec2_instance_id() {
    local cluster_name="$1"
    local task_arn="$2"

    local container_instance_arn=$(retry_command aws ecs describe-tasks --cluster "$cluster_name" --tasks "$task_arn" --query 'tasks[0].containerInstanceArn' | jq -r '.')

    if [ -z "$container_instance_arn" ] || [ "$container_instance_arn" == "null" ]; then
        echo "❌ 선택된 태스크의 컨테이너 인스턴스 ARN을 찾을 수 없습니다." >&2
        exit 1
    fi

    local ec2_instance_id=$(retry_command aws ecs describe-container-instances --cluster "$cluster_name" --container-instances "$container_instance_arn" --query 'containerInstances[0].ec2InstanceId' | jq -r '.')

    if [ -z "$ec2_instance_id" ] || [ "$ec2_instance_id" == "null" ]; then
        echo "❌ 컨테이너 인스턴스에서 EC2 인스턴스 ID를 찾을 수 없습니다." >&2
        exit 1
    fi
    echo "$ec2_instance_id"
}

# 선택된 태스크의 컨테이너 ID 추출
get_container_id() {
    local cluster_name="$1"
    local task_arn="$2"

    local container_id=$(retry_command aws ecs describe-tasks --cluster "$cluster_name" --tasks "$task_arn" --query 'tasks[0].containers[0].runtimeId' | jq -r '.')

    if [ -z "$container_id" ] || [ "$container_id" == "null" ]; then
        # Do not exit here, as the script might still be useful with just EC2 instance ID
        echo ""
        return 0
    fi
    echo "$container_id"
}

# 클립보드에 복사
copy_to_clipboard() {
    local text="$1"
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        echo "$text" | xclip -selection clipboard
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        echo "$text" | pbcopy
    else
        # This case is handled in the summary
        return 1
    fi
}

# --- 메인 로직 ---

run_main_logic() {
    # This is the part of the script that runs after authentication
    echo "✅ 인증 완료. 메인 로직을 실행합니다." >&2

    local selected_cluster
    local service_name
    local selected_task_arn
    local ec2_instance_id
    local container_id

    clusters=$(get_ecs_clusters)
    selected_cluster=$(select_ecs_cluster "$clusters")
    if [ -z "$selected_cluster" ]; then
        exit 1
    fi
    echo "✅ 선택된 클러스터: $selected_cluster" >&2

    service_name=$(get_ecs_service_name)
    echo "✅ 입력된 서비스 이름: $service_name" >&2

    selected_task_arn=$(select_ecs_task "$selected_cluster" "$service_name")
    if [ -z "$selected_task_arn" ]; then
        exit 1
    fi
    echo "✅ 선택된 태스크 ARN: $selected_task_arn" >&2

    ec2_instance_id=$(get_ec2_instance_id "$selected_cluster" "$selected_task_arn")
    container_id=$(get_container_id "$selected_cluster" "$selected_task_arn")

    # 최종 결과 요약
    clear
    copy_to_clipboard "$ec2_instance_id"

    echo "🎉 작업 완료! '$ec2_instance_id'가 클립보드에 복사되었습니다."
    echo
    echo "---"
    echo "[선택 요약 정보]"
    echo "• 프로필:     ${AWS_PROFILE:-${AWS_VAULT_PROFILE:-Unknown}}"
    echo "• 클러스터:   $selected_cluster"
    echo "• 서비스:     $service_name"
    echo "• 인스턴스 ID: $ec2_instance_id"
    if [ -n "$container_id" ]; then
        echo "• 컨테이너 ID: $container_id"
    fi
    echo "---"

    if [[ "$OSTYPE" != "linux-gnu"* ]] && [[ "$OSTYPE" != "darwin"* ]]; then
        echo "🚫 지원되지 않는 운영체제입니다. 클립보드 복사 기능을 사용할 수 없습니다." >&2
        echo "💡 인스턴스 ID: $ec2_instance_id" >&2
    fi
}

main() {
    # If we are in an internal run, skip auth and proceed to main logic
    if [[ "${1:-}" == "--internal-run" ]]; then
        shift
        run_main_logic
        exit 0
    fi

    check_core_dependencies

    local auth_tool=""
    local auth_tool_status
    auth_tool_status=$(detect_auth_tools)

    case "$auth_tool_status" in
        "vault")
            echo "ℹ️ aws-vault가 감지되었습니다." >&2
            auth_tool="aws-vault"
            ;;
        "assume")
            echo "ℹ️ granted (assume)가 감지되었습니다." >&2
            auth_tool="granted"
            ;;
        "both")
            selected_tool=$(printf "aws-vault\ngranted" | fzf --prompt="사용할 인증 도구를 선택하세요 > ")
            if [ -z "$selected_tool" ]; then
                echo "❌ 도구가 선택되지 않았습니다. 스크립트를 종료합니다." >&2
                exit 1
            fi
            auth_tool=$selected_tool
            ;;
        "none")
            echo "❌ 인증 도구(aws-vault 또는 assume)를 찾을 수 없습니다." >&2
            echo "💡 aws-vault 또는 granted를 설치한 후 다시 시도해 주세요." >&2
            exit 1
            ;;
    esac

    local profiles
    profiles=$(get_aws_profiles)

    local selected_profile
    selected_profile=$(select_profile "$profiles")
    if [ -z "$selected_profile" ]; then
        exit 1
    fi

    if [[ "$auth_tool" == "aws-vault" ]]; then
        echo "🚀 $selected_profile 프로필로 AWS 세션을 시작합니다. (aws-vault)" >&2
        exec aws-vault exec "$selected_profile" -- "$0" --internal-run
    elif [[ "$auth_tool" == "granted" ]]; then
        echo "🚀 $selected_profile 프로필로 AWS 세션을 시작합니다. (granted)" >&2
        set +e # Temporarily disable exit-on-error
        # shellcheck disable=SC1090
        . assume "$selected_profile"
        local exit_code=$?
        set -e # Re-enable exit-on-error

        if [ $exit_code -ne 0 ]; then
            echo "❌ 인증에 실패했습니다. 다시 시도해주세요." >&2
            exit 1
        fi
        run_main_logic
    fi
}

main "$@"
