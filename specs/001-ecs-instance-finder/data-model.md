# Data Model: ECS 인스턴스 찾기 도구

## 1. AWS Profile

*   **설명**: `~/.aws/config` 파일에 정의된 AWS 계정 및 자격 증명 정보.
*   **속성**:
    *   `name` (문자열): 프로필의 고유 이름. (예: `default`, `dev`, `prod`)
    *   `region` (문자열, 선택 사항): 프로필과 연결된 기본 AWS 리전.
    *   `output` (문자열, 선택 사항): AWS CLI 출력 형식.
*   **관계**: ECS Cluster, ECS Service, ECS Task와 간접적으로 연결 (인증 세션을 통해).

## 2. ECS Cluster

*   **설명**: AWS ECS 서비스에서 태스크를 실행하는 논리적 그룹.
*   **속성**:
    *   `clusterArn` (문자열): 클러스터의 Amazon 리소스 이름.
    *   `clusterName` (문자열): 클러스터의 사용자 친화적인 이름.
    *   `status` (문자열): 클러스터의 현재 상태.
*   **관계**: 여러 ECS Service를 포함할 수 있습니다.

## 3. ECS Service

*   **설명**: ECS 클러스터 내에서 원하는 수의 태스크를 실행하고 유지 관리하는 정의.
*   **속성**:
    *   `serviceArn` (문자열): 서비스의 Amazon 리소스 이름.
    *   `serviceName` (문자열): 서비스의 사용자 친화적인 이름.
    *   `status` (문자열): 서비스의 현재 상태.
    *   `taskDefinition` (문자열): 서비스가 사용하는 태스크 정의 ARN.
*   **관계**: 여러 ECS Task를 실행할 수 있습니다. ECS Cluster에 속합니다.

## 4. ECS Task (EC2)

*   **설명**: ECS 서비스 내에서 실행되는 애플리케이션의 단일 인스턴스 (EC2 인스턴스에서 실행되는 태스크). Fargate 태스크는 제외됩니다.
*   **속성**:
    *   `taskArn` (문자열): 태스크의 Amazon 리소스 이름.
    *   `taskDefinitionArn` (문자열): 태스크가 사용하는 태스크 정의 ARN.
    *   `lastStatus` (문자열): 태스크의 마지막 상태 (예: `RUNNING`, `STOPPED`).
    *   `desiredStatus` (문자열): 태스크의 원하는 상태.
    *   `containerInstanceArn` (문자열): 태스크가 실행 중인 컨테이너 인스턴스의 ARN.
*   **관계**: ECS Service에 속하며, 하나의 EC2 Instance ID에 연결됩니다.

## 5. EC2 Instance ID

*   **설명**: AWS EC2 인스턴스를 고유하게 식별하는 ID.
*   **속성**:
    *   `instanceId` (문자열): EC2 인스턴스의 고유 식별자. (예: `i-0abcdef1234567890`)
*   **관계**: 하나의 ECS Task (EC2)에 연결됩니다.
