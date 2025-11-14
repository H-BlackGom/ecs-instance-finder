<!--
Sync Impact Report:
- Version change: None (initial creation) -> 0.1.0
- List of modified principles:
    - I. 명확한 목적과 단일 책임 (Clear Purpose and Single Responsibility)
    - II. 안전한 AWS 자격 증명 관리 (Secure AWS Credential Management)
    - III. 사용자 친화적인 인터랙션 (User-Friendly Interaction)
    - IV. 견고한 데이터 처리 및 파싱 (Robust Data Processing and Parsing)
    - V. 출력의 명확성과 클립보드 통합 (Clear Output and Clipboard Integration)
- Added sections:
    - 기술 스택 및 도구 (Technology Stack & Tools)
    - 개발 및 검토 프로세스 (Development & Review Process)
- Removed sections: None
- Templates requiring updates:
    - .specify/templates/plan-template.md: ⚠ pending (manual review needed for alignment with new principles)
    - .specify/templates/spec-template.md: ⚠ pending (manual review needed for alignment with new principles)
    - .specify/templates/tasks-template.md: ⚠ pending (manual review needed for alignment with new principles)
    - .specify/templates/commands/*.md: ⚠ pending (manual review needed for outdated references)
    - README.md: ⚠ pending (manual review needed for runtime guidance)
- Follow-up TODOs: None
-->
# ECS 인스턴스 파인더 Constitution

## 핵심 원칙

### I. 명확한 목적과 단일 책임
각 스크립트 또는 함수는 명확하고 단일한 목적을 가져야 합니다. 복잡한 로직은 작은 함수로 분리하여 재사용성과 가독성을 높입니다.
**근거**: 스크립트의 유지보수성을 향상시키고, 오류 발생 시 문제 해결을 용이하게 합니다.

### II. 안전한 AWS 자격 증명 관리
AWS 자격 증명은 `aws-vault`를 통해 안전하게 관리하고 사용해야 합니다. 스크립트 내에 하드코딩된 자격 증명은 허용되지 않습니다.
**근거**: 보안 취약점을 방지하고, AWS 리소스에 대한 접근을 통제합니다.

### III. 사용자 친화적인 인터랙션
`fzf`를 활용하여 사용자에게 클러스터, 서비스, 태스크 선택 등 인터랙티브하고 직관적인 선택 환경을 제공해야 합니다.
**근거**: 스크립트의 사용성을 높이고, 휴먼 에러를 줄입니다.

### IV. 견고한 데이터 처리 및 파싱
`jq`를 사용하여 AWS CLI 출력과 같은 JSON 데이터를 안정적으로 파싱하고 처리해야 합니다. 오류 처리 로직을 포함하여 예상치 못한 데이터 형식에 대비합니다.
**근거**: 스크립트의 신뢰성을 확보하고, 데이터 처리 과정에서의 오류를 최소화합니다.

### V. 출력의 명확성과 클립보드 통합
스크립트의 최종 출력은 사용자에게 필요한 정보를 명확하게 전달해야 합니다. 특히, 인스턴스 ID와 같은 핵심 정보는 클립보드에 자동으로 복사되어야 합니다.
**근거**: 사용자의 편의성을 극대화하고, 수동 복사/붙여넣기 과정에서 발생할 수 있는 오류를 방지합니다.

## 기술 스택 및 도구

*   **AWS CLI**: AWS 서비스와의 상호작용을 위한 공식 명령줄 인터페이스.
*   **aws-vault**: AWS 자격 증명을 안전하게 저장하고 관리하기 위한 도구.
*   **fzf**: 인터랙티브 필터링 및 선택을 위한 명령줄 퍼지 파인더.
*   **jq**: JSON 데이터를 처리하고 파싱하기 위한 명령줄 프로세서.
*   **Bash**: 스크립트 실행 환경.
*   **xclip/pbcopy**: 클립보드 통합을 위한 유틸리티 (OS에 따라 선택적 사용).

## 개발 및 검토 프로세스

*   **코드 가독성**: 모든 스크립트는 명확하고 이해하기 쉬운 코드로 작성되어야 합니다. 적절한 주석과 변수명 사용을 권장합니다.
*   **오류 처리**: 스크립트는 예상치 못한 오류 상황에 대비하여 적절한 오류 처리 로직을 포함해야 합니다.
*   **테스트**: 핵심 로직에 대한 단위 테스트 또는 통합 테스트를 고려합니다 (필요시).
*   **코드 리뷰**: 모든 변경 사항은 최소 한 명의 동료 개발자에 의해 코드 리뷰를 거쳐야 합니다.

## 거버넌스

이 헌법은 프로젝트의 모든 개발 활동에 우선합니다.
모든 풀 리퀘스트(PR) 및 코드 리뷰는 이 헌법의 원칙 준수 여부를 확인해야 합니다.
헌법 개정은 문서화된 제안, 팀 승인, 그리고 필요한 경우 기존 구현에 대한 마이그레이션 계획을 수반해야 합니다.
복잡성은 반드시 정당화되어야 하며, 단순성을 추구합니다.
런타임 개발 지침은 `README.md` 또는 별도의 `docs/` 디렉토리에서 제공될 수 있습니다.

**버전**: 0.1.0 | **비준일**: 2025-11-14 | **최종 개정일**: 2025-11-14