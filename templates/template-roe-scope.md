---
title: Rules of Engagement (RoE) & Scope Brief Template (Annotated + Tailorable)
type: reusable engagement-authorization & scope template
author: archon-myth
date: 2026-12-21
purpose: >
  Upstream authorization and scope-control document completed BEFORE any active testing begins.
  Defines in-scope assets, explicit out-of-scope boundaries, permitted vs prohibited TTPs,
  testing windows, emergency escalation contacts, and evidence retention rules.
companion: template-pentest-report.md · template-redteam-report.md
variants: LITE (single-app / lab simulation) · FULL (multi-target / client engagement)
usage: >
  Copy this file → pick LITE or FULL → delete the annotation call-outs → obtain written sign-off
  before sending the first packet. Reference this signed document (do not reproduce confidential
  details) inside your final pentest or red-team report.
---

[← Dashboard](../dashboard/index.md) | [📝 Templates Index](README.md) | [📘 Style Guide](DOCS-STYLE-GUIDE.md)

# Rules of Engagement (RoE) & Scope Brief — Annotated & Tailorable

> [!CAUTION]
> **Hard Gate:** Do **not** begin reconnaissance or active testing until **§1 Authorization Sign-Off** is completed in writing by an authorized asset owner or sponsor.

> **How to read this file.** Each section carries a grey annotation block (`> WHY / HOW / EXAMPLE`). Read it to understand why each control exists, then remove annotation blocks in your working copy.

---

## 1. Engagement Overview & Authorization Sign-Off

> **WHY:** Written authorization separates legal security testing from unauthorized intrusion. Every downstream report references this sign-off rather than duplicating it.

| Field | Value |
| :--- | :--- |
| **Engagement ID** | `[ENG-YYYY-NNN]` |
| **Client / Organization** | `[Organization Name]` |
| **Engagement Type** | `[Black-Box / Grey-Box / White-Box · Pentest / Red Team / Purple Team]` |
| **Test Window** | `[YYYY-MM-DD HH:MM TZ]` → `[YYYY-MM-DD HH:MM TZ]` |
| **Report Delivery Date** | `[YYYY-MM-DD]` |
| **Retest Window** | `[YYYY-MM-DD – YYYY-MM-DD / N/A]` |
| **Primary Sponsor (Signer)** | `[Full Name, Title, Email, Phone]` |
| **Lead Operator / Tester** | `[Full Name / Handle, Email, Phone]` |
| **Testing Source IP(s)** | `[Static Egress IP(s) / VPN Range]` |
| **Authorization Document Ref** | `[SOW / Letter of Authorization filename or ticket ID]` |

### Sign-Off Checklist
- [ ] Written Letter of Authorization / SOW signed by asset owner
- [ ] Third-party cloud / hosting provider testing policies reviewed (if applicable)
- [ ] Legal & local compliance boundaries verified (e.g., PDPA / Computer Crime Act / GDPR)

---

## 2. Target Scope (In-Scope Assets)

> **HOW:** Be unambiguous. Exact hostnames, CIDR blocks, API base URLs, and environments eliminate accidental drift into production systems.

| # | Asset / System | Hostname / URL / IP-CIDR | Environment | Notes / Access Level |
| :---: | :--- | :--- | :---: | :--- |
| 1 | `[Web App]` | `[https://staging.example.com]` | `Staging` | `[Unauthenticated + 2 test accounts]` |
| 2 | `[Internal Subnet]` | `[192.168.56.0/24]` | `Lab / QA` | `[Exclude gateway .1]` |
| 3 | `[REST API]` | `[https://api-staging.example.com/v1]` | `Staging` | `[OpenAPI spec provided]` |

### Provided Test Credentials & Prerequisites
- **Account A (Low Privilege):** `[Stored securely in password manager — Ref ID only, never plaintext here]`
- **Account B (Admin / Peer):** `[Stored securely in password manager — Ref ID only]`
- **VPN / Network Access:** `[Config provided via secure channel]`

---

## 3. Explicit Out-of-Scope & No-Touch Boundaries

> **WHY:** Listing what is **forbidden** protects critical business operations and third-party SaaS platforms that are not owned by the client.

- **Out-of-Scope Domains / IPs:** `[e.g., prod.example.com, payments.example.com, 203.0.113.0/24]`
- **Third-Party Services / SaaS:** `[e.g., Stripe, Auth0, Zendesk, CDN edge infrastructure]`
- **Critical Production Systems:** `[e.g., live databases, SCADA/OT devices, active billing pipelines]`
- **Sensitive Data / PII:** Do not download, retain, or modify real customer PII; stop immediately upon confirming exposure and capture a minimal redacted sample.

---

## 4. Permitted vs Prohibited Testing Activities (TTPs)

> **HOW:** Align explicitly with the sponsor on high-risk categories so expectations are locked before testing starts.

| Activity / Category | Status | Conditions & Guardrails |
| :--- | :---: | :--- |
| **Passive Recon & OSINT** | `Permitted / Prohibited` | `[Public sources only]` |
| **Active Port / Service Scanning** | `Permitted / Prohibited` | `[Rate limit: max requests/sec or off-peak only]` |
| **Web Application Vulnerability Testing** | `Permitted / Prohibited` | `[No automated destructive fuzzing on state-changing routes]` |
| **Exploitation & PoC Validation** | `Permitted / Prohibited` | `[Non-destructive PoC only; stop at proof of access]` |
| **Credential Attacks / Brute-Force** | `Permitted / Prohibited` | `[Confirm lockout policy before testing]` |
| **Denial-of-Service (DoS / Stress)** | `Prohibited` | `[Strictly forbidden unless dedicated isolated env]` |
| **Social Engineering / Phishing** | `Permitted / Prohibited` | `[Approved target list & pre-cleared pretext required]` |
| **Physical Intrusion / BadUSB** | `Permitted / Prohibited` | `[Separate physical-security sign-off required]` |
| **Persistence / Account Creation** | `Permitted / Prohibited` | `[Must document every artifact and remove on teardown]` |
| **Lateral Movement / Pivoting** | `Permitted / Prohibited` | `[Within in-scope subnets only]` |

---

## 5. Testing Windows & Communication / Escalation Protocol

> **EXAMPLE:** If a critical vulnerability (e.g., unauthenticated RCE or exposed PII database) is discovered mid-test, notify the Emergency Contact within **1 hour** rather than waiting for the final report.

### Escalation & Deconfliction Contacts

| Role | Name | Contact Channel | Availability / SLA |
| :--- | :--- | :--- | :--- |
| **Emergency Stop / Abort Contact** | `[Name, Title]` | `[Phone / Signal / Secure Chat]` | `Immediate (24/7 during test)` |
| **Technical Point of Contact (POC)** | `[Name, Title]` | `[Email / Chat]` | `[Business hours]` |
| **Blue Team / SOC Lead** *(if announced)* | `[Name, Title]` | `[Email / Phone]` | `[Deconfliction only]` |
| **Lead Tester** | `[Name]` | `[Email / Phone]` | `[During active window]` |

### Immediate Notification Triggers
- Suspected active breach or third-party attacker activity observed on target systems
- Unintended service outage, crash, or degraded performance
- **Critical** severity finding (e.g., active RCE, exposed production secrets, mass PII exposure)
- Any accidental interaction with an out-of-scope asset

---

## 6. Evidence Handling, Data Retention & Cleanup Policy

- **Storage & Encryption:** Store all screenshots, logs, packet captures, and notes inside an encrypted volume (`VeraCrypt` / disk encryption) — never in public cloud links or unencrypted chat.
- **Redaction:** Mask real tokens, passwords, session cookies, and PII in all report evidence.
- **Cleanup / Teardown:** Remove all test accounts, temporary files, and artifacts created during testing and confirm removal with the Technical POC.
- **Retention & Secure Deletion:** Retain encrypted working data for `[30 / 60 / 90 days]` post-retest (or per contract), then securely destroy it and send written confirmation.

---

## 7. Findings Traceability Hook (RTM)

> **HOW:** Assign a unique, never-reused Finding ID (`[ENG-F01]`, `[ENG-F02]`) so every issue stays synchronized across the finding card, engagement report, and retest verification.

| Finding ID | Short Title | Asset | Severity | Status | Verified Date |
| :---: | :--- | :--- | :---: | :---: | :---: |
| `ENG-F01` | `[Title placeholder]` | `[Asset]` | `[Critical/High/Med/Low]` | `Open / Fixed / Verified` | `[YYYY-MM-DD]` |

---

> **Downstream Consumers:** Once signed, execute testing with [template-recon-checklist.md](template-recon-checklist.md), record individual issues with [template-vuln-finding.md](template-vuln-finding.md), and deliver final results using [template-pentest-report.md](template-pentest-report.md) or [template-redteam-report.md](template-redteam-report.md).

---

*Template standard: offsec-begin — authorized engagement authorization & scope brief. Never test any asset without prior written consent.*

[← Dashboard](../dashboard/index.md) | [📝 Templates Index](README.md) | [📘 Style Guide](DOCS-STYLE-GUIDE.md)
