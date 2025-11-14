# Quickstart: ECS 인스턴스 찾기 도구

이 문서는 `ecs-instance-finder.sh` 스크립트를 빠르게 시작하고 사용하는 방법을 안내합니다.

## 1. 전제 조건

스크립트를 실행하기 전에 다음 도구들이 시스템에 설치되어 있고 올바르게 구성되어 있는지 확인하십시오.

*   **Bash**: 스크립트 실행 환경.
*   **AWS CLI**: AWS 서비스와 상호작용하기 위한 명령줄 인터페이스.
    *   [AWS CLI 설치 가이드](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)
*   **aws-vault**: AWS 자격 증명을 안전하게 관리하기 위한 도구.
    *   [aws-vault GitHub 저장소](https://github.com/99designs/aws-vault)
*   **fzf**: 인터랙티브 필터링 및 선택을 위한 명령줄 퍼지 파인더.
    *   [fzf GitHub 저장소](https://github.com/junegunn/fzf)
*   **jq**: JSON 데이터를 처리하고 파싱하기 위한 명령줄 프로세서.
    *   [jq 다운로드](https://stedolan.github.io/jq/download/)
*   **xclip** (Linux) 또는 **pbcopy** (macOS): 클립보드 통합을 위한 유틸리티.
    *   Linux: `sudo apt-get install xclip` 또는 `sudo yum install xclip`
    *   macOS: 기본적으로 `pbcopy`가 제공됩니다.

## 2. AWS 자격 증명 설정

`aws-vault`를 사용하여 AWS 프로필을 설정해야 합니다. `~/.aws/config` 파일에 프로필이 정의되어 있어야 하며, `aws-vault`에 해당 프로필에 대한 자격 증명이 구성되어 있어야 합니다.

예시 `~/.aws/config`:

```ini
[profile dev]
region = ap-northeast-2
output = json
```

`aws-vault`에 자격 증명 추가:

```bash
aws-vault add dev
```

## 3. 스크립트 실행

스크립트를 실행하려면 다음 명령어를 터미널에 입력하십시오:

```bash
./ecs-instance-finder.sh
```

## 4. 인터랙티브 흐름

스크립트 실행 후 다음 단계에 따라 진행됩니다:

1.  **AWS 프로필 선택**: `fzf`를 통해 `~/.aws/config`에 정의된 AWS 프로필 목록이 표시됩니다. 원하는 프로필을 선택하십시오.
2.  **ECS 클러스터 선택**: 선택된 프로필로 인증 세션이 시작된 후, `fzf`를 통해 사용 가능한 ECS 클러스터 목록이 표시됩니다. 원하는 클러스터를 선택하십시오.
3.  **ECS 서비스 이름 입력**: 선택된 클러스터 내에서 찾고자 하는 ECS 서비스의 이름을 직접 입력하십시오.
4.  **EC2 태스크 선택**: 입력된 서비스에 속하는 "RUNNING" 상태의 EC2 태스크 목록이 `fzf`를 통해 표시됩니다. 각 태스크의 태스크 정의(TaskDef)와 현재 상태(Status) 정보가 함께 표시됩니다. 원하는 태스크를 선택하십시오.
5.  **EC2 인스턴스 ID 복사**: 선택된 태스크의 EC2 인스턴스 ID가 자동으로 시스템 클립보드에 복사되고 스크립트가 종료됩니다.

## 5. 문제 해결

*   **전제 조건 누락**: `~/.aws/config` 파일이 없거나 `fzf`가 설치되어 있지 않은 경우, 스크립트는 오류 메시지를 표시하고 문제를 해결한 후 재시도하도록 안내합니다.
*   **AWS API 호출 실패**: 일시적인 AWS API 호출 실패 시 스크립트는 몇 차례 자동으로 재시도합니다. 지속적인 실패 시 오류 메시지를 표시합니다.
