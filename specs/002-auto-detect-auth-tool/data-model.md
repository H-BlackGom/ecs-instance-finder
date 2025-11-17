# 데이터 모델: `granted (assume)` 지원 및 인증 도구 자동 감지

- **기능 ID**: `002`
- **기능명**: `auto-detect-auth-tool`
- **작성자**: Gemini
- **최종 수정일**: 2025-11-17

## 1. 개요

이 기능은 기존 `ecs-instance-finder` 스크립트의 핵심 데이터 모델을 변경하지 않습니다. 주로 AWS 인증 방식의 확장에 초점을 맞추고 있으며, 기존에 스크립트가 활용하던 AWS 프로필 정보 및 ECS 리소스 메타데이터를 그대로 사용합니다.

## 2. 주요 엔티티

### 2.1. AWS 프로필 (AWS Profile)

- **설명**: `~/.aws/config` 파일에 정의된 AWS 계정 및 역할 정보.
- **속성**:
    - `profile_name` (문자열): 프로필의 고유 이름 (예: `remember-alpha`).
    - `region` (문자열, 선택 사항): 해당 프로필의 기본 AWS 리전.
    - `output` (문자열, 선택 사항): AWS CLI 출력 형식 (예: `json`).
    - `source_profile` (문자열, 선택 사항): 다른 프로필을 참조하는 경우의 원본 프로필 이름.
    - `role_arn` (문자열, 선택 사항): IAM 역할 ARN.
- **관계**: 사용자가 `fzf`를 통해 선택하는 대상.
- **유효성 검사**: `~/.aws/config` 파일에 존재하고, `aws-cli`를 통해 유효성이 검증될 수 있어야 함.

### 2.2. ECS 클러스터 (ECS Cluster)

- **설명**: AWS ECS 서비스에서 실행되는 컨테이너 인스턴스 그룹.
- **속성**:
    - `cluster_arn` (문자열): 클러스터의 고유 ARN.
    - `cluster_name` (문자열): 클러스터의 이름.
- **관계**: `aws ecs list-clusters` 명령을 통해 조회되며, 사용자가 `fzf`를 통해 선택하는 대상.

### 2.3. ECS 서비스 (ECS Service)

- **설명**: ECS 클러스터 내에서 지정된 수의 태스크 정의 복제본을 실행하고 유지 관리하는 메커니즘.
- **속성**:
    - `service_arn` (문자열): 서비스의 고유 ARN.
    - `service_name` (문자열): 서비스의 이름.
- **관계**: 특정 ECS 클러스터에 속하며, `aws ecs list-services` 명령을 통해 조회되고 사용자가 `fzf`를 통해 선택하는 대상.

### 2.4. ECS 태스크 (ECS Task)

- **설명**: ECS에서 실행되는 컨테이너화된 애플리케이션의 단일 인스턴스.
- **속성**:
    - `task_arn` (문자열): 태스크의 고유 ARN.
    - `task_id` (문자열): 태스크의 고유 ID.
    - `container_instance_arn` (문자열): 태스크가 실행 중인 컨테이너 인스턴스의 ARN.
- **관계**: 특정 ECS 서비스에 속하며, `aws ecs list-tasks` 명령을 통해 조회되고 사용자가 `fzf`를 통해 선택하는 대상.

### 2.5. EC2 인스턴스 (EC2 Instance)

- **설명**: ECS 컨테이너 인스턴스가 실행되는 실제 EC2 가상 서버.
- **속성**:
    - `instance_id` (문자열): EC2 인스턴스의 고유 ID.
    - `private_ip_address` (문자열, 선택 사항): 인스턴스의 프라이빗 IP 주소.
- **관계**: ECS 컨테이너 인스턴스와 연결되며, `aws ec2 describe-instances` 명령을 통해 조회되고 최종적으로 클립보드에 복사되는 대상.

## 3. 데이터 흐름 (Data Flow)

1.  스크립트 시작 시 `~/.aws/config`에서 AWS 프로필 목록을 읽어옵니다.
2.  사용자가 선택한 프로필을 기반으로 AWS 인증을 수행합니다 (`aws-vault` 또는 `granted`).
3.  인증된 세션을 사용하여 `aws ecs list-clusters`를 호출하여 클러스터 목록을 가져옵니다.
4.  사용자가 클러스터를 선택하면, `aws ecs list-services`를 호출하여 서비스 목록을 가져옵니다.
5.  사용자가 서비스를 선택하면, `aws ecs list-tasks`를 호출하여 태스크 목록을 가져옵니다.
6.  사용자가 태스크를 선택하면, `aws ecs describe-tasks`를 호출하여 태스크 상세 정보를 가져옵니다.
7.  태스크 상세 정보에서 `container_instance_arn`을 추출하여 `aws ecs describe-container-instances`를 호출합니다.
8.  컨테이너 인스턴스 상세 정보에서 `ec2_instance_id`를 추출하여 `aws ec2 describe-instances`를 호출합니다.
9.  최종적으로 얻은 `instance_id`를 클립보드에 복사합니다.
