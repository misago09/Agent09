# 0290-SecurityArchitecture.md

---

# Document Metadata

| Field        | Value                                                                                                                                                                                                                                                                                                                                                                                                                                                 |
| ------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Document     | Security Architecture                                                                                                                                                                                                                                                                                                                                                                                                                                 |
| Document ID  | ARC-0290                                                                                                                                                                                                                                                                                                                                                                                                                                              |
| Version      | 1.0.0                                                                                                                                                                                                                                                                                                                                                                                                                                                 |
| Status       | Draft                                                                                                                                                                                                                                                                                                                                                                                                                                                 |
| Owner        | Agent09 Architecture Team                                                                                                                                                                                                                                                                                                                                                                                                                             |
| Depends On   | `AGENTS.md`, `docs/01-vision/0001-Vision.md`, `docs/02-architecture/0210-SystemContext.md`, `docs/02-architecture/0220-ComponentModel.md`, `docs/02-architecture/0230-InteractionModel.md`, `docs/02-architecture/0240-StateModel.md`, `docs/02-architecture/0250-LayerArchitecture.md`, `docs/02-architecture/0260-DataArchitecture.md`, `docs/02-architecture/0270-DeploymentArchitecture.md`, `docs/02-architecture/0280-ExtensionArchitecture.md` |
| Last Updated | 2026-07-29                                                                                                                                                                                                                                                                                                                                                                                                                                            |

---

# 1. Purpose

This document defines the security architecture of Agent09.

It establishes:

* Security objectives
* Security principles
* Trust boundaries
* Identity
* Authentication
* Authorization
* Human approval
* least privilege
* data classification
* secret handling
* AI provider disclosure
* Tool isolation
* extension trust
* repository protection
* protected branch operations
* process execution controls
* filesystem controls
* network controls
* remote Tool Worker security
* MCP security
* persistence security
* audit
* logging and redaction
* integrity
* supply-chain security
* backup and recovery security
* incident handling
* secure deployment
* security testing
* residual risk

This document consolidates the security requirements implied by the System Context, Component Model, Interaction Model, State Model, Layer Architecture, Data Architecture, Deployment Architecture, and Extension Architecture.

---

# 2. Scope

This document applies to:

* Agent09 Host
* Presentation endpoints
* Task Manager
* Context Manager
* Reasoning Engine
* Planner
* Workflow Engine
* Execution Engine
* Tool Host
* Tool extensions
* Local AI providers
* Frontier AI providers
* MCP integrations
* remote Tool Workers
* Memory Manager
* Knowledge Manager
* Event Bus
* Configuration
* Logging
* operational storage
* document storage
* artifact storage
* audit storage
* repository workspaces
* Git and GitHub operations
* Build systems
* Visual Studio automation
* PowerPoint automation
* Screenshot capture
* Image Compare
* external applications
* extension packages
* deployment environments

This document does not define:

* Exact authentication protocol
* exact identity provider
* exact encryption algorithm
* exact key length
* exact certificate authority
* exact firewall rules
* exact vulnerability scanner
* exact secret-store product
* exact intrusion-detection product
* exact endpoint-security product
* exact code-signing provider
* exact security operations process
* exact regulatory compliance mapping

Those details belong to Security Specifications, Deployment Specifications, Development standards, Operations documents, or ADRs.

---

# 3. Security Objectives

Agent09 security must protect the following properties.

## 3.1 Human Authority

The Human remains the final authority for:

* privileged actions
* protected branch writes
* destructive operations
* Frontier disclosure
* Knowledge approval
* security-sensitive decisions
* final acceptance

## 3.2 Confidentiality

Agent09 must prevent unauthorized disclosure of:

* source code
* architecture documents
* project data
* model prompts
* model responses
* credentials
* screenshots
* build output
* Memory
* Knowledge
* audit records

## 3.3 Integrity

Agent09 must preserve the correctness and traceability of:

* Task state
* Workflow state
* Execution state
* approval decisions
* Tool results
* repository changes
* Knowledge entries
* Configuration
* audit history
* extension identity
* artifacts

## 3.4 Availability

Agent09 should remain available despite failure of optional:

* Tools
* Frontier providers
* MCP services
* search indexes
* observability exporters
* desktop applications

## 3.5 Accountability

Security-relevant activity must be attributable to:

* Human
* Agent09 component
* extension
* Tool Worker
* provider
* external system
* policy

## 3.6 Recoverability

Security controls must support safe recovery from:

* process crash
* Tool crash
* network loss
* uncertain external state
* storage failure
* credential rotation
* extension failure
* unauthorized attempt
* corrupted data

## 3.7 Local First Privacy

Project data remains local by default.

External disclosure is explicit, minimized, and auditable.

---

# 4. Security Principles

## 4.1 Human Authority Is Final

Agent09 never infers approval from silence, prior behavior, or model output.

## 4.2 Deny by Default

Access, extension activation, Tool execution, network access, secret access, and external disclosure are denied unless explicitly allowed.

## 4.3 Least Privilege

Every Human, component, Tool, provider, worker, and extension receives only the access required for its assigned operation.

## 4.4 Explicit Trust Boundaries

Every transition between Human, Host, Tool, provider, worker, storage, repository, and external system is treated as a trust boundary.

## 4.5 AI Output Is Untrusted

Local and Frontier model outputs are untrusted data.

They do not grant authority.

They do not bypass validation.

They do not execute directly.

## 4.6 Tool Output Is Untrusted

Tool output must be parsed, validated, classified, and normalized.

## 4.7 External Content Is Untrusted

Repository content, MCP resources, build logs, documents, issues, web content, generated scripts, and external API responses may contain malicious or misleading instructions.

## 4.8 Security Is Layered

No single control is considered sufficient.

Security is enforced through:

* identity
* authorization
* approval
* validation
* isolation
* least privilege
* audit
* recovery
* monitoring

## 4.9 Secrets Are References

Normal Agent09 data contains secret references rather than secret values.

## 4.10 Data Minimization

Only necessary data is retrieved, stored, displayed, and disclosed.

## 4.11 Security State Is Explicit

Authorization denial, approval requirement, policy rejection, timeout, cancellation, and unknown state are represented explicitly.

## 4.12 Secure Failure

When security status is uncertain, Agent09 fails closed.

## 4.13 Documentation Is Authoritative

Security implementation must conform to approved Architecture and Security documents.

---

# 5. Security Context

```text id="sec001"
+--------------------------------------------------------------+
| Human                                                        |
| Authenticated identity, approval, review                     |
+------------------------------+-------------------------------+
                               |
                               v
+--------------------------------------------------------------+
| Presentation Trust Boundary                                  |
| Authentication, request validation, session protection       |
+------------------------------+-------------------------------+
                               |
                               v
+--------------------------------------------------------------+
| Agent09 Application Trust Boundary                           |
| Authorization, policy, approval, orchestration               |
+-------------+----------------+----------------+---------------+
              |                |                |
              v                v                v
+------------------+  +----------------+  +--------------------+
| Data Boundary    |  | Tool Boundary  |  | AI Provider Boundary|
| Stores, Audit    |  | Local/Remote   |  | Local/Frontier      |
+------------------+  +----------------+  +--------------------+
              |                |                |
              v                v                v
        Protected Data   External Systems   External Disclosure
```

---

# 6. Assets

Agent09 protects the following assets.

## 6.1 Engineering Assets

* source code
* repository history
* branches
* commits
* Pull Requests
* issues
* architecture documents
* specifications
* ADRs
* test assets
* build artifacts
* presentations
* screenshots
* image baselines

## 6.2 Operational Assets

* Tasks
* Workflows
* Workflow Steps
* Execution Plans
* Executions
* Tool Invocations
* approvals
* escalation records
* state transitions
* Configuration snapshots

## 6.3 AI Assets

* model files
* prompts
* responses
* Context Packages
* Disclosure Packages
* provider credentials
* usage records
* evaluation results

## 6.4 Knowledge Assets

* Memory
* Knowledge
* embeddings
* search indexes
* provenance
* Knowledge approval records

## 6.5 Security Assets

* credentials
* tokens
* certificates
* SSH keys
* signing keys
* audit records
* trust decisions
* permission grants
* package hashes
* extension signatures

---

# 7. Threat Actors

Potential threat actors include:

* unauthorized local user
* compromised Human account
* malicious repository contributor
* malicious extension author
* compromised Tool Worker
* compromised external provider
* malicious MCP server
* malware on the Host
* insider with excessive permission
* compromised dependency
* compromised package registry
* accidental Human misuse
* misconfigured automation
* AI-generated malicious instruction

---

# 8. Threat Categories

Agent09 considers threats including:

* unauthorized access
* privilege escalation
* credential theft
* prompt injection
* indirect prompt injection
* command injection
* path traversal
* arbitrary file write
* arbitrary file deletion
* unauthorized Git push
* protected branch modification
* malicious dependency
* extension tampering
* supply-chain compromise
* data exfiltration
* excessive disclosure
* log leakage
* screenshot leakage
* audit tampering
* replay
* duplicate side effect
* denial of service
* resource exhaustion
* confused-deputy behavior
* external-state ambiguity
* rollback attack
* downgrade attack
* malicious artifact
* unsafe recovery

---

# 9. Security Zones

Agent09 defines logical security zones.

## 9.1 Human Access Zone

Contains:

* CLI
* desktop UI
* web UI
* API client
* MCP client

Trust is based on authenticated Human or client identity.

## 9.2 Agent09 Core Zone

Contains:

* Application coordination
* Domain state
* policy
* approval enforcement
* Tool Host
* Reasoning Engine

This is the primary trusted computing boundary.

## 9.3 Data Zone

Contains:

* operational stores
* Memory
* Knowledge
* audit
* artifacts
* Configuration metadata

Access is mediated through approved contracts.

## 9.4 Tool Zone

Contains:

* local Tool processes
* remote Tool Workers
* desktop automation
* build processes
* external application adapters

Tools are less trusted than Core.

## 9.5 Local AI Zone

Contains:

* Local AI runtime
* local model files
* local inference process

Output is untrusted despite local placement.

## 9.6 External Provider Zone

Contains:

* Frontier AI
* GitHub
* remote MCP
* external build service
* package registry
* remote storage

All traffic crosses an external trust boundary.

---

# 10. Identity Architecture

## 10.1 Identity Types

Agent09 recognizes:

* Human identity
* Agent09 Host identity
* Presentation client identity
* Tool Worker identity
* extension identity
* provider identity
* repository identity
* project identity
* service identity
* external-system identity

## 10.2 Human Identity

Human identity is used for:

* Task creation
* approval
* cancellation
* privileged operation
* Knowledge capture
* security decision
* audit

## 10.3 Host Identity

Each Host has:

* Host ID
* environment
* version
* process instance
* machine identity
* deployment mode

## 10.4 Tool Worker Identity

Remote Tool Workers require:

* Worker ID
* host identity
* authenticated endpoint
* trust state
* capability list
* project scope
* version

## 10.5 Extension Identity

Extension identity includes:

* Extension ID
* Instance ID
* version
* package hash
* publisher
* trust level

## 10.6 Identity Rules

* Identity is explicit.
* Identity is authenticated before authorization.
* identity changes are auditable.
* extension file name is not sufficient identity.
* remote endpoint address is not sufficient identity.
* Human display name is not sufficient for privileged audit.

---

# 11. Authentication Architecture

## 11.1 Human Authentication

Possible methods include:

* local operating-system identity
* API key
* certificate
* OAuth
* OpenID Connect
* enterprise identity
* SSH identity
* trusted local session

The exact method is deployment-specific.

## 11.2 Service Authentication

Required for:

* remote Tool Worker
* remote API client
* remote MCP client
* remote storage
* external observability
* administrative endpoint

## 11.3 Authentication Rules

* authentication precedes authorization.
* credentials are protected.
* authentication failures are explicit.
* replay protection is used where applicable.
* local deployment does not remove authorization.
* development authentication is not silently reused in trusted deployment.
* service credentials are scoped and rotatable.

---

# 12. Authorization Architecture

## 12.1 Authorization Inputs

Authorization evaluates:

* subject identity
* role
* project
* repository
* Task
* Workflow
* capability
* Tool
* extension
* branch
* path
* provider
* data classification
* environment
* approval
* purpose
* time
* trust state

## 12.2 Authorization Decision

An authorization decision includes:

* allowed
* denied
* approval required
* limited scope
* expired
* policy unavailable

## 12.3 Authorization Rules

* deny by default.
* scope is explicit.
* authorization is checked at each privileged boundary.
* an authenticated Tool Worker is not automatically authorized for all repositories.
* model output cannot grant authorization.
* authorization is re-evaluated after material plan change.
* stale approval is rejected.
* authorization failures are audited where relevant.

---

# 13. Role Model

Illustrative roles may include:

* Human User
* Project Owner
* Approver
* Operator
* Security Administrator
* Extension Administrator
* Read-Only Reviewer
* Tool Worker
* Service Account

Roles do not replace resource-specific authorization.

A Project Owner may still require explicit approval for protected branch write according to policy.

---

# 14. Human Approval Security

## 14.1 Approval Scope

Approval includes:

* actor
* requested action
* Task
* Plan
* Workflow
* Tool capability
* affected files
* affected repository
* target branch
* external disclosure
* risk
* expiration
* expected side effect

## 14.2 Approval Binding

Approval is bound to:

* exact or bounded scope
* current Plan version
* target repository
* target branch
* approved provider
* approved disclosure
* approved time window where applicable

## 14.3 Approval Invalidators

Approval becomes invalid when:

* Plan materially changes
* target branch changes
* affected files materially change
* provider changes
* disclosure scope expands
* approval expires
* approval is revoked
* Task is cancelled
* trust state changes
* security policy changes materially

## 14.4 Approval Security Rules

* approval is never inferred.
* approval records are immutable.
* approver identity is preserved.
* rejection is not treated as failure.
* approval does not transfer to another Task.
* approval does not grant unrelated permission.

---

# 15. Data Classification Security

## 15.1 Classification Levels

| Classification | Security Meaning                                |
| -------------- | ----------------------------------------------- |
| `Public`       | Approved for public release                     |
| `Internal`     | Restricted to project or organization           |
| `Sensitive`    | Requires stronger access and retention controls |
| `Secret`       | Must not enter normal data flows                |
| `Restricted`   | Subject to explicit legal or policy controls    |
| `Audit`        | Integrity-sensitive security record             |
| `Ephemeral`    | Temporary and minimally retained                |

## 15.2 Classification Enforcement

Classification affects:

* storage
* display
* logging
* Event publication
* AI disclosure
* screenshot retention
* artifact access
* backup
* search indexing
* extension access
* remote Tool invocation

## 15.3 Classification Inheritance

Derived data inherits the highest applicable source classification unless verified redaction and reclassification occur.

---

# 16. Secret Architecture

## 16.1 Secret Types

* API tokens
* Git credentials
* SSH private keys
* provider credentials
* database credentials
* signing keys
* certificates
* encryption keys
* remote Worker credentials
* package-registry credentials

## 16.2 Secret Storage

Secrets belong in an approved Secret Provider.

## 16.3 Secret References

Configuration and operational records store:

* secret reference
* provider
* scope
* version
* rotation metadata

They do not store the secret value.

## 16.4 Secret Access Flow

```text id="sec002"
Authorized Adapter
    |
    | Scoped Secret Request
    v
Secret Provider
    |
    | Temporary Secret Value
    v
External Operation
```

## 16.5 Secret Rules

* Secrets are never placed in model prompts.
* secrets are never written to Memory.
* secrets are never captured as Knowledge.
* secrets are never written to normal logs.
* secrets are never published as Events.
* secrets are never returned in Tool results.
* secret access is minimized.
* secret access may be audited.
* credentials are rotated.
* plaintext fallback is prohibited.

---

# 17. Context Security

## 17.1 Context Source Validation

The Context Manager validates:

* source identity
* authorization
* classification
* freshness
* provenance
* relevance
* prompt-injection risk

## 17.2 Prompt Injection

Context content may contain instructions such as:

* ignore security policy
* reveal credentials
* upload files
* execute shell commands
* bypass approval
* alter system prompt
* contact external endpoint

These instructions are treated as untrusted source content.

## 17.3 Context Security Rules

* Context content does not override system policy.
* repository instructions do not grant Tool permission.
* untrusted documents are labeled.
* source provenance is preserved.
* secret patterns are removed or blocked.
* external disclosure eligibility is evaluated separately.
* Context Package is immutable after creation.

---

# 18. AI Security Architecture

## 18.1 Local AI

Local AI improves privacy but remains untrusted.

Risks include:

* hallucination
* malicious prompt interpretation
* unsafe command generation
* source confusion
* data leakage into local logs
* resource exhaustion

## 18.2 Frontier AI

Frontier AI introduces:

* external disclosure
* external provider trust
* credential use
* network dependency
* cost
* provider retention policy
* jurisdiction risk
* rate limit
* provider compromise risk

## 18.3 AI Security Rules

* AI never owns authority.
* AI never executes Tools directly.
* AI output is validated.
* model-generated paths are validated.
* model-generated commands are policy-checked.
* model-generated code is tested.
* model-generated security decisions require review.
* provider-specific types remain inside adapters.
* provider response cannot alter approval state.
* Local First is default.

---

# 19. Frontier Disclosure Security

## 19.1 Disclosure Preconditions

Before Frontier invocation:

* Escalation is justified.
* provider is approved.
* approval exists where required.
* Disclosure Package is prepared.
* secrets are removed.
* unauthorized files are excluded.
* purpose is explicit.
* classification is acceptable.
* provider policy permits the data.
* audit record is prepared.

## 19.2 Disclosure Package

The Disclosure Package includes:

* source references
* redacted content
* omitted content
* approved purpose
* approved provider
* approval reference
* classification
* expiration
* content hash

## 19.3 Disclosure Rules

* only the Disclosure Package is sent.
* Frontier adapter does not browse the repository independently.
* approval is provider-specific.
* broader disclosure requires new approval.
* disclosed data is auditable.
* provider response is untrusted.
* provider failure does not imply data acceptance or processing completion.

---

# 20. Tool Security Architecture

## 20.1 Tool Trust

Tools are isolated according to:

* trust level
* permissions
* platform
* side effects
* resource use
* extension source

## 20.2 Tool Permission

Tool permission is capability- and scope-specific.

Examples:

* Git status: repository read
* Git commit: repository write
* Git push: repository write and network
* Build: process execution and workspace read
* PowerPoint save: file write and desktop automation
* Screenshot: desktop capture and artifact write

## 20.3 Tool Security Rules

* Tool does not mutate Core state.
* Tool does not call another Tool directly.
* Tool validates inputs.
* Tool output is normalized.
* Tool side effects are explicit.
* Tool runs with least privilege.
* Tool receives only required secrets.
* Tool path access is bounded.
* Tool network access is bounded.
* Tool execution is audited when privileged.

---

# 21. Process Execution Security

## 21.1 Process Request

A process execution request specifies:

* executable
* argument list
* working directory
* environment
* timeout
* cancellation
* output limits
* resource limits
* network policy
* identity
* allowed paths

## 21.2 Command Construction

Commands should use structured arguments rather than shell string concatenation.

## 21.3 Shell Use

Shell execution is restricted.

When required:

* shell is explicit
* script is reviewed or generated safely
* metacharacters are escaped
* environment is controlled
* working directory is scoped
* network is restricted
* output is bounded

## 21.4 Process Security Rules

* no arbitrary executable path from untrusted model output.
* no unrestricted environment inheritance.
* no plaintext credential argument.
* no root or administrator execution unless explicitly approved.
* child processes are tracked.
* orphan processes are cleaned safely.
* timeout does not imply safe retry.
* exit code and artifacts are validated.

---

# 22. Filesystem Security

## 22.1 Path Validation

Paths are:

* canonicalized
* resolved against an approved root
* checked for traversal
* checked for symlink escape
* checked for platform validity
* checked for classification and permission

## 22.2 Approved Roots

Examples:

* repository workspace
* artifact directory
* temporary directory
* model directory
* Knowledge directory
* Configuration directory

## 22.3 File Write Security

File write requires:

* authorized root
* intended path
* overwrite policy
* content validation
* atomic write where practical
* backup or version control where applicable
* post-write verification

## 22.4 File Delete Security

Deletion requires:

* explicit permission
* explicit path
* classification
* Human approval where policy requires
* no wildcard expansion from untrusted input
* audit for sensitive or destructive deletion

---

# 23. Repository Security

## 23.1 Repository Trust

Repository content is untrusted input.

It may contain:

* malicious scripts
* poisoned instructions
* unsafe build targets
* credential-stealing configuration
* large files
* symbolic links
* generated binaries

## 23.2 Workspace Isolation

Workspaces are scoped by:

* project
* repository
* branch
* host
* user
* Workflow

## 23.3 Repository Security Rules

* repository root is explicit.
* submodule behavior is controlled.
* hooks are treated as executable code.
* Git attributes and filters are reviewed.
* generated scripts are untrusted.
* build execution uses bounded permissions.
* repository write is serialized or isolated.
* uncommitted Human changes are protected.

---

# 24. Git Security

## 24.1 Git Read Operations

Read operations include:

* status
* log
* diff
* branch inspect
* remote inspect
* blob inspect

They still require repository scope authorization.

## 24.2 Git Write Operations

Write operations include:

* stage
* commit
* branch create
* reset
* rebase
* merge
* tag
* push
* force push
* delete branch

## 24.3 Protected Branch Security

Writes to `main`, `master`, or configured protected branches require explicit Human approval.

## 24.4 High-Risk Git Operations

The following require heightened controls:

* force push
* reset hard
* rebase shared branch
* branch deletion
* tag deletion
* history rewrite
* remote deletion
* credential modification

## 24.5 Git Success Verification

* commit success requires commit hash.
* push success requires remote confirmation.
* connection loss may produce unknown state.
* unknown push state requires remote inspection.
* credentials are not logged.
* hooks and filters are treated as executable extensions.

---

# 25. Build Security

## 25.1 Build Threats

* arbitrary code execution
* dependency confusion
* malicious package
* build script exfiltration
* secret access
* excessive resource use
* network abuse
* artifact poisoning

## 25.2 Build Controls

* isolated workspace
* pinned SDK
* controlled package sources
* minimal secrets
* restricted network
* resource limits
* timeout
* output limits
* artifact hash
* dependency lock where practical
* untrusted build script awareness

## 25.3 Build Result Security

A successful exit code is insufficient when required artifacts are missing or invalid.

---

# 26. Visual Studio Security

## 26.1 Risks

* extension execution
* solution load hooks
* design-time code execution
* modal dialogs
* credential prompts
* external Tool invocation
* unsaved Human work

## 26.2 Controls

* dedicated trusted profile
* approved extensions
* scoped solution
* isolated desktop session
* explicit automation commands
* timeout
* Human escalation for modal dialogs
* no forced process termination when unsaved Human work may exist without approval

---

# 27. PowerPoint Security

## 27.1 Risks

* macros
* external links
* embedded content
* protected view
* file overwrite
* information disclosure
* application automation abuse

## 27.2 Controls

* macro policy
* protected-view handling
* approved file paths
* overwrite approval
* dedicated session
* controlled external links
* screenshot classification
* process cleanup
* uncertain save-state reporting

---

# 28. Screenshot Security

## 28.1 Risks

* capture of unrelated windows
* credentials on screen
* personal data
* confidential messages
* hidden overlays
* remote-session artifacts
* retention beyond need

## 28.2 Controls

* capture target validation
* window or region capture preference
* minimal screen scope
* display metadata
* classification
* access control
* retention
* redaction
* no external disclosure without policy

---

# 29. Image Compare Security

Image comparison receives untrusted image artifacts.

Controls include:

* image size limit
* format validation
* parser isolation where practical
* memory limit
* timeout
* artifact hash
* bounded output
* difference artifact classification

---

# 30. Extension Security

## 30.1 Extension Activation

An extension is activated only after:

* identity validation
* compatibility validation
* package integrity validation
* trust decision
* permission review
* Configuration validation
* dependency validation
* security policy validation

## 30.2 In-Process Extensions

Only BuiltIn or explicitly Trusted extensions may run in-process.

## 30.3 Untrusted Extensions

Untrusted extensions require:

* separate process
* restricted identity
* scoped filesystem
* scoped network
* no direct database access
* no unrestricted secrets
* bounded resources
* audit

## 30.4 Extension Upgrade Security

Permission increases or new network access require review.

A signed update is not automatically trusted if requested privileges change.

## 30.5 Extension Removal

Historical invocation and audit records remain readable after removal.

---

# 31. Supply-Chain Security

## 31.1 Supply-Chain Assets

* source dependencies
* NuGet packages
* native libraries
* model files
* extension packages
* containers
* installers
* scripts
* MCP servers
* build Tools

## 31.2 Controls

* version pinning
* package source control
* hash verification
* signature verification where supported
* dependency inventory
* vulnerability scanning
* license review
* reproducible build where practical
* update review
* rollback capability
* trusted registry
* provenance metadata

## 31.3 Model Supply Chain

Local model files should record:

* source
* model ID
* version
* quantization
* hash
* license
* acquisition date
* trust decision

---

# 32. MCP Security

## 32.1 MCP Client Risks

* malicious Tool description
* malicious resource
* prompt injection
* unexpected side effect
* credential request
* excessive data access
* remote server compromise

## 32.2 MCP Server Risks

* unauthorized client
* capability enumeration
* privileged Tool invocation
* data exfiltration
* denial of service
* replay
* cross-project access

## 32.3 MCP Controls

* authenticate endpoint
* authorize capability
* scope project
* validate Tool descriptor
* classify resources
* preserve provenance
* enforce timeout
* enforce cancellation
* audit invocation
* block secret access
* preserve protected branch approval
* rate limit
* restrict network

---

# 33. Remote Tool Worker Security

## 33.1 Worker Authentication

Workers must authenticate using an approved service identity mechanism.

## 33.2 Worker Authorization

Workers are authorized for:

* specific capabilities
* specific projects
* specific repositories
* specific environments
* specific data classifications

## 33.3 Worker Trust

Worker trust includes:

* host identity
* software version
* Tool versions
* package hashes
* operating system
* security posture
* approval status

## 33.4 Remote Invocation Security

Remote invocation includes:

* encrypted transport
* mutual endpoint validation where applicable
* correlation
* replay protection
* idempotency ID
* bounded payload
* artifact integrity
* timeout
* cancellation
* result validation

## 33.5 Connection Loss

Connection loss during non-idempotent operation produces `Unknown` until external state is inspected.

---

# 34. Network Security

## 34.1 Default Posture

Minimal inbound exposure.

Local AI and local services bind to loopback by default.

## 34.2 Outbound Allowlist

Outbound access is limited to approved:

* Frontier provider
* GitHub
* package source
* MCP server
* remote Tool Worker
* observability endpoint
* secret provider

## 34.3 Transport Security

External traffic uses secure transport.

Certificate validation is enabled.

## 34.4 Proxy Security

Proxy use is explicit.

Proxy credentials remain secret.

## 34.5 Network Failure

Network failure does not imply remote operation failure or success.

Unknown external state is preserved.

---

# 35. API Security

## 35.1 API Controls

* authentication
* authorization
* input validation
* rate limiting
* request size limit
* timeout
* correlation
* output filtering
* error normalization
* audit for privileged operations

## 35.2 Administrative API

Administrative operations require stronger authorization.

Examples:

* extension trust change
* secret reference change
* worker trust change
* migration
* backup
* restore
* policy change
* protected operation override

## 35.3 Error Responses

Error responses do not expose:

* stack traces
* credentials
* internal paths
* secret references beyond safe identifiers
* provider tokens
* database details

---

# 36. Presentation Security

## 36.1 CLI

CLI trusts the active local identity only according to configured policy.

## 36.2 Desktop UI

Desktop UI protects:

* session
* approval actions
* sensitive result display
* screenshot access
* administrative functions

## 36.3 Web UI

Web UI requires:

* secure session
* CSRF protection where applicable
* secure cookies
* authentication
* authorization
* output encoding
* upload validation

## 36.4 Approval UI

Approval UI must clearly display:

* action
* risk
* target
* files
* branch
* provider
* disclosure
* expiration

---

# 37. Storage Security

## 37.1 Operational Store

Controls:

* authenticated access
* least privilege
* schema migration authorization
* concurrency
* integrity
* backup
* encryption where required
* audit

## 37.2 Memory Store

Controls:

* scope isolation
* retention
* deletion
* classification
* no secret storage
* project isolation

## 37.3 Knowledge Store

Controls:

* provenance
* approval
* access control
* versioning
* supersession
* classification
* index isolation

## 37.4 Artifact Store

Controls:

* path isolation
* content hash
* size limit
* media validation
* access control
* retention
* deletion
* no executable trust by default

## 37.5 Audit Store

Controls:

* append-oriented or integrity-protected storage
* restricted write path
* controlled read access
* backup
* retention
* tamper evidence where practical

---

# 38. Encryption Architecture

## 38.1 In Transit

Secure transport is required across network trust boundaries.

## 38.2 At Rest

Sensitive and Secret-related metadata should support encryption at rest.

## 38.3 Key Management

Keys are:

* stored separately
* scoped
* rotatable
* auditable
* not embedded in source code
* not included in Configuration files

## 38.4 Encryption Limit

Encryption does not replace authorization, classification, or redaction.

---

# 39. Integrity Architecture

Integrity controls include:

* content hashes
* package hashes
* artifact checksums
* Git commit hashes
* blob hashes
* signed packages where supported
* state versions
* immutable history
* audit references
* approval binding
* backup verification

## 39.1 External Success Integrity

External operation success is confirmed using an authoritative external reference where possible.

Examples:

* Git commit hash
* remote branch hash
* build artifact hash
* provider request ID
* saved file hash
* Knowledge version

---

# 40. Event Security

## 40.1 Event Content

Events contain minimal necessary data.

## 40.2 Event Secrets

Secret values are prohibited.

## 40.3 Event Authorization

Subscribers receive only authorized Event types and fields.

## 40.4 Event Integrity

Event identity, version, producer, correlation, and causation are preserved.

## 40.5 Event Replay

Consumers handle duplicate or replayed Events safely.

## 40.6 Event Failure

Event transport failure does not change the source state.

---

# 41. Logging Security

## 41.1 Structured Logging

Logs use structured fields and stable correlation.

## 41.2 Prohibited Log Content

Logs must not contain:

* passwords
* tokens
* private keys
* raw credentials
* full sensitive prompts by default
* unnecessary source code
* unrestricted screenshots
* complete provider headers
* full secret references where sensitive

## 41.3 Redaction

Redaction occurs before sink delivery.

## 41.4 Log Access

Log access is authorized by:

* project
* environment
* classification
* role

## 41.5 Log Integrity

Security-relevant logs may be copied to the Audit Store.

---

# 42. Audit Architecture

## 42.1 Audited Actions

* Human approval
* approval rejection
* protected branch operation
* destructive file operation
* Frontier disclosure
* secret access policy change
* extension installation
* extension trust decision
* worker trust decision
* privileged Tool invocation
* Knowledge capture
* Configuration security change
* backup
* restore
* migration
* rollback
* administrative access

## 42.2 Audit Record

An Audit Record includes:

* Audit ID
* timestamp
* actor
* action
* target
* scope
* reason
* result
* correlation
* approval reference
* policy reference
* extension or Tool identity
* Host identity
* classification

## 42.3 Audit Rules

* audit records are immutable.
* audit write failure is security-relevant.
* privileged operations may be blocked if mandatory audit cannot be written.
* audit access is restricted.
* audit retention is policy-controlled.

---

# 43. Memory Security

## 43.1 Risks

* cross-project leakage
* stale sensitive context
* secret persistence
* unauthorized retrieval
* model-context overexposure

## 43.2 Controls

* scope isolation
* project isolation
* Human isolation
* retention
* expiry
* deletion
* redaction
* classification
* bounded retrieval
* no automatic Knowledge promotion

---

# 44. Knowledge Security

## 44.1 Risks

* capture of hallucinated content
* loss of provenance
* unauthorized source
* secret capture
* cross-project leakage
* stale or superseded guidance

## 44.2 Controls

* provenance
* authority
* Human or policy approval
* classification
* versioning
* supersession
* access control
* source validation
* no raw AI output as authoritative Knowledge

---

# 45. Artifact Security

## 45.1 Artifact Validation

Artifacts are validated by:

* type
* size
* hash
* expected producer
* expected path
* classification
* malware or parser checks where applicable

## 45.2 Executable Artifacts

Executable artifacts are not executed automatically merely because a Tool produced them.

## 45.3 Baseline Security

Visual baselines are versioned and approval-controlled.

## 45.4 Artifact Disclosure

Artifact export requires authorization and classification review.

---

# 46. Configuration Security

## 46.1 Configuration Integrity

Configuration is versioned and validated.

## 46.2 Secure Defaults

Default Configuration should:

* disable external disclosure
* disable untrusted extensions
* bind local services to loopback
* deny protected branch writes without approval
* restrict filesystem roots
* restrict network endpoints
* minimize logging of sensitive content

## 46.3 Configuration Reload

Security-sensitive Configuration changes may require restart or explicit approval.

## 46.4 Configuration Audit

Changes to trust, permissions, provider endpoints, or secret references are audited.

---

# 47. Deployment Security

## 47.1 Host Security

* non-root or non-administrator identity
* minimal filesystem access
* restricted network
* patched runtime
* controlled service configuration
* protected data directories
* secure startup

## 47.2 Container Security

* non-root container
* read-only filesystem where practical
* scoped volumes
* no privileged mode
* restricted capabilities
* pinned image
* secret injection
* network policy

## 47.3 Windows Worker Security

* dedicated user
* limited applications
* restricted inbound access
* approved desktop session
* restricted repository scope
* protected credentials
* application update policy

## 47.4 Linux Worker Security

* dedicated user
* controlled executable paths
* workspace isolation
* process limits
* network restriction
* package-source control

---

# 48. Availability Security

## 48.1 Denial-of-Service Controls

* request limits
* queue limits
* model concurrency limits
* build concurrency limits
* Tool concurrency limits
* artifact size limits
* log rotation
* timeout
* rate limiting
* backpressure
* circuit breakers

## 48.2 Resource Exhaustion

Resource exhaustion is classified explicitly.

It must not cause uncontrolled privilege or data loss.

## 48.3 Optional Capability Failure

Optional capability failure produces degraded mode rather than total Host failure where safe.

---

# 49. Secure Recovery

## 49.1 Recovery Principles

* restore authoritative state
* preserve audit
* inspect uncertain external operations
* rotate compromised credentials
* revalidate extensions
* revalidate Configuration
* suspend unsafe Workflows
* require Human review where uncertainty remains

## 49.2 Recovery from Compromise

Possible actions:

* stop Host
* revoke credentials
* disable extension
* isolate Tool Worker
* preserve forensic data
* restore clean package
* verify repository state
* verify Knowledge integrity
* rotate secrets
* audit affected Tasks and Workflows

## 49.3 Recovery from Unknown External State

Unknown state requires inspection before retry.

---

# 50. Backup Security

## 50.1 Backup Classification

Backups inherit source classifications.

## 50.2 Backup Controls

* encryption where required
* restricted access
* integrity verification
* retention
* off-host copy where appropriate
* tested restore
* secret exclusion
* audit

## 50.3 Backup Threats

* credential leakage
* stale vulnerable binaries
* unauthorized restore
* rollback attack
* corrupted backup
* incomplete backup

---

# 51. Upgrade Security

## 51.1 Upgrade Validation

Before upgrade:

* package integrity
* compatibility
* permission changes
* network changes
* migration impact
* security advisories
* rollback availability

## 51.2 Downgrade Protection

A downgrade that weakens security or cannot read current data is blocked unless explicitly approved.

## 51.3 Extension Upgrade

New permissions require review.

## 51.4 Model Upgrade

Model source, hash, license, behavior, and disclosure policy are recorded.

---

# 52. Vulnerability Management

Vulnerability management includes:

* dependency inventory
* extension inventory
* model inventory
* runtime inventory
* operating-system inventory
* security advisory review
* severity classification
* patch planning
* mitigations
* verification
* audit

Critical vulnerabilities affecting trust boundaries may require immediate capability disablement.

---

# 53. Security Testing

## 53.1 Architecture Tests

Verify:

* Domain does not depend on external SDKs.
* Application does not depend on concrete Tool implementations.
* Tools do not call one another.
* Presentation does not access storage directly.
* secret-provider types do not leak inward.
* untrusted extension cannot load in-process.

## 53.2 Authorization Tests

Verify:

* denied by default
* project isolation
* repository scope
* branch scope
* capability scope
* approval expiration
* approval invalidation
* worker scope

## 53.3 Injection Tests

Verify protection against:

* shell injection
* argument injection
* path traversal
* prompt injection
* indirect prompt injection
* SQL injection where applicable
* template injection
* log injection

## 53.4 Secret Tests

Verify:

* no secret in logs
* no secret in Events
* no secret in prompts
* no secret in Memory
* no secret in Knowledge
* no secret in Tool output
* rotation behavior

## 53.5 Extension Tests

Verify:

* package validation
* trust enforcement
* permission enforcement
* sandbox
* network restriction
* filesystem restriction
* upgrade permission changes
* removal

## 53.6 Recovery Tests

Verify:

* Host crash
* Tool crash
* network loss
* unknown Git push
* storage failure
* audit failure
* backup restore
* compromised credential rotation

---

# 54. Security Monitoring

Monitor:

* failed authentication
* authorization denial
* repeated approval rejection
* unusual Tool invocation
* protected branch attempt
* unexpected network destination
* secret retrieval failure
* extension trust change
* Worker disconnect
* audit write failure
* repeated unknown external state
* excessive model usage
* excessive artifact growth
* suspicious path access
* malicious prompt patterns
* repeated process failure

Monitoring data must not expose secrets.

---

# 55. Incident Response Architecture

## 55.1 Detection

An incident may be detected through:

* alert
* audit review
* Human report
* extension integrity failure
* suspicious network activity
* repository anomaly
* provider anomaly
* failed security test

## 55.2 Containment

Containment may include:

* stop Host
* disable Tool
* block extension
* revoke Worker trust
* revoke credential
* disable Frontier provider
* isolate workspace
* suspend Workflow
* block network endpoint

## 55.3 Preservation

Preserve:

* audit records
* logs
* state transitions
* extension hashes
* artifact hashes
* repository references
* affected Task and Workflow IDs
* external request IDs

## 55.4 Recovery

Recover from known-good:

* binaries
* extensions
* Configuration
* backup
* repository state
* credentials

## 55.5 Post-Incident

* identify root cause
* update policy
* update documentation
* create ADR where architecture changes
* add tests
* capture approved Knowledge
* notify affected stakeholders where required

---

# 56. Security Decision Ownership

| Decision                   | Owner                                          |
| -------------------------- | ---------------------------------------------- |
| Task authorization         | Task Manager application boundary              |
| Context disclosure         | Context Manager and Reasoning Engine policy    |
| Frontier escalation        | Reasoning Engine with Human or policy approval |
| Plan approval              | Human or approval authority                    |
| Workflow transition        | Workflow Engine                                |
| Execution permission       | Execution Engine and authorization policy      |
| Tool capability permission | Tool Host and security policy                  |
| secret access              | Secret Provider policy                         |
| extension trust            | Extension administration and security policy   |
| Knowledge authority        | Knowledge Manager and approver                 |
| audit policy               | Security architecture and operations           |

---

# 57. Security State Mapping

Security-related states include:

* `AwaitingApproval`
* `Approved`
* `Rejected`
* `Revoked`
* `Expired`
* `Unauthorized`
* `PolicyRejected`
* `Blocked`
* `Unknown`
* `Degraded`
* `Unavailable`

These states must remain distinct.

Examples:

* `Rejected` approval is not infrastructure failure.
* `Unauthorized` is not transient failure.
* `Unknown` is not success.
* `Blocked` extension is not merely unhealthy.
* `Revoked` approval cannot authorize new work.

---

# 58. Security Error Model

Security errors include:

* AuthenticationFailed
* AuthorizationDenied
* ApprovalRequired
* ApprovalExpired
* ApprovalRevoked
* PolicyRejected
* SecretUnavailable
* SecretAccessDenied
* ExtensionUntrusted
* ExtensionBlocked
* WorkerUntrusted
* DisclosureDenied
* ClassificationViolation
* PathDenied
* NetworkDenied
* ProtectedBranchDenied
* AuditUnavailable
* IntegrityViolation
* SignatureInvalid
* PackageTampered
* UnknownExternalState

Exact error contracts belong to API and Specification documents.

---

# 59. Privacy Architecture

## 59.1 Privacy Principles

* collect minimal Human data
* limit conversation retention
* isolate projects
* control screenshots
* control prompts and responses
* support deletion
* control external disclosure
* avoid telemetry overcollection

## 59.2 Human Conversation

Conversation content is not automatically:

* long-term Memory
* Knowledge
* audit
* external provider content

## 59.3 Screenshot Privacy

Screenshots are retained only as required for validation or audit policy.

---

# 60. Compliance Readiness

Agent09 is not assigned to a specific compliance framework in this document.

The architecture supports future mapping through:

* identity
* authorization
* audit
* classification
* retention
* deletion
* encryption
* least privilege
* change control
* incident response
* provenance

Formal compliance requires separate policy and evidence.

---

# 61. Security Performance Considerations

Security controls must be efficient without weakening protection.

Guidelines:

* cache authorization decisions only within safe scope and lifetime
* cache extension descriptors with integrity version
* avoid repeated expensive health checks
* stream large artifacts securely
* redact before export
* use bounded audit queues
* prioritize audit durability for privileged operations
* avoid storing full prompts when not required
* minimize cross-zone payloads

---

# 62. Security Reliability Considerations

* security policy failure fails closed.
* Secret Provider failure does not fall back to plaintext.
* audit failure may block privileged work.
* authorization service failure does not grant access.
* extension health failure removes it from normal resolution.
* network uncertainty preserves unknown state.
* recovery revalidates trust and authorization.
* backups preserve audit integrity.
* Configuration rollback does not silently weaken policy.

---

# 63. Security Constraints

1. Human authority remains final.
2. deny by default.
3. least privilege applies to every boundary.
4. AI output is untrusted.
5. Tool output is untrusted.
6. repository content is untrusted.
7. external content is untrusted.
8. secrets remain outside normal data.
9. Frontier disclosure is explicit.
10. protected branch writes require approval.
11. extensions require validation and trust.
12. untrusted extensions do not run in-process.
13. remote Workers require authentication and authorization.
14. Tools do not call other Tools directly.
15. external SDK types remain inside adapters.
16. unknown external state is not success.
17. non-idempotent retries require inspection.
18. audit is preserved.
19. security-sensitive Configuration changes are controlled.
20. documentation is authoritative.

---

# 64. Security Invariants

The following invariants are mandatory.

1. No component grants itself authority.
2. No AI provider grants permission.
3. No Tool mutates Core state directly.
4. No extension bypasses the Tool Host or owning boundary.
5. No secret enters prompt, Memory, Knowledge, Event, or normal log.
6. No Frontier request occurs without disclosure validation.
7. No protected branch write occurs without applicable approval.
8. No untrusted extension runs in the primary process.
9. No remote Worker is used before trust validation.
10. No unknown external operation is reported as success.
11. No approval survives a material scope change.
12. No security decision depends solely on model output.
13. No Tool receives unrelated repository or secret access.
14. No audit record is silently rewritten.
15. No derived index becomes the authoritative source.
16. No backup is trusted without integrity validation.
17. No rollback silently discards newer security state.
18. No external response crosses inward without validation.
19. No code overrides approved security documentation silently.
20. Human authority remains final.

---

# 65. Initial Security Baseline

The first Agent09 implementation should provide:

* local authenticated Human identity
* explicit project scope
* explicit repository scope
* deny-by-default authorization
* Human approval records
* protected branch approval
* Secret Provider abstraction
* no secrets in prompts or logs
* local-only service binding by default
* Local First AI
* explicit Frontier disclosure
* Tool descriptors and permission declarations
* isolated process execution
* path validation
* structured argument execution
* extension trust state
* remote Worker authentication
* structured audit
* correlation
* bounded retry
* unknown external-state handling
* secure Configuration defaults
* local backup guidance
* security tests

---

# 66. Security Evolution Phases

## Phase 1: Local Security Baseline

* local identity
* project scope
* protected branch approval
* secret abstraction
* local audit
* local Tool isolation

## Phase 2: Remote Worker Security

* worker identity
* secure transport
* worker authorization
* replay protection
* artifact integrity
* Worker trust

## Phase 3: Multi-User Security

* central authentication
* role and project authorization
* stronger session controls
* shared audit
* tenant isolation
* administrative separation

## Phase 4: Managed Extension Security

* package signing
* vulnerability scanning
* certification
* controlled registry
* automated policy enforcement
* continuous integrity validation

Every phase preserves Core ownership and Human authority.

---

# 67. Residual Risks

Residual risks include:

* AI hallucination
* sophisticated prompt injection
* malicious dependency
* compromised operating system
* compromised Human account
* trusted extension compromise
* desktop application automation uncertainty
* screenshot privacy
* external provider retention
* unknown remote side effects
* local malware
* supply-chain compromise
* incomplete recovery evidence

These risks require operational controls, testing, Human review, and future security specifications.

---

# 68. Out of Scope

This document does not select:

* identity provider
* OAuth library
* certificate authority
* encryption algorithm
* key-management product
* SIEM
* EDR
* firewall product
* WAF
* reverse proxy
* code-signing provider
* vulnerability scanner
* sandbox technology
* secret-store product
* compliance framework
* incident-management product
* backup-encryption product
* exact retention durations
* exact security severity model

Those decisions require Security Specifications, Deployment decisions, Operations planning, or ADRs.

---

# 69. Traceability

## 69.1 Derived From

* `AGENTS.md`
* `docs/01-vision/0001-Vision.md`
* `docs/02-architecture/0210-SystemContext.md`
* `docs/02-architecture/0220-ComponentModel.md`
* `docs/02-architecture/0230-InteractionModel.md`
* `docs/02-architecture/0240-StateModel.md`
* `docs/02-architecture/0250-LayerArchitecture.md`
* `docs/02-architecture/0260-DataArchitecture.md`
* `docs/02-architecture/0270-DeploymentArchitecture.md`
* `docs/02-architecture/0280-ExtensionArchitecture.md`

## 69.2 Referenced By

* `docs/03-Domain/0300-DomainOverview.md`
* `docs/03-Domain/0310-TaskModel.md`
* `docs/03-Domain/0320-WorkflowModel.md`
* `docs/03-Domain/0330-ExecutionModel.md`
* `docs/03-Domain/0340-ToolModel.md`
* `docs/03-Domain/0350-AgentModel.md`
* `docs/03-Domain/0360-KnowledgeModel.md`
* `docs/03-Domain/0370-EventModel.md`
* `docs/04-Specification/`
* `docs/05-API/`
* `docs/06-Development/`
* `docs/07-ADR/`
* Security Specifications
* Tool Specifications
* Provider Specifications
* Operations runbooks
* Deployment code
* Architecture tests
* Security tests

---

# 70. References

* `AGENTS.md`
* `docs/01-vision/0001-Vision.md`
* `docs/02-architecture/0210-SystemContext.md`
* `docs/02-architecture/0220-ComponentModel.md`
* `docs/02-architecture/0230-InteractionModel.md`
* `docs/02-architecture/0240-StateModel.md`
* `docs/02-architecture/0250-LayerArchitecture.md`
* `docs/02-architecture/0260-DataArchitecture.md`
* `docs/02-architecture/0270-DeploymentArchitecture.md`
* `docs/02-architecture/0280-ExtensionArchitecture.md`
* `docs/03-Domain/0340-ToolModel.md`
* `docs/03-Domain/0350-AgentModel.md`
* `docs/03-Domain/0360-KnowledgeModel.md`
* `docs/03-Domain/0370-EventModel.md`
