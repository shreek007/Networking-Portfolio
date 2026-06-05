# Enterprise Windows Server Infrastructure & Active Directory Blueprint

## Project Overview
This project contains the architectural blueprint, provisioning automation, and systems administration framework for an enterprise-scale Microsoft Windows Server environment. It proves competency in core system engineer domains including **Active Directory Domain Services (AD DS)**, **Role-Based Access Control (RBAC)**, corporate **Group Policy Object (GPO)** structural design, and automated administrative operations via advanced **PowerShell scripting**.

## Systems Architecture & Domain Layout
The core infrastructure is organized into a centralized root domain mapping corporate resources under strict administrative borders:

* **Domain Name Space:** `enterprise.local` (Simulating a hybrid-cloud identity boundary)
* **Identity Management Architecture:** Organized via hierarchical Organizational Units (OUs) separating corporate divisions (`Corporate_HQ`, `Engineering`, `Finance`, `IT_Admins`).
* **Access Control Methodology:** Implemented a clean AGDLP (Accounts, Global Groups, Domain Local Groups, Permissions) architecture for secure, granular user privilege provisioning.

---

## Technical Implementation & Security Hardening

### 1. Identity Infrastructure Automation (PowerShell IaC)
* Developed and implemented `deploy_ad_infrastructure.ps1`, a reusable PowerShell module to automatically generate nested OU structures and provision security groups.
* Enforced account security variables globally, including mandatory complex password criteria and forcing a `ChangePasswordAtLogon` toggle upon initial user registration.

### 2. Group Policy Object (GPO) Hardening Strategies
Designed and structured enterprise Group Policies to achieve absolute operational compliance across network nodes:
* **Default Domain Policy:** Configured standard account lockout boundaries (Lockout after 5 failed authentication cycles within 30 minutes).
* **Workstation Security GPO:** Applied to client computers to explicitly disable local administrative command options, force automated security update processing, and restrict USB mass storage insertions to mitigate physical data exfiltration risks.

---

## Operational Verification & Troubleshooting Log

### Troubleshooting Context: Resolving GPO Processing Overlaps
During staging rollouts, engineering endpoints failed to download updated folder-redirection policies, defaulting to localized folder parameters and causing data synchronization anomalies across server shares.

**Root Cause Analysis:** Diagnostic probing via the command engine command `gpresult /h gpreport.html` isolated an inheritance collision. A legacy policy bound higher up the hierarchy tree had a strict `Enforced` override flag active, blocking the down-level localized GPO maps from executing.

**Remediation Action:** Removed the legacy structural enforcement parameter on the root domain object, restructured the targeting priorities within the Group Policy Management Console (GPMC), and executed a remote policy refresh:

```text
C:\Windows\system32> gpupdate /force
Updating policy...
Computer Policy update has completed successfully.
User Policy update has completed successfully.