# 빠른 시작 가이드: `granted (assume)` 지원 및 인증 도구 자동 감지

- **기능 ID**: `002`
- **기능명**: `auto-detect-auth-tool`
- **작성자**: Gemini
- **최종 수정일**: 2025-11-17

## 1. 개요

이 가이드는 `ecs-instance-finder.sh` 스크립트를 사용하여 AWS ECS 인스턴스 ID를 찾는 방법을 설명합니다. 특히, `aws-vault` 또는 `granted (assume)`를 통한 AWS 인증 설정 및 스크립트 사용법에 초점을 맞춥니다.

## 2. 전제 조건

- **Bash**: 스크립트 실행 환경.
- **AWS CLI**: AWS 서비스와의 상호작용을 위한 명령줄 도구.
- **fzf**: 인터랙티브 선택을 위한 퍼지 파인더.
- **jq**: JSON 데이터 파싱을 위한 도구.
- **aws-vault 또는 granted**: AWS 자격 증명 관리 도구 중 하나 이상 설치 및 설정.
- **xclip 또는 pbcopy**: 클립보드 복사를 위한 유틸리티 (Linux의 경우 `xclip`, macOS의 경우 `pbcopy`가 기본).

## 3. AWS 인증 도구 설정

### 3.1. `aws-vault` 사용자

`aws-vault`를 사용하는 경우, `~/.aws/config` 파일에 다음과 같이 프로필이 설정되어 있어야 합니다.

```ini
[profile remember-alpha]
aws_access_key_id = <YOUR_ACCESS_KEY_ID>
aws_secret_access_key = <YOUR_SECRET_ACCESS_KEY>
region = ap-northeast-2
output = json
```

또는 IAM 역할 기반 인증을 사용하는 경우:

```ini
[profile remember-alpha]
region = ap-northeast-2
output = json
role_arn = arn:aws:iam::123456789012:role/YourIAMRole
source_profile = default
```

`aws-vault` 설정에 대한 자세한 내용은 [aws-vault 공식 문서](https://github.com/99designs/aws-vault)를 참조하십시오.

### 3.2. `granted (assume)` 사용자

`granted`를 사용하는 경우, `~/.aws/config` 파일에 다음과 같이 프로필이 설정되어 있어야 합니다.

```ini
[profile remember-alpha]
region = ap-northeast-2
output = json
granted_sso_start_url = https://your-sso-portal.awsapps.com/start
granted_sso_region = ap-northeast-2
granted_sso_role_name = YourSSORole
```

`granted` 설정에 대한 자세한 내용은 [granted 공식 문서](https://granted.dev/docs/getting-started)를 참조하십시오. `assume` 헬퍼 스크립트가 `PATH`에 포함되어 있는지 확인하십시오.

## 4. `ecs-instance-finder.sh` 사용법

1.  **스크립트 다운로드 및 실행 권한 부여**:
    ```bash
    # 스크립트 다운로드 (예시)
    # curl -o ecs-instance-finder.sh <스크립트_URL>
    chmod +x ecs-instance-finder.sh
    ```

2.  **스크립트 실행**:
    ```bash
    ./ecs-instance-finder.sh
    ```

3.  **인증 도구 선택 (두 도구 모두 설치된 경우)**:
    *   `aws-vault`와 `granted (assume)`가 모두 감지되면, `fzf`를 통해 사용할 인증 도구를 선택하라는 프롬프트가 나타납니다. 원하는 도구를 선택하십시오.
    *   하나의 도구만 설치된 경우, 스크립트가 자동으로 해당 도구를 사용합니다.

4.  **AWS 프로필 선택**:
    *   `fzf`를 통해 `~/.aws/config`에 설정된 AWS 프로필 목록이 표시됩니다. 원하는 프로필을 선택하십시오.

5.  **ECS 리소스 선택**:
    *   스크립트의 지시에 따라 `fzf`를 사용하여 ECS 클러스터, 서비스, 태스크를 순서대로 선택하십시오.

6.  **결과 확인**:
    *   선택한 태스크가 실행 중인 EC2 인스턴스 ID가 출력되고, 자동으로 클립보드에 복사됩니다.

## 5. 문제 해결

- **"인증 도구(aws-vault 또는 assume)를 찾을 수 없습니다."**: `aws-vault` 또는 `granted`가 설치되어 있지 않거나 `PATH`에 등록되어 있지 않습니다. 해당 도구를 설치하고 `PATH`를 확인하십시오.
- **"인증에 실패했습니다. 다시 시도해주세요."**: 선택한 프로필의 자격 증명이 유효하지 않거나 만료되었습니다. `aws-vault` 또는 `granted`를 통해 자격 증명을 갱신하십시오.
- **"`~/.aws/config` 파일을 찾을 수 없습니다. AWS 프로필을 설정해주세요."**: `~/.aws/config` 파일이 존재하지 않거나 스크립트가 접근할 수 없습니다. AWS CLI를 통해 프로필을 설정하십시오.
