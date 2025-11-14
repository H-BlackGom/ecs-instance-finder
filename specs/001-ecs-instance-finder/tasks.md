# Tasks: ECS 인스턴스 찾기 도구

**Branch**: `001-ecs-instance-finder` | **Date**: 2025년 11월 15일 토요일 | **Spec**: ./specs/001-ecs-instance-finder/spec.md

## Implementation Strategy

MVP (Minimum Viable Product)를 우선으로 개발하며, 각 사용자 스토리를 독립적으로 구현하고 테스트합니다.

## Phase 1: Setup

*   [x] T001 `ecs-instance-finder.sh` 스크립트 파일 생성 in `ecs-instance-finder.sh`
*   [x] T002 `ecs-instance-finder.sh` 파일에 실행 권한 부여 in `ecs-instance-finder.sh`

## Phase 2: Foundational Tasks

*   [x] T003 `fzf` 설치 여부 확인 및 미설치 시 오류 메시지 출력 및 재시도 안내 로직 구현 in `ecs-instance-finder.sh`
*   [x] T004 `aws-vault` 설치 여부 확인 및 미설치 시 오류 메시지 출력 및 재시도 안내 로직 구현 in `ecs-instance-finder.sh`
*   [x] T005 `jq` 설치 여부 확인 및 미설치 시 오류 메시지 출력 및 재시도 안내 로직 구현 in `ecs-instance-finder.sh`
*   [x] T006 `aws cli` 설치 여부 확인 및 미설치 시 오류 메시지 출력 및 재시도 안내 로직 구현 in `ecs-instance-finder.sh`
*   [x] T007 `xclip` 또는 `pbcopy` 설치 여부 확인 및 미설치 시 오류 메시지 출력 및 재시도 안내 로직 구현 in `ecs-instance-finder.sh`
*   [x] T008 `~/.aws/config` 파일 존재 여부 및 유효한 프로필 확인 로직 구현 in `ecs-instance-finder.sh`
*   [x] T009 AWS API 호출 실패 시 몇 차례 자동으로 재시도하는 로직 구현 in `ecs-instance-finder.sh`

## Phase 3: User Story 1 - ECS 인스턴스 ID 찾기 및 복사 (P1)

**목표**: 사용자가 AWS 프로필 선택부터 EC2 인스턴스 ID 클립보드 복사까지의 전체 과정을 완료할 수 있도록 합니다.
**독립 테스트 기준**: 스크립트를 실행하여 AWS 프로필 선택부터 EC2 인스턴스 ID 클립보드 복사까지의 전체 흐름이 성공적으로 작동하는지 확인합니다.

*   [x] T010 [US1] `~/.aws/config` 파일에서 AWS 프로필 목록을 읽어오는 함수 구현 in `ecs-instance-finder.sh`
*   [x] T011 [US1] `fzf`를 사용하여 AWS 프로필 목록을 표시하고 사용자 선택을 받는 함수 구현 in `ecs-instance-finder.sh`
*   [x] T012 [US1] 선택된 AWS 프로필로 `aws-vault exec` 명령을 실행하여 인증 세션을 시작하는 로직 구현 in `ecs-instance-finder.sh`
*   [x] T013 [US1] AWS CLI를 사용하여 ECS 클러스터 목록을 가져오는 함수 구현 in `ecs-instance-finder.sh`
*   [x] T014 [US1] `fzf`를 사용하여 ECS 클러스터 목록을 표시하고 사용자 선택을 받는 함수 구현 in `ecs-instance-finder.sh`
*   [x] T015 [US1] 사용자로부터 ECS 서비스 이름을 직접 입력받는 함수 구현 in `ecs-instance-finder.sh`
*   [x] T016 [US1] 선택된 클러스터 및 입력된 서비스에 대해 "RUNNING" 상태의 EC2 태스크 목록을 가져오는 함수 구현 (Fargate 제외) in `ecs-instance-finder.sh`
*   [x] T017 [US1] "RUNNING" 상태의 EC2 태스크 목록을 태스크 정의(TaskDef) 및 현재 상태(Status) 정보와 함께 `fzf`로 표시하고 사용자 선택을 받는 함수 구현 in `ecs-instance-finder.sh`
*   [ ] T018 [US1] 선택된 태스크에서 EC2 인스턴스 ID를 추출하는 함수 구현 in `ecs-instance-finder.sh`
*   [ ] T019 [US1] 추출된 EC2 인스턴스 ID를 시스템 클립보드에 자동으로 복사하는 함수 구현 in `ecs-instance-finder.sh`

## Phase 4: User Story 2 - 사용자 친화적인 안내 및 피드백 (P2)

**목표**: 스크립트의 각 단계에서 명확한 안내 문구와 이모지를 통해 시각적인 피드백을 제공합니다.
**독립 테스트 기준**: 스크립트의 각 단계별 안내 문구와 이모지 표시 여부 및 적절성을 확인합니다.

*   [ ] T020 [US2] 각 단계(프로필 선택, 서비스 이름 입력, 클러스터/태스크 선택)에 명확한 안내 문구 추가 in `ecs-instance-finder.sh`
*   [ ] T021 [US2] 안내 및 에러 메시지에 이모지를 활용하여 시각적인 피드백 강화 in `ecs-instance-finder.sh`

## Final Phase: Polish & Cross-Cutting Concerns

*   [ ] T022 [P] 빈 목록(프로필, 클러스터, 태스크)에 대한 에러 처리 및 사용자 피드백 개선 in `ecs-instance-finder.sh`
*   [ ] T023 [P] 전반적인 오류 메시지 및 사용자 피드백 개선 in `ecs-instance-finder.sh`
*   [ ] T024 [P] 스크립트 코드 가독성 및 주석 개선 in `ecs-instance-finder.sh`

## Dependencies

*   Phase 1 (Setup) -> Phase 2 (Foundational Tasks)
*   Phase 2 (Foundational Tasks) -> Phase 3 (User Story 1)
*   Phase 3 (User Story 1) -> Phase 4 (User Story 2)

## Parallel Execution Examples

*   **Phase 2**: T003, T004, T005, T006, T007, T008, T009는 서로 독립적으로 구현될 수 있습니다.
*   **Phase 3**: T010부터 T019까지는 순차적으로 진행되어야 합니다.
*   **Phase 4**: T020, T021은 독립적으로 구현될 수 있습니다.
*   **Final Phase**: T022, T023, T024는 서로 독립적으로 구현될 수 있습니다.

## Suggested MVP Scope

User Story 1 (ECS 인스턴스 ID 찾기 및 복사)과 관련된 모든 태스크 (T010-T019)를 포함하며, Phase 1 및 Phase 2의 모든 태스크가 완료되어야 합니다.
