---
title: Bug Bounty Submission Report Template (Triage-Ready)
type: reusable bug-bounty submission template
author: archon-myth
date: 2026-12-21
purpose: >
  Concise, triager-friendly vulnerability report template tailored for bug bounty platforms.
  Structured so a triage engineer can confirm scope, reproduce reliably, and validate impact
  in under 5 minutes without unnecessary filler.
companion: template-vuln-finding.md · ../dashboard/bug-bounty-log.md
platforms: HackerOne · Bugcrowd · Intigriti
usage: >
  Copy this file → fill every section with minimal, deterministic, sanitized evidence →
  complete the Pre-Submission Triage Checklist → submit and log the status in dashboard/bug-bounty-log.md.
---

[← Dashboard](../dashboard/index.md) | [📝 Templates Index](README.md) | [📘 Style Guide](DOCS-STYLE-GUIDE.md)

# Bug Bounty Submission Report — Triage-Ready

> [!TIP]
> **Triager Mindset:** Write for a busy reviewer checking dozens of reports a day. Clear title + exact endpoint + reproducible steps + realistic impact = faster validation and fewer `N/A` / `Needs More Info` responses.

---

## 1. Submission Header

**Title Format:** `[Vulnerability Class] in [Component / Endpoint] leads to [Concrete Impact]`

> **Example:** `IDOR in /api/v2/invoices/{id} allows authenticated users to read other accounts' billing records`

| Field | Value |
| :--- | :--- |
| **Title** | `[Vuln Class] in [Component] leads to [Impact]` |
| **Platform & Program** | `[HackerOne / Bugcrowd / Intigriti — Program Name]` |
| **In-Scope Asset** | `[Exact domain / mobile app / API listed in program scope]` |
| **Weakness / CWE** | `[e.g., CWE-639 Authorization Bypass / CWE-79 XSS]` |
| **Suggested Severity** | `[Critical / High / Medium / Low]` |
| **CVSS v3.1 Vector** | `[CVSS:3.1/AV:.../AC:.../PR:.../UI:.../S:.../C:.../I:.../A:... (Score)]` |
| **Date Discovered** | `[YYYY-MM-DD]` |

---

## 2. Executive Summary

> Write **2–3 concise sentences** answering: **What** is vulnerable? **Where** is it located? **What** can an attacker actually achieve?

`[A concise summary describing the vulnerability, affected feature, required privilege level, and concrete security impact.]`

---

## 3. Affected Endpoint / Asset & Preconditions

- **Endpoint / Feature:** `[METHOD https://target.example/path/to/endpoint]`
- **Affected Parameter(s):** `[e.g., invoice_id / redirect_uri / filter]`
- **Authentication Required:** `[None / Low-privilege standard user / Role X]`
- **Other Preconditions:** `[e.g., two self-registered test accounts, default browser]`
- **Environment Tested:** `[Browser / OS / Tooling version]`

---

## 4. Steps to Reproduce

> Keep steps numbered, deterministic, and strictly scoped to **your own test accounts**. Use placeholders rather than real user data or destructive actions.

1. Create two standard test accounts owned by you: **Account A (attacker)** and **Account B (victim)**.
2. Authenticate as **Account B** and create a sample resource (`<resource_id_B>`).
3. Authenticate as **Account A** and navigate to `[feature / URL]`.
4. Send the sanitized request shown in **§5**, replacing Account A's resource identifier with `<resource_id_B>`.
5. Observe that the server returns Account B's data (HTTP `200 OK`) instead of rejecting with `403 Forbidden` / `404 Not Found`.

---

## 5. Supporting Evidence (Sanitized Request / Response)

> [!WARNING]
> Redact real session cookies, Bearer tokens, API keys, passwords, and any personal data **before** submitting or saving screenshots.

```text
# Sanitized Request (illustrative placeholder)
GET /api/v2/resource/<resource_id_B> HTTP/1.1
Host: target.example
Authorization: Bearer <REDACTED_ACCOUNT_A_TOKEN>
Accept: application/json

# Sanitized Response (minimal proof only)
HTTP/1.1 200 OK
Content-Type: application/json

{
  "id": "<resource_id_B>",
  "owner": "<REDACTED_ACCOUNT_B_EMAIL>",
  "note": "<REDACTED_SAMPLE_VALUE>"
}
```

- **Attachments:** `[screenshot-01-account-b-resource.png, screenshot-02-account-a-response.png]` *(redacted)*

---

## 6. Impact Analysis

> Describe **real, proven impact** based on what you demonstrated — do not exaggerate or chain unproven hypothetical bugs.

- **Confidentiality / Integrity / Availability:** `[What data or action is exposed/modifiable?]`
- **Scale & Exploitability:** `[e.g., Sequential numeric IDs allow automated enumeration across accounts.]`
- **Realistic Attack Scenario:** `[1–2 sentences describing how a malicious user abuses this finding.]`

---

## 7. Recommended Remediation

- `[Primary fix — e.g., enforce server-side object-level authorization checking resource.owner_id == current_user.id on every request.]`
- `[Defense-in-depth — e.g., return consistent 404/403 responses and consider non-sequential UUIDs.]`

---

## 8. Pre-Submission Triage Checklist

- [ ] Asset is explicitly **in-scope** and vulnerability class is **not excluded** by program policy
- [ ] Tested strictly against **my own test accounts** (no real user data accessed or altered)
- [ ] Checked for **known issues / duplicates** within program disclosures and policy notes
- [ ] Proof-of-concept is **minimal, deterministic, and reproducible** on the first try
- [ ] All tokens, cookies, credentials, and PII are **redacted** from text and screenshots
- [ ] Title clearly states `[Vuln Class] + [Component] + [Impact]`
- [ ] Submission tracked in [bug-bounty-log.md](../dashboard/bug-bounty-log.md)

---

> **Related Templates:** Need a deeper internal report card with retest tracking? Use [template-vuln-finding.md](template-vuln-finding.md). Writing a full client engagement report? Use [template-pentest-report.md](template-pentest-report.md).

---

*Template standard: offsec-begin — triage-ready bug bounty reporting. Follow each program's Safe Harbor and disclosure policy strictly.*

[← Dashboard](../dashboard/index.md) | [📝 Templates Index](README.md) | [📘 Style Guide](DOCS-STYLE-GUIDE.md)
