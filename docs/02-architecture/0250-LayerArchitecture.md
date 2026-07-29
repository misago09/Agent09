# 0250-LayerArchitecture.md

---

# Document Metadata

| Field        | Value                                                                                                                                                                                                                                 |
| ------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Document     | Layer Architecture                                                                                                                                                                                                                    |
| Document ID  | ARC-0250                                                                                                                                                                                                                              |
| Version      | 1.0.0                                                                                                                                                                                                                                 |
| Status       | Draft                                                                                                                                                                                                                                 |
| Owner        | Agent09 Architecture Team                                                                                                                                                                                                             |
| Depends On   | `AGENTS.md`, `docs/01-vision/0001-Vision.md`, `docs/02-architecture/0210-SystemContext.md`, `docs/02-architecture/0220-ComponentModel.md`, `docs/02-architecture/0230-InteractionModel.md`, `docs/02-architecture/0240-StateModel.md` |
| Last Updated | 2026-07-29                                                                                                                                                                                                                            |

---

# 1. Purpose

This document defines the logical layer architecture of Agent09.

It establishes:

* The responsibility of each architectural layer
* The components assigned to each layer
* The allowed dependency direction
* The boundaries between Domain, Application, Infrastructure, Integration, Hosting, and Presentation concerns
* The distinction between internal layers and external actors or systems
* The placement of AI reasoning, planning, Workflow coordination, execution, Tools, Memory, and Knowledge
* The rules that preserve Core isolation
* The relationship between layers and the component ownership model
* The rules for extending Agent09 without creating architectural coupling

This document does not replace the Component Model.

`0220-ComponentModel.md` defines component responsibilities and ownership.

This document defines how those components are organized into logical layers and how dependencies may flow between those layers.

---

# 2. Scope

This document defines:

* Logical architectural layers
* Layer responsibilities
* Component placement
* Dependency direction
* Interface placement
* Adapter placement
* Cross-cutting concerns
* Core isolation
* Tool integration boundaries
* AI provider integration boundaries
* Persistence boundaries
* Presentation and hosting boundaries
* Extension rules
* Forbidden dependencies
* Expected project mapping principles

This document does not define:

* Exact solution or project names
* Namespace declarations
* Concrete classes
* Public API signatures
* Database schemas
* Network protocols
* Deployment topology
* User interface design
* Tool-specific implementations
* Provider-specific implementations
* Concrete Dependency Injection registrations

Concrete implementation structure belongs to Development and Specification documents.

---

# 3. Architectural Context

Agent09 is an Engineering Operating System for AI-assisted software development.

Its architecture must support:

* Human-controlled engineering work
* Task-centered execution
* Context preparation
* Local First AI reasoning
* Frontier escalation
* Execution planning
* Workflow coordination
* Tool-based execution
* Failure recovery
* Memory
* Knowledge preservation
* Git, Build, Visual Studio, PowerPoint, Screenshot, Image Compare, and MCP integrations
* Replaceable providers
* Long-term maintainability

The layer architecture exists to prevent these concerns from becoming tightly coupled.

Without explicit layers, the following architectural failures are likely:

* Domain concepts depending on GitHub or Visual Studio
* Workflow logic depending on concrete Tool implementations
* AI models directly writing files
* Tools directly invoking other Tools
* persistence details leaking into Domain objects
* UI code owning execution behavior
* external provider types becoming Core types
* Memory and Knowledge responsibilities becoming indistinguishable
* Local and Frontier provider logic spreading through the system
* application orchestration becoming inseparable from hosting technology

The layer architecture prevents these failures through dependency rules.

---

# 4. Layer Architecture Principles

## 4.1 Dependencies Point Inward

Dependencies point toward more stable policy and Domain layers.

Outer layers may depend on inner-layer contracts.

Inner layers must not depend on outer-layer implementations.

```text
Outer Layers
    |
    v
Inner Layers
```

## 4.2 Domain Is Independent

The Domain Layer defines the meaning and invariants of Agent09 engineering concepts.

It must not depend on:

* AI SDKs
* Git libraries
* GitHub APIs
* Visual Studio automation
* PowerPoint automation
* MCP implementations
* database providers
* web frameworks
* desktop frameworks
* operating-system-specific APIs
* logging frameworks

## 4.3 Application Coordinates Use Cases

The Application Layer coordinates Domain behavior and invokes abstractions.

It may define:

* use cases
* commands
* queries
* application services
* orchestration contracts
* transaction boundaries
* policy coordination

It does not implement external systems.

## 4.4 Infrastructure Implements Technical Capabilities

The Infrastructure Layer implements technical abstractions such as:

* persistence
* Event Bus transport
* logging
* Configuration
* secret access
* clock
* filesystem access
* process execution
* caching
* indexing

Infrastructure must not own Domain policy.

## 4.5 Integrations Isolate External Systems

The Integration Layer contains adapters for external systems and providers.

Examples:

* Local AI provider adapters
* Frontier AI provider adapters
* Git adapters
* GitHub adapters
* Build Tool
* Visual Studio Tool
* PowerPoint Tool
* Screenshot Tool
* Image Compare Tool
* MCP adapters

External SDK types must not cross the Integration boundary.

## 4.6 Hosting Composes the Runtime

The Hosting Layer creates the running application.

It owns:

* process entry point
* Dependency Injection composition
* startup
* shutdown
* environment selection
* host configuration
* lifecycle coordination

It does not own Domain or Workflow policy.

## 4.7 Presentation Exposes Human Interaction

The Presentation Layer presents Agent09 capabilities to Humans and external clients.

Examples:

* command-line interface
* desktop UI
* web UI
* API endpoint
* MCP server endpoint

Presentation translates input into Application commands and queries.

It does not directly invoke Infrastructure or Tools.

## 4.8 External Actors Are Not Layers

The Human is an actor, not an internal software layer.

GitHub, Visual Studio, PowerPoint, AI providers, operating systems, and Build Systems are external systems, not Agent09 layers.

## 4.9 Cross-Cutting Concerns Do Not Become Catch-All Layers

Logging, Configuration, security, validation, and observability are cross-cutting capabilities.

They must have explicit contracts and implementations rather than becoming unrestricted dependency shortcuts.

## 4.10 Documentation Is Authoritative

Layer assignments and dependency rules defined here govern implementation structure.

Implementation code must conform to this document unless an approved ADR changes the architecture.

---

# 5. Layer Overview

Agent09 uses the following logical layers:

```text
+------------------------------------------------------------+
| Presentation Layer                                         |
| Human and external client interaction                      |
+------------------------------------------------------------+
                          |
                          v
+------------------------------------------------------------+
| Hosting Layer                                              |
| Runtime composition, startup, shutdown, environment        |
+------------------------------------------------------------+
                          |
                          v
+------------------------------------------------------------+
| Application Layer                                          |
| Use cases, orchestration, planning, Workflow, execution     |
+------------------------------------------------------------+
                          |
             +------------+------------+
             |                         |
             v                         v
+----------------------------+  +----------------------------+
| Domain Layer               |  | Port and Contract Boundary |
| Engineering meaning        |  | Required external services |
+----------------------------+  +----------------------------+
                                          ^
                                          |
             +----------------------------+------------------+
             |                                               |
             v                                               v
+----------------------------+  +----------------------------+
| Infrastructure Layer       |  | Integration and Tool Layer |
| Storage and runtime tech   |  | External system adapters   |
+----------------------------+  +----------------------------+
             |                                               |
             +----------------------+------------------------+
                                    |
                                    v
                         External Systems
```

The diagram shows logical dependency and responsibility boundaries.

It does not prescribe deployment processes or physical machines.

---

# 6. Layer Definitions

## 6.1 Presentation Layer

### Purpose

Provide Human-facing and client-facing access to Agent09.

### Responsibilities

* Receive Human or client input
* Validate presentation-level syntax
* Convert input into Application commands or queries
* Display progress
* Display approval requests
* Display results
* Display failures
* Preserve correlation identifiers
* Support cancellation and redirection
* Present audit and diagnostic information according to authorization

### May Contain

* CLI commands
* desktop views
* web controllers
* API endpoints
* MCP server endpoint adapters
* request and response mapping
* presentation models
* user input validation
* formatting
* localization

### Must Not Contain

* Task Domain rules
* Workflow state transition logic
* AI provider routing logic
* retry policy ownership
* Tool invocation logic
* Git implementation
* persistence implementation
* Knowledge governance
* secret access logic

### Allowed Dependencies

* Application Layer contracts
* presentation-specific frameworks
* shared primitive contracts where explicitly approved

### Forbidden Dependencies

* concrete Infrastructure implementations
* Tool implementations
* external provider SDKs
* database implementations
* Domain repositories directly

### Interaction Example

```text
Human
    |
    v
Presentation
    |
    | CreateTaskCommand
    v
Application
```

---

## 6.2 Hosting Layer

### Purpose

Compose and operate the Agent09 runtime.

### Responsibilities

* Define process entry point
* Load environment-specific host settings
* Register services
* Register adapters
* Configure Dependency Injection
* Configure logging bootstrap
* Start the Event Bus
* Initialize providers
* Initialize the Tool Host
* Start presentation endpoints
* Validate runtime readiness
* Coordinate shutdown
* Flush telemetry

### May Contain

* executable entry point
* host builder
* composition root
* service registration modules
* environment bootstrapping
* lifecycle services
* health endpoint wiring
* configuration source registration

### Must Not Contain

* Domain policy
* Task lifecycle rules
* Workflow decision logic
* AI retry or escalation rules
* Tool capability definitions
* business validation
* external integration logic beyond registration

### Allowed Dependencies

The Hosting Layer may depend on:

* Presentation Layer
* Application Layer
* Infrastructure Layer
* Integration Layer
* Tool modules
* Configuration abstractions
* Logging abstractions

This broad dependency permission is limited to composition.

Runtime business behavior must not be implemented in the Host.

### Composition Rule

The Hosting Layer is the only layer allowed to select concrete implementations for abstract contracts during runtime composition.

---

## 6.3 Application Layer

### Purpose

Coordinate Agent09 use cases and component interactions.

### Responsibilities

* Implement application use cases
* Coordinate Task operations
* Request Context preparation
* Request reasoning
* Request planning
* coordinate Workflow creation
* coordinate Workflow execution
* coordinate Human approval
* coordinate cancellation
* coordinate recovery
* expose commands and queries
* enforce application-level authorization
* define transaction and consistency boundaries
* translate Domain outcomes into application results
* publish or request application events

### Main Components

The following component responsibilities primarily belong to the Application Layer:

* Context Manager
* Reasoning Engine
* Planner
* Workflow Engine
* Execution Engine
* application-facing portion of Task Manager
* application-facing portion of Knowledge Manager
* application-facing portion of Memory Manager
* Tool Host coordination contracts

Task, Workflow, Execution, and other state-bearing Domain models remain in the Domain Layer.

### May Contain

* commands
* command handlers
* queries
* query handlers
* application services
* use-case coordinators
* provider-neutral reasoning services
* planning coordinators
* Workflow coordinators
* execution coordinators
* approval coordinators
* application policies
* ports required from outer layers
* application result models
* transaction boundaries

### Must Not Contain

* concrete database code
* concrete AI SDK calls
* concrete Git commands
* Visual Studio automation
* PowerPoint automation
* filesystem implementation
* operating-system-specific process code
* UI formatting
* HTTP-specific response behavior
* concrete secret-store access

### Allowed Dependencies

* Domain Layer
* Port and Contract Boundary
* shared abstractions explicitly owned by inner layers

### Forbidden Dependencies

* concrete Infrastructure classes
* concrete Tool classes
* external SDKs
* Presentation frameworks
* Hosting implementation

---

## 6.4 Domain Layer

### Purpose

Define the engineering meaning, rules, entities, values, and invariants of Agent09.

### Responsibilities

* Define Task concepts
* Define Workflow concepts
* Define Execution concepts
* Define Tool capability concepts
* Define Agent and reasoning concepts
* Define Memory and Knowledge concepts
* Define Event concepts
* Define state transitions and invariants
* Define Domain errors
* Define Domain policies that do not require external systems
* Protect ownership boundaries
* Represent Human approval decisions
* Represent retry, recovery, and escalation meaning

### Domain Areas

The Domain Layer includes models corresponding to:

* Task Model
* Workflow Model
* Execution Model
* Tool Model
* Agent Model
* Knowledge Model
* Event Model

### May Contain

* entities
* value objects
* aggregates
* Domain services
* Domain policies
* specifications
* Domain events
* state machines
* invariants
* Domain errors
* repository contracts where Domain ownership requires them

### Must Not Contain

* framework attributes tied to persistence
* database connections
* AI client SDK types
* GitHub API response types
* Visual Studio COM types
* PowerPoint COM types
* HTTP request types
* CLI parsing
* logging framework dependencies
* filesystem paths with platform-specific behavior
* process launching code

### Dependency Rule

The Domain Layer must not depend on any other Agent09 implementation layer.

It may depend only on:

* language and runtime primitives
* deliberately approved foundational libraries
* its own abstractions

### Domain Purity Rule

A Domain operation must be testable without:

* network access
* filesystem access
* model invocation
* Git repository
* database
* desktop application
* external process
* environment configuration

---

## 6.5 Port and Contract Boundary

### Purpose

Define the capabilities that inner layers require from outer layers.

This is a logical boundary rather than necessarily one physical project.

### Responsibilities

* Define provider-neutral interfaces
* Define persistence contracts
* Define Tool contracts
* Define AI provider contracts
* Define external service contracts
* Define clock and identifier contracts
* Define filesystem and process abstractions
* Define event publication contracts
* Define secret-provider contracts
* Define transactional contracts
* Define result and error envelopes crossing layer boundaries

### Typical Ports

* `IAiProvider`
* `ILocalAiProvider`
* `IFrontierAiProvider`
* `ITaskRepository`
* `IWorkflowRepository`
* `IKnowledgeStore`
* `IMemoryStore`
* `IEventPublisher`
* `ITool`
* `IToolRegistry`
* `IToolInvoker`
* `IFileSystem`
* `IProcessRunner`
* `ISecretProvider`
* `IClock`
* `IIdentifierGenerator`
* `IUnitOfWork`
* `IRepositoryWorkspace`

Names are illustrative.

Concrete API names are defined later.

### Contract Ownership

A contract belongs to the layer that requires the capability.

Examples:

* If the Application Layer requires model invocation, the provider contract belongs to the Application boundary.
* If the Domain requires persistence of an aggregate, the repository contract belongs to the Domain or Application boundary according to ownership.
* If a Tool requires a platform service internally, that service contract belongs within the Tool implementation boundary, not the Core.

### Contract Rules

* Contracts use provider-neutral types.
* Contracts do not expose external SDK types.
* Contracts represent cancellation.
* Long-running contracts represent timeout.
* Contracts use structured results.
* Contracts preserve correlation.
* Contracts distinguish failure categories.
* Contracts document idempotency.
* Contracts document security requirements.

---

## 6.6 Infrastructure Layer

### Purpose

Implement technical capabilities required by the Application and Domain layers.

### Responsibilities

* persistence
* storage
* indexing
* Configuration implementation
* Logging implementation
* Event Bus transport
* secret-provider integration
* system clock
* identifier generation
* caching
* file storage
* process infrastructure
* transaction coordination
* serialization
* migration
* health monitoring

### May Contain

* repository implementations
* database contexts
* storage adapters
* local file persistence
* event transports
* logging sinks
* tracing exporters
* configuration loaders
* secret-store adapters
* cache implementations
* indexing implementations
* embedding storage implementation
* operating-system abstractions

### Must Not Contain

* Task Domain policy
* Workflow branching policy
* execution acceptance criteria
* AI escalation policy
* Human approval decisions
* Tool sequencing
* presentation formatting

### Allowed Dependencies

* Domain contracts
* Application ports
* approved infrastructure frameworks
* operating-system and storage libraries

### Forbidden Dependencies

* Presentation Layer
* Hosting behavior except registration contracts
* Tool-to-Tool coordination
* Human interface assumptions

### Infrastructure Rule

Infrastructure may know how data is stored.

It must not decide what the data means.

---

## 6.7 Integration and Tool Layer

### Purpose

Isolate concrete external engineering systems and provide them as replaceable capabilities.

### Responsibilities

* implement Tool contracts
* implement AI provider contracts
* translate Agent09 requests into external-system operations
* translate external responses into Agent09 results
* manage external SDK usage
* enforce integration-specific timeout and cancellation
* report health
* normalize failures
* protect external credentials
* isolate platform-specific behavior

### Integration Categories

#### AI Providers

* Local AI adapter
* Frontier AI adapter
* provider capability descriptors
* model invocation transport
* provider health checks
* streaming adapters

#### Engineering Tools

* Git Tool
* GitHub Tool
* Build Tool
* Visual Studio Tool
* PowerPoint Tool
* Screenshot Tool
* Image Compare Tool
* MCP Tool

#### Platform Adapters

* Windows automation
* Linux process integration
* desktop application automation
* filesystem-specific integrations
* remote execution adapters

### May Contain

* external SDK references
* command-line invocation
* process management
* protocol clients
* COM automation
* HTTP clients
* provider-specific serialization
* Tool descriptors
* Tool health checks
* integration-specific validation

### Must Not Contain

* Workflow coordination
* direct Task mutation
* direct Knowledge capture
* direct AI escalation
* Human approval policy
* cross-Tool sequencing
* application-wide retry policy
* Domain state ownership

### Allowed Dependencies

* Tool and provider contracts
* Domain value objects approved for boundary use
* Application ports
* Infrastructure primitives where explicitly required
* external SDKs and protocols

### Forbidden Dependencies

* Presentation Layer
* other Tool implementations
* concrete Workflow Engine
* concrete Planner
* Task Manager internals
* Knowledge Manager internals
* Memory Manager internals

### Tool Isolation Rule

Tools do not depend on other Tools.

A sequence involving multiple Tools is coordinated by the Workflow Engine through the Execution Engine and Tool Host.

---

# 7. Cross-Cutting Capabilities

## 7.1 Configuration

Configuration has:

* inner contracts
* outer implementation
* Host composition

Inner components depend on typed Configuration contracts.

They do not read arbitrary environment variables directly.

## 7.2 Logging and Observability

Inner layers depend on logging and telemetry abstractions only where needed.

Domain entities should generally communicate meaning through Domain results and events rather than direct logging.

Outer layers implement:

* structured logs
* traces
* metrics
* sinks
* exporters
* audit storage

## 7.3 Security

Security is enforced across layers.

### Domain

Defines security-relevant meaning and invariants.

### Application

Enforces use-case authorization and approval boundaries.

### Infrastructure

Protects data, secrets, storage, and audit records.

### Integration

Applies least privilege to external operations.

### Presentation

Authenticates and validates callers.

### Hosting

Configures trust boundaries and secure defaults.

## 7.4 Validation

Validation is divided by responsibility:

| Validation Type           | Layer                          |
| ------------------------- | ------------------------------ |
| Input syntax              | Presentation                   |
| Use-case preconditions    | Application                    |
| Domain invariants         | Domain                         |
| Configuration validity    | Infrastructure and Hosting     |
| External request validity | Integration                    |
| Tool output validity      | Integration and Application    |
| AI response validity      | Application Reasoning boundary |

## 7.5 Events

Domain Events originate from Domain state changes.

Application Events describe use-case outcomes.

Integration Events communicate across process or system boundaries.

The Event Bus implementation belongs to Infrastructure.

Event meaning belongs to the layer that owns the event.

---

# 8. Component-to-Layer Mapping

| Component                   | Primary Layer                      | Supporting Layers                   |
| --------------------------- | ---------------------------------- | ----------------------------------- |
| Agent09 Host                | Hosting                            | Infrastructure, Presentation        |
| Task Manager                | Application                        | Domain, Infrastructure              |
| Context Manager             | Application                        | Infrastructure, Integration         |
| Reasoning Engine            | Application                        | Domain, Integration, Infrastructure |
| Planner                     | Application                        | Domain                              |
| Workflow Engine             | Application                        | Domain, Infrastructure              |
| Execution Engine            | Application                        | Domain, Infrastructure              |
| Tool Host                   | Application / Integration Boundary | Infrastructure, Integration         |
| Knowledge Manager           | Application                        | Domain, Infrastructure              |
| Memory Manager              | Application                        | Domain, Infrastructure              |
| Event Bus                   | Infrastructure                     | Application contracts               |
| Configuration               | Infrastructure / Hosting           | Application contracts               |
| Logging                     | Infrastructure                     | All layers through abstractions     |
| Tool implementations        | Integration                        | Infrastructure                      |
| AI provider implementations | Integration                        | Infrastructure                      |
| Human interface             | Presentation                       | Hosting, Application                |

A component may span more than one physical project when its Domain model, Application coordinator, and Infrastructure implementation are separated.

The component's state ownership remains singular even when implementation responsibilities span layers.

---

# 9. Task Manager Layer Placement

The Task Manager is divided logically into:

## 9.1 Domain Portion

* Task aggregate
* Task identity
* Task state
* Task hierarchy
* Task invariants
* Task transition rules
* Task Domain events

## 9.2 Application Portion

* Create Task use case
* update Task use case
* cancel Task use case
* prioritize Task use case
* query Task
* coordinate Task with Workflow outcomes
* authorization
* transaction boundary

## 9.3 Infrastructure Portion

* Task repository implementation
* persistence mapping
* event persistence
* query indexing

This separation prevents storage technology from owning Task behavior.

---

# 10. Context Manager Layer Placement

The Context Manager belongs primarily to the Application Layer.

## 10.1 Application Responsibilities

* receive Context Request
* determine required source categories
* coordinate retrieval
* apply relevance policy
* apply token budget
* produce Context Package
* record omissions
* request compression
* enforce disclosure rules

## 10.2 Domain Responsibilities

* Context Package value model
* context provenance model
* source classification
* token budget value
* omission reason
* Context invariants

## 10.3 Infrastructure Responsibilities

* document index
* file retrieval
* cache
* token estimation implementation
* local storage
* semantic retrieval implementation

## 10.4 Integration Responsibilities

* repository adapters
* external document providers
* MCP resources
* external search providers where approved

The Context Manager must not depend directly on a specific AI provider.

---

# 11. Reasoning Engine Layer Placement

The Reasoning Engine belongs primarily to the Application Layer.

## 11.1 Application Responsibilities

* create Reasoning Request
* select provider category
* apply Local First policy
* coordinate prompt construction
* invoke provider abstraction
* validate output
* normalize result
* coordinate retry
* evaluate escalation
* enforce disclosure policy
* return Reasoning Result

## 11.2 Domain Responsibilities

* Reasoning Operation model
* Model Invocation model
* Escalation model
* provider capability values
* failure categories
* retry eligibility meaning
* escalation invariants

## 11.3 Integration Responsibilities

* `llama.cpp` adapter
* Local model transport
* Frontier provider adapters
* provider authentication
* provider streaming
* provider-specific token reporting
* provider health checks

## 11.4 Infrastructure Responsibilities

* prompt template storage
* invocation history persistence
* usage metrics
* provider Configuration
* secret resolution

The Reasoning Engine must not contain concrete provider SDK code.

---

# 12. Planner Layer Placement

The Planner belongs to the Application Layer with Domain planning models.

## 12.1 Application Responsibilities

* coordinate plan creation
* retrieve required capabilities
* apply planning policy
* validate plan structure
* request Human approval
* create plan versions
* coordinate replanning

## 12.2 Domain Responsibilities

* Execution Plan
* Plan Step
* dependency model
* acceptance criteria
* risk classification
* approval requirement
* plan invariants
* plan state

## 12.3 Forbidden Responsibilities

The Planner does not:

* execute Tools
* select concrete Tool implementations
* invoke AI providers directly
* persist through a concrete database
* access Presentation state
* bypass approval

---

# 13. Workflow Engine Layer Placement

The Workflow Engine spans Domain and Application responsibilities.

## 13.1 Domain Responsibilities

* Workflow aggregate
* Workflow Step
* Workflow state
* Step state
* transition rules
* branching meaning
* recovery state
* Workflow Domain events

## 13.2 Application Responsibilities

* create Workflow from approved plan
* schedule Steps
* evaluate dependencies
* coordinate approvals
* dispatch executions
* receive execution results
* coordinate recovery
* request replanning
* coordinate cancellation
* complete Workflow

## 13.3 Infrastructure Responsibilities

* Workflow repository
* durable scheduler state
* event outbox
* Workflow history
* retry scheduling infrastructure

The Workflow Engine does not implement Tool operations.

---

# 14. Execution Engine Layer Placement

The Execution Engine belongs primarily to the Application Layer.

## 14.1 Application Responsibilities

* create Execution Context
* enforce execution policy
* enforce timeout
* enforce cancellation
* enforce concurrency
* request Tool resolution
* request Tool invocation
* classify execution failure
* coordinate retry
* normalize Step result

## 14.2 Domain Responsibilities

* Execution
* Execution Attempt
* execution state
* failure category
* retry eligibility
* timeout meaning
* cancellation meaning
* Execution result

## 14.3 Infrastructure Responsibilities

* execution queue
* concurrency limiter
* timer
* durable attempt storage
* resource tracking
* process isolation primitives

## 14.4 Integration Responsibilities

Concrete operation execution remains inside Tools.

The Execution Engine must not depend on external SDKs.

---

# 15. Tool Host Layer Placement

The Tool Host forms a boundary between Application and Integration.

## 15.1 Application-Facing Responsibilities

* expose capability catalog
* resolve capability requests
* provide provider-neutral invocation contract
* return normalized Tool results
* report availability

## 15.2 Integration-Facing Responsibilities

* discover Tool implementations
* validate descriptors
* initialize Tool instances
* invoke concrete Tool
* monitor Tool health
* dispose Tool instances
* isolate Tool failures

## 15.3 Infrastructure Responsibilities

* Tool registry persistence where required
* Tool package discovery
* sandbox implementation
* process isolation
* health scheduling
* secret access

## 15.4 Boundary Rule

Application code may know:

* capability identifier
* Tool descriptor
* normalized invocation result

Application code must not know:

* COM object
* external SDK client
* shell command implementation
* HTTP response implementation
* platform-specific handle

---

# 16. Knowledge Manager Layer Placement

The Knowledge Manager spans Domain, Application, and Infrastructure.

## 16.1 Domain Responsibilities

* Knowledge entry
* provenance
* version
* authority
* supersession
* classification
* capture state
* Knowledge invariants

## 16.2 Application Responsibilities

* validate Knowledge candidate
* coordinate approval
* request storage
* request indexing
* coordinate supersession
* expose retrieval use cases
* prevent unapproved capture

## 16.3 Infrastructure Responsibilities

* Knowledge store
* document index
* embedding index
* search implementation
* retention implementation
* migration
* backup

## 16.4 Integration Responsibilities

* optional external embedding providers
* document importers
* MCP Knowledge sources
* external indexing services

External indexing must not redefine Knowledge authority.

---

# 17. Memory Manager Layer Placement

The Memory Manager spans Domain, Application, and Infrastructure.

## 17.1 Domain Responsibilities

* Memory entry
* Memory scope
* retention metadata
* expiry
* deletion state
* source relationship
* promotion candidate

## 17.2 Application Responsibilities

* classify Memory
* apply scope
* coordinate redaction
* enforce retention
* retrieve relevant Memory
* summarize Memory
* coordinate deletion
* propose Knowledge promotion

## 17.3 Infrastructure Responsibilities

* Memory store
* expiry scheduler
* cache
* compaction
* encryption
* deletion implementation

Memory must not become a general-purpose unrestricted data store.

---

# 18. Human Boundary

The Human exists outside Agent09.

The Human is not:

* a Domain Layer
* a Presentation Layer
* an Infrastructure Layer
* an orchestration component

The Presentation Layer represents Human interaction.

The Application Layer represents authorized use cases.

The Domain Layer represents approval and decision records where required.

```text
Human
   |
   v
Presentation Layer
   |
   v
Application Layer
```

Human authority must not be modeled as a software dependency.

---

# 19. External System Boundary

External systems exist outside Agent09.

Examples:

* Local AI runtime
* Frontier AI provider
* Git repository
* GitHub
* Build System
* Visual Studio
* PowerPoint
* Screenshot service
* Image comparison engine
* MCP system
* filesystem
* operating system
* secret provider

They are accessed through Integration or Infrastructure adapters.

```text
Application
   |
   v
Port
   |
   v
Integration or Infrastructure Adapter
   |
   v
External System
```

An external system is not an Agent09 layer.

---

# 20. Dependency Direction

## 20.1 Primary Direction

```text
Presentation
     |
     v
Application
     |
     v
Domain
```

## 20.2 Outer Implementation Direction

```text
Infrastructure ------> Application Port
Integration ---------> Application Port
Hosting -------------> All registration contracts
```

The arrow indicates compile-time dependency.

Runtime calls may flow outward through an interface even though compile-time dependencies point inward.

## 20.3 Dependency Inversion

Example:

```text
Application
    |
    | depends on
    v
IAiProvider
    ^
    | implements
    |
LocalAiProviderAdapter
```

The Application Layer owns the required contract.

The Integration Layer implements it.

---

# 21. Runtime Call Direction

Compile-time dependency and runtime call direction are different.

A runtime Tool invocation flows outward:

```text
Application
    |
    v
Tool Contract
    |
    v
Tool Adapter
    |
    v
External System
```

The result flows inward:

```text
External System
    |
    v
Tool Adapter
    |
    v
Normalized Tool Result
    |
    v
Application
```

The Application Layer remains independent of the concrete Tool implementation.

---

# 22. Allowed Dependencies

| Source Layer        | Allowed Dependency                                                     |
| ------------------- | ---------------------------------------------------------------------- |
| Presentation        | Application contracts                                                  |
| Hosting             | Presentation, Application, Infrastructure, Integration for composition |
| Application         | Domain and inner contracts                                             |
| Domain              | Domain primitives only                                                 |
| Infrastructure      | Domain and Application contracts                                       |
| Integration         | Domain boundary values and Application contracts                       |
| Tool implementation | Tool contracts and required infrastructure primitives                  |
| Test projects       | Target layer and approved test utilities                               |

---

# 23. Forbidden Dependencies

## 23.1 Domain Forbidden Dependencies

```text
Domain -> Application
Domain -> Infrastructure
Domain -> Integration
Domain -> Presentation
Domain -> Hosting
Domain -> External SDK
```

## 23.2 Application Forbidden Dependencies

```text
Application -> Concrete Database
Application -> Concrete AI SDK
Application -> GitHub SDK
Application -> Visual Studio COM
Application -> PowerPoint COM
Application -> Presentation Framework
Application -> Host Builder
```

## 23.3 Tool Forbidden Dependencies

```text
Git Tool -> Build Tool
Build Tool -> Visual Studio Tool
PowerPoint Tool -> Screenshot Tool
Screenshot Tool -> Image Compare Tool
Tool -> Workflow Engine implementation
Tool -> Task Manager implementation
Tool -> Knowledge Manager implementation
```

## 23.4 Presentation Forbidden Dependencies

```text
Presentation -> Database Context
Presentation -> Tool Implementation
Presentation -> AI Provider SDK
Presentation -> Git Library
Presentation -> Workflow Repository implementation
```

## 23.5 Infrastructure Forbidden Dependencies

Infrastructure must not depend on Presentation behavior or Human interface state.

---

# 24. Tool Sequencing Rule

Tool sequencing occurs only through Workflow coordination.

Incorrect:

```text
PowerPoint Tool
    |
    v
Screenshot Tool
    |
    v
Image Compare Tool
```

Correct:

```text
Workflow Engine
    |
    +--> Execution Engine -> PowerPoint Tool
    |
    +--> Execution Engine -> Screenshot Tool
    |
    +--> Execution Engine -> Image Compare Tool
```

Each Tool remains independently replaceable and testable.

---

# 25. AI Interaction Rule

Only the Reasoning Engine boundary coordinates AI providers.

Incorrect:

```text
Planner -> Local Model SDK
Workflow Engine -> Frontier API
Tool -> AI Provider
Presentation -> AI Provider
```

Correct:

```text
Planner or Application Use Case
    |
    v
Reasoning Engine
    |
    v
AI Provider Contract
    |
    +--> Local Provider Adapter
    +--> Frontier Provider Adapter
```

The Reasoning Engine owns:

* provider selection
* Local First policy
* retry
* escalation
* response validation
* normalization

---

# 26. Persistence Rule

Domain and Application code depend on persistence contracts.

Concrete storage belongs to Infrastructure.

Incorrect:

```text
Task Manager -> SQLite Connection
Workflow Engine -> Entity Framework DbContext
Knowledge Manager -> Vector Database SDK
```

Correct:

```text
Task Manager -> Task Repository Contract
Workflow Engine -> Workflow Repository Contract
Knowledge Manager -> Knowledge Store Contract

Infrastructure implements each contract.
```

Persistence mapping must not redefine Domain state transitions.

---

# 27. Event Layering

## 27.1 Domain Event

Represents a Domain fact.

Examples:

* `TaskCreated`
* `WorkflowCompleted`
* `ExecutionFailed`

Defined by the state owner.

## 27.2 Application Event

Represents an application use-case outcome.

Examples:

* Context preparation completed
* plan approval requested
* escalation completed

## 27.3 Integration Event

Represents a fact exchanged across a process or external boundary.

Integration Events may be derived from Domain or Application Events.

## 27.4 Event Transport

The Event Bus implementation belongs to Infrastructure.

The Event Bus does not own event meaning.

---

# 28. Error Layering

Errors are translated at layer boundaries.

## 28.1 Integration Error

Examples:

* HTTP failure
* COM failure
* process exit code
* provider SDK exception

## 28.2 Infrastructure Error

Examples:

* database unavailable
* file permission failure
* event transport failure
* secret retrieval failure

## 28.3 Application Error

Examples:

* required capability unavailable
* use case rejected
* approval missing
* retry exhausted

## 28.4 Domain Error

Examples:

* invalid Task transition
* invalid Workflow transition
* invalid plan dependency
* violated invariant

External exception types must not cross into Domain or Presentation as authoritative error contracts.

---

# 29. Security Layering

## 29.1 Presentation

* caller authentication
* request validation
* secure display
* anti-forgery where applicable

## 29.2 Application

* authorization
* approval enforcement
* use-case security
* disclosure policy
* audit intent

## 29.3 Domain

* security-related invariants
* permission meaning
* approval meaning
* classification meaning

## 29.4 Infrastructure

* encryption
* secret storage
* secure persistence
* audit storage
* access-control implementation

## 29.5 Integration

* provider credentials
* least-privilege external access
* safe command execution
* input and output validation
* sandboxing

## 29.6 Hosting

* secure defaults
* environment isolation
* trusted registration
* transport security configuration

---

# 30. Testing by Layer

## 30.1 Domain Tests

Test:

* invariants
* state transitions
* value objects
* Domain policies
* Domain events

Domain tests require no external systems.

## 30.2 Application Tests

Test:

* use-case coordination
* dependency interaction
* policy application
* retry decisions
* escalation decisions
* approval enforcement
* error translation

Application tests use test doubles for outer ports.

## 30.3 Infrastructure Tests

Test:

* persistence
* migrations
* event delivery
* Configuration loading
* secret integration
* indexing
* concurrency behavior

## 30.4 Integration and Tool Tests

Test:

* external protocol translation
* Tool descriptors
* timeout
* cancellation
* health checks
* output normalization
* failure mapping
* platform-specific behavior

## 30.5 Presentation Tests

Test:

* request mapping
* response mapping
* input validation
* progress presentation
* approval UI
* authorization surface

## 30.6 Architecture Tests

Architecture tests should verify:

* Domain has no outer-layer dependency
* Application does not depend on concrete adapters
* Tools do not depend on other Tools
* Presentation does not access Infrastructure directly
* external SDK types do not cross inner boundaries
* project dependency direction matches this document

---

# 31. Extension Rules

## 31.1 Adding a New Tool

A new Tool requires:

1. A capability definition
2. A Tool contract implementation
3. A Tool descriptor
4. Permission declaration
5. lifecycle definition
6. health behavior
7. failure normalization
8. tests
9. documentation
10. Host registration

It does not require modifying Domain logic unless the capability introduces a new Domain concept.

## 31.2 Adding a New AI Provider

A new provider requires:

1. Provider adapter
2. capability descriptor
3. Configuration
4. secret integration
5. health check
6. timeout and cancellation support
7. usage metadata
8. response translation
9. tests
10. Host registration

The Reasoning Engine remains unchanged unless new provider capability semantics require an approved contract change.

## 31.3 Adding a New Presentation

A new Presentation may be added without changing Domain or Tool implementations.

Examples:

* CLI
* desktop
* web
* service API
* MCP server

## 31.4 Adding a New Storage Provider

A new storage provider implements existing persistence contracts.

Domain and Application layers remain unchanged.

---

# 32. Expected Solution Mapping

The final physical project structure is defined in Development documents.

A possible logical mapping is:

```text
src/
├── Agent09.Domain/
├── Agent09.Application/
├── Agent09.Contracts/
├── Agent09.Infrastructure/
├── Agent09.Integrations/
├── Agent09.Tools/
├── Agent09.Presentation/
└── Agent09.Host/
```

Tool modules may be separated:

```text
src/
└── Tools/
    ├── Agent09.Tool.Git/
    ├── Agent09.Tool.Build/
    ├── Agent09.Tool.VisualStudio/
    ├── Agent09.Tool.PowerPoint/
    ├── Agent09.Tool.Screenshot/
    ├── Agent09.Tool.ImageCompare/
    └── Agent09.Tool.Mcp/
```

This mapping is illustrative.

The approved physical project structure must preserve the logical rules in this document.

---

# 33. Mapping to the Existing Blueprint

The existing repository blueprint includes:

```text
src/
├── Core/
├── Tools/
├── Workflow/
├── Retry/
├── Escalation/
└── Agent09/
```

This physical structure may evolve during implementation planning.

Regardless of project names:

* Domain policy remains isolated.
* Application orchestration remains independent of adapters.
* Retry is not a global catch-all module detached from operation ownership.
* Escalation remains owned by the Reasoning Engine.
* Workflow coordination remains separate from execution.
* Tools remain isolated.
* the Host remains the composition root.

A future project-structure change requires a Development document or ADR.

This Layer Architecture does not independently rename approved repository folders.

---

# 34. Layer Boundary Examples

## 34.1 Build Workflow

```text
Presentation
    |
    | Build Task request
    v
Application
    |
    | Workflow coordination
    v
Domain
    |
    | Execution and Step rules
    v
Tool Contract
    |
    v
Build Tool
    |
    v
External Build System
```

## 34.2 Frontier Escalation

```text
Application Reasoning Engine
    |
    | Escalation policy
    v
Domain Escalation Model
    |
    | Approved provider request
    v
Frontier Provider Contract
    |
    v
Frontier Provider Adapter
    |
    v
External Frontier Service
```

## 34.3 Git Commit

```text
Presentation
    |
    | Human approval
    v
Application Workflow
    |
    | Commit capability
    v
Tool Contract
    |
    v
Git Tool
    |
    v
Git Repository
```

## 34.4 Knowledge Capture

```text
Application
    |
    | Validate and approve candidate
    v
Domain Knowledge Model
    |
    | Store contract
    v
Infrastructure Knowledge Store
```

---

# 35. Layer Boundary Violations

The following are architectural violations.

## 35.1 AI Model Writes Files Directly

Violation:

```text
AI Provider -> Filesystem
```

Required flow:

```text
AI Result
    -> Planner
    -> Workflow
    -> Execution
    -> File Tool
```

## 35.2 Tool Changes Task State

Violation:

```text
Build Tool -> Task Manager Internal State
```

Required flow:

```text
Build Tool
    -> Execution Result
    -> Workflow Result
    -> Task Manager Command
```

## 35.3 UI Invokes Git Directly

Violation:

```text
UI -> Git Library
```

Required flow:

```text
UI
    -> Application Command
    -> Workflow
    -> Git Tool
```

## 35.4 Domain Depends on Database

Violation:

```text
Task Aggregate -> Database Context
```

Required flow:

```text
Application
    -> Task Repository Contract
    -> Infrastructure Repository
```

## 35.5 Planner Selects Concrete Tool

Violation:

```text
Planner -> PowerPointTool class
```

Required flow:

```text
Planner -> Presentation Automation Capability
Tool Host -> PowerPoint Tool
```

---

# 36. Migration and Refactoring Rules

When existing code violates layer boundaries:

1. Identify the owned responsibility.
2. Move Domain meaning inward.
3. define a port at the requiring boundary.
4. move concrete implementation outward.
5. translate external types at the adapter boundary.
6. add architecture tests.
7. preserve behavior with tests.
8. record material architectural changes in an ADR.

Refactoring must not combine unrelated responsibilities merely to reduce project count.

---

# 37. Performance Considerations

Layer boundaries must not create unnecessary overhead.

Guidelines:

* Use in-process calls for local boundaries unless isolation requires otherwise.
* Avoid repeated serialization between in-process layers.
* Stream large Tool output.
* pass references to large artifacts where appropriate.
* cache stable capability descriptors.
* avoid excessive repository calls.
* batch persistence where consistency allows.
* keep Domain operations deterministic and lightweight.
* use asynchronous operations for external I/O.
* preserve cancellation across layer boundaries.
* propagate timeout budgets rather than creating unrelated timeouts.

Performance optimization must not bypass ownership or security boundaries.

---

# 38. Reliability Considerations

* Outer-layer failures must not corrupt Domain state.
* persistence failures are explicit.
* external-system uncertainty is represented.
* retry remains owned by the relevant operation.
* Tool failure is isolated.
* provider failure is isolated.
* Workflow state is durable where recovery requires it.
* state transitions remain valid after process restart.
* event delivery failure does not rewrite completed Domain state.
* Host shutdown follows dependency order.

---

# 39. Security Considerations

* External SDK types are contained in adapters.
* secrets remain in Infrastructure or Integration boundaries.
* Domain and Application objects do not contain plaintext credentials.
* Tool permissions are explicit.
* provider disclosure is enforced before Integration invocation.
* Presentation does not bypass authorization.
* Hosting registers only trusted modules.
* plugin loading validates identity and permissions.
* filesystem and process integrations are constrained.
* logs and events redact sensitive values.
* architecture tests should detect prohibited references where possible.

---

# 40. Architectural Constraints

1. Human is an external actor, not a software layer.
2. External systems are not Agent09 layers.
3. Domain is independent.
4. Application coordinates use cases.
5. Infrastructure implements technical services.
6. Integration isolates external systems.
7. Hosting composes the runtime.
8. Presentation exposes Human and client interaction.
9. Dependencies point inward.
10. Runtime calls may flow outward through inner-owned contracts.
11. AI providers are accessed through the Reasoning Engine boundary.
12. Tools are accessed through the Tool Host.
13. Tools do not depend on other Tools.
14. Planner selects capabilities, not concrete Tool implementations.
15. Workflow coordinates.
16. Execution executes.
17. Memory and Knowledge remain separate.
18. persistence does not define Domain meaning.
19. external SDK types do not enter inner layers.
20. code implements approved architecture documentation.

---

# 41. Layer Invariants

The following invariants are mandatory:

* Domain compiles without Infrastructure.
* Domain compiles without Integration.
* Application compiles without concrete adapters.
* Presentation can be replaced without changing Domain.
* Infrastructure can be replaced without changing Domain.
* AI providers can be replaced without changing Planner or Workflow Domain logic.
* Tools can be replaced without changing Execution Plan meaning.
* Tool implementations remain independently testable.
* external failures are translated before crossing inward.
* the Host is the composition root.
* only owning components change state.
* Human approval remains explicit.
* architectural boundaries remain testable.

---

# 42. Out of Scope

This document does not decide:

* Exact number of .NET projects
* Exact assembly names
* Exact namespaces
* Monorepo or multi-repository strategy
* database product
* message broker
* UI framework
* Dependency Injection library
* state-machine library
* plugin loading framework
* MCP SDK
* AI provider SDK
* Git library
* process runner implementation
* deployment packaging

Those decisions belong to Development, Specification, Deployment, or ADR documents.

---

# 43. Traceability

## 43.1 Derived From

* `AGENTS.md`
* `docs/01-vision/0001-Vision.md`
* `docs/02-architecture/0210-SystemContext.md`
* `docs/02-architecture/0220-ComponentModel.md`
* `docs/02-architecture/0230-InteractionModel.md`
* `docs/02-architecture/0240-StateModel.md`

## 43.2 Referenced By

* `docs/02-architecture/0260-DataArchitecture.md`
* `docs/02-architecture/0270-DeploymentArchitecture.md`
* `docs/02-architecture/0280-ExtensionArchitecture.md`
* `docs/02-architecture/0290-SecurityArchitecture.md`
* `docs/03-Domain/0300-DomainOverview.md`
* `docs/03-Domain/0310-TaskModel.md`
* `docs/03-Domain/0320-WorkflowModel.md`
* `docs/03-Domain/0330-ExecutionModel.md`
* `docs/03-Domain/0340-ToolModel.md`
* `docs/03-Domain/0350-AgentModel.md`
* `docs/03-Domain/0360-KnowledgeModel.md`
* `docs/03-Domain/0370-EventModel.md`
* Future Specification documents
* Future API documents
* Development documents
* Implementation projects
* Architecture tests

---

# 44. References

* `AGENTS.md`
* `docs/01-vision/0001-Vision.md`
* `docs/02-architecture/0210-SystemContext.md`
* `docs/02-architecture/0220-ComponentModel.md`
* `docs/02-architecture/0230-InteractionModel.md`
* `docs/02-architecture/0240-StateModel.md`
* `docs/02-architecture/0260-DataArchitecture.md`
* `docs/02-architecture/0270-DeploymentArchitecture.md`
* `docs/02-architecture/0280-ExtensionArchitecture.md`
* `docs/02-architecture/0290-SecurityArchitecture.md`
* `docs/03-Domain/0300-DomainOverview.md`
