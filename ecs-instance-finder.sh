#!/bin/bash

# ECS 인스턴스 파인더 스크립트

# 전역 변수 및 설정
# ... (추후 추가될 내용)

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

# ... (추후 추가될 내용)

# 메인 로직
check_prerequisites
# ... (추후 추가될 내용)