@echo off
setlocal

echo ======================================
echo Initializing Agent09 Repository...
echo ======================================

REM ======================================
REM Create Directories
REM ======================================

mkdir docs\00-Governance 2>nul
mkdir docs\01-Vision 2>nul
mkdir docs\02-Architecture 2>nul
mkdir docs\03-Domain 2>nul

mkdir docs\04-Specification 2>nul
mkdir docs\04-Specification\Core 2>nul
mkdir docs\04-Specification\Planner 2>nul
mkdir docs\04-Specification\Workflow 2>nul
mkdir docs\04-Specification\Execution 2>nul
mkdir docs\04-Specification\Retry 2>nul
mkdir docs\04-Specification\ToolHost 2>nul
mkdir docs\04-Specification\GitTool 2>nul
mkdir docs\04-Specification\BuildTool 2>nul
mkdir docs\04-Specification\VisualStudioTool 2>nul
mkdir docs\04-Specification\ScreenshotTool 2>nul
mkdir docs\04-Specification\ImageCompareTool 2>nul
mkdir docs\04-Specification\PowerPointTool 2>nul
mkdir docs\04-Specification\McpTool 2>nul

mkdir docs\05-API 2>nul
mkdir docs\05-API\Core 2>nul
mkdir docs\05-API\Planner 2>nul
mkdir docs\05-API\Workflow 2>nul
mkdir docs\05-API\Execution 2>nul
mkdir docs\05-API\Tool 2>nul
mkdir docs\05-API\Host 2>nul

mkdir docs\06-Development 2>nul
mkdir docs\07-ADR 2>nul

mkdir src 2>nul
mkdir tests 2>nul

REM ======================================
REM Create Root Files
REM ======================================

type nul > README.md
type nul > AGENTS.md

REM ======================================
REM Governance
REM ======================================

type nul > docs\00-Governance\0000-DocumentHierarchy.md
type nul > docs\00-Governance\0010-DocumentationStandard.md
type nul > docs\00-Governance\0020-NamingConvention.md
type nul > docs\00-Governance\0030-VersioningPolicy.md
type nul > docs\00-Governance\0040-Glossary.md
type nul > docs\00-Governance\0050-DocumentationProcess.md

REM ======================================
REM Vision
REM ======================================

type nul > docs\01-Vision\0100-Vision.md

REM ======================================
REM Architecture
REM ======================================

type nul > docs\02-Architecture\0200-ArchitectureOverview.md
type nul > docs\02-Architecture\0210-SystemContext.md
type nul > docs\02-Architecture\0220-ComponentModel.md
type nul > docs\02-Architecture\0230-InteractionModel.md
type nul > docs\02-Architecture\0240-StateModel.md
type nul > docs\02-Architecture\0250-LayerArchitecture.md
type nul > docs\02-Architecture\0260-DataArchitecture.md
type nul > docs\02-Architecture\0270-DeploymentArchitecture.md
type nul > docs\02-Architecture\0280-ExtensionArchitecture.md
type nul > docs\02-Architecture\0290-SecurityArchitecture.md

REM ======================================
REM Domain
REM ======================================

type nul > docs\03-Domain\0300-DomainOverview.md
type nul > docs\03-Domain\0310-TaskModel.md
type nul > docs\03-Domain\0320-WorkflowModel.md
type nul > docs\03-Domain\0330-ExecutionModel.md
type nul > docs\03-Domain\0340-ToolModel.md
type nul > docs\03-Domain\0350-AgentModel.md
type nul > docs\03-Domain\0360-KnowledgeModel.md
type nul > docs\03-Domain\0370-EventModel.md

REM ======================================
REM Development
REM ======================================

type nul > docs\06-Development\CodingStandard.md
type nul > docs\06-Development\TestingStrategy.md
type nul > docs\06-Development\BuildProcess.md
type nul > docs\06-Development\ReleaseProcess.md
type nul > docs\06-Development\ContributionGuide.md

REM ======================================
REM ADR
REM ======================================

type nul > docs\07-ADR\ADR-0001.md
type nul > docs\07-ADR\ADR-0002.md

echo.
echo ======================================
echo Agent09 structure created successfully.
echo ======================================
pause