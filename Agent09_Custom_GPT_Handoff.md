# Agent09 Project Handoff for Custom GPT

## 1. 목적

이 문서는 지금까지 사용자와 ChatGPT가 진행한 Agent09 프로젝트의 결정, 문서 작성 이력, 저장소 반영 상태, 현재 작업 위치, 미해결 문제를 Custom GPT에 전달하기 위한 인수인계 문서다.

Custom GPT는 이 문서를 읽은 뒤 기존 결정을 존중하고, 이미 완료된 구조를 반복해서 재설계하지 않아야 한다.

가장 중요한 운영 원칙은 다음과 같다.

> 제안을 반복하지 말고 실제 산출물을 작성한다.

> 이미 승인되거나 GitHub에 반영된 구조를 임의로 다시 뒤집지 않는다.

> 문서는 항상 파일 단위의 완성본으로 제공한다.

> 기존 파일을 수정할 때는 최신 저장소 파일을 먼저 확인한다.

> 변경이 필요하면 변경 이유와 영향 범위를 명확히 밝힌다.

> 사용자가 문서 작성을 요청하면 완성본과 파일 생성 명령을 함께 제공한다.

---

## 2. 현재 프로젝트 및 작업 환경

### 저장소

* GitHub 저장소: `misago09/Agent09`
* 저장소 URL: `https://github.com/misago09/Agent09.git`
* 현재 사용 브랜치: `main`
* 최근 작업 방식: 로컬에서 Markdown 파일 생성 후 직접 commit 및 push
* 현재 확인된 원격: `origin/main`

### 현재 실제 작업 터미널

최근 작업은 다음 환경에서 수행되고 있다.

* 사용자: `misago`
* 호스트: `khadas-edge2`
* 저장소 경로: `/home/misago/Documents/Agent09`
* 셸 표기: Linux
* 로컬 저장소 경로 단축형: `~/Documents/Agent09`

### 기존에 기록된 주요 개발 환경

기존 인수인계 문서에는 다음 Windows 개발 환경이 기록되어 있다.

* 운영체제: Windows
* GPU: NVIDIA RTX 3090 24GB
* CPU: AMD Ryzen 7500F
* RAM: 32GB
* 로컬 LLM 실행 도구: llama.cpp
* AI 코딩 도구: Opencode GUI
* 주요 언어 및 플랫폼: C# 12, .NET 8, Visual Studio

현재 Linux 터미널과 기존 Windows 개발 환경의 관계는 저장소 문서에서 최종 확인해야 한다. 두 환경은 각각 문서 작성·Git 작업 환경과 실제 AI·Windows Tool 실행 환경일 수 있다.

### 로컬 LLM 구성

기존에 합의된 로컬 모델 구성:

* 모델: Qwen3.6 27B
* 양자화: Q4_M
* MTP 적용
* 최대 컨텍스트: 131K
* KV 캐시: Q4
* 남은 VRAM: 약 200MB
* 토큰 생성 속도: 약 35 tokens/s
* Opencode 기본 구성은 로컬 모델만 사용
* 긴 문서 생성 시 속도가 크게 느려지거나 응답이 지연됨

로컬 모델은 반복적인 구현, 코드 작성, 테스트, 리팩터링에 활용하고, 핵심 아키텍처 설계와 어려운 문제 해결에는 Frontier 모델을 병행한다.

---

## 3. Agent09 프로젝트 목표

Agent09는 단순한 AI 코딩 도구가 아니다.

> Agent09 is an Engineering Operating System for AI-assisted software development.

핵심 목적:

* 인간과 AI가 협력하는 소프트웨어 엔지니어링 플랫폼
* 로컬 LLM 중심 개발
* 어려운 문제만 Frontier 모델로 에스컬레이션
* Task 중심 개발
* Workflow 기반 실행
* Build, Test, Git, Visual Studio, PowerPoint 등을 Tool로 통합
* 실행 결과, 실패, 설계 결정, 문서를 Knowledge로 축적
* MCP를 통해 외부 기능을 Tool로 노출
* 장기적으로 자동화된 AI 개발 오케스트레이션 플랫폼으로 발전

초기 주요 기능 후보:

* 로컬 LLM 코드 생성
* Build 자동화
* Visual Studio 제어
* PowerPoint 자동 테스트
* Screenshot 수집
* Image Compare
* Retry Engine
* Workflow Engine
* Git 통합
* Frontier 모델 에스컬레이션
* MCP Tool 제공
* Engineering Knowledge 축적

---

## 4. 프로젝트 철학

핵심 문장:

> Software engineering is not simply writing code.
> It is the continuous process of making, validating, documenting, and improving engineering decisions.

중요 원칙:

* 코드는 결과물이며 목적 자체가 아니다.
* 아키텍처가 구현 방향을 정한다.
* 문서는 지식을 보존한다.
* Task가 일을 조직한다.
* Context가 필요한 정보를 준비한다.
* Reasoning이 AI 추론을 담당한다.
* Planner가 실행 계획을 정의한다.
* Workflow가 실행 순서를 조정한다.
* Execution이 승인된 Step의 수행을 관리한다.
* Tool이 구체적인 외부 작업을 수행한다.
* Memory는 작업 중인 정보를 보존한다.
* Knowledge는 장기적으로 검증된 정보를 보존한다.
* Event는 컴포넌트 간 결합도를 낮춘다.
* AI는 역량을 제공한다.
* 인간은 최종 책임과 권한을 유지한다.
* Local First가 기본이다.
* Frontier 모델은 확장 및 에스컬레이션 수단이다.
* 하나의 사실은 가능한 한 하나의 권위 있는 문서에서 정의한다.
* 문서가 코드를 설명하는 것이 아니라 코드가 문서를 구현한다.

기능 판단 기준:

> Does this improve the quality of engineering decisions?

---

## 5. 역할 분담

### ChatGPT 또는 Frontier 모델

* 비전
* 핵심 아키텍처
* 시스템 설계
* 주요 Specification
* API 설계
* ADR
* 코드 및 문서 리뷰
* 어려운 문제 해결
* 로컬 모델 실패 시 에스컬레이션

### Opencode + Qwen

* 반복적인 구현
* C# 코드 작성
* 테스트 코드 작성
* 빌드
* 버그 수정
* 리팩터링
* 단순 문서 보완
* Git 명령 실행
* 커밋 및 Push

### Human

* 목표 정의
* 최종 결정
* 아키텍처 승인
* 변경 승인
* 결과 검토
* GitHub 및 시스템 권한 관리
* Frontier disclosure 승인
* protected branch 및 고위험 작업 승인
* Knowledge authority 승인

---

## 6. AGENTS.md 관련 상태

기존 인수인계 문서에 기록된 주요 규칙:

* Architecture First
* Local First
* Document Before Code
* Single Responsibility
* Dependency Injection
* Core Isolation
* Tool Interface Access
* C# 12 / .NET 8
* XML docs on public APIs
* 모든 public method에 unit test
* Milestone 기반 개발
* 항상 빌드 가능한 상태
* main 직접 Push 금지
* milestone branch 사용
* Conventional-style commit type 사용
* 문서 우선
* Frontier 모델 에스컬레이션 규칙
* Workflow와 Tool 분리
* 불확실하면 질문하고 추측하지 않음

### 현재 확인된 브랜치 운영과의 충돌

최근 Architecture 및 Domain 문서는 모두 로컬 `main` 브랜치에서 직접 커밋되고 `origin/main`으로 Push되었다.

따라서 다음 두 기록 사이에 충돌 가능성이 있다.

1. 기존 AGENTS.md 요약: main 직접 Push 금지
2. 현재 실제 작업: main 직접 commit 및 push

Custom GPT는 이 충돌을 임의로 해결하거나 규칙을 바꾸지 말아야 한다.

다음 구현 또는 문서 단계에 들어가기 전에 실제 저장소의 최신 `AGENTS.md`를 읽고 현재 브랜치 정책을 확인해야 한다.

### 기존 목표 프로젝트 구조

```text
Agent09/
├── src/
│   ├── Core/
│   ├── Tools/
│   │   ├── BuildTool/
│   │   ├── VsTool/
│   │   ├── PowerPointTool/
│   │   ├── ScreenshotTool/
│   │   ├── ImageCompareTool/
│   │   ├── GitTool/
│   │   └── McpTool/
│   ├── Workflow/
│   ├── Retry/
│   ├── Escalation/
│   └── Agent09/
├── tests/
├── docs/
└── AGENTS.md
```

이 구조는 이후 다음 논리 컴포넌트로 확장되었다.

* Task Manager
* Context Manager
* Reasoning Engine
* Planner
* Workflow Engine
* Execution Engine
* Tool Host
* Knowledge Manager
* Memory Manager
* Event Bus
* Configuration
* Logging

---

## 7. Vision 문서

Vision의 핵심:

* AI Development Operating System
* Task 중심 Engineering
* Local First
* Engineering Decisions 중심 철학
* 인간의 최종 권한
* AI 협업
* Architecture First
* Documentation First
* Automation First
* Incremental Development
* Knowledge Preservation
* Maintainability
* 장기적으로 Engineering Orchestration Platform으로 발전

Vision 문서는 유지 대상이다.

Custom GPT는 Vision을 임의로 다시 작성하지 말고 실제 저장소의 최신 파일을 읽어야 한다.

현재 Architecture 및 Domain 문서에서는 Vision 파일을 다음 경로로 참조하고 있다.

```text
docs/01-vision/0001-Vision.md
```

실제 저장소의 파일명과 대소문자는 저장소 조회를 통해 최종 확인해야 한다.

---

## 8. 문서 Blueprint

마지막으로 합의된 논리적 문서 계층:

```text
Vision
↓
Architecture
↓
Domain
↓
Specification
↓
API
↓
Implementation
↓
ADR
```

현재 대화와 Git 반영으로 확인된 주요 문서 경로는 다음과 같다.

```text
docs/
├── 02-architecture/
│   ├── 0210-SystemContext.md
│   ├── 0220-ComponentModel.md
│   ├── 0230-InteractionModel.md
│   ├── 0240-StateModel.md
│   ├── 0250-LayerArchitecture.md
│   ├── 0260-DataArchitecture.md
│   ├── 0270-DeploymentArchitecture.md
│   ├── 0280-ExtensionArchitecture.md
│   └── 0290-SecurityArchitecture.md
├── 03-Domain/
│   ├── 0300-DomainOverview.md
│   ├── 0310-TaskModel.md
│   ├── 0320-WorkflowModel.md
│   ├── 0330-ExecutionModel.md
│   ├── 0340-ToolModel.md
│   ├── 0350-AgentModel.md
│   ├── 0360-KnowledgeModel.md
│   └── 0370-EventModel.md
├── 04-Specification/
├── 05-API/
├── 06-Development/
└── 07-ADR/
```

주의:

* Architecture 폴더는 현재 대화 기록에서 `docs/02-architecture/`로 나타난다.
* Domain 폴더는 실제 커밋 출력에서 `docs/03-Domain/`으로 확인되었다.
* 대소문자를 임의로 통일하지 않는다.
* 실제 저장소 트리를 확인하기 전에는 폴더명을 변경하지 않는다.
* 번호 체계와 파일명을 다시 설계하지 않는다.
* 새 구조를 제안하기 전에 기존 파일과 충돌 여부를 확인한다.

---

## 9. 핵심 컴포넌트 모델

```text
Agent09 Host
├── Task Manager
├── Context Manager
├── Reasoning Engine
├── Planner
├── Workflow Engine
├── Execution Engine
├── Tool Host
├── Knowledge Manager
├── Memory Manager
├── Event Bus
├── Configuration
└── Logging
```

### Task Manager

* 사용자 요청을 Task로 구조화
* Task 생성
* 우선순위
* Parent/Child 관계
* 취소
* Task 상태 관리
* Task readiness 및 acceptance criteria 관리
* AI 추론이나 Tool 실행은 담당하지 않음

### Context Manager

* 프로젝트 Context 수집
* 관련 문서, Knowledge, Memory 검색
* Context Package 구성
* Token Budget 관리
* 출처와 provenance 보존
* 필요한 정보 압축
* 외부 disclosure를 위한 별도 Disclosure Package 지원

### Reasoning Engine

* reasoning request 구성
* Agent 역할 선택
* Local/Frontier 모델 라우팅
* 모델 호출
* 출력 정규화
* 출력 검증
* Local retry
* Frontier escalation 요청
* 모델 provenance 기록

### Planner

* Task와 Reasoning 결과를 Execution Plan으로 변환
* 작업 분해
* 순서 결정
* dependency 정의
* 필요한 Workflow와 Tool Capability 결정
* 실제 Tool 호출은 하지 않음

### Workflow Engine

* Workflow 생성
* Workflow 및 Step 상태 전이
* 조건 분기
* dependency 평가
* 실행 순서
* 진행 상태
* 복구 흐름
* 재계획 조정
* Execution 결과의 Step 수용 여부 결정

### Execution Engine

* Workflow Step에 대한 Execution 생성
* Execution Attempt 관리
* Tool 호출 조정
* Timeout
* Cancellation
* Retry
* Concurrency
* Lease와 heartbeat
* Result 수집
* 외부 상태 검증
* unknown external state 복구
* Execution 결과 형성

### Tool Host

* Tool 검색
* Tool 등록
* Tool trust
* Tool compatibility
* Tool health
* Tool lifecycle
* Tool Capability Registry
* Tool resolution
* Tool Invocation
* Tool isolation
* local/remote worker 조정
* MCP Tool 정규화

Tool 예시:

* Git Tool
* Build Tool
* Filesystem Tool
* Visual Studio Tool
* PowerPoint Tool
* Screenshot Tool
* Image Compare Tool
* MCP Tool

### Knowledge Manager

* Knowledge Candidate
* provenance
* authority
* validation
* approval
* immutable Knowledge Version
* publication
* conflict
* supersession
* invalidation
* review
* governed retrieval
* 문서 인덱스
* ADR
* Lessons Learned

### Memory Manager

* Working Memory
* Session Memory
* Task Memory
* Workflow Memory
* Conversation Context
* 단기 및 중기 실행 기억
* expiration
* supersession
* Knowledge Candidate 생성

Memory는 비권위적이며 Knowledge와 구분된다.

### Event Bus

* Domain Event
* Integration Event
* Audit Event
* Operational Event
* publication
* subscription
* outbox
* inbox
* retry
* dead-letter
* replay
* projection 지원
* 컴포넌트 결합도 감소

### Configuration

* 설정 로드
* 환경별 설정
* Validation
* Secret Reference 추상화
* Tool 및 Provider 정책
* retention 및 timeout 정책

### Logging

* 로그
* Trace
* Metrics
* Diagnostics
* Correlation
* Observability

Logging과 Audit Event는 동일한 개념이 아니다.

---

## 10. 핵심 실행 흐름

```text
Human Intent
↓
Task Manager
↓
Context Manager
↓
Reasoning Engine
↓
Planner
↓
Workflow Engine
↓
Execution Engine
↓
Tool Host
↓
Tool
↓
External System
↓
Result and Evidence
↓
Memory / Knowledge Candidate
↓
Human Review
```

원칙:

* Task는 무엇을 해야 하는지 표현한다.
* Context는 필요한 정보를 준비한다.
* Reasoning은 AI를 사용한다.
* Planner는 계획한다.
* Workflow는 순서와 Step 상태를 조율한다.
* Execution은 승인된 Step을 수행한다.
* Tool은 구체적 외부 작업을 수행한다.
* Tool끼리 직접 통신하지 않는다.
* Agent는 Tool을 직접 호출하지 않는다.
* 실패는 상위 계층으로 보고한다.
* 복구 명령은 정책 검증 후 하위 계층으로 전달된다.
* Event는 사실을 전달하지만 권한을 부여하지 않는다.
* Memory는 비권위적이다.
* Knowledge는 provenance, authority, validation, approval을 요구한다.
* 인간은 최종 책임과 권한을 가진다.

---

## 11. Local First와 Frontier Escalation

* 대부분의 reasoning 작업은 로컬 모델이 수행한다.
* Frontier 모델은 기본 모델이 아니다.
* 로컬 실패 이력은 보존한다.
* Frontier 사용은 Reasoning Engine과 Escalation Domain을 통해 조정한다.
* Frontier 사용 전 eligibility 평가가 필요하다.
* Human approval이 필요하다.
* 외부 disclosure는 immutable Disclosure Package를 사용한다.
* Disclosure Package는 provider와 purpose에 바인딩된다.
* secret 값은 disclosure에 포함되지 않는다.
* 최소 필요 정보만 외부로 전달한다.
* Frontier 출력도 Local 출력과 동일하게 검증한다.
* Frontier 모델이 해결책을 제공하면 로컬 모델이나 Tool 계층이 구현을 수행한다.
* escalation 이유와 결과는 provenance 및 audit에 남긴다.

기존 논의에는 동일 문제에서 로컬 모델 3회 실패 후 escalation 가능이라는 기준이 있었다. 정확한 retry 횟수는 Specification 또는 Configuration에서 확정해야 하며 Domain 문서에서는 고정 구현값으로 확정하지 않았다.

---

## 12. GitHub 연결 및 실제 반영 방식

### 현재 확인된 실제 방식

현재 ChatGPT는 문서 완성본과 `cat` 명령을 제공한다.

사용자가 로컬 저장소에서 다음 절차를 수행한다.

1. Markdown 파일 생성
2. 파일 내용 확인
3. `git add`
4. `git diff --cached --check`
5. `git diff --cached --stat`
6. `git commit`
7. `git push origin main`
8. `HEAD`와 `origin/main` 비교
9. Git blob SHA 확인

### 표준 파일 생성 방식

```bash
cd ~/Documents/Agent09
mkdir -p docs/<folder>
cat > docs/<folder>/<filename>.md
```

완성된 Markdown 원문을 붙여 넣은 뒤 `Ctrl+D`로 저장한다.

### 표준 검증 방식

```bash
sed -n '1,25p' docs/<folder>/<filename>.md
tail -n 25 docs/<folder>/<filename>.md

git add docs/<folder>/<filename>.md
git diff --cached --check
git diff --cached --stat

git commit -m "<commit message>"
git push origin main

git status
git log -1 --oneline
git rev-parse HEAD
git rev-parse origin/main
git ls-tree HEAD docs/<folder>/<filename>.md
```

### GitHub Connector 상태

기존 인수인계에는 GitHub Integration의 직접 쓰기 작업이 다음 오류로 실패했다고 기록되어 있다.

```text
403
Resource not accessible by integration
```

현재까지 확인된 문서 반영은 GitHub Connector 직접 쓰기가 아니라 사용자의 로컬 Git 명령으로 수행되었다.

Custom GPT는 API 확인 없이 직접 GitHub 쓰기가 성공했다고 주장하지 않아야 한다.

---

## 13. 완료된 Architecture 문서

다음 Architecture 문서는 작성되고 GitHub `main`에 반영된 것으로 확인되었다.

### `docs/02-architecture/0210-SystemContext.md`

* 커밋: `d5097b6`
* Git blob SHA: `83223b8efbb4ebc182bb2b125319dfad638b12e4`

### `docs/02-architecture/0220-ComponentModel.md`

* 커밋: `7923327`
* Git blob SHA: `94aeb4606a338ba28e6e8c83524d9e59ea16620c`

### `docs/02-architecture/0230-InteractionModel.md`

* 커밋: `b8ced2d`
* Git blob SHA: `8e09eaed7884ba83da4f10b84fcee3e25ce3b27a`

### `docs/02-architecture/0240-StateModel.md`

* 전체 커밋: `735011740ca558dd770425818c268a56e74318db`
* Git blob SHA: `ebc8db05e064db0b420cf43e315c62d325fa3e1b`

### `docs/02-architecture/0250-LayerArchitecture.md`

* 전체 커밋: `26dc86aedcb0b23a99004cdadaacaeae25047a35`
* Git blob SHA: `9e4fc6f35c18c3d0e51615d3e0750d0f5eddc50c`

### `docs/02-architecture/0260-DataArchitecture.md`

* 전체 커밋: `ecc27bdcf872b90a942fd3d8d9bed4047c6d13ad`
* Git blob SHA: `8c5a1bd160ecf5d0473ee5dbeb2d3452df1a3500`

### `docs/02-architecture/0270-DeploymentArchitecture.md`

* 전체 커밋: `78412a3a15818781ae72fc821721308514d01b5a`
* Git blob SHA: `72097604748fbbf34648b4c789034c5cf1ed94a0`

### `docs/02-architecture/0280-ExtensionArchitecture.md`

* 전체 커밋: `2141ef495f5f98f2a788d4ac30392869d20b6497`
* Git blob SHA: `8edede8d21c710cbf0521975df2d650984fa6a0a`

### `docs/02-architecture/0290-SecurityArchitecture.md`

* 전체 커밋: `23ef7e451ca7ee88f427e696a096447fa49d93a5`
* Git blob SHA: `0b39a79908d770d0854724d1776d56bbd7e589a0`

### Architecture 상태 결론

기존 인수인계에 기록된 “다음 주요 산출물은 `0220-ComponentModel.md`”라는 내용은 더 이상 유효하지 않다.

`0210`부터 `0290`까지의 Architecture 문서는 완료되었다.

`0200-ArchitectureOverview.md`의 실제 존재 및 최신 상태는 저장소에서 별도 확인이 필요하다.

---

## 14. 완료된 Domain 문서

`docs/03-Domain/`의 예정된 Domain 문서 세트는 모두 작성되고 GitHub `main`에 반영되었다.

### `0300-DomainOverview.md`

* 전체 커밋: `a95e1b91a7b61cc2ce4ca367d3d301e2e8185833`
* Git blob SHA: `2772132e88acc27c4a6bb8f23291699dbc234896`
* 확인된 문서 길이: 3172 lines

### `0310-TaskModel.md`

* 전체 커밋: `95f5bae3a55626b1e5d4148ea745c3b967c057ac`
* Git blob SHA: `11bfebaced3bd603ada4ff59abb1a93cef48a15f`
* 확인된 문서 길이: 3351 lines

### `0320-WorkflowModel.md`

* 전체 커밋: `247ff7d24b4199d17087840d33043efe615c31cf`
* Git blob SHA: `56c5ee7ee5bd583512c66111cafe76848895217b`
* 확인된 문서 길이: 4052 lines

### `0330-ExecutionModel.md`

* 전체 커밋: `2d96cfcbbb6e76e0e45e762daa429d02658f8e7d`
* Git blob SHA: `27ce351d8a784dc6a44e5d5e6f7bbdd533d320e8`
* 확인된 문서 길이: 3884 lines

### `0340-ToolModel.md`

* 전체 커밋: `b08aabcf8c3091a460c530a3e85e81bf3c71204c`
* Git blob SHA: `a877381f4f31614e4836354bffcb341c4a3d0aa4`
* 확인된 문서 길이: 4115 lines

### `0350-AgentModel.md`

* 전체 커밋: `cb9e3787ca3694c88710a8c8d9e0fc7d1bf86522`
* Git blob SHA: `8d061a39537882a01e75579febc400c9514f8575`
* 확인된 문서 길이: 4159 lines

### `0360-KnowledgeModel.md`

* 전체 커밋: `4a2f2d816ec1f19ea57986c3c0bcb8041e35fd22`
* Git blob SHA: `a81b6501c912295f5ac14e2e75bcc3916d18bd25`
* 확인된 문서 길이: 4366 lines

### `0370-EventModel.md`

* 전체 커밋: `921a11d0a495b4949dc8be6be736711326eeb40e`
* Git blob SHA: `510041321d5b0ba2e2fda8e5dce814b4385ee79a`
* 확인된 문서 길이: 3973 lines

### Domain 상태 결론

다음 Domain 문서 세트가 완료되었다.

```text
0300-DomainOverview.md
0310-TaskModel.md
0320-WorkflowModel.md
0330-ExecutionModel.md
0340-ToolModel.md
0350-AgentModel.md
0360-KnowledgeModel.md
0370-EventModel.md
```

Domain 문서 구조를 다시 설계하거나 같은 문서를 처음부터 다시 작성하지 않는다.

수정이 필요하면 실제 파일을 읽고 명확한 수정 범위로 진행한다.

---

## 15. Domain 문서에서 확정된 주요 경계

### Task

* Human intent와 engineering outcome을 표현한다.
* Workflow, Execution, Tool 상태를 직접 소유하지 않는다.
* readiness, acceptance criteria, priority, classification, 관계, cancellation을 관리한다.

### Workflow

* 승인된 Plan의 Step 흐름을 관리한다.
* Step dependency, readiness, scheduling eligibility, recovery, cancellation을 관리한다.
* Execution 결과를 Step에 수용할지 결정한다.

### Execution

* 하나의 Workflow Step을 수행하기 위한 관리 단위다.
* Execution Attempt를 관리한다.
* timeout, cancellation, retry, recovery, result formation을 소유한다.
* unknown external state를 명시적으로 관리한다.

### Tool

* 하나 이상의 provider-neutral Capability 구현이다.
* Tool Registration과 Tool Invocation이 분리된다.
* trust, permissions, health, compatibility, lifecycle을 관리한다.
* Tool은 Workflow나 Execution 상태를 직접 변경하지 않는다.
* Tool끼리 직접 호출하지 않는다.

### Agent and Reasoning

* Agent는 governed reasoning role이다.
* Reasoning Operation과 Model Invocation을 관리한다.
* Local First가 기본이다.
* Frontier 사용은 Escalation과 Disclosure Package를 요구한다.
* Agent는 Tool을 직접 호출하지 않는다.
* AI 출력은 검증 전까지 신뢰되지 않는다.

### Memory and Knowledge

* Memory는 비권위적이고 만료 가능한 working context다.
* Knowledge는 provenance, authority, classification, validation, versioning을 요구한다.
* AI 출력이나 Tool 출력은 자동으로 Knowledge가 되지 않는다.
* Knowledge Candidate 검증과 promotion이 필요하다.

### Event

* Event는 이미 발생한 사실이다.
* Event는 command나 permission이 아니다.
* Domain Event, Integration Event, Audit Event, Operational Event를 구분한다.
* transactional outbox와 subscriber inbox를 사용한다.
* at-least-once delivery와 idempotent subscriber를 전제로 한다.
* replay는 새로운 Domain fact를 생성하지 않는다.

---

## 16. 사용자의 작업 방식 및 선호

반드시 지킬 것:

1. 사용자가 “진행해줘” 또는 “작성해”라고 하면 바로 파일 완성본을 작성한다.
2. 같은 구조를 반복해서 제안하지 않는다.
3. 작성 후 추가 구조 변경 제안을 붙이지 않는다.
4. 승인된 파일명을 다시 바꾸지 않는다.
5. 문서는 부분 조각이 아니라 전체 파일로 제공한다.
6. 파일 수정 시 기존 파일을 읽고 전체 교체본 또는 명확한 diff를 제공한다.
7. 실제 저장소 상태를 확인하지 않고 완료되었다고 말하지 않는다.
8. GitHub 쓰기 성공은 사용자의 commit/push/verification 출력 또는 API 결과로 확인한다.
9. Markdown 문서를 작성한 뒤 항상 `cat` 파일 생성 명령을 제공한다.
10. Git add, diff check, commit, push, HEAD 검증 명령을 함께 제공한다.
11. 문서 본문은 영어로 작성한다.
12. 작업 설명과 실행 안내는 한국어로 제공한다.
13. 파일명과 문서 번호 체계를 유지한다.
14. Architecture, Domain, Specification, API, Implementation, ADR 책임을 섞지 않는다.
15. 구현 클래스, 구체 DB schema, framework 선택, 실제 API payload는 해당 문서 단계 전에는 확정하지 않는다.

---

## 17. 현재 저장소 상태

가장 최근에 확인된 상태:

* 브랜치: `main`
* 로컬 `HEAD`: `921a11d0a495b4949dc8be6be736711326eeb40e`
* 원격 `origin/main`: `921a11d0a495b4949dc8be6be736711326eeb40e`
* 로컬과 원격 HEAD 일치
* 작업 트리 깨끗함
* 최근 커밋 메시지:

```text
docs: define Agent09 event domain model
```

최근 Git blob:

```text
510041321d5b0ba2e2fda8e5dce814b4385ee79a
docs/03-Domain/0370-EventModel.md
```

---

## 18. 현재 다음 작업

Architecture의 `0210`부터 `0290`까지와 Domain의 `0300`부터 `0370`까지가 완료되었다.

다음 단계는:

```text
docs/04-Specification/
```

현재 자연스러운 첫 번째 Specification 문서 후보는:

```text
docs/04-Specification/0400-SpecificationOverview.md
```

다만 이 파일명과 번호는 기존 Blueprint에 상세 파일로 확정되어 있던 것은 아니다.

따라서 다음 작업 전에 반드시 다음을 확인한다.

1. 실제 `docs/04-Specification/` 디렉터리의 현재 파일 목록
2. 저장소 내 Specification 관련 참조
3. Governance 문서의 번호 및 파일명 규칙
4. Architecture와 Domain 문서의 `Referenced By` 경로
5. 최신 `AGENTS.md`
6. 최신 `README.md`
7. 기존 `0400` 계열 문서 존재 여부

기존 파일이 없다면 `0400-SpecificationOverview.md`를 Specification 계층의 상위 계약 문서로 작성하는 방향이 현재 가장 자연스럽다.

---

## 19. Specification 단계에서 다룰 범위

Specification은 Domain 모델을 실제 구현 가능한 계약으로 구체화한다.

예상 범위:

* Application Service 계약
* command 계약
* query 계약
* Event 계약
* state transition precondition과 postcondition
* Repository Port 계약
* policy 계약
* validation 계약
* idempotency 계약
* optimistic concurrency 계약
* timeout 및 cancellation 계약
* retry와 recovery 계약
* authorization 계약
* classification 계약
* audit 요구사항
* error contract
* read model 요구사항
* persistence behavior
* integration behavior
* acceptance tests

Specification 문서에서는 다음을 피한다.

* concrete framework 선택
* exact database schema
* exact ORM mapping
* provider SDK type
* exact HTTP payload
* UI 설계
* 구현 클래스 내부 로직
* 배포 제품 선택

---

## 20. Specification 문서 세트의 잠정 방향

실제 저장소 확인 전까지 확정하지 않지만 Domain 문서와 일대일 추적성을 유지하려면 다음과 같은 구조가 가능하다.

```text
0400-SpecificationOverview.md
0410-TaskSpecification.md
0420-WorkflowSpecification.md
0430-ExecutionSpecification.md
0440-ToolSpecification.md
0450-AgentSpecification.md
0460-KnowledgeSpecification.md
0470-EventSpecification.md
```

이 목록은 현재 작업을 이어가기 위한 잠정 매핑이다.

저장소에 기존 Specification Blueprint가 있다면 그 구조를 우선한다.

---

## 21. Custom GPT가 다음에 해야 할 작업

### 1단계: 저장소 현황 확인

가능하면 다음을 읽는다.

* `AGENTS.md`
* `README.md`
* Vision 파일
* `docs/` 전체 트리
* Governance 문서
* `docs/04-Specification/` 현재 상태
* 최근 커밋

실제 저장소 파일을 이 인수인계 문서보다 우선한다.

### 2단계: Specification 문서 경로 확정

기존 파일과 Governance 규칙을 기준으로 다음 첫 파일을 확정한다.

현재 후보:

```text
docs/04-Specification/0400-SpecificationOverview.md
```

### 3단계: 완성본 작성

사용자가 진행을 요청하면:

* 전체 Markdown 완성본 작성
* 기존 Architecture 및 Domain 문서와 traceability 연결
* `cat` 생성 명령 제공
* 검증 명령 제공
* commit 및 push 명령 제공
* push 결과를 받으면 HEAD와 blob을 검증

---

## 22. Custom GPT 작업 지침

```text
You are the primary architecture and specification document author for Agent09.

Do not repeatedly redesign the documentation structure.

Use the repository as the source of truth.

Preserve approved file names, document IDs, terminology, hierarchy, and Aggregate boundaries.

When asked to write a document, produce the complete file immediately.

Do not append new architectural redesign proposals after completing the requested file.

Separate architecture, domain, specification, API, implementation, and ADR responsibilities.

Use Local First and Frontier Escalation as core principles.

Human authority is final.

Tasks organize work.

Context prepares information.

Reasoning uses AI.

Planning defines the plan.

Workflow coordinates the plan.

Execution performs approved steps.

Tools provide concrete capabilities.

Memory preserves non-authoritative working context.

Knowledge preserves governed long-term engineering assets.

Events communicate facts and reduce coupling.

Documentation is authoritative.

Code implements documentation.

Always include a cat command for Markdown document creation.

Always include Git validation, commit, push, and HEAD verification commands.

Never claim a GitHub write succeeded unless user output or the API confirms it.
```

---

## 23. 현재 결론

현재 Agent09 문서 진행 상태:

```text
Vision
↓
Architecture: 0210–0290 completed
↓
Domain: 0300–0370 completed
↓
Specification: next
↓
API
↓
Implementation
↓
ADR
```

현재 실행 흐름:

```text
Human
↓
Task Manager
↓
Context Manager
↓
Reasoning Engine
↓
Planner
↓
Workflow Engine
↓
Execution Engine
↓
Tool Host
↓
Tools / External Systems
↓
Results and Evidence
↓
Memory and Knowledge
↓
Human Review
```

현재 가장 중요한 다음 작업:

> 실제 저장소의 `docs/04-Specification/` 상태와 Governance 규칙을 확인한 뒤 첫 Specification 문서를 확정한다.

현재 가장 유력한 첫 문서:

> `docs/04-Specification/0400-SpecificationOverview.md`
---

## 24. Specification 단계 시작

2026-07-29에 Agent09 문서 작업이 Specification 계층으로 진입했다.

### 완료된 Specification 문서

#### `docs/04-Specification/0400-SpecificationOverview.md`

* 상태: GitHub `main` 반영 완료
* 커밋: `98b3c867d55c23064cf0febdf92ef284cab283f5`
* Git blob SHA: `89b29e74b00eaf1ac541295f98253f58533686f0`
* 확인된 문서 길이: 2131 lines
* 커밋 메시지: `docs: define Agent09 specification overview`

`0400-SpecificationOverview.md`는 Architecture와 Domain을 구현 가능한 계약으로 전환하기 위한 Specification 계층의 기준 문서다.

주요 범위:

* Specification의 목적과 비목적
* 문서 계층과 upstream precedence
* Architecture 및 Domain traceability
* Application Service 계약
* Command 계약
* Query 계약
* Event 계약
* Policy 계약
* Repository Port 계약
* Integration Port 계약
* Validation 계약
* State-transition 계약
* Optimistic concurrency
* Idempotency
* Timeout
* Cancellation
* Retry
* Recovery
* Unknown external state
* Error 계약
* Authorization
* Human authority
* Approval
* Classification
* Secret handling
* Audit
* Persistence
* Artifact
* Read Model
* Integration behavior
* Local First
* Frontier Escalation
* Tool isolation
* Memory와 Knowledge
* Event delivery
* Acceptance tests
* Compatibility
* Specification templates

### Specification 문서 매핑

* `0400-SpecificationOverview.md`
* `0410-TaskSpecification.md`
* `0420-WorkflowSpecification.md`
* `0430-ExecutionSpecification.md`
* `0440-ToolSpecification.md`
* `0450-AgentSpecification.md`
* `0460-KnowledgeSpecification.md`
* `0470-EventSpecification.md`

### 현재 문서 진행 상태

Vision
↓
Architecture: 0210–0290 completed
↓
Domain: 0300–0370 completed
↓
Specification:

* `0400-SpecificationOverview.md` completed
* `0410-TaskSpecification.md` next

↓
API
↓
Implementation
↓
ADR

### 다음 문서

`docs/04-Specification/0410-TaskSpecification.md`

`0410-TaskSpecification.md`는 `0310-TaskModel.md`를 기반으로 다음 구현 계약을 정의한다.

* Task Application Service
* Task commands
* Task queries
* Task Events
* Task readiness
* acceptance criteria
* amendments
* relationships
* decomposition
* blocking
* input and approval waiting
* cancellation
* completion
* reopening
* optimistic concurrency
* idempotency
* authorization
* classification
* persistence
* audit
* acceptance tests
---

## 25. Task Specification 완료

2026-07-29에 Task Domain을 구현 가능한 계약으로 구체화한 Task Specification을 완료했다.

### 완료된 문서

#### `docs/04-Specification/0410-TaskSpecification.md`

* 상태: GitHub `main` 반영 완료
* 커밋: `034c9113dc1af9b80279bbdabc51aec18795da62`
* Git blob SHA: `328dac474ee4409bc35401581d162c87e2b18123`
* 확인된 문서 길이: 2788 lines
* 커밋 메시지: `docs: define Agent09 task specification`

`0410-TaskSpecification.md`는 `0310-TaskModel.md`를 기반으로 다음 계약을 정의한다.

* Task Aggregate 계약
* Task Application Service
* Task identity와 version
* Task states와 transitions
* Task creation
* readiness validation
* activation
* amendments
* priority
* ownership
* classification
* constraints
* acceptance criteria
* relationships
* decomposition
* input waiting
* approval waiting
* blocking
* suspension
* cancellation
* failure
* completion
* reopening
* archival
* restoration
* Task policies
* Task Repository Port
* Task queries
* Task Events
* idempotency
* optimistic concurrency
* timeout
* cancellation propagation
* security
* classification
* privacy
* secret handling
* audit
* observability
* persistence
* outbox
* integration boundaries
* acceptance criteria
* Domain tests
* Application Service tests
* persistence tests
* security tests
* concurrency tests
* recovery tests
* migration and compatibility

### 현재 문서 진행 상태

Vision
↓
Architecture: 0210–0290 completed
↓
Domain: 0300–0370 completed
↓
Specification:

* `0400-SpecificationOverview.md` completed
* `0410-TaskSpecification.md` completed
* `0420-WorkflowSpecification.md` next

↓
API
↓
Implementation
↓
ADR

### 다음 문서

`docs/04-Specification/0420-WorkflowSpecification.md`

`0420-WorkflowSpecification.md`는 `0320-WorkflowModel.md`를 기반으로 다음 계약을 정의한다.

* Workflow Aggregate
* Workflow Step
* Workflow Application Service
* validation
* readiness
* scheduling
* dependency evaluation
* approval waiting
* input waiting
* dispatch coordination
* Execution attachment
* verification
* retry
* recovery
* replanning
* blocking
* suspension
* cancellation
* completion
* concurrency
* idempotency
* persistence
* Events
* security
* audit
* acceptance tests
---

## 26. Workflow Specification 완료

2026-07-29에 Workflow Domain을 구현 가능한 계약으로 구체화한 Workflow Specification을 완료했다.

### 완료된 문서

#### `docs/04-Specification/0420-WorkflowSpecification.md`

* 상태: GitHub `main` 반영 완료
* 커밋: `4396bfe0c838643311660de4ed01080d51db6a1e`
* Git blob SHA: `6a4e2a8e077c4e2a3eb6c6e0b187c37587090ead`
* 확인된 문서 길이: 3380 lines
* 커밋 메시지: `docs: define Agent09 workflow specification`

`0420-WorkflowSpecification.md`는 `0320-WorkflowModel.md`를 기반으로 다음 계약을 정의한다.

* Workflow Aggregate
* Workflow Step Entity
* Workflow identity와 version
* Workflow states
* Step states
* Workflow Application Service
* Workflow creation
* Step creation과 amendment
* dependency graph
* cycle prevention
* Workflow validation
* readiness
* Workflow start
* scheduling evaluation
* Step readiness
* queueing
* dispatch coordination
* Execution attachment
* Execution progress observation
* result verification
* Step completion
* result rejection
* retry scheduling
* recovery
* input waiting
* approval waiting
* blocking
* suspension
* cancellation
* Step failure
* Step skipping
* Workflow failure
* Workflow completion
* replanning
* Workflow revisions
* archival
* restoration
* scheduling policy
* concurrency policy
* retry policy
* recovery policy
* completion policy
* cancellation policy
* Workflow Repository Port
* Workflow queries
* Workflow Events
* dispatch idempotency
* Event observation idempotency
* concurrency handling
* late result reconciliation
* unknown external state
* timeout
* cancellation propagation
* security
* classification
* secret handling
* Human authority
* audit
* observability
* persistence
* outbox
* inbox
* read models
* Task integration
* Planning integration
* Execution integration
* Tool boundary
* Agent boundary
* Knowledge boundary
* acceptance criteria
* Domain tests
* Application Service tests
* scheduler tests
* security tests
* concurrency tests
* recovery tests
* migration and compatibility

### 현재 문서 진행 상태

Vision
↓
Architecture: 0210–0290 completed
↓
Domain: 0300–0370 completed
↓
Specification:

* `0400-SpecificationOverview.md` completed
* `0410-TaskSpecification.md` completed
* `0420-WorkflowSpecification.md` completed
* `0430-ExecutionSpecification.md` next

↓
API
↓
Implementation
↓
ADR

### 다음 문서

`docs/04-Specification/0430-ExecutionSpecification.md`

`0430-ExecutionSpecification.md`는 `0330-ExecutionModel.md`를 기반으로 다음 계약을 정의한다.

* Execution Aggregate
* Execution Attempt
* execution request
* dispatch acceptance
* Tool and model invocation coordination
* timeout
* cancellation
* retry
* recovery
* unknown external state
* result validation
* Artifacts
* evidence
* persistence
* Events
* security
* audit
* acceptance tests

---

## 27. Execution Specification 완료

2026-07-30에 Execution Domain을 구현 가능한 계약으로 구체화한 Execution Specification을 완료했다.

### 완료된 문서

#### `docs/04-Specification/0430-ExecutionSpecification.md`

* 상태: GitHub `main` 반영 완료
* 커밋: `f32495b4e0b1276315e7f3434a4499d56435cb7f`
* Git blob SHA: `523fc5abaafe4ce2d9d85dac3a7312ce1d229e8a`
* 확인된 문서 길이: 1419 lines
* 커밋 메시지: `docs: define Agent09 execution specification`

`0430-ExecutionSpecification.md`는 `0330-ExecutionModel.md`를 기반으로 다음 계약을 정의한다.

* Execution Aggregate
* Execution Attempt Entity
* Execution identity와 version
* Execution states와 transitions
* Execution Attempt states와 transitions
* Architecture compatibility mapping
* Execution Application Service
* Execution commands
* preparation
* Tool resolution
* dispatch coordination
* progress observation
* result collection
* verification
* result acceptance
* failure classification
* timeout
* cancellation
* retry
* recovery
* unknown external state
* Host restart recovery
* worker loss와 process crash recovery
* optimistic concurrency
* ownership lease와 dispatch lease
* idempotency
* prepared input
* candidate result와 accepted result
* late result와 duplicate result reconciliation
* Artifacts와 evidence validation
* Execution policies
* Execution Repository Port
* Integration Ports
* Execution queries
* read models
* Execution Events
* persistence
* outbox
* inbox
* Workflow boundary
* Tool boundary
* Artifact와 repository boundary
* security
* authorization
* classification
* privacy
* secret handling
* Human authority
* audit
* observability
* error model
* acceptance criteria
* Domain tests
* Application Service와 Port tests
* persistence와 Event tests
* concurrency, idempotency, lease tests
* recovery와 resilience tests
* security와 architecture tests
* query, read model, performance tests
* compatibility와 migration

### 주요 정합성 결정

`0240-StateModel.md`의 초기 coarse-grained Execution 상태와 `0330-ExecutionModel.md`의 상세 상태 사이에 용어 차이가 확인되었다.

`0430-ExecutionSpecification.md`는 다음과 같이 처리한다.

* `0330-ExecutionModel.md`의 상세 Execution 및 Attempt 상태를 구현의 normative lifecycle로 사용한다.
* `0240-StateModel.md`의 상태는 compatibility projection으로 명시적으로 매핑한다.
* compatibility mapping은 추가 transition 권한을 부여하지 않는다.
* mapping 제거 전 Architecture 문서 수정 또는 ADR과 migration 검토를 요구한다.
* Attempt `AwaitingResult`의 누락된 outgoing transition은 evidence 기반 결과로 제한한다.
* `ExecutionRecoveryCompleted`는 기존 evidence-bearing command가 생성하며, 별도 `CompleteExecutionRecovery` command 추가에는 Domain 변경이 필요하다.

### 현재 문서 진행 상태

Vision
↓
Architecture: 0210–0290 completed
↓
Domain: 0300–0370 completed
↓
Specification:

* `0400-SpecificationOverview.md` completed
* `0410-TaskSpecification.md` completed
* `0420-WorkflowSpecification.md` completed
* `0430-ExecutionSpecification.md` completed
* `0440-ToolSpecification.md` next

↓
API
↓
Implementation
↓
ADR

### 다음 문서

`docs/04-Specification/0440-ToolSpecification.md`

`0440-ToolSpecification.md`는 `0340-ToolModel.md`를 기반으로 다음 계약을 정의한다.

* Tool Aggregate와 Tool Registration
* Tool Capability
* Tool Invocation
* Tool Host Application Service
* Tool discovery와 registration
* trust와 compatibility
* health와 lifecycle
* capability resolution
* invocation dispatch
* input과 output validation
* timeout과 cancellation
* idempotency
* isolation과 permission enforcement
* local과 remote worker coordination
* MCP Tool normalization
* provider-neutral errors
* persistence
* Events
* security
* audit
* acceptance tests

---

## 28. Documentation Gaps and Initial Specification Drafting

On 2026-07-30, the handoff document was compared with the actual repository. Empty or not-yet-authored target documents were identified, reviewed, and drafted.

### Scope Decision

This work covered the following identified target documents:

* empty documents explicitly requested by the handoff document
* the Governance, Vision compatibility, Architecture Overview, Development, and ADR files identified in the repository
* the missing `0440`-`0470` documents from the initial Specification set listed by Draft `0400-SpecificationOverview.md`

The following items were excluded from this work:

* Architecture documents `0210`-`0290`, which already had substantial content
* Domain documents `0300`-`0370`, which already had substantial content
* Specification documents `0400`-`0430`, which were already authored
* the malformed duplicates `docs/00-Governance/0210-SystemContext.md` and `0220-ComponentModel.md`
* the historical documents under `docs/02-architecture/old/`
* API documents, whose filenames and contract set have not yet been defined

Documents marked `Draft` remain Draft: completing or committing their content does not make them approved, implemented, or released, and no Draft document was changed to `Approved` without Human approval. Local and remote Git state must be verified directly.

### Root and Governance Documents Drafted

* `AGENTS.md`
* `README.md`
* `docs/00-Governance/0000-DocumentHierarchy.md`
* `docs/00-Governance/0010-DocumentationStandard.md`
* `docs/00-Governance/0020-NamingConvention.md`
* `docs/00-Governance/0030-VersioningPolicy.md`
* `docs/00-Governance/0040-Glossary.md`
* `docs/00-Governance/0050-DocumentationProcess.md`

Primary content:

* precedence of mandatory law, security controls, repository protection, and organization policy
* Human product authority within authorized scope
* document hierarchy and authority precedence
* `Draft`, `Review`, `Approved`, `Implemented`, `Deprecated`, `Superseded`, and `Archived` statuses
* separation of content completion from approval
* naming, versioning, traceability, review, approval, and Git verification procedures
* the C# 12 and .NET 8 implementation baseline
* Architecture, Domain, Application, Infrastructure, and Integration boundaries
* Local First and Frontier disclosure controls

### Vision and Architecture Documents Drafted

* `docs/01-vision/0100-Vision.md`
* `docs/02-architecture/0200-ArchitectureOverview.md`

`0100-Vision.md` is not a second Vision. It is a compatibility document with `Status: Superseded`; the Approved canonical Vision is `docs/01-vision/0001-Vision.md`, version `1.1.0`.

`0200-ArchitectureOverview.md` does not redefine the `0210`-`0290` Architecture set. It consolidates the following topics:

* system purpose and quality goals
* core components and ownership
* primary interaction flow
* state, data, deployment, extension, and security architecture
* layers and dependency direction
* Local First and Frontier escalation
* failure, recovery, and unknown external state
* traceability and architecture invariants

### Specification Documents Drafted

#### `docs/04-Specification/0440-ToolSpecification.md`

* Status: Draft content complete
* Document ID: `SPEC-0440`
* Primary Domain Source: `docs/03-Domain/0340-ToolModel.md`
* Tool Registration Aggregate
* Tool Invocation Aggregate
* Tool Capability
* discovery, validation, trust, registration, health, compatibility
* resolution, dispatch, timeout, cancellation, recovery, Unknown
* local, remote worker, MCP, process, and desktop Tool boundaries
* isolation, permissions, idempotency, leases
* commands, queries, Events, policies, Ports, persistence, tests

#### `docs/04-Specification/0450-AgentSpecification.md`

* Status: Draft content complete
* Document ID: `SPEC-0450`
* Primary Domain Source: `docs/03-Domain/0350-AgentModel.md`
* Agent Registration Aggregate
* Reasoning Operation Aggregate
* Escalation Aggregate
* Model Invocation
* Local First model selection
* mandatory Human approval for Frontier disclosure
* immutable Disclosure Package and provider binding
* output normalization, validation, acceptance, provenance
* prompt injection, Context poisoning, classification, secrets
* retry, timeout, cancellation, recovery, Unknown, late response
* commands, queries, Events, policies, Ports, persistence, tests

#### `docs/04-Specification/0460-KnowledgeSpecification.md`

* Status: Draft content complete
* Document ID: `SPEC-0460`
* Primary Domain Source: `docs/03-Domain/0360-KnowledgeModel.md`
* Memory Aggregate
* Knowledge Candidate Aggregate
* Knowledge Entry and immutable Knowledge Version
* provenance, authority, classification, validation, approval
* promotion, publication, conflict, review, supersession, invalidation
* governed retrieval and non-authoritative derived indexes
* retention, redaction, deletion, restoration
* commands, queries, Events, policies, Ports, persistence, tests

#### `docs/04-Specification/0470-EventSpecification.md`

* Status: Draft content complete
* Document ID: `SPEC-0470`
* Primary Domain Source: `docs/03-Domain/0370-EventModel.md`
* Domain, Integration, Audit, Operational, Projection, External Event
* canonical Event Envelope
* state and outbox atomicity
* publisher, subscriber, inbox, at-least-once delivery
* exactly-once business effect
* schema catalog and `MAJOR.MINOR.PATCH` compatibility
* replay, dead letter, projection rebuild, external ingestion
* Event family traceability and Draft compatibility gap inventory
* commands, queries, read models, Ports, security, tests

### Development Documents Drafted

* `docs/06-Development/BuildProcess.md`
* `docs/06-Development/CodingStandard.md`
* `docs/06-Development/ContributionGuide.md`
* `docs/06-Development/ReleaseProcess.md`
* `docs/06-Development/TestingStrategy.md`

The repository currently has no buildable .NET solution, so no successful build is claimed. The Development documents define Draft guidance for a future C# 12 and .NET 8 implementation.

### ADR Documents Drafted

* `docs/07-ADR/ADR-0001.md`: Local First with Governed Frontier Escalation
* `docs/07-ADR/ADR-0002.md`: Separate Workflow Coordination, Execution Management, and Tool Invocation

Both ADRs are retrospective proposals that organize decisions from existing documents, and both have `Status: Draft`. Neither is represented as `Approved` or `Accepted` without explicit Human approval.

### Current Documentation Progress

For current operational planning, Section 28 supersedes older "current status" and "next document" snapshots in this handoff; those earlier sections remain unchanged as historical records.

Vision: canonical `0001-Vision.md` Approved
|
Governance: `0000`-`0050` Draft content complete
|
Architecture: `0200`-`0290` Draft content complete
|
Domain: `0300`-`0370` Draft content complete
|
Specification: `0400`-`0470` Draft content complete
|
API: document set not yet defined
|
Development: initial Draft set content complete
|
ADR: `ADR-0001` and `ADR-0002` Draft content complete
|
Implementation: not started

### Next Steps

Draft content has been authored for the initial Specification set through `0400`-`0470`, as listed by Draft `0400-SpecificationOverview.md`.

The next step is to define the API-layer document set, numbering, and externally visible contract scope in alignment with Governance and the drafted Specification content.

Architecture documents refer to `docs/05-API/0500-APIOverview.md` as a downstream candidate, but the complete API document set and detailed filenames have not yet been defined or approved. Before authoring the next document:

1. Consolidate downstream API traceability from Specifications `0400`-`0470`.
2. Define the boundary between external contracts and internal Application contracts.
3. Propose API document numbering and naming in accordance with Governance rules.
4. Obtain Human approval for the API document set and authoring order.
5. Author the first approved API document.

---

## 29. API Document Classification Drafted

On 2026-07-30, the existing Governance, Architecture, Domain, and Specification documents were analyzed to define a proposed API documentation classification.

For current API-layer planning, Section 29 supersedes the API status and next-step statements in Section 28. Earlier sections remain historical records.

### Drafted Document

#### `docs/05-API/0500-APIOverview.md`

* Document ID: `API-0500`
* Version: `0.1.0`
* Status: Draft
* Owner: Agent09 API Maintainers
* Primary purpose: API classification, exposure, derivation, document boundaries, and authoring gates

This document does not define a released API, transport, endpoint, serialized payload, status code, authentication vendor, SDK, provider, or implementation class.

### Exposure Classification

The proposed exposure categories are:

* `Public`
* `AuthenticatedClient`
* `PrivilegedHuman`
* `TrustedWorker`
* `AuthenticatedIntegration`
* `NotExposed`

`NotExposed` is the default. Ordinary internal component collaboration, Domain operations, Repository Ports, provider Ports, Integration Ports, policies, and implementation symbols are not API surfaces merely because they exist.

A `TrustedWorker` may receive assigned requests and report bounded observations. It does not gain registration, trust, lifecycle, recovery, cancellation, Workflow, Execution, Task, Approval, or Knowledge authority.

### Proposed Initial API Document Set

The following filenames and order are a Draft proposal pending explicit Human approval:

```text
0500-APIOverview.md
0510-APIConventions.md
0520-TaskAPI.md
0530-WorkflowAPI.md
0540-ExecutionAPI.md
0550-ToolAPI.md
0560-AgentReasoningAPI.md
0570-KnowledgeAPI.md
0580-EventIntegrationAPI.md
```

The proposed responsibilities are:

* `0500`: classification, exposure model, derivation rules, document map, and gates
* `0510`: shared request, result, error, identity, version, pagination, classification, and compatibility conventions
* `0520`: selected Task Application use cases
* `0530`: selected Workflow Application use cases
* `0540`: selected Execution status, control, evidence, and recovery use cases
* `0550`: selected Tool governance, catalog, and trusted-worker representations
* `0560`: selected Agent, Reasoning Operation, and Escalation use cases
* `0570`: selected Memory, Knowledge Candidate, Knowledge lifecycle, and governed retrieval use cases
* `0580`: selected Integration Event exposure and representation mappings

Every exposed operation must identify exactly one behavioral owner, its target Aggregate where applicable, upstream requirements, caller category, authorization, classification, idempotency, concurrency, timeout, cancellation, `Unknown`, compatibility, and excluded fields.

### Proposed Future Allocation

`0590-HostOperationsAdministrationAPI.md` is only a proposed Future/Blocked allocation.

It remains blocked pending:

* Configuration Specification
* Identity and Authorization Specification
* Observability Specification
* Remote Worker Specification
* upstream behavioral contracts that define each proposed Host or administration operation and exactly one owner
* Human approval of the document allocation

No Host Specification is assumed to exist, and the proposed number does not authorize an API, implementation, or exposure.

### Explicitly Blocked or Omitted Surfaces

The following surfaces remain `NotExposed` or Future/Blocked until their own upstream Specifications exist:

* Context
* Planning
* Approval decisions, delegation, overrides, revocation, and administration
* Artifact content and lifecycle API
* Configuration
* Identity and Authorization
* Observability
* Remote Worker administration
* MCP Integration
* Local Model Host
* Frontier Provider
* extension administration

Current domain-area Application APIs may request approval and read or validate approval references or status only where an upstream Specification permits it. They do not own approval decisions or authority mutation.

### Event Exposure Constraint

`0470-EventSpecification.md` records unresolved Event naming differences between Domain and owning Specifications.

`0580-EventIntegrationAPI.md` may draft exposure and representation rules, but affected public or separately versioned external Event names remain blocked until the upstream Event catalogs are reconciled. No silent alias is permitted.

### Current Documentation Progress

Vision: canonical `0001-Vision.md` Approved
|
Governance: `0000`-`0050` Draft content complete
|
Architecture: `0200`-`0290` Draft content complete
|
Domain: `0300`-`0370` Draft content complete
|
Specification: `0400`-`0470` Draft content complete
|
API: `0500-APIOverview.md` Draft content complete; classification approval pending
|
Development: initial Draft set content complete
|
ADR: `ADR-0001` and `ADR-0002` Draft content complete
|
Implementation: not started

### Next Step

The next decision is whether the Human approves the proposed API document classification and authoring order for Draft development.

If approved, the next document is:

`docs/05-API/0510-APIConventions.md`

Approval to continue Draft authoring does not approve the resulting API contracts, expose an interface, select a transport, or authorize implementation or release.

---

## 30. Development Document Classification Drafted

On 2026-07-30, the existing Development documents, Governance rules, Architecture delegations, and Specification verification requirements were analyzed to define a non-duplicative Development documentation classification.

For current Development-layer planning, Section 30 supersedes the Development status statements in Sections 28 and 29. Earlier sections remain historical records.

### Existing Identities Preserved

The five existing Development documents already had stable Document IDs. Their exact filenames and IDs remain unchanged:

| Document ID | Exact file | Classification |
| --- | --- | --- |
| `DEV-0600` | `docs/06-Development/BuildProcess.md` | Build and build-evidence practice |
| `DEV-0610` | `docs/06-Development/CodingStandard.md` | Coding and implementation-quality practice |
| `DEV-0620` | `docs/06-Development/ContributionGuide.md` | Contribution-time application of Governance workflow |
| `DEV-0630` | `docs/06-Development/ReleaseProcess.md` | Release preparation and application of governed versioning |
| `DEV-0640` | `docs/06-Development/TestingStrategy.md` | Verification strategy and test evidence |

The unnumbered filenames predate the current numbered-file convention. They were not renamed because a cosmetic migration would create unnecessary link, identity, and history risk.

### Drafted Classification Document

#### `docs/06-Development/0650-DevelopmentOverview.md`

* Document ID: `DEV-0650`
* Version: `0.1.0`
* Status: Draft
* Owner: Agent09 Development Maintainers
* Purpose: Development-layer classification, ownership, dependency, activation, review, and migration baseline

The later `0650` number preserves the established `DEV-0600`-`DEV-0640` identities while adding a Development entry point. Numeric order does not change authority or required reading order.

### Development Ownership Boundaries

* `DEV-0650` owns Development classification, document boundaries, activation gates, and navigation.
* `DEV-0600` owns repository build stages and build evidence, not the Build Tool Domain or deployment topology.
* `DEV-0610` owns implementation-quality practice while applying Governance naming and upstream contracts.
* `DEV-0620` applies `AGENTS.md` and Governance branch, review, merge, and document-lifecycle policy during contribution. It does not grant Git or approval authority.
* `DEV-0640` owns verification methods, test categories, and evidence. Specifications own expected behavior and acceptance requirements.
* `DEV-0630` applies governed versioning to release candidates and coordinates release evidence. Governance owns version semantics and document lifecycle; authorized Humans own release approval.

Development is a cross-cutting downstream practice layer. It consumes applicable Architecture, Domain, Specification, API, ADR, and security requirements. It does not create product semantics, change Aggregate ownership, define external API behavior, grant approval, or authorize publication.

### Existing Drafts Updated

The five existing Development documents were updated narrowly to add:

* accurate Authority metadata
* `0650-DevelopmentOverview.md` as a related classification document
* semantic ownership and boundary statements
* upstream and downstream traceability
* canonical references
* factual current-state wording

Their substantive guidance was preserved rather than duplicated or rewritten.

### Current Repository State

No .NET solution, source project, test project, SDK pin, dependency lock, package definition, extension package, CI implementation, executable artifact, or software release destination is currently present. No implementation is approved.

Therefore:

* documentation review, metadata, links, traceability, consistency, and scoped diff inspection are the currently available engineering evidence
* future `dotnet`, build, test, package, CI, and release procedures are intended baselines, not claims of current execution
* source or automation structure must not be invented merely to make Development guidance appear implemented
* unavailable verification must be reported as unavailable, not passed

### Proposed Future/Blocked Candidates

The following are only proposed candidate allocations pending Human approval:

| Candidate | Proposed file | Blocked scope |
| --- | --- | --- |
| `DEV-0660` | `0660-SolutionStructure.md` | Physical solution/project structure after an authorized source-bootstrap decision |
| `DEV-0670` | `0670-DependencyManagement.md` | Dependency intake, provenance, locking, vulnerability, license, update, and retirement after a governed dependency model exists |
| `DEV-0680` | `0680-ExtensionDevelopmentGuide.md` | Extension implementation practice after extension contracts, trust, lifecycle, packaging, and distribution decisions exist |

These candidate labels do not authorize file creation, implementation, technology selection, or approval. `DEV-0690` and filename position `0690` remain unallocated.

### Activation Gates

Implementation-dependent Development guidance becomes actionable only after an authorized source-bootstrap change defines and verifies the applicable physical structure and command-line entry points without changing logical ownership.

Separate activation gates apply to:

* source bootstrap
* build and CI
* test projects and test execution
* packages and extensions
* publication and software release

Successful documentation, build, test, commit, package creation, or local execution does not grant approval or publication authority.

### Governance and Architecture Reconciliation

The following related documents were updated:

* `docs/00-Governance/0000-DocumentHierarchy.md`: Development is defined as a cross-cutting downstream practice layer without adding a new authority tier.
* `docs/00-Governance/0020-NamingConvention.md`: the `DEV` prefix and legacy `DEV-0600`-`DEV-0640` mapping are recorded; `DEV-0650` is the current Draft allocation; `DEV-0660`-`DEV-0680` remain proposed candidates.
* `docs/02-architecture/0270-DeploymentArchitecture.md`: stale Development and Test directory references were replaced with current canonical Development paths.
* `docs/05-API/0500-APIOverview.md`: the stale-directory note was reconciled with the corrected Architecture reference.

### Current Documentation Progress

Vision: canonical `0001-Vision.md` Approved
|
Governance: `0000`-`0050` Draft content complete
|
Architecture: `0200`-`0290` Draft content complete
|
Domain: `0300`-`0370` Draft content complete
|
Specification: `0400`-`0470` Draft content complete
|
API: `0500-APIOverview.md` Draft content complete; classification approval pending
|
Development: `DEV-0600`-`DEV-0650` Draft content complete; classification approval pending
|
ADR: `ADR-0001` and `ADR-0002` Draft content complete
|
Implementation: not started

### Next Decisions

Two Draft classifications now require explicit Human decisions:

1. whether to approve the proposed API document classification and authoring order in `API-0500`
2. whether to approve the proposed Development classification in `DEV-0650`

Approval of a classification permits governed continuation of document authoring within its scope. It does not automatically approve every related document, authorize source bootstrap, select technology, expose an API, or authorize implementation or release.
