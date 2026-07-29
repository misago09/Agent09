# 0280-ExtensionArchitecture.md

---

# Document Metadata

| Field        | Value                                                                                                                                                                                                                                                                                                                                                                                           |
| ------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Document     | Extension Architecture                                                                                                                                                                                                                                                                                                                                                                          |
| Document ID  | ARC-0280                                                                                                                                                                                                                                                                                                                                                                                        |
| Version      | 1.0.0                                                                                                                                                                                                                                                                                                                                                                                           |
| Status       | Draft                                                                                                                                                                                                                                                                                                                                                                                           |
| Owner        | Agent09 Architecture Team                                                                                                                                                                                                                                                                                                                                                                       |
| Depends On   | `AGENTS.md`, `docs/01-vision/0001-Vision.md`, `docs/02-architecture/0210-SystemContext.md`, `docs/02-architecture/0220-ComponentModel.md`, `docs/02-architecture/0230-InteractionModel.md`, `docs/02-architecture/0240-StateModel.md`, `docs/02-architecture/0250-LayerArchitecture.md`, `docs/02-architecture/0260-DataArchitecture.md`, `docs/02-architecture/0270-DeploymentArchitecture.md` |
| Last Updated | 2026-07-29                                                                                                                                                                                                                                                                                                                                                                                      |

---

# 1. Purpose

This document defines the extension architecture of Agent09.

It establishes how Agent09 may be extended without violating:

* Component ownership
* Layer boundaries
* state ownership
* Tool isolation
* Local First behavior
* Human approval
* security policy
* data provenance
* deployment boundaries
* compatibility guarantees
* audit requirements

The Extension Architecture defines extension mechanisms for:

* Tools
* Tool capabilities
* AI providers
* Local AI runtimes
* Frontier AI providers
* MCP clients and servers
* Workflow templates
* planning policies
* Context sources
* Memory providers
* Knowledge providers
* storage providers
* Event subscribers
* presentation surfaces
* observability exporters
* Configuration sources
* authentication providers
* remote Tool Workers
* deployment adapters

This document ensures that extensions remain replaceable, testable, governable, secure, and compatible with Agent09 Core architecture.

---

# 2. Scope

This document defines:

* Extension types
* Extension contracts
* Extension ownership
* extension discovery
* registration
* validation
* activation
* deactivation
* lifecycle
* health
* capability declaration
* permission declaration
* compatibility
* versioning
* isolation
* trust
* Configuration
* data access
* error normalization
* timeout
* cancellation
* observability
* testing
* packaging
* deployment
* upgrade
* rollback
* removal

This document does not define:

* Exact C# interface declarations
* exact package format
* exact plugin loader implementation
* exact assembly-loading mechanism
* exact MCP SDK
* exact Dependency Injection library
* exact package registry
* exact signing algorithm
* exact sandbox implementation
* exact semantic version library
* exact extension marketplace
* exact remote Tool protocol
* exact extension manifest serialization

Those details belong to Specification, API, Security, Development, and ADR documents.

---

# 3. Extension Architecture Goals

Agent09 extensions must support the following goals.

## 3.1 Core Stability

Extensions must not require modification of stable Core Domain concepts unless they introduce a genuinely new Domain concept.

## 3.2 Replaceability

An extension implementation should be replaceable with another implementation of the same contract.

## 3.3 Isolation

A faulty extension should not corrupt Agent09 Core state.

## 3.4 Explicit Capability

Extensions declare what they can do.

They do not receive unrestricted access by default.

## 3.5 Explicit Permission

Extensions declare what resources and privileges they require.

## 3.6 Compatibility

Agent09 validates extension contract compatibility before activation.

## 3.7 Human Authority

Extensions do not bypass Human approval or policy controls.

## 3.8 Local First

Local extensions and Local AI remain preferred where practical.

## 3.9 Traceability

Extension usage is correlated to Task, Workflow, Execution, Tool Invocation, or Reasoning Operation.

## 3.10 Security

Extensions are treated as untrusted until validated and explicitly trusted.

## 3.11 Observability

Extension health, version, failures, and usage are observable.

## 3.12 Controlled Evolution

Extension contracts evolve through documented versioning and compatibility rules.

---

# 4. Extension Principles

## 4.1 Extensions Implement Contracts

Extensions implement contracts owned by the layer that requires the capability.

Examples:

* AI provider implements a Reasoning Engine port.
* Tool implements a Tool Host contract.
* storage provider implements an Application or Domain persistence contract.
* presentation extension invokes Application commands and queries.
* observability exporter implements a Logging or telemetry contract.

## 4.2 Extensions Do Not Own Core State

Extensions do not own:

* Task state
* Workflow state
* Execution state
* Escalation state
* approval state
* Knowledge authority
* Human authority

They may own extension-specific operational state.

## 4.3 Extensions Do Not Bypass Owners

A Tool result may request or cause an Application decision.

It does not directly mutate Workflow or Task state.

## 4.4 Extensions Are Capability-Oriented

Core components request capabilities.

They do not depend on concrete extension class names.

## 4.5 Extensions Are Explicitly Registered

An extension is not active merely because an assembly, executable, or MCP endpoint exists.

It must be:

* discovered
* identified
* validated
* trusted
* registered
* configured
* initialized
* marked available

## 4.6 Extensions Have Bounded Interfaces

Extension contracts must:

* use provider-neutral types
* use structured inputs and outputs
* support cancellation where applicable
* support timeout where applicable
* preserve correlation
* expose failure classification
* avoid leaking SDK types
* document idempotency
* document side effects

## 4.7 Extension Output Is Untrusted

Extension output is validated before use.

This applies to:

* AI response
* Tool result
* MCP response
* repository content
* storage response
* external event
* authentication claims
* generated artifact

## 4.8 Extension Removal Is Supported

Removing an extension should not corrupt Agent09 state.

Unavailable capabilities become explicit.

## 4.9 Extension Configuration Is Typed

Extensions do not read arbitrary global Configuration.

Each extension receives only its validated Configuration scope.

## 4.10 Extensions Are Auditable

Privileged extension operations produce audit records.

---

# 5. Extension Types

Agent09 supports the following logical extension types.

| Extension Type                 | Primary Host Boundary                   |
| ------------------------------ | --------------------------------------- |
| Tool Extension                 | Tool Host                               |
| AI Provider Extension          | Reasoning Engine                        |
| Context Source Extension       | Context Manager                         |
| Storage Extension              | Infrastructure contracts                |
| Memory Extension               | Memory Manager                          |
| Knowledge Extension            | Knowledge Manager                       |
| Event Subscriber Extension     | Event Bus                               |
| Workflow Template Extension    | Planner and Workflow Engine             |
| Planning Policy Extension      | Planner                                 |
| Authentication Extension       | Presentation and Security boundary      |
| Presentation Extension         | Application command/query boundary      |
| Observability Extension        | Logging and telemetry boundary          |
| Configuration Source Extension | Configuration boundary                  |
| MCP Extension                  | Integration and Presentation boundaries |
| Remote Worker Extension        | Tool Host and Deployment boundary       |
| Artifact Processor Extension   | Execution and Artifact boundary         |

---

# 6. Extension Architecture Overview

```text id="ext001"
+---------------------------------------------------------------+
| Agent09 Core                                                  |
|---------------------------------------------------------------|
| Domain | Application | Extension Contracts | Policy           |
+-----------------------------+---------------------------------+
                              |
                              v
+---------------------------------------------------------------+
| Extension Host Boundaries                                     |
|---------------------------------------------------------------|
| Tool Host | Reasoning Engine | Event Bus | Storage Adapters    |
+-----------------------------+---------------------------------+
                              |
             +----------------+----------------+
             |                                 |
             v                                 v
+----------------------------+   +-----------------------------+
| Local Extensions           |   | Remote Extensions           |
| Assemblies, Processes      |   | MCP, Tool Workers, Services |
+----------------------------+   +-----------------------------+
```

---

# 7. Extension Descriptor

Every extension must expose or provide an Extension Descriptor.

## 7.1 Descriptor Fields

An Extension Descriptor includes:

* Extension ID
* name
* description
* extension type
* vendor or owner
* extension version
* contract version
* minimum Agent09 version
* maximum Agent09 version where applicable
* entry point
* deployment model
* supported operating systems
* supported architectures
* capabilities
* permissions
* Configuration schema
* secret references
* lifecycle support
* timeout support
* cancellation support
* health-check support
* idempotency declarations
* network requirements
* filesystem requirements
* external dependencies
* artifact types
* data classifications
* trust requirement
* package hash
* signature information
* documentation reference

## 7.2 Descriptor Rules

* Descriptor identity is stable.
* Extension version is explicit.
* Capabilities are explicit.
* Permissions are explicit.
* Secret values are not included.
* External dependencies are explicit.
* Unsupported platforms are explicit.
* Descriptor changes are versioned.
* Descriptor is validated before extension code is activated.

---

# 8. Extension Identity

## 8.1 Extension ID

The Extension ID uniquely identifies an extension implementation family.

Example logical forms:

```text id="ext002"
agent09.tool.git
agent09.tool.powerpoint
agent09.provider.local.llamacpp
agent09.provider.frontier.openai
agent09.storage.sqlite
agent09.presentation.cli
```

Names are illustrative.

## 8.2 Instance ID

Multiple configured instances of one extension may exist.

Examples:

* two GitHub providers
* two Local AI endpoints
* multiple Build Workers
* multiple MCP servers

Each configured instance receives an Instance ID.

## 8.3 Identity Rules

* Extension ID identifies implementation.
* Instance ID identifies deployment or Configuration.
* version identifies implementation release.
* Worker ID identifies remote host.
* identity must be preserved in logs and audit.
* extension identity must not be inferred from file name alone.

---

# 9. Capability Model

## 9.1 Capability Definition

A capability defines what an extension can perform.

Examples:

* `repository.inspect`
* `repository.commit`
* `repository.push`
* `build.compile`
* `test.execute`
* `presentation.open`
* `presentation.navigate`
* `screen.capture`
* `image.compare`
* `ai.reason.local`
* `ai.reason.frontier`
* `knowledge.search`
* `artifact.transform`

Names are illustrative.

## 9.2 Capability Descriptor

A Capability Descriptor includes:

* Capability ID
* version
* description
* input contract
* output contract
* side effects
* required permissions
* supported timeout
* supported cancellation
* idempotency classification
* supported platforms
* cost characteristics
* security classification
* health dependency

## 9.3 Capability Matching

The Planner requests a capability.

The Tool Host or provider registry resolves an implementation.

Resolution may consider:

* capability version
* Tool health
* platform
* permission
* trust
* project policy
* data classification
* latency
* resource availability
* deployment location
* Human approval
* cost

## 9.4 Capability Rule

A capability is not permission.

A Tool may implement a capability but remain unauthorized for a given Task or project.

---

# 10. Permission Model

## 10.1 Permission Categories

Extensions may request:

* repository read
* repository write
* filesystem read
* filesystem write
* process execution
* network outbound
* network inbound
* desktop automation
* screenshot capture
* secret access
* model access
* Knowledge read
* Memory read
* artifact read
* artifact write
* Configuration read
* remote worker access
* protected branch operation

## 10.2 Permission Scope

Permissions are scoped by:

* project
* repository
* path
* branch
* host
* user
* environment
* capability
* provider
* network destination
* data classification
* duration

## 10.3 Permission Rules

* Permissions are denied by default.
* Extension declaration does not grant permission.
* Agent09 policy grants permission per scope.
* Human approval may be required.
* Secret access is separately controlled.
* Permission elevation is auditable.
* An extension must fail explicitly when permission is denied.

---

# 11. Extension Trust Model

## 11.1 Trust Levels

| Trust Level  | Description                             |
| ------------ | --------------------------------------- |
| `BuiltIn`    | Distributed and maintained with Agent09 |
| `Trusted`    | Explicitly approved extension           |
| `Restricted` | Approved with limited permissions       |
| `Untrusted`  | Not permitted in the primary process    |
| `Blocked`    | Not allowed to load or execute          |
| `Unknown`    | Not yet evaluated                       |

## 11.2 Trust Decision Inputs

* source
* publisher
* signature
* package hash
* code review
* license
* vulnerability scan
* requested permissions
* deployment model
* network access
* external dependencies
* update mechanism
* project policy

## 11.3 Trust Rules

* Discovery does not imply trust.
* Signature does not imply unrestricted permission.
* Built-in does not imply unlimited access.
* Untrusted extensions run only in an approved isolation boundary.
* Blocked extensions are not initialized.
* Trust changes are audited.

---

# 12. Extension Lifecycle

## 12.1 Lifecycle States

| State           | Description                                      |
| --------------- | ------------------------------------------------ |
| `Discovered`    | Extension package or endpoint was found          |
| `Inspecting`    | Descriptor is being read without activating code |
| `Validating`    | Compatibility, integrity, and policy are checked |
| `AwaitingTrust` | Human or policy trust decision is required       |
| `Registered`    | Extension is registered but not initialized      |
| `Initializing`  | Extension initialization is running              |
| `Available`     | Extension may receive work                       |
| `Degraded`      | Extension remains partially usable               |
| `Unavailable`   | Extension cannot receive normal work             |
| `Stopping`      | Extension is shutting down                       |
| `Stopped`       | Extension stopped normally                       |
| `Invalid`       | Descriptor or package is invalid                 |
| `Blocked`       | Policy prohibits activation                      |
| `Failed`        | Extension lifecycle failed                       |
| `Removed`       | Extension is no longer registered                |

## 12.2 Lifecycle Diagram

```text id="ext003"
Discovered
   |
   v
Inspecting
   |
   v
Validating
   |
   +--> Invalid
   +--> Blocked
   +--> AwaitingTrust
   |       |
   |       +--> Registered
   |       +--> Blocked
   |
   +--> Registered
           |
           v
       Initializing
           |
           +--> Available
           |       |
           |       +--> Degraded
           |       |       |
           |       |       +--> Available
           |       |       +--> Unavailable
           |       |
           |       +--> Unavailable
           |       +--> Stopping
           |
           +--> Failed

Stopping
   |
   +--> Stopped
   +--> Failed

Stopped
   |
   +--> Initializing
   +--> Removed
```

## 12.3 Lifecycle Ownership

The relevant Host boundary owns extension lifecycle state.

Examples:

* Tool Host owns Tool extension lifecycle.
* Reasoning Engine provider registry owns AI provider lifecycle.
* Hosting owns Presentation extension process lifecycle.
* Infrastructure owns storage adapter initialization state.

---

# 13. Extension Discovery

## 13.1 Discovery Sources

Extensions may be discovered from:

* built-in registration
* Configuration
* local package directory
* installed application
* executable path
* remote Tool Worker registration
* MCP server Configuration
* package registry
* Dependency Injection registration
* explicit API registration

## 13.2 Safe Discovery

Discovery should inspect metadata before executing extension code where practical.

## 13.3 Discovery Rules

* Search paths are explicit.
* Arbitrary current-directory loading is prohibited.
* Package hashes may be validated.
* Symlink and path traversal risks are checked.
* Duplicate Extension IDs are resolved by policy.
* Remote discovery does not create trust automatically.
* discovery failures are observable.

---

# 14. Extension Registration

Registration records:

* Extension ID
* Instance ID
* version
* contract version
* capabilities
* permissions
* trust
* deployment location
* Configuration reference
* health
* registration timestamp
* package hash
* Worker ID where applicable

Registration does not imply availability.

---

# 15. Extension Validation

Validation includes:

* descriptor schema
* identity
* version
* contract compatibility
* package integrity
* publisher or signature
* platform compatibility
* architecture compatibility
* required dependencies
* requested permissions
* Configuration schema
* secret references
* network requirements
* known policy restrictions
* duplicate capability conflict
* trust decision
* security scan where applicable

Validation failure is explicit.

---

# 16. Extension Initialization

Initialization may include:

* resolving Configuration
* resolving secret references
* checking dependencies
* creating clients
* starting process
* connecting remote endpoint
* loading model metadata
* registering capabilities
* checking health
* allocating resources

## 16.1 Initialization Rules

* Initialization is bounded by timeout.
* Initialization supports cancellation where practical.
* partial initialization is cleaned up.
* secrets are not logged.
* failure does not corrupt Core state.
* unavailable optional extension may cause degraded Host state.
* required extension failure may prevent readiness.

---

# 17. Extension Deactivation and Removal

## 17.1 Deactivation

Before deactivation:

* stop new invocation
* drain or cancel active work
* persist extension-owned operational state
* release resources
* unregister health
* mark unavailable

## 17.2 Removal

Removal includes:

* unregister extension
* remove Configuration references
* preserve historical invocation identity
* preserve audit history
* preserve artifacts and results
* invalidate active capability resolution
* identify dependent Workflows

## 17.3 Removal Rules

Historical data remains readable even after extension removal.

A missing extension must not make old Tool Invocation records unintelligible.

---

# 18. Tool Extension Architecture

## 18.1 Tool Contract

A Tool extension provides:

* descriptor
* capabilities
* lifecycle
* health
* invocation
* progress
* cancellation
* normalized result
* structured failure

## 18.2 Tool Invocation Flow

```text id="ext004"
Execution Engine
    |
    | Capability Request
    v
Tool Host
    |
    | Resolve Tool
    v
Tool Extension
    |
    | External Operation
    v
External System
```

## 18.3 Tool Extension Rules

* Tool does not mutate Task state.
* Tool does not mutate Workflow state.
* Tool does not call another Tool directly.
* Tool does not select Frontier escalation.
* Tool does not capture Knowledge directly.
* Tool does not expose secrets in output.
* Tool output is normalized.
* Tool side effects are explicit.
* Tool idempotency is declared.
* Tool failure classification is structured.

## 18.4 Tool-Specific Operational State

A Tool may maintain:

* connection pool
* process handle
* application session
* local cache
* provider session
* health metadata

This state does not replace Agent09 Execution or Tool Invocation state.

---

# 19. AI Provider Extension Architecture

## 19.1 Provider Types

* Local AI provider
* Frontier AI provider
* embedding provider
* reranking provider
* classification provider
* summarization provider

## 19.2 Provider Contract

A provider extension exposes:

* provider descriptor
* model descriptors
* capabilities
* context limits
* input constraints
* streaming support
* cancellation support
* usage reporting
* health
* model invocation
* normalized provider error

## 19.3 Provider Rules

* Provider does not create Tasks.
* Provider does not create Workflows.
* Provider does not invoke Tools.
* Provider does not approve plans.
* Provider output is untrusted.
* Provider response enters Reasoning validation.
* Frontier provider receives only approved disclosure data.
* provider-specific types remain inside adapter.

## 19.4 Local Provider Extension

A Local provider may connect through:

* in-process API
* local HTTP
* named pipe
* Unix socket
* standard input and output
* local RPC

It binds to loopback by default.

## 19.5 Frontier Provider Extension

A Frontier provider requires:

* approved endpoint
* Secret Provider integration
* disclosure policy
* secure transport
* timeout
* cost metadata
* rate-limit handling
* audit

---

# 20. Model Descriptor

A Model Descriptor includes:

* model ID
* provider ID
* display name
* model family
* model version
* context limit
* output limit
* supported capabilities
* tool-call support
* structured-output support
* streaming support
* modality
* local or Frontier classification
* data policy
* cost metadata
* latency profile
* health
* deprecation status

Model descriptors are operational metadata, not Domain truth.

---

# 21. Context Source Extension

## 21.1 Purpose

A Context Source extension provides candidate data to the Context Manager.

Examples:

* repository source
* document source
* issue tracker
* build history
* MCP resource
* external documentation
* Knowledge source
* code search provider

## 21.2 Contract

A Context Source extension supports:

* source descriptor
* authorization
* query
* retrieval
* content reference
* provenance
* classification
* version
* freshness
* cancellation
* timeout

## 21.3 Rules

* Context Source does not decide final inclusion.
* Context Manager applies ranking and token budget.
* source content is untrusted.
* provenance is mandatory.
* access policy is enforced before retrieval.
* secret content is excluded.
* external retrieval is auditable where required.

---

# 22. Storage Extension Architecture

## 22.1 Storage Extension Types

* Task repository
* Workflow repository
* Execution repository
* Memory store
* Knowledge store
* artifact store
* audit store
* event transport
* index store
* cache

## 22.2 Storage Rules

* Storage does not redefine Domain state transitions.
* storage-specific types remain in Infrastructure.
* concurrency conflicts are explicit.
* migrations are versioned.
* failure is not hidden.
* data classification is preserved.
* deletion semantics are honored.
* backup and restore are documented.

## 22.3 Storage Provider Replacement

Replacement requires:

* contract compatibility
* migration plan
* data validation
* backup
* rollback
* performance validation
* security validation
* provenance preservation

---

# 23. Memory Extension Architecture

A Memory extension may provide:

* storage
* retrieval
* ranking
* summarization
* expiry
* compaction
* encryption
* deletion

Memory Manager retains ownership of:

* scope
* retention policy
* classification
* deletion decision
* promotion decision

An extension must not promote Memory to Knowledge automatically.

---

# 24. Knowledge Extension Architecture

A Knowledge extension may provide:

* storage
* full-text indexing
* semantic indexing
* retrieval
* import
* export
* document parsing
* embedding
* supersession support

Knowledge Manager retains ownership of:

* Knowledge authority
* provenance requirements
* approval
* version
* supersession
* classification
* capture state

An external vector store is not the authoritative Knowledge source.

---

# 25. Event Subscriber Extension

## 25.1 Purpose

An Event Subscriber extension reacts to Domain, Application, Integration, or Infrastructure Events.

Examples:

* notification
* audit export
* metrics update
* search projection
* Knowledge candidate detection
* external integration

## 25.2 Rules

* Event subscriber does not mutate publisher state directly.
* duplicate Events are handled.
* failures are isolated.
* delivery policy is explicit.
* ordering assumptions are explicit.
* sensitive Event data is minimized.
* subscriber-specific failure does not rewrite source state.

## 25.3 Side Effects

A subscriber with external side effects must declare:

* idempotency
* destination
* permission
* retry policy
* compensation or verification behavior

---

# 26. Workflow Template Extension

## 26.1 Purpose

A Workflow Template defines a reusable Workflow structure for a known engineering scenario.

Examples:

* code change
* build and test
* PowerPoint validation
* screenshot comparison
* Git commit
* Knowledge capture

## 26.2 Template Contents

* Template ID
* version
* purpose
* required capabilities
* Plan Step patterns
* dependencies
* approval gates
* retry guidance
* acceptance criteria
* recovery guidance
* required inputs
* produced artifacts

## 26.3 Rules

* Template is not an active Workflow.
* Planner validates template applicability.
* Workflow Engine creates actual Workflow Steps.
* template cannot bypass approval.
* template references capabilities, not concrete Tools.
* template changes are versioned.
* active Workflows retain the template version used.

---

# 27. Planning Policy Extension

A Planning Policy extension may influence:

* decomposition
* risk classification
* approval requirement
* capability selection constraints
* retry eligibility
* acceptance criteria
* recovery recommendations

It must not:

* execute Tools
* directly change Task state
* select a concrete Tool endpoint
* bypass Domain invariants
* grant permission

Planning policy output is validated by the Planner.

---

# 28. Presentation Extension Architecture

## 28.1 Presentation Types

* CLI
* desktop
* web
* API
* MCP server
* chat interface

## 28.2 Rules

* Presentation invokes Application commands and queries.
* Presentation does not access repositories directly.
* Presentation does not invoke Tools directly.
* Presentation does not access database implementations.
* Presentation does not own Task or Workflow state.
* authentication and request validation are explicit.
* progress and approval remain correlated.

## 28.3 Presentation Replacement

A new Presentation should be addable without modifying Domain or Tool implementations.

---

# 29. Authentication Extension

An Authentication extension may integrate:

* local operating-system identity
* API key
* OAuth
* OpenID Connect
* enterprise identity provider
* certificate identity
* MCP client identity

## 29.1 Rules

* Authentication establishes identity.
* Authorization remains separate.
* external claims are validated.
* claim mapping is explicit.
* secret material is protected.
* identity provider failure is explicit.
* local development authentication does not become a production default silently.

---

# 30. Configuration Source Extension

A Configuration Source extension may retrieve values from:

* file
* environment
* command line
* user profile
* remote Configuration service
* operating-system registry
* project settings

## 30.1 Rules

* Configuration precedence is deterministic.
* source failure is explicit.
* secret values use references.
* Configuration values are typed.
* invalid snapshots are rejected.
* extension-specific Configuration is scoped.
* runtime reload is validated.

---

# 31. Observability Extension

Observability extensions may provide:

* log sink
* trace exporter
* metrics exporter
* audit exporter
* alert integration
* dashboard projection

## 31.1 Rules

* exporter failure does not corrupt Domain state.
* secrets are redacted.
* project content is not exported by default.
* high-cardinality identifiers are controlled.
* audit integrity is preserved.
* telemetry export follows data policy.
* exporter health is observable.

---

# 32. MCP Extension Architecture

## 32.1 MCP Client Extension

An MCP client extension connects Agent09 to an external MCP server.

It may provide:

* Tools
* resources
* prompts
* contextual data

## 32.2 MCP Server Extension

An MCP server extension exposes approved Agent09 capabilities to external clients.

## 32.3 MCP Rules

* MCP does not bypass Tool Host.
* MCP does not bypass Application authorization.
* MCP resources are untrusted.
* MCP Tools require capability registration.
* remote identity is validated.
* data scope is explicit.
* MCP endpoint access is audited.
* secret access is not exposed.
* protected branch operations still require approval.

---

# 33. Remote Tool Worker Extension

## 33.1 Worker Registration

A remote Tool Worker registers:

* Worker ID
* host
* operating system
* version
* trust
* capabilities
* Tool versions
* health
* supported projects
* resource limits
* protocol version

## 33.2 Worker Rules

* Worker authentication is mandatory.
* trust is explicit.
* capabilities are scoped.
* repository access is scoped.
* results are normalized.
* connection loss may produce unknown state.
* non-idempotent retry requires verification.
* worker logs do not replace Host state.

## 33.3 Windows Worker

A Windows Worker may extend Agent09 with:

* Visual Studio
* PowerPoint
* screenshot
* Windows Build
* Office automation
* COM-based integrations

---

# 34. Extension Packaging

## 34.1 Package Contents

An extension package may include:

* descriptor
* binaries
* dependencies
* Configuration schema
* permission declaration
* documentation
* license
* integrity metadata
* signature
* migration scripts
* tests or validation metadata

## 34.2 Package Rules

* package contents are deterministic where practical.
* package version is immutable.
* dependency versions are declared.
* native dependencies are declared.
* platform requirements are declared.
* package hash is recorded.
* package extraction prevents path traversal.
* executable content is not run during inspection.

---

# 35. Extension Versioning

## 35.1 Version Dimensions

Agent09 distinguishes:

* extension implementation version
* extension contract version
* capability version
* Configuration schema version
* data schema version
* protocol version
* artifact format version

## 35.2 Semantic Meaning

A version change may indicate:

* backward-compatible fix
* backward-compatible capability addition
* behavior change
* contract-breaking change
* security fix
* deprecation
* platform change

## 35.3 Compatibility Rules

* exact compatibility is validated before activation.
* unsupported major contract versions are rejected.
* optional new fields are tolerated when contract permits.
* required unknown fields cause validation failure.
* active operations retain the version used at start.
* historical records preserve extension version.

---

# 36. Contract Evolution

## 36.1 Additive Change

Preferred changes:

* optional field
* new capability
* new nonbreaking error code
* new optional metadata
* new health detail

## 36.2 Breaking Change

Breaking changes include:

* removed required field
* changed field meaning
* changed idempotency
* changed side effect
* changed permission requirement
* incompatible result shape
* incompatible protocol

## 36.3 Breaking Change Rule

A breaking contract change requires:

* new major contract version
* migration guidance
* compatibility documentation
* tests
* deprecation period where practical
* ADR when architecture is materially affected

---

# 37. Extension Compatibility Matrix

Compatibility should be evaluated across:

| Dimension            | Example                      |
| -------------------- | ---------------------------- |
| Agent09 version      | `1.x`                        |
| Contract version     | Tool Contract `1`            |
| OS                   | Linux, Windows               |
| CPU architecture     | x64, ARM64                   |
| Runtime              | .NET version                 |
| External application | PowerPoint version           |
| Protocol             | Remote Tool Protocol version |
| Configuration schema | version                      |
| Data schema          | version                      |
| Security policy      | required trust level         |

---

# 38. Extension Upgrade

## 38.1 Upgrade Sequence

```text id="ext005"
Stop New Invocation
    |
    v
Drain or Cancel Active Work
    |
    v
Validate New Package
    |
    v
Backup Extension Data
    |
    v
Apply Migration
    |
    v
Initialize New Version
    |
    v
Run Health Validation
    |
    v
Mark Available
```

## 38.2 Upgrade Rules

* active invocation is not silently transferred.
* package integrity is validated.
* Configuration compatibility is checked.
* migration is versioned.
* rollback plan exists.
* capability changes are reported.
* security permission changes require review.
* Human approval may be required for increased permission.

---

# 39. Extension Rollback

Rollback requires:

* previous package
* compatible Configuration
* compatible data
* migration rollback or backup
* prior permission state
* prior trust state

Rollback must not discard invocation history.

If rollback compatibility cannot be established, the extension remains unavailable.

---

# 40. Extension Deprecation

Deprecation includes:

* deprecation reason
* replacement
* support end date
* migration guidance
* affected capabilities
* affected platforms
* security implications

Deprecated extension may remain usable according to policy.

Blocked extensions are not usable.

---

# 41. Extension Isolation

## 41.1 Isolation Options

* in-process
* separate AssemblyLoadContext or equivalent
* child process
* restricted process
* container
* virtual machine
* remote worker
* external service

## 41.2 Isolation Selection

Factors:

* trust
* privilege
* native dependency
* crash risk
* resource use
* platform
* licensing
* network access
* data sensitivity
* performance

## 41.3 In-Process Restriction

Only BuiltIn or explicitly Trusted extensions should run in-process.

## 41.4 Untrusted Extension

Untrusted extensions require a process, container, VM, or remote isolation boundary and restricted permissions.

---

# 42. Extension Communication

## 42.1 In-Process Communication

Uses direct contract invocation.

## 42.2 Local Process Communication

May use:

* standard input and output
* named pipe
* Unix socket
* loopback HTTP
* local RPC

## 42.3 Remote Communication

Requires:

* secure transport
* endpoint authentication
* authorization
* protocol versioning
* timeout
* cancellation
* result integrity
* correlation
* replay protection

## 42.4 Communication Rule

Transport concerns remain outside Domain contracts.

---

# 43. Extension Data Access

## 43.1 Data Access Principle

Extensions receive only the data required for the current operation.

## 43.2 Direct Database Access

Extensions must not directly access Agent09 operational databases unless they are the registered storage implementation for that contract.

## 43.3 Context Access

AI and Tool extensions receive prepared inputs.

They do not query arbitrary Context sources unless their contract explicitly represents a Context Source extension.

## 43.4 Knowledge Access

Knowledge access occurs through Knowledge Manager contracts.

## 43.5 Memory Access

Memory access occurs through Memory Manager contracts and scope policy.

## 43.6 Filesystem Access

Filesystem access is limited to approved paths.

---

# 44. Extension Secret Access

An extension requiring a secret declares a secret reference requirement.

Runtime flow:

```text id="ext006"
Extension
    |
    | Secret Reference Request
    v
Secret Provider
    |
    | Scoped Secret
    v
Extension Adapter
```

Rules:

* secret value is not persisted in invocation data.
* secret value is not logged.
* secret access is bounded by purpose.
* secret is released as soon as practical.
* extension cannot enumerate unrelated secrets.
* secret access may be audited.

---

# 45. Extension Network Access

Network permission includes:

* destination
* port
* protocol
* purpose
* data classification
* proxy
* timeout
* certificate policy

An extension must not open arbitrary outbound connections unless policy explicitly allows it.

Inbound listening requires explicit deployment approval.

---

# 46. Extension Error Model

Extension errors are normalized into categories such as:

* InvalidInput
* Unauthorized
* PolicyRejected
* Unavailable
* DependencyUnavailable
* Timeout
* Cancelled
* Conflict
* ResourceExhausted
* InvalidOutput
* TransientFailure
* PermanentFailure
* Unknown

Provider-specific exceptions remain inside the extension boundary.

---

# 47. Extension Timeout

Every potentially long-running extension operation defines:

* timeout support
* default timeout
* maximum timeout
* timeout behavior
* cleanup behavior
* external-state uncertainty behavior

Timeout does not automatically imply safe retry.

---

# 48. Extension Cancellation

Cancellation support is declared.

Possible support levels:

* immediate
* cooperative
* best effort
* unsupported

An extension that cannot cancel immediately must report:

* cancellation requested
* current operation status
* expected cleanup
* uncertainty

---

# 49. Extension Idempotency

Each operation declares:

* idempotent
* conditionally idempotent
* non-idempotent
* unknown

Examples:

| Operation          | Classification           |
| ------------------ | ------------------------ |
| Repository status  | Idempotent               |
| Build              | Conditionally idempotent |
| Screenshot capture | Usually idempotent       |
| Image compare      | Idempotent               |
| Git commit         | Non-idempotent           |
| Git push           | Non-idempotent           |
| File deletion      | Non-idempotent           |
| Knowledge indexing | Conditionally idempotent |

Retry policy uses this declaration.

---

# 50. Extension Health

## 50.1 Health Information

* extension state
* last successful operation
* last failure
* dependency health
* resource health
* version
* latency
* queue depth
* available capabilities
* degraded capabilities

## 50.2 Health Rules

* health checks are bounded.
* expensive checks are avoided.
* health does not replace actual invocation validation.
* stale health is marked.
* health failure may remove extension from capability resolution.
* degraded extension is used only when policy allows.

---

# 51. Extension Observability

Every invocation should expose:

* Extension ID
* Instance ID
* version
* capability
* Task ID
* Workflow ID
* Execution ID
* Tool Invocation or Model Invocation ID
* duration
* result
* failure category
* retry
* resource use
* remote Worker ID
* artifact references

Sensitive content is not included by default.

---

# 52. Extension Audit

Audit is required for:

* extension installation
* trust grant
* trust revocation
* permission change
* secret access policy
* protected branch capability
* destructive capability
* Frontier provider registration
* external disclosure
* remote Worker trust
* extension upgrade
* rollback
* removal

---

# 53. Extension Testing

## 53.1 Contract Tests

Verify:

* descriptor validity
* input validation
* output schema
* error normalization
* timeout
* cancellation
* correlation
* version compatibility
* idempotency declaration

## 53.2 Integration Tests

Verify:

* real external system interaction
* authentication
* permission enforcement
* lifecycle
* health
* cleanup
* artifact production
* failure mapping

## 53.3 Security Tests

Verify:

* path traversal protection
* command injection protection
* secret redaction
* permission boundaries
* network restriction
* malicious output handling
* package integrity
* trust enforcement

## 53.4 Compatibility Tests

Verify extension against supported:

* Agent09 versions
* contract versions
* operating systems
* runtime versions
* external application versions
* protocol versions

## 53.5 Failure Tests

Verify:

* process crash
* network loss
* timeout
* cancellation
* malformed output
* dependency failure
* partial external side effect
* unknown state
* restart recovery

---

# 54. Tool Certification Levels

Optional certification levels may include:

| Level             | Meaning                                              |
| ----------------- | ---------------------------------------------------- |
| `Experimental`    | Incomplete and unstable                              |
| `Development`     | Suitable for development use                         |
| `Validated`       | Contract and integration tests passed                |
| `Trusted`         | Security and operational review passed               |
| `ProductionReady` | Full support, compatibility, and recovery validation |

Certification is metadata and does not replace runtime permission checks.

---

# 55. Extension Documentation Requirements

Each extension should document:

* purpose
* capabilities
* permissions
* supported platforms
* dependencies
* Configuration
* secret requirements
* lifecycle
* health
* timeout
* cancellation
* side effects
* idempotency
* failure categories
* artifacts
* data classification
* deployment
* upgrade
* rollback
* testing
* troubleshooting

---

# 56. Example: Git Tool Extension

## 56.1 Capabilities

* repository inspect
* status
* diff
* stage
* commit
* push
* fetch
* branch inspect

## 56.2 Permissions

* repository read
* repository write
* process execution
* network outbound for remote operation
* credential helper use

## 56.3 Rules

* protected branch operation requires approval.
* commit success requires commit hash.
* push success requires remote confirmation.
* credentials are not returned.
* repository path is scoped.
* connection loss during push may produce unknown state.

---

# 57. Example: PowerPoint Tool Extension

## 57.1 Capabilities

* open presentation
* navigate slide
* start slideshow
* save
* export
* close presentation

## 57.2 Deployment

* Windows Tool Worker
* interactive desktop session
* PowerPoint installed
* licensed user context

## 57.3 Permissions

* presentation file read
* presentation file write when approved
* desktop automation
* application process access

## 57.4 Rules

* Tool does not call Screenshot Tool directly.
* Workflow coordinates capture.
* overwrite requires policy approval.
* application crash is isolated.
* uncertain save state is explicit.

---

# 58. Example: Screenshot Tool Extension

## 58.1 Capabilities

* capture screen
* capture window
* capture region

## 58.2 Permissions

* desktop capture
* artifact write

## 58.3 Rules

* target scope is explicit.
* unrelated screen content is minimized.
* output classification is inherited.
* display metadata is recorded.
* screenshot is stored as an Artifact.

---

# 59. Example: Local AI Provider Extension

## 59.1 Capabilities

* local reasoning
* local structured output
* local summarization
* optional embedding

## 59.2 Deployment

* separate local process
* loopback or local IPC
* model files on local storage

## 59.3 Rules

* provider does not access repository directly.
* prompt is supplied by Reasoning Engine.
* response is validated.
* model health is reported.
* GPU and memory usage are bounded.
* provider failure is isolated.

---

# 60. Example: Frontier AI Provider Extension

## 60.1 Capabilities

* Frontier reasoning
* architecture review
* difficult diagnosis
* optional structured output

## 60.2 Permissions

* approved outbound network
* scoped Secret Provider access
* approved Disclosure Package access

## 60.3 Rules

* Human or policy approval is enforced.
* only disclosure-safe Context is sent.
* usage metadata is captured.
* provider response is untrusted.
* provider does not execute Tools.
* failure does not stop Local operation.

---

# 61. Example: Knowledge Index Extension

## 61.1 Capabilities

* full-text indexing
* semantic indexing
* search
* reindex
* delete index entries

## 61.2 Rules

* index is derived data.
* Knowledge source remains authoritative.
* source version is preserved.
* external embedding requires disclosure policy.
* index failure does not delete Knowledge.
* source deletion triggers cleanup.

---

# 62. Example: Workflow Template Extension

A PowerPoint validation template may define:

```text id="ext007"
Open Presentation
    |
    v
Navigate Slide
    |
    v
Capture Screenshot
    |
    v
Compare Image
    |
    v
Close Presentation
```

It references capabilities rather than Tool classes.

The Workflow Engine creates the executable Workflow.

---

# 63. Extension Conflict Resolution

Conflicts may occur when multiple extensions provide the same capability.

Resolution considers:

* explicit project preference
* trust
* health
* capability version
* platform
* latency
* Local First policy
* cost
* resource availability
* security classification
* deployment location

Ambiguous resolution without policy causes explicit failure rather than arbitrary selection.

---

# 64. Extension Fallback

Fallback may occur when:

* selected extension unavailable
* health degraded
* dependency unavailable
* policy permits alternative
* capability contract is compatible

Fallback must not:

* reduce required security
* bypass Human approval
* change side effects silently
* disclose data externally without approval
* select a lower-capability extension without validation

---

# 65. Extension Configuration Isolation

Each extension receives a Configuration section scoped to its Instance ID.

Example logical structure:

```text id="ext008"
extensions:
  agent09.tool.git:
    instances:
      local:
        enabled: true
        executable: git
        timeout: 60
```

Structure is illustrative.

Extensions must not scan unrelated Configuration sections.

---

# 66. Extension Resource Limits

Limits may include:

* concurrent invocations
* CPU
* memory
* GPU
* process count
* open files
* network bandwidth
* artifact size
* log size
* execution time
* queue size

Resource-limit violation produces explicit failure or backpressure.

---

# 67. Extension Security Constraints

1. Extensions are denied by default until validated.
2. Discovery does not imply activation.
3. Activation does not imply unrestricted permission.
4. Extension output is untrusted.
5. external SDK types remain inside adapters.
6. secrets are scoped.
7. network access is explicit.
8. filesystem access is scoped.
9. untrusted extensions do not run in-process.
10. protected branch operations require approval.
11. Frontier disclosure remains explicit.
12. Tool extensions do not invoke other Tools directly.
13. extensions do not mutate Core state directly.
14. audit is preserved.
15. package integrity is checked.
16. remote Workers are authenticated.
17. unknown external state is not treated as success.
18. extension upgrade cannot silently increase permissions.
19. Human authority remains final.
20. documentation remains authoritative.

---

# 68. Extension Performance Rules

* capability resolution is cached where safe.
* health checks are bounded.
* large outputs use streaming or artifact references.
* remote invocation uses bounded payloads.
* extension initialization may be lazy when optional.
* expensive providers use queues.
* backpressure is applied.
* retries are bounded.
* extension logging does not overwhelm storage.
* indexing and embedding may run asynchronously.

Performance optimization must not bypass security or ownership.

---

# 69. Extension Reliability Rules

* active invocation is correlated.
* failure is normalized.
* timeout is explicit.
* cancellation is explicit.
* process crash is isolated where practical.
* retries preserve attempt history.
* remote connection loss may produce unknown state.
* durable Core state remains authoritative.
* extension removal does not erase history.
* upgrade and rollback preserve compatibility information.

---

# 70. Extension Invariants

The following invariants are mandatory.

1. Extensions implement contracts.
2. Extensions do not own Core state.
3. Extensions do not bypass component owners.
4. Tools do not call other Tools directly.
5. AI providers do not execute Tools.
6. Presentation extensions do not access Infrastructure directly.
7. storage extensions do not redefine Domain meaning.
8. Memory extensions do not create Knowledge authority.
9. Knowledge indexes remain derived.
10. extension output is untrusted.
11. capability is separate from permission.
12. trust is explicit.
13. discovery is separate from activation.
14. version compatibility is validated.
15. active operations preserve extension version.
16. extension failure is isolated.
17. secrets remain scoped.
18. protected operations preserve approval.
19. Human authority remains final.
20. code implements approved Architecture documents.

---

# 71. Initial Extension Baseline

The first Agent09 implementation should support:

* built-in extension registration
* Tool descriptors
* Tool capability registry
* Local AI provider contract
* Frontier AI provider contract
* Git Tool
* Build Tool
* Image Compare Tool
* optional Windows Tool Worker
* Visual Studio Tool
* PowerPoint Tool
* Screenshot Tool
* Context Source contracts
* storage adapter contracts
* in-process Event subscribers
* typed extension Configuration
* health reporting
* version validation
* permission declarations
* audit for privileged operations

Dynamic third-party plugin loading may be introduced after Core contracts stabilize.

---

# 72. Extension Evolution Phases

## Phase 1: Built-In Extensions

* compile-time registration
* trusted implementations
* simple lifecycle
* contract tests

## Phase 2: Local Package Extensions

* descriptor
* package validation
* trust decision
* isolated loading
* independent versioning

## Phase 3: Remote Tool Workers

* authenticated worker registration
* capability routing
* remote invocation
* artifact transfer
* version negotiation

## Phase 4: Managed Extension Ecosystem

* package registry
* signatures
* policy
* certification
* automated compatibility testing
* controlled updates

Each phase must preserve Core ownership and security rules.

---

# 73. Extension Decision Guidelines

Add a new extension when:

* an existing contract supports another implementation
* a new external system must be integrated
* a capability must be platform-specific
* isolation is required
* provider replacement is desired
* deployment flexibility is needed

Change Core architecture only when:

* a new Domain concept is required
* existing ownership is insufficient
* existing contracts cannot represent the capability safely
* an approved ADR authorizes the change

Do not change Core merely to accommodate one vendor-specific SDK.

---

# 74. Out of Scope

This document does not select:

* MEF
* Managed Extensibility Framework implementation
* custom plugin framework
* AssemblyLoadContext strategy
* NuGet package registry
* OCI image registry
* extension marketplace
* code-signing provider
* vulnerability scanner
* sandbox runtime
* remote Tool protocol technology
* MCP SDK
* extension manifest format
* package installation directory
* automatic update mechanism
* license-enforcement mechanism

Those decisions require later Specifications, Security decisions, Development planning, or ADRs.

---

# 75. Traceability

## 75.1 Derived From

* `AGENTS.md`
* `docs/01-vision/0001-Vision.md`
* `docs/02-architecture/0210-SystemContext.md`
* `docs/02-architecture/0220-ComponentModel.md`
* `docs/02-architecture/0230-InteractionModel.md`
* `docs/02-architecture/0240-StateModel.md`
* `docs/02-architecture/0250-LayerArchitecture.md`
* `docs/02-architecture/0260-DataArchitecture.md`
* `docs/02-architecture/0270-DeploymentArchitecture.md`

## 75.2 Referenced By

* `docs/02-architecture/0290-SecurityArchitecture.md`
* `docs/03-Domain/0340-ToolModel.md`
* `docs/03-Domain/0350-AgentModel.md`
* `docs/03-Domain/0360-KnowledgeModel.md`
* `docs/03-Domain/0370-EventModel.md`
* `docs/04-Specification/`
* `docs/05-API/`
* `docs/06-Development/`
* Tool Specifications
* Provider Specifications
* MCP Specifications
* Remote Worker Specifications
* Extension packaging documents
* Extension development guides
* Architecture tests

---

# 76. References

* `AGENTS.md`
* `docs/01-vision/0001-Vision.md`
* `docs/02-architecture/0210-SystemContext.md`
* `docs/02-architecture/0220-ComponentModel.md`
* `docs/02-architecture/0230-InteractionModel.md`
* `docs/02-architecture/0240-StateModel.md`
* `docs/02-architecture/0250-LayerArchitecture.md`
* `docs/02-architecture/0260-DataArchitecture.md`
* `docs/02-architecture/0270-DeploymentArchitecture.md`
* `docs/02-architecture/0290-SecurityArchitecture.md`
* `docs/03-Domain/0340-ToolModel.md`
* `docs/03-Domain/0350-AgentModel.md`
* `docs/03-Domain/0370-EventModel.md`
