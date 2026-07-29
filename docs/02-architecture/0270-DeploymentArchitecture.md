# 0270-DeploymentArchitecture.md

---

# Document Metadata

| Field        | Value                                                                                                                                                                                                                                                                                                                                    |
| ------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Document     | Deployment Architecture                                                                                                                                                                                                                                                                                                                  |
| Document ID  | ARC-0270                                                                                                                                                                                                                                                                                                                                 |
| Version      | 1.0.1                                                                                                                                                                                                                                                                                                                                    |
| Status       | Draft                                                                                                                                                                                                                                                                                                                                    |
| Owner        | Agent09 Architecture Team                                                                                                                                                                                                                                                                                                                |
| Depends On   | `AGENTS.md`, `docs/01-vision/0001-Vision.md`, `docs/02-architecture/0210-SystemContext.md`, `docs/02-architecture/0220-ComponentModel.md`, `docs/02-architecture/0230-InteractionModel.md`, `docs/02-architecture/0240-StateModel.md`, `docs/02-architecture/0250-LayerArchitecture.md`, `docs/02-architecture/0260-DataArchitecture.md` |
| Last Updated | 2026-07-30                                                                                                                                                                                                                                                                                                                               |

---

# 1. Purpose

This document defines the deployment architecture of Agent09.

It establishes:

* The logical and physical runtime topology
* Supported deployment modes
* Process and host boundaries
* Local First deployment behavior
* Local AI runtime placement
* Frontier AI connectivity
* Tool execution boundaries
* Operating-system integration
* Windows application automation
* Linux host execution
* repository workspace placement
* persistent storage placement
* Event Bus placement
* artifact storage
* process isolation
* network boundaries
* security zones
* startup and shutdown behavior
* health and readiness
* scaling
* resilience
* backup and recovery
* upgrade and rollback
* observability
* development, test, and production-like environments

This document defines how Agent09 architecture is deployed without changing the ownership, interaction, state, layer, or data rules defined in preceding Architecture documents.

---

# 2. Scope

This document covers deployment architecture for:

* Agent09 Host
* Presentation endpoints
* Task Manager
* Context Manager
* Reasoning Engine
* Planner
* Workflow Engine
* Execution Engine
* Tool Host
* Memory Manager
* Knowledge Manager
* Event Bus
* Configuration
* Logging and observability
* Local AI runtime
* Frontier AI providers
* Git repositories
* Build systems
* Visual Studio
* PowerPoint
* Screenshot capture
* Image comparison
* MCP integrations
* structured operational storage
* document storage
* artifact storage
* search and embedding indexes
* secret providers

This document does not define:

* Exact cloud vendor
* Exact database product
* Exact container platform
* Exact operating-system image
* Exact Kubernetes manifests
* Exact systemd unit
* Exact Windows Service configuration
* Exact firewall commands
* Exact TLS certificate process
* Exact CI/CD implementation
* Exact package format
* Exact infrastructure-as-code implementation
* Exact server sizing

Those details belong to Deployment Specifications, Operations documents, Security Specifications, or ADRs.

---

# 3. Deployment Goals

Agent09 deployment must support the following goals.

## 3.1 Local First

Agent09 should perform normal reasoning, planning, Workflow coordination, execution, data storage, and Tool invocation locally whenever practical.

Frontier services are optional and policy-controlled.

## 3.2 Human Control

The deployment must preserve Human approval and review boundaries.

No topology may bypass:

* approval gates
* protected branch controls
* disclosure policy
* privileged Tool authorization
* cancellation
* audit

## 3.3 Recoverability

The deployment must preserve sufficient durable state to recover:

* Tasks
* Workflows
* Workflow Steps
* Execution history
* approval waits
* retry schedules
* escalation state
* Knowledge
* critical audit history

## 3.4 Isolation

Tool failures, provider failures, and external-system failures should be isolated from Core state ownership.

## 3.5 Replaceability

Local models, Frontier providers, Tools, storage adapters, presentation surfaces, and infrastructure technologies should be replaceable without redefining Domain concepts.

## 3.6 Operability

The runtime must expose:

* health
* readiness
* state
* logs
* traces
* metrics
* failure reasons
* active work
* waiting work
* blocked work
* version information

## 3.7 Security

The deployment must enforce:

* least privilege
* secret isolation
* network restriction
* disclosure control
* filesystem boundaries
* process boundaries
* auditability
* secure defaults

## 3.8 Portability

The architecture should support:

* local Linux deployment
* local Windows deployment
* mixed Linux and Windows deployment
* developer workstation deployment
* dedicated workstation deployment
* optional remote service deployment

---

# 4. Deployment Principles

## 4.1 Logical Components Do Not Require Separate Processes

A component boundary does not automatically imply a separate executable or network service.

By default, Agent09 components may run in one process when:

* ownership remains clear
* failure isolation is acceptable
* scaling does not require separation
* security does not require separation
* deployment simplicity is preferred

## 4.2 Process Separation Is Deliberate

A component or Tool should move to a separate process when one or more of the following applies:

* platform incompatibility
* external application automation
* crash isolation
* resource isolation
* privilege separation
* incompatible runtime
* long-running Tool operation
* GPU isolation
* remote host requirement
* independent scaling
* untrusted plugin execution

## 4.3 Deployment Does Not Change Ownership

Moving a component into another process does not transfer ownership.

Examples:

* The Workflow Engine still owns Workflow state if hosted remotely.
* The Tool Host still owns Tool Invocation state if Tool execution is remote.
* The Reasoning Engine still owns Escalation state if a provider adapter is remote.
* The Human still retains final authority.

## 4.4 Local Data Is Preferred

Operational data, project files, Context Packages, Memory, Knowledge, and audit records remain local by default.

External storage requires explicit architectural and security approval.

## 4.5 External Services Are Treated as Untrusted

Frontier AI providers, remote MCP servers, GitHub, and remote Tool hosts are external systems.

Their responses are validated and classified.

## 4.6 Durable State Precedes Recovery Claims

Agent09 must not claim recoverability unless the required state is durably stored.

## 4.7 One Host Is the Default

The initial deployment should favor a single Agent09 Host process plus isolated external Tool or AI processes where required.

Distribution is introduced only for a demonstrated requirement.

## 4.8 Configuration Is Environment-Specific

Deployment-specific values belong to Configuration.

Domain and Application behavior must not contain environment-specific addresses or paths.

---

# 5. Deployment Context

```text id="dcmt01"
+--------------------------------------------------------------+
| Human                                                        |
| CLI, Desktop UI, Web UI, API, or MCP Client                 |
+--------------------------------------------------------------+
                              |
                              v
+--------------------------------------------------------------+
| Agent09 Host                                                 |
| Presentation, Application Coordination, Domain, Runtime      |
+--------------------------------------------------------------+
        |                  |                   |
        |                  |                   |
        v                  v                   v
+---------------+  +----------------+  +----------------------+
| Local Storage |  | Local AI      |  | Tool Execution       |
| Operational   |  | Runtime       |  | Processes or Hosts   |
| Knowledge     |  | llama.cpp     |  | Git, Build, VS, PPT  |
| Memory        |  | or compatible |  | Screenshot, Compare  |
+---------------+  +----------------+  +----------------------+
        |
        v
+--------------------------------------------------------------+
| Optional External Systems                                    |
| Frontier AI, GitHub, Remote MCP, Package Registries          |
+--------------------------------------------------------------+
```

---

# 6. Deployment Units

A Deployment Unit is a process, service, application, container, or externally managed runtime deployed independently.

Agent09 defines the following potential Deployment Units.

| Deployment Unit           | Default Placement                  | Mandatory Separation                 |
| ------------------------- | ---------------------------------- | ------------------------------------ |
| Agent09 Host              | Local primary machine              | No                                   |
| CLI Presentation          | Agent09 Host process               | No                                   |
| Desktop Presentation      | Local workstation                  | Sometimes                            |
| Web/API Presentation      | Agent09 Host or separate process   | No                                   |
| Local AI Runtime          | Local machine                      | Recommended                          |
| Frontier AI Adapter       | Agent09 Host                       | No                                   |
| Tool Worker               | Local or remote host               | Depends on Tool                      |
| Windows Automation Worker | Windows machine                    | Yes when primary Host is non-Windows |
| Build Worker              | Local or remote machine            | No                                   |
| Git Worker                | Local repository host              | No                                   |
| PowerPoint Worker         | Windows machine with PowerPoint    | Yes                                  |
| Visual Studio Worker      | Windows machine with Visual Studio | Yes                                  |
| Screenshot Worker         | Target desktop session             | Often                                |
| Image Compare Worker      | Local primary machine              | No                                   |
| Operational Data Store    | Local primary machine              | No                                   |
| Artifact Store            | Local primary machine              | No                                   |
| Knowledge Index           | Local primary machine              | No                                   |
| Event Transport           | In-process by default              | No                                   |
| Observability Collector   | Local or external                  | No                                   |

---

# 7. Primary Deployment Modes

Agent09 supports four principal deployment modes.

## 7.1 Mode A: Single-Machine Local Deployment

All Agent09 Core components and most Tools run on one machine.

```text id="dcmt02"
Machine A
├── Agent09 Host
├── Local AI Runtime
├── Operational Store
├── Memory Store
├── Knowledge Store
├── Artifact Store
├── Git Tool
├── Build Tool
├── Screenshot Tool
└── Image Compare Tool
```

Suitable for:

* initial development
* Linux-based engineering work
* personal workstation use
* local repositories
* simple build environments

Benefits:

* simple deployment
* minimal network exposure
* low latency
* strong Local First behavior
* straightforward debugging

Limitations:

* one-machine resource contention
* limited crash isolation
* platform-specific Tools may be unavailable
* GPU and build workloads may compete

## 7.2 Mode B: Mixed Linux and Windows Deployment

The primary Agent09 Host runs on Linux.

Windows-specific Tools run on a Windows Tool Worker.

```text id="dcmt03"
Linux Machine
├── Agent09 Host
├── Local AI Runtime
├── Operational Store
├── Knowledge and Memory
├── Git Tool
├── Build Tool
└── Image Compare Tool
        |
        | Authenticated Tool Protocol
        v
Windows Machine
├── Windows Tool Worker
├── Visual Studio Tool
├── PowerPoint Tool
└── Screenshot Tool
```

Suitable for:

* Linux-based Agent09 development
* Visual Studio automation
* PowerPoint testing
* Windows desktop capture
* mixed-platform engineering

Benefits:

* preserves Linux primary environment
* supports Windows-only applications
* separates desktop automation failures
* supports dedicated Windows test workstation

Limitations:

* network and identity complexity
* cross-machine workspace synchronization
* external-state uncertainty
* desktop session management
* higher operational complexity

## 7.3 Mode C: Dedicated Local Workstation Deployment

Agent09 runs on a dedicated engineering workstation with GPU and Tools.

```text id="dcmt04"
Dedicated Workstation
├── Agent09 Host
├── Local AI Runtime
├── GPU
├── Repository Workspaces
├── Build Tools
├── Desktop Automation
├── Operational Storage
└── Observability
```

Suitable for:

* frequent local AI use
* long-running Workflows
* isolated engineering automation
* reduced impact on Human workstation

## 7.4 Mode D: Distributed Service Deployment

Agent09 components or workers run across multiple machines or services.

```text id="dcmt05"
Presentation Host
        |
        v
Application Host
        |
        +--> Data Services
        +--> Local AI Host
        +--> Tool Worker Pool
        +--> Windows Automation Worker
        +--> Observability
```

Suitable for:

* multiple users
* multiple repositories
* high concurrency
* dedicated worker pools
* organizational deployment

This mode is not the default initial implementation.

It requires stronger service authentication, durable messaging, distributed coordination, and operations maturity.

---

# 8. Recommended Initial Deployment

The recommended initial deployment is:

* Linux primary Host
* single Agent09 Host process
* local structured storage
* local document and artifact storage
* local Event Bus
* local AI runtime
* local Git and Build Tools
* optional Windows Tool Worker
* optional Frontier AI connectivity
* local observability
* manually configured trusted Tool endpoints

```text id="dcmt06"
Khadas Edge2 or Linux Workstation
├── Agent09 Host
│   ├── Presentation
│   ├── Task Manager
│   ├── Context Manager
│   ├── Reasoning Engine
│   ├── Planner
│   ├── Workflow Engine
│   ├── Execution Engine
│   ├── Tool Host
│   ├── Memory Manager
│   └── Knowledge Manager
├── Local AI Runtime
├── Local Data
├── Repository Workspace
└── Local Tools

Optional Windows Workstation
├── Windows Tool Worker
├── Visual Studio
├── PowerPoint
└── Screenshot Capture
```

---

# 9. Agent09 Host Deployment

## 9.1 Responsibilities

The Agent09 Host Deployment Unit:

* starts the runtime
* validates Configuration
* initializes storage
* initializes Event Bus
* initializes Application components
* initializes Tool Host
* registers provider adapters
* starts Presentation endpoints
* exposes health and readiness
* coordinates shutdown
* flushes logs and telemetry

## 9.2 Process Model

The default Agent09 Host is one process.

It may contain:

* Hosting Layer
* Presentation Layer
* Application Layer
* Domain Layer
* Infrastructure adapters
* provider adapters
* in-process Tools

## 9.3 Host Boundary

The Host process must not directly contain:

* Windows-only application automation when running on Linux
* untrusted Tool plugin code without isolation
* large external model runtime if process isolation is needed
* unrestricted shell access outside Tool policy

## 9.4 Host Identity

The Host should have a stable runtime identity including:

* instance ID
* host name
* environment
* version
* process start time
* Configuration version
* deployment mode
* supported capabilities

---

# 10. Presentation Deployment

## 10.1 CLI

The CLI may run:

* in the Agent09 Host process
* as a thin client to a local Agent09 service
* as a remote authenticated client

The initial deployment may use an in-process CLI.

## 10.2 Desktop UI

A desktop UI may run:

* in the same process as the Host
* in a separate process on the same machine
* as a remote client

Separate process deployment is preferred when UI failure should not stop active Workflows.

## 10.3 Web or API

A Web or API surface may run:

* in the Host process
* in a separate Presentation process

A separate process is preferred when:

* multiple users are supported
* independent scaling is required
* internet or network exposure exists
* stricter network zoning is required

## 10.4 MCP Server Presentation

An Agent09 MCP server endpoint may expose approved Agent09 capabilities.

It must not expose:

* unrestricted Tool execution
* raw secret access
* direct Domain mutation
* unapproved Frontier disclosure
* protected branch write without approval

---

# 11. Local AI Runtime Deployment

## 11.1 Purpose

The Local AI runtime provides the default reasoning capability.

## 11.2 Placement

The Local AI runtime may run:

* as a separate local process
* as a local service
* as an in-process library where supported
* on a dedicated local AI machine

A separate process is recommended because it provides:

* memory isolation
* crash isolation
* model lifecycle isolation
* easier replacement
* clearer GPU resource boundaries

## 11.3 Local AI Topology

```text id="dcmt07"
Agent09 Host
    |
    | Local provider contract
    v
Local AI Adapter
    |
    | Local IPC or loopback transport
    v
Local AI Runtime
    |
    v
Model Files
```

## 11.4 Local AI Data Rules

* model files remain local
* prompts remain local
* responses remain local
* model usage is recorded
* provider failure is isolated
* secrets are excluded
* Context Package references remain traceable

## 11.5 GPU Deployment

GPU use is optional.

The deployment should support:

* CPU-only local reasoning
* GPU-accelerated reasoning
* configurable model selection
* memory limit
* concurrent invocation limit
* model unload
* health monitoring

## 11.6 Resource Contention

Local model execution may compete with:

* build processes
* image comparison
* desktop automation
* other AI invocations

The deployment must support resource policy and concurrency limits.

---

# 12. Frontier AI Deployment

## 12.1 Purpose

Frontier AI provides optional escalation capability.

## 12.2 Placement

The Frontier adapter normally runs in the Agent09 Host.

The provider runs externally.

```text id="dcmt08"
Agent09 Host
    |
    | Approved disclosure request
    v
Frontier Provider Adapter
    |
    | TLS
    v
External Frontier AI Provider
```

## 12.3 Network Policy

Outbound connectivity should be restricted to:

* approved provider endpoints
* approved ports
* approved DNS names
* approved proxy paths

## 12.4 Secret Placement

Provider credentials belong in a Secret Provider.

They must not be stored in:

* Task data
* Context Packages
* Memory
* Knowledge
* logs
* Events
* repository files
* model prompts

## 12.5 Disclosure Boundary

The Frontier adapter receives only the approved Disclosure Package.

It must not independently retrieve arbitrary project data.

## 12.6 Frontier Failure

Frontier provider failure does not stop the Agent09 Host.

It results in:

* failed or timed-out Model Invocation
* failed or recoverable Escalation
* Human-visible diagnostic
* no change to Local data ownership

---

# 13. Tool Deployment Architecture

## 13.1 Tool Placement Categories

Tools may run:

* in-process
* out-of-process on the same machine
* on a remote Tool Worker
* through an external service
* through MCP

## 13.2 In-Process Tool

Suitable for:

* deterministic libraries
* low-risk operations
* image comparison
* local metadata inspection
* simple file parsing

Benefits:

* low latency
* simple deployment

Risks:

* Tool crash may affect Host
* weaker privilege isolation

## 13.3 Local Out-of-Process Tool

Suitable for:

* build process
* Git command execution
* local model process
* document conversion
* untrusted parser
* long-running operation

Benefits:

* crash isolation
* timeout enforcement
* process termination
* resource limits

## 13.4 Remote Tool Worker

Suitable for:

* Windows-only Tools
* dedicated build machine
* GPU machine
* licensed desktop applications
* isolated repository environment

## 13.5 External Service Tool

Suitable for:

* GitHub API
* remote build service
* approved MCP server
* package registry
* external issue tracker

## 13.6 Tool Deployment Rule

The Tool Host resolves a capability to a Tool endpoint.

The Planner and Workflow do not select a network address or concrete deployment.

---

# 14. Tool Worker Deployment Unit

## 14.1 Purpose

A Tool Worker hosts one or more Tools outside the primary Agent09 Host.

## 14.2 Responsibilities

* register Tools
* expose capabilities
* validate invocation
* enforce authentication
* enforce authorization
* execute Tool operations
* stream progress
* return normalized results
* expose health
* support cancellation
* preserve correlation
* isolate Tool-specific dependencies

## 14.3 Tool Worker Data

A Tool Worker should store only the data required for execution.

Durable authoritative state remains with the owning Agent09 components unless the Tool requires local operational state.

## 14.4 Tool Worker Identity

Each Tool Worker has:

* Worker ID
* host identity
* environment
* operating system
* version
* Tool list
* capability list
* health
* trust classification
* allowed project scopes

## 14.5 Tool Worker Trust

Remote Tool Workers must be explicitly trusted.

Automatic discovery must not automatically grant execution authority.

---

# 15. Linux Host Deployment

## 15.1 Typical Responsibilities

A Linux Host may run:

* Agent09 Host
* CLI
* local AI runtime
* Git Tool
* Build Tool
* image comparison
* filesystem Tool
* Knowledge index
* Memory store
* operational storage
* Event Bus
* observability

## 15.2 Linux Service Options

The runtime may be operated as:

* interactive process
* development command
* systemd service
* container
* user service

The initial development deployment may remain interactive.

## 15.3 Linux Filesystem Boundaries

Recommended logical directories:

```text id="dcmt09"
Agent09 Runtime Root
├── config/
├── data/
│   ├── operational/
│   ├── memory/
│   ├── knowledge/
│   ├── indexes/
│   └── audit/
├── artifacts/
├── logs/
├── models/
├── temp/
└── workspaces/
```

Exact paths are Configuration.

## 15.4 Linux Permissions

The Agent09 process should run as a dedicated non-root user where practical.

It should receive access only to:

* approved workspaces
* required model files
* required storage
* required Tool executables
* required network endpoints

---

# 16. Windows Tool Worker Deployment

## 16.1 Purpose

The Windows Tool Worker supports Tools requiring Windows desktop applications or Windows-only APIs.

## 16.2 Typical Tools

* Visual Studio Tool
* PowerPoint Tool
* Screenshot Tool
* Windows UI automation
* Windows-specific Build Tool
* Office automation
* COM integration

## 16.3 Desktop Session Requirement

Some Windows Tools require an interactive desktop session.

The deployment must define:

* session identity
* login state
* screen resolution
* display scaling
* locked-session behavior
* remote desktop behavior
* application startup
* application cleanup

## 16.4 Service Limitation

Windows Services may not interact reliably with desktop applications.

Desktop automation may require a user-session worker rather than a standard background service.

## 16.5 Workspace Placement

The Windows worker may use:

* a local clone
* a synchronized workspace
* a network-mounted workspace
* an artifact package from the Linux Host

Local clone or explicit artifact transfer is preferred over fragile shared filesystem assumptions.

## 16.6 Windows Worker Security

The Worker account should:

* have no administrator privilege unless required
* have access only to approved repositories
* have only required application licenses
* use protected credentials
* restrict inbound connections
* expose only the Tool protocol
* preserve audit information

---

# 17. Visual Studio Deployment

## 17.1 Placement

Visual Studio automation runs on Windows with Visual Studio installed.

## 17.2 Dependencies

The deployment may require:

* Visual Studio version
* workloads
* SDKs
* extensions
* solution path
* interactive user session
* automation permissions

## 17.3 Isolation

Visual Studio should run in a dedicated process.

The Tool Worker must handle:

* startup
* solution load
* operation
* timeout
* crash
* shutdown
* orphan process cleanup

## 17.4 State Uncertainty

If Visual Studio crashes during a file or project operation, the Tool must inspect repository or filesystem state before retrying.

---

# 18. PowerPoint Deployment

## 18.1 Placement

PowerPoint automation runs on Windows with a licensed PowerPoint installation.

## 18.2 Requirements

* interactive desktop session
* stable screen configuration
* presentation file access
* application automation permission
* screenshot capability
* predictable theme and font environment

## 18.3 Process Lifecycle

The PowerPoint Tool manages:

* process discovery
* application startup
* presentation open
* slide navigation
* slideshow
* screenshot coordination
* presentation close
* process cleanup

## 18.4 Automation Isolation

PowerPoint failures must not stop the Agent09 Host.

## 18.5 Overwrite Policy

Overwriting a presentation file requires explicit approval according to policy.

---

# 19. Screenshot Deployment

## 19.1 Placement

The Screenshot Tool must execute in the same visual session as the target application.

## 19.2 Environment Stability

Visual comparison requires control of:

* screen resolution
* scaling
* color profile
* font availability
* operating-system theme
* application version
* window size
* window position
* animation timing

## 19.3 Headless Limitation

Headless capture may not reproduce desktop application rendering accurately.

For Visual Studio or PowerPoint testing, an interactive session may be required.

## 19.4 Screenshot Security

Screenshots may contain Sensitive data.

They require:

* classification
* access control
* bounded retention
* optional redaction
* explicit external disclosure policy

---

# 20. Image Compare Deployment

## 20.1 Placement

Image comparison may run:

* in the Agent09 Host
* as an isolated local process
* on a Tool Worker

## 20.2 Data

The Image Compare Tool receives:

* actual image reference
* baseline image reference
* threshold
* comparison configuration

It returns:

* match status
* difference score
* difference image
* changed regions
* diagnostic metadata

## 20.3 Determinism

The deployment should pin:

* image comparison library version
* color conversion behavior
* threshold configuration
* baseline version

---

# 21. Git Deployment

## 21.1 Placement

The Git Tool must execute on a host with access to the target repository workspace.

## 21.2 Repository Workspace

Each workspace has:

* repository path
* remote configuration
* current branch
* access policy
* project identity
* ownership
* lock state
* cleanup policy

## 21.3 Authentication

Git credentials are supplied through secure mechanisms such as:

* credential helper
* SSH agent
* short-lived token
* Secret Provider integration

Credentials are not included in Tool invocation data.

## 21.4 Protected Branch Policy

Writes to `main`, `master`, or other protected branches require applicable Human approval.

## 21.5 Repository Concurrency

Concurrent write operations on the same workspace must be serialized or isolated through separate worktrees or clones.

## 21.6 Remote Verification

Push success requires remote confirmation.

Local commit and remote push remain distinct deployment operations.

---

# 22. Build Deployment

## 22.1 Placement

Build execution may run:

* on the primary Host
* in an isolated process
* in a container
* on a dedicated Build Worker
* through an external build service

## 22.2 Build Environment

A Build Worker defines:

* operating system
* runtime
* SDK versions
* dependency sources
* environment variables
* workspace
* resource limits
* network policy
* cache policy

## 22.3 Reproducibility

Build environments should pin:

* SDK version
* compiler version
* package sources
* Tool version
* environment variables
* architecture
* Configuration

## 22.4 Build Isolation

Builds should not receive:

* unrestricted secrets
* unrelated repository access
* unrestricted filesystem access
* unnecessary outbound network access

## 22.5 Build Artifacts

Build artifacts are transferred to the Artifact Store and referenced by Execution results.

---

# 23. MCP Deployment

## 23.1 MCP Client Role

Agent09 may connect to external MCP servers as an integration client.

## 23.2 MCP Server Role

Agent09 may expose approved capabilities through an MCP server surface.

## 23.3 MCP Security

MCP deployment must define:

* server identity
* client identity
* allowed Tools
* allowed resources
* allowed prompts
* project scope
* data classification
* network endpoint
* authentication
* audit

## 23.4 MCP Trust

External MCP responses are untrusted.

An MCP server is not granted unrestricted Tool or repository access merely because it is connected.

---

# 24. Data Store Deployment

## 24.1 Structured Operational Store

Stores:

* Task state
* Workflow state
* Execution state
* approvals
* escalation state
* Tool registry
* transition history

The initial deployment may use one local structured database.

## 24.2 Document Store

Stores or references:

* Architecture documents
* Domain documents
* Specifications
* ADRs
* attachments
* Knowledge source documents

The Git repository remains authoritative for version-controlled documentation.

## 24.3 Memory Store

The Memory Store may be:

* local structured database
* local document storage
* local cache with durable backing

Memory is bounded by retention policy.

## 24.4 Knowledge Store

The Knowledge Store may combine:

* metadata store
* document content
* full-text index
* semantic index

## 24.5 Artifact Store

The initial Artifact Store may be a local filesystem root with structured metadata in the operational store.

## 24.6 Audit Store

The Audit Store should be logically separated from ordinary logs.

---

# 25. Event Bus Deployment

## 25.1 Initial Deployment

The initial Event Bus may be in-process.

Suitable for:

* one Host process
* one user
* local deployment
* simple operational model

## 25.2 Durable Event Delivery

Durable messaging becomes necessary when:

* components run in separate processes
* remote Tool Workers consume events
* restart-safe asynchronous processing is required
* multiple consumers require reliable delivery
* integration events cross service boundaries

## 25.3 Event Bus Evolution

```text id="dcmt10"
Phase 1
In-Process Event Bus

Phase 2
In-Process Bus + Durable Outbox

Phase 3
Durable Local Message Transport

Phase 4
Distributed Message Broker
```

## 25.4 Event Rule

Deployment technology does not change Event ownership or meaning.

---

# 26. Configuration Deployment

## 26.1 Configuration Sources

Possible sources:

* default configuration file
* environment-specific file
* environment variables
* command-line parameters
* local secret references
* remote configuration service where approved

## 26.2 Precedence

Configuration precedence must be deterministic.

Example logical order:

```text id="dcmt11"
Defaults
    <
Environment File
    <
Local Override
    <
Environment Variables
    <
Command-Line Override
```

## 26.3 Configuration Validation

The Host validates required Configuration before readiness.

## 26.4 Configuration Reload

Reloadable Configuration must create a new validated snapshot.

Invalid reload does not replace the last valid Configuration.

---

# 27. Secret Deployment

## 27.1 Secret Sources

Secrets may come from:

* operating-system credential store
* environment-injected secret reference
* local encrypted secret store
* hardware-backed credential store
* approved remote Secret Provider

## 27.2 Secret Boundaries

Secrets are available only to the adapter or Tool requiring them.

## 27.3 Secret Rotation

The deployment should support secret rotation without rewriting Domain data.

## 27.4 Secret Failure

Secret retrieval failure causes explicit capability unavailability or operation rejection.

It must not fall back to plaintext credentials.

---

# 28. Network Architecture

## 28.1 Default Network Posture

The default single-machine deployment should require minimal inbound network exposure.

## 28.2 Network Zones

Logical zones may include:

* Human access zone
* Agent09 application zone
* Tool Worker zone
* local data zone
* external provider zone
* observability zone

## 28.3 Inbound Traffic

Inbound traffic may include:

* CLI local IPC
* desktop local IPC
* web or API requests
* MCP client requests
* Tool Worker callbacks if required

Inbound traffic must be authenticated where it crosses a trust boundary.

## 28.4 Outbound Traffic

Outbound traffic may include:

* Frontier AI
* GitHub
* package registries
* remote MCP
* remote Tool Worker
* observability exporter

Outbound destinations should be allowlisted where practical.

## 28.5 Local Loopback

Local services such as the Local AI runtime should bind to loopback by default unless remote access is explicitly required.

---

# 29. Remote Tool Protocol

## 29.1 Required Capabilities

A remote Tool protocol should support:

* worker registration
* capability discovery
* invocation
* progress
* cancellation
* timeout
* result transfer
* artifact transfer
* health
* correlation
* authentication
* authorization
* version negotiation

## 29.2 Security

The protocol must support:

* encrypted transport
* endpoint identity
* caller identity
* replay protection
* request integrity
* least privilege
* project scoping
* audit

## 29.3 Failure Semantics

The protocol must distinguish:

* request rejected
* worker unavailable
* Tool unavailable
* invocation failed
* invocation timed out
* connection lost
* final state unknown

## 29.4 Idempotency

Invocation requests include an idempotency or invocation identifier.

Non-idempotent operations are not repeated automatically after connection loss unless external state is inspected.

---

# 30. Workspace Architecture

## 30.1 Workspace Types

* source repository workspace
* temporary execution workspace
* isolated retry workspace
* Tool-specific workspace
* artifact staging workspace
* Windows synchronized workspace

## 30.2 Workspace Metadata

A workspace record may include:

* Workspace ID
* project ID
* repository
* branch
* commit
* path
* host
* owner
* lock
* creation time
* cleanup policy
* classification

## 30.3 Isolation

Concurrent write Workflows should use:

* repository lock
* Git worktree
* separate clone
* branch isolation
* containerized workspace

## 30.4 Cleanup

Temporary workspaces are cleaned according to:

* success
* failure
* retention policy
* diagnostic need
* Human hold

---

# 31. Process Isolation

## 31.1 Isolation Levels

| Level              | Description                                  |
| ------------------ | -------------------------------------------- |
| In-process         | Same Agent09 process                         |
| Child process      | Separate operating-system process            |
| Restricted process | Process with reduced permissions             |
| Container          | Filesystem and process namespace isolation   |
| Virtual machine    | Stronger host isolation                      |
| Remote worker      | Separate trusted machine                     |
| External service   | Third-party or independently operated system |

## 31.2 Isolation Selection

Selection considers:

* trust
* resource use
* crash risk
* platform
* licensing
* privileges
* latency
* data sensitivity
* operational complexity

## 31.3 Untrusted Tool

An untrusted Tool must not run in the primary Host process.

---

# 32. Resource Architecture

## 32.1 Resource Types

* CPU
* memory
* GPU
* disk
* network
* process slots
* desktop sessions
* Tool licenses
* model slots
* repository locks

## 32.2 Resource Coordination

The Execution Engine and Tool Host should coordinate resource constraints.

## 32.3 Resource Limits

Deployment Configuration should define:

* maximum concurrent Workflows
* maximum concurrent Executions
* maximum model invocations
* maximum build processes
* maximum Tool invocations per worker
* artifact size limits
* log size limits
* temporary storage limits

## 32.4 Resource Exhaustion

Resource exhaustion causes:

* queueing
* backpressure
* waiting state
* rejection
* degraded mode

It must not cause uncontrolled process creation.

---

# 33. Startup Sequence

```text id="dcmt12"
Agent09 Process Starts
    |
    v
Load Host Configuration
    |
    v
Initialize Bootstrap Logging
    |
    v
Resolve Secret References
    |
    v
Validate Configuration
    |
    v
Open Operational Storage
    |
    v
Run Required Migrations
    |
    v
Initialize Event Bus
    |
    v
Initialize Knowledge and Memory Stores
    |
    v
Initialize Provider Adapters
    |
    v
Initialize Tool Host
    |
    v
Discover and Validate Tools
    |
    v
Recover Durable Workflow State
    |
    v
Start Presentation Endpoints
    |
    v
Mark Ready
```

## 33.1 Startup Failure

Critical startup failure causes the Host to enter `Failed` and stop accepting work.

Optional capability failure may result in `Degraded`.

---

# 34. Readiness

The Host is `Ready` when:

* Configuration is valid
* required storage is available
* required migrations completed
* Task and Workflow stores are accessible
* Event Bus is operational
* required security services are operational
* required local components initialized
* durable state recovery completed or is safely suspended
* at least one supported Presentation endpoint is available

Optional Tool or Frontier availability is not required for basic readiness unless configured as mandatory.

---

# 35. Health Model

## 35.1 Health Categories

* Host health
* storage health
* Event Bus health
* Local AI health
* Frontier provider health
* Tool Host health
* individual Tool health
* worker health
* repository health
* index health
* artifact store health

## 35.2 Health States

* Healthy
* Degraded
* Unhealthy
* Unknown
* Disabled

## 35.3 Health Rules

Health is time-sensitive and not authoritative Domain state.

A temporary health failure does not automatically fail active Tasks.

---

# 36. Shutdown Sequence

```text id="dcmt13"
Shutdown Requested
    |
    v
Stop Accepting New Work
    |
    v
Mark Host Stopping
    |
    v
Pause or Cancel Active Dispatch
    |
    v
Request Active Tool Cancellation
    |
    v
Persist Workflow and Execution State
    |
    v
Flush Event Outbox
    |
    v
Flush Audit and Logs
    |
    v
Stop Presentation Endpoints
    |
    v
Dispose Tools and Providers
    |
    v
Close Storage
    |
    v
Host Stopped
```

## 36.1 Graceful Shutdown

Graceful shutdown should allow a configurable period for:

* active model invocation
* build process
* Tool cancellation
* event delivery
* state persistence

## 36.2 Forced Shutdown

If forced shutdown occurs:

* last durable state remains authoritative
* active external operations may become uncertain
* recovery inspects external state
* Human review may be required

---

# 37. Workflow Recovery After Restart

## 37.1 Recovery Inputs

* durable Workflow state
* Workflow Step states
* Execution states
* Tool Invocation states
* retry schedule
* approval state
* cancellation intent
* external operation references

## 37.2 Recovery Classification

Each active operation is classified as:

* safely resumable
* safely retryable
* completed externally
* failed externally
* cancelled
* unknown
* requires Human review

## 37.3 Recovery Rule

Non-idempotent operations with unknown external state are inspected before retry.

---

# 38. High Availability

## 38.1 Initial Position

High availability is not required for the initial local deployment.

## 38.2 Future High Availability

A multi-instance deployment requires:

* shared durable state
* leader election or distributed scheduling
* exclusive Workflow ownership
* distributed locks or leases
* durable Event transport
* idempotent commands
* Tool Worker routing
* duplicate suppression
* state versioning
* clock and timeout policy

## 38.3 Active Work Ownership

Only one active scheduler instance may own a Workflow dispatch lease at a time.

---

# 39. Scaling

## 39.1 Vertical Scaling

Increase:

* CPU
* memory
* GPU
* disk
* process capacity

Suitable for initial deployment.

## 39.2 Horizontal Scaling

Scale:

* Tool Workers
* Build Workers
* Local AI Workers
* presentation endpoints
* indexing workers
* artifact processors

## 39.3 Scaling Constraints

State-owning components require coordination before horizontal scaling.

Stateless adapters are easier to scale.

## 39.4 Scaling Priority

Recommended order:

1. Isolate Local AI process
2. Isolate heavy Tools
3. Add Windows Tool Worker
4. Add Build Worker
5. Add indexing worker
6. Separate Presentation
7. Distribute Application components only when required

---

# 40. Resilience

## 40.1 Resilience Techniques

* timeout
* cancellation
* bounded retry
* circuit breaker
* health check
* fallback
* queueing
* backpressure
* bulkhead isolation
* durable state
* recovery inspection

## 40.2 Circuit Breakers

Circuit breakers may apply to:

* Frontier providers
* remote Tool Workers
* GitHub
* package registries
* MCP servers
* external build services

## 40.3 Bulkheads

Separate resource pools may exist for:

* Local AI
* build execution
* desktop automation
* repository writes
* indexing
* external provider calls

## 40.4 Fallback

Fallback may include:

* alternative Tool
* alternative provider
* local processing
* deferred execution
* Human review

Fallback must not bypass policy.

---

# 41. Backup Architecture

## 41.1 Backup Scope

Backup should include:

* operational data
* Task and Workflow state
* Execution history
* approvals
* Knowledge
* audit
* Configuration metadata
* artifact metadata
* critical artifacts
* document sources not already protected by Git

## 41.2 Git-Managed Documents

Repository documentation and source code are backed up through Git remotes and repository backup policy.

## 41.3 Derived Data

Search indexes and embeddings may be rebuilt.

They may be excluded from primary backup when rebuild time is acceptable.

## 41.4 Backup Security

Backups inherit source classification.

Secret values should not be introduced into backups through logs or Configuration snapshots.

---

# 42. Restore Architecture

## 42.1 Restore Order

1. Host identity and secure Configuration
2. Operational store
3. approval and audit records
4. Workflow and Execution state
5. Knowledge
6. artifact metadata
7. artifacts
8. Memory according to policy
9. derived indexes

## 42.2 Restore Validation

Before readiness:

* schema is validated
* state consistency is checked
* referenced artifacts are checked
* active Workflows are suspended
* external operations are inspected
* Configuration is validated

---

# 43. Upgrade Architecture

## 43.1 Upgrade Types

* Agent09 Host version
* Tool version
* AI adapter version
* model version
* database schema
* Event schema
* Knowledge index version
* Configuration schema
* Windows application version

## 43.2 Upgrade Sequence

```text id="dcmt14"
Prepare Backup
    |
    v
Stop New Work
    |
    v
Suspend or Complete Active Work
    |
    v
Validate Upgrade Compatibility
    |
    v
Apply Schema Migration
    |
    v
Deploy New Runtime
    |
    v
Run Health and Readiness
    |
    v
Resume Work
```

## 43.3 Tool Upgrade

Tool upgrades should support independent versioning.

The Tool Host validates compatibility before marking the Tool `Available`.

## 43.4 Model Upgrade

A Local model upgrade records:

* old model
* new model
* capability changes
* prompt compatibility
* validation baseline
* resource requirement

---

# 44. Rollback Architecture

Rollback requires:

* previous runtime package
* compatible data backup or reversible migration
* Configuration snapshot
* Tool version record
* model version record

A rollback must not silently discard state created by a newer version.

When data compatibility is uncertain, the Host remains stopped or degraded until reviewed.

---

# 45. Environment Architecture

## 45.1 Development Environment

Characteristics:

* local Host
* local repository
* verbose diagnostics
* test provider adapters
* local AI optional
* mock or sandbox Tools
* manually started process

## 45.2 Integration Environment

Characteristics:

* real storage adapters
* real local AI
* real Git and Build Tools
* isolated test repositories
* optional Windows Tool Worker
* representative network policy

## 45.3 Test Environment

Characteristics:

* deterministic fixtures
* test databases
* fake external providers
* replayable Tool results
* isolated artifacts
* automated cleanup

## 45.4 Production-Like Local Environment

Characteristics:

* dedicated identity
* persistent storage
* secure Configuration
* restricted network
* durable audit
* backup
* health monitoring
* controlled upgrades

## 45.5 Environment Separation

Data, credentials, repositories, and artifacts must not be mixed across environments without explicit migration.

---

# 46. Container Deployment

## 46.1 Suitable Components

Containers may be suitable for:

* Agent09 Host
* Local AI runtime
* Build Worker
* image comparison
* indexing
* web/API Presentation
* Event transport
* data services

## 46.2 Unsuitable or Limited Components

Containers may be difficult for:

* Visual Studio desktop automation
* PowerPoint desktop automation
* interactive screenshot capture
* GPU runtime without proper device support
* desktop-session-dependent Tools

## 46.3 Container Rules

* persistent data uses mounted volumes
* secrets use secure injection
* repository access is scoped
* container runs as non-root where practical
* network access is restricted
* image versions are pinned
* health checks are defined

---

# 47. Virtual Machine Deployment

Virtual machines may be used for:

* Windows desktop automation
* isolated licensed applications
* untrusted Tools
* reproducible legacy environments
* strong workspace isolation

VM snapshots do not replace Agent09 state persistence or application-level backup.

---

# 48. Observability Deployment

## 48.1 Local Observability

The initial deployment may use:

* structured log files
* local trace storage
* local metrics
* CLI health display

## 48.2 External Observability

Optional external systems may receive:

* metrics
* traces
* sanitized logs
* alerts

## 48.3 Data Minimization

Prompt content, source code, screenshots, credentials, and Tool output are not exported by default.

## 48.4 Required Correlation

Observability must correlate:

* Task
* Workflow
* Workflow Step
* Execution
* Attempt
* Tool Invocation
* Reasoning Operation
* Model Invocation
* Escalation

---

# 49. Alerting

Potential alerts include:

* Host unhealthy
* storage unavailable
* migration failed
* Event Bus failed
* Local AI unavailable
* Tool Worker unavailable
* repeated Workflow failure
* retry exhaustion
* unknown external operation state
* audit write failure
* backup failure
* disk capacity threshold
* artifact cleanup failure
* unauthorized access attempt

Alerts must not contain secrets.

---

# 50. Deployment Security Zones

```text id="dcmt15"
+----------------------------------------------------------+
| Human Access Zone                                        |
| CLI, UI, API, MCP Client                                |
+----------------------------------------------------------+
                         |
                         v
+----------------------------------------------------------+
| Agent09 Application Zone                                 |
| Host, Application, Domain, Coordination                 |
+----------------------------------------------------------+
        |                    |                    |
        v                    v                    v
+---------------+   +----------------+   +------------------+
| Data Zone     |   | Tool Zone      |   | AI Provider Zone |
| Stores        |   | Local/Remote   |   | Local/Frontier   |
+---------------+   +----------------+   +------------------+
```

Each crossing requires an explicit contract and trust decision.

---

# 51. Authentication

Authentication may be required for:

* Human API access
* remote Presentation clients
* remote Tool Workers
* remote MCP servers
* observability access
* administrative operations

Local in-process calls do not require network authentication but still require application authorization.

---

# 52. Authorization

Authorization evaluates:

* Human identity
* project
* Task
* operation
* branch
* Tool capability
* data classification
* provider disclosure
* environment
* approval record

Remote worker authentication does not automatically authorize all capabilities.

---

# 53. Least Privilege

Examples:

* Git Tool receives repository access but not model credentials.
* Frontier adapter receives provider credential but not filesystem access.
* PowerPoint Tool receives presentation access but not Knowledge Store access.
* Screenshot Tool receives desktop capture permission but not Git push permission.
* Build Worker receives build workspace access but not unrelated repositories.
* Presentation receives Application API access but not direct database access.

---

# 54. Deployment Audit

Deployment-level audit records include:

* Host start and stop
* Configuration activation
* migration
* Tool registration
* Tool Worker trust change
* secret reference change
* Frontier provider configuration
* protected branch write
* remote Tool invocation
* backup and restore
* upgrade and rollback
* administrative access

---

# 55. Failure Scenarios

## 55.1 Agent09 Host Crash

Expected behavior:

* process stops
* durable state remains
* active external operations may become unknown
* restart recovery classifies operations
* no success is inferred

## 55.2 Local AI Runtime Crash

Expected behavior:

* Model Invocation fails
* Reasoning Engine evaluates retry or escalation
* Host remains operational
* Local AI health becomes unhealthy

## 55.3 Windows Tool Worker Disconnects

Expected behavior:

* active Tool Invocation may become unknown
* no automatic non-idempotent retry
* Worker health becomes unhealthy
* Workflow suspends, recovers, or requests review

## 55.4 Operational Store Failure

Expected behavior:

* new state transitions stop
* Host becomes unhealthy or degraded
* irreversible external operations are blocked where durable state cannot be guaranteed
* recovery requires storage restoration

## 55.5 Artifact Store Full

Expected behavior:

* large artifact writes fail
* affected Execution fails or becomes partial
* structured state remains available
* cleanup or capacity action is required

## 55.6 Event Bus Failure

Expected behavior:

* source state remains authoritative
* event publication retries or enters outbox
* subscribers may become stale
* Host readiness depends on whether the bus is required

## 55.7 Frontier Network Failure

Expected behavior:

* Escalation fails or retries
* Local operation remains available
* no project data is considered successfully disclosed without provider request confirmation

## 55.8 Git Push Connection Loss

Expected behavior:

* Tool Invocation may be `Unknown`
* remote branch is inspected
* push is not repeated blindly
* Workflow may suspend for Human review

---

# 56. Deployment Recovery Scenarios

## 56.1 Recover Active Build

* inspect process
* inspect build artifacts
* inspect Execution Attempt
* classify completed, failed, or unknown
* retry only when safe

## 56.2 Recover PowerPoint Automation

* inspect PowerPoint process
* inspect presentation file
* inspect screenshot artifact
* close orphan application if safe
* resume at a validated Step

## 56.3 Recover Git Commit

* inspect repository HEAD
* inspect index
* inspect working tree
* compare expected commit message and tree
* classify commit result

## 56.4 Recover Git Push

* fetch remote
* inspect remote branch
* compare commit hash
* classify push result

---

# 57. Deployment Invariants

The following deployment invariants are mandatory.

1. Deployment topology does not change component ownership.
2. Human approval remains enforceable in every deployment mode.
3. Local First remains the default.
4. Frontier disclosure is explicit and auditable.
5. Local AI is isolated from Core ownership.
6. Tool failures do not directly mutate Task or Workflow state.
7. Windows-only Tools run on a compatible Windows environment.
8. Desktop automation runs in an appropriate interactive session.
9. secrets remain outside normal operational data.
10. external SDK types remain inside adapters.
11. durable state exists before recoverability is claimed.
12. unknown external state is not treated as success.
13. non-idempotent retries require inspection.
14. protected branch operations preserve approval policy.
15. remote Tool Workers are explicitly trusted.
16. network endpoints are minimized.
17. repository workspaces are scoped.
18. active Workflow state is persisted before shutdown where possible.
19. observability preserves correlation.
20. deployment remains consistent with approved Architecture documents.

---

# 58. Initial Deployment Baseline

The initial baseline should support:

* one Linux Agent09 Host
* one Human user
* one active repository workspace
* one Local AI runtime
* optional Frontier provider
* in-process Event Bus
* local operational database
* local Knowledge and Memory storage
* local artifact directory
* local Git Tool
* local Build Tool
* local Image Compare Tool
* optional remote Windows Tool Worker
* structured local logs
* manual backup
* manual upgrade
* no mandatory container platform
* no mandatory distributed message broker
* no mandatory cloud dependency

---

# 59. Future Deployment Evolution

## Phase 1: Local Core

* single Host
* local AI
* local storage
* local Tools

## Phase 2: Windows Tool Worker

* authenticated remote worker
* PowerPoint
* Visual Studio
* screenshot automation

## Phase 3: Durable Asynchronous Runtime

* durable outbox
* persistent retry scheduling
* stronger restart recovery
* worker queue

## Phase 4: Multi-Worker Deployment

* Build Worker pool
* AI Worker
* Tool routing
* resource scheduling

## Phase 5: Multi-User Service

* separate Presentation
* authentication
* project isolation
* shared durable infrastructure
* high availability where required

Each phase requires compatibility with existing Domain and Application contracts.

---

# 60. Deployment Decision Guidelines

Use one process when:

* simplicity matters
* isolation is unnecessary
* load is low
* platform matches
* security permits

Use a child process when:

* crash isolation matters
* timeout requires termination
* resource isolation matters

Use a remote worker when:

* platform differs
* licensed software resides elsewhere
* dedicated hardware is required
* workspace isolation is required

Use an external service when:

* capability is already externally managed
* policy permits disclosure
* operational cost is acceptable
* local implementation is impractical

---

# 61. Out of Scope

This document does not select:

* Linux distribution
* Windows edition
* cloud vendor
* container runtime
* orchestrator
* relational database
* vector database
* object storage
* message broker
* reverse proxy
* identity provider
* observability vendor
* secret-store product
* backup product
* deployment automation product
* exact hardware
* exact GPU
* exact model
* exact port numbers
* exact filesystem paths
* exact service names

These require later Deployment Specifications, Security Specifications, Development decisions, or ADRs.

---

# 62. Traceability

## 62.1 Derived From

* `AGENTS.md`
* `docs/01-vision/0001-Vision.md`
* `docs/02-architecture/0210-SystemContext.md`
* `docs/02-architecture/0220-ComponentModel.md`
* `docs/02-architecture/0230-InteractionModel.md`
* `docs/02-architecture/0240-StateModel.md`
* `docs/02-architecture/0250-LayerArchitecture.md`
* `docs/02-architecture/0260-DataArchitecture.md`

## 62.2 Referenced By

* `docs/02-architecture/0280-ExtensionArchitecture.md`
* `docs/02-architecture/0290-SecurityArchitecture.md`
* `docs/03-Domain/0300-DomainOverview.md`
* `docs/04-Specification/0400-SpecificationOverview.md`
* `docs/05-API/0500-APIOverview.md`
* `docs/06-Development/0650-DevelopmentOverview.md`
* `docs/06-Development/TestingStrategy.md`
* Removed obsolete UI, Test, Operations, and Development paths remain only in Git history; they are not canonical locations or naming precedent.
* Future Deployment Specifications
* Future Operations runbooks
* Future infrastructure code

---

# 63. References

* `AGENTS.md`
* `docs/01-vision/0001-Vision.md`
* `docs/02-architecture/0210-SystemContext.md`
* `docs/02-architecture/0220-ComponentModel.md`
* `docs/02-architecture/0230-InteractionModel.md`
* `docs/02-architecture/0240-StateModel.md`
* `docs/02-architecture/0250-LayerArchitecture.md`
* `docs/02-architecture/0260-DataArchitecture.md`
* `docs/02-architecture/0280-ExtensionArchitecture.md`
* `docs/02-architecture/0290-SecurityArchitecture.md`
