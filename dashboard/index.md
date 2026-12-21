[🏠 Repo Home](../README.md) | [📋 Phase Tracker](phase-tracker.md) | [📝 Templates](../templates/README.md) | [📘 Style Guide](../templates/DOCS-STYLE-GUIDE.md)

# ⚔️ offsec-begin — Master Dashboard

---

## 🎯 Current Mission Status (Phase A — Core Foundations: 100%)

> [!TIP]
> **Active Focus:** Phase A — Core Foundations (Month 2–3)  
> **Progress:** [██████████] 100% (Phase 1 & 2 Complete · Networking 5/5 Modules · Bash Scripts Done)  
> **Status:** ✅ **Complete** | **Last Updated:** 2026-12-21  
> **Full Tracker Details:** [เปิดดูตาราง Phase Tracker แบบละเอียด](phase-tracker.md)  
>  
> **✅ 1. พื้นฐานที่จบแล้ว (Completed):**  
> - Lab Baseline: VirtualBox Kali Linux (`Golden_Base_Clean`), Windows 11 Lab, External SSD (`D:\Engine`, `D:\Security`, `E:\Active_Labs`)  
> - Phase A Notes (4/4 เล่ม) & Scripts: [linux-fundamentals](../phase-a-foundations/notes/linux-fundamentals.md), [bash-scripting-mastery](../phase-a-foundations/notes/bash-scripting-mastery.md), [linux-internals-and-security](../phase-a-foundations/notes/linux-internals-and-security.md) (8/8 Modules), [networking-packet-mechanics](../phase-a-foundations/notes/networking-packet-mechanics.md) (5/5 Modules), และ [scripts/](../phase-a-foundations/scripts/) (`ping-sweep.sh`, `nmap-parse.sh`)  
>  
> **⏳ 2. เป้าหมายถัดไป (Next Actions):**  
> - ทดสอบสคริปต์ Phase A บน Kali Lab + Cold Recall Phase 2 (`Networking & Packet Mechanics`)  
> - เริ่ม Phase 3 (`Recon & Core Toolchains`): `3.1` Nmap & OSINT + TryHackMe Pre-Security ควบคู่ Lab

---

## 🗂️ Quick Navigators

| File / Folder | Description & Direct Link |
| :--- | :--- |
| **Phase Tracker** | [phase-tracker.md](phase-tracker.md) — ความคืบหน้าระดับ Phase, เปอร์เซ็นต์, และ KPI Gates |
| **Bug Bounty Log** | [bug-bounty-log.md](bug-bounty-log.md) — บันทึกผลการล่าช่องโหว่และ Bug Bounty |
| **Docs Style Guide** | [DOCS-STYLE-GUIDE.md](../templates/DOCS-STYLE-GUIDE.md) — มาตรฐานเขียนโน้ต GitHub (Hub-and-Spoke, Alerts, Tables) |
| **Study Note Template** | [template-study-note.md](../templates/template-study-note.md) — แม่แบบ Hub & Module Spoke สำหรับ Phase A–H |
| **All Templates** | [templates/README.md](../templates/README.md) — ดัชนีแม่แบบรายงานและบันทึกแล็บทั้งหมด |

---

## 🗺️ 22-Month Roadmap (Phases 0 → H)

| Phase | Folder | Focus Domain | Key Notes Available |
| :---: | :--- | :--- | :--- |
| **0** | [phase-0-setup/](../phase-0-setup/) | Setup & Mindset | [Setup-VirtualBox](../phase-0-setup/notes/Setup-VirtualBox.md), [Setup-HybridSSD](../phase-0-setup/notes/Setup-HybridSSD.md) |
| **A** | [phase-a-foundations/](../phase-a-foundations/) | Linux, Networking, Bash | [linux-fundamentals](../phase-a-foundations/notes/linux-fundamentals.md), [bash-scripting-mastery](../phase-a-foundations/notes/bash-scripting-mastery.md), [linux-internals-and-security](../phase-a-foundations/notes/linux-internals-and-security.md), [networking-packet-mechanics](../phase-a-foundations/notes/networking-packet-mechanics.md) |
| **B** | [phase-b-scripting/](../phase-b-scripting/) | Python, Regex, Recon | [python-for-offsec](../phase-b-scripting/notes/python-for-offsec.md), [regex-mastery](../phase-b-scripting/notes/regex-mastery.md), [recon-automation](../phase-b-scripting/notes/recon-automation.md), [reverse-shells-and-metasploit](../phase-b-scripting/notes/reverse-shells-and-metasploit.md), [password-cracking-hashcat](../phase-b-scripting/notes/password-cracking-hashcat.md), [hardware-badusb-attacks](../phase-b-scripting/notes/hardware-badusb-attacks.md) |
| **C** | [phase-c-web/](../phase-c-web/) | Web Exploitation & OWASP | [owasp-top-10-deep-dive](../phase-c-web/notes/owasp-top-10-deep-dive.md), [portswigger-web-security-academy](../phase-c-web/notes/portswigger-web-security-academy.md), [burp-suite-mastery](../phase-c-web/notes/burp-suite-mastery.md), [bug-bounty-methodology](../phase-c-web/notes/bug-bounty-methodology.md) |
| **D** | [phase-d-exploit/](../phase-d-exploit/) | Binary Exploitation & BoF | [x86-x64-assembly-internals](../phase-d-exploit/notes/x86-x64-assembly-internals.md), [buffer-overflow-fundamentals](../phase-d-exploit/notes/buffer-overflow-fundamentals.md), [modern-binary-protections](../phase-d-exploit/notes/modern-binary-protections.md) |
| **E** | [phase-e-cloud/](../phase-e-cloud/) | Cloud Offensive Security | [aws-offensive-security](../phase-e-cloud/notes/aws-offensive-security.md), [azure-and-gcp-offensive-security](../phase-e-cloud/notes/azure-and-gcp-offensive-security.md), [container-and-k8s-security](../phase-e-cloud/notes/container-and-k8s-security.md) |
| **F** | [phase-f-redteam/](../phase-f-redteam/) | Red Teaming & Active Directory | [active-directory-attacks](../phase-f-redteam/notes/active-directory-attacks.md), [c2-and-post-exploitation](../phase-f-redteam/notes/c2-and-post-exploitation.md), [evasion-and-defense-evasion](../phase-f-redteam/notes/evasion-and-defense-evasion.md) |
| **G** | [phase-g-portfolio/](../phase-g-portfolio/) | Professionalization & OSCP | [oscp-methodology-and-notes](../phase-g-portfolio/notes/oscp-methodology-and-notes.md), [professional-pentest-reporting](../phase-g-portfolio/notes/professional-pentest-reporting.md), [portfolio-and-github-showcase](../phase-g-portfolio/notes/portfolio-and-github-showcase.md) |
| **H** | [phase-h-internship/](../phase-h-internship/) | Internship Niche Sprint | [pnpt-methodology-and-notes](../phase-h-internship/notes/pnpt-methodology-and-notes.md), [niche-specialization](../phase-h-internship/notes/niche-specialization.md), [interview-readiness-and-scenarios](../phase-h-internship/notes/interview-readiness-and-scenarios.md) |

---

## 📜 Certification Target Milestones

| Target | Certification | Study Guide | Target Window | Core Competency & Milestone |
| :---: | :--- | :--- | :---: | :--- |
| 🥉 | **eJPT** (eLearnSecurity Junior Pentester) | [eJPT Study Guide](../certs/ejpt/study-guide.md) | **Month 8–10** | Junior Pentester Baseline · Practical Network Penetration Testing |
| ☁️ | **AWS SAA** (Solutions Architect Associate) | *(Cloud Architecture)* | **Month 11–12** | Cloud Infrastructure Security & Offensive Cloud Foundations |
| 🥈 | **PNPT** (Practical Network Pentester) | [PNPT Study Guide](../certs/pnpt/study-guide.md) | **Month 13–16** | Practical Network Pentesting · Real-world Enterprise Engagement |
| 🥈 | **CRTO** (Certified Red Team Operator) | [CRTO Study Guide](../certs/crto/study-guide.md) | **Month 19–21** | Active Directory Attacks, C2 Operations & Evasion Tradecraft |
| 🥇 | **OSCP** (OffSec Certified Professional) | [OSCP Study Guide](../certs/oscp/study-guide.md) | **Month 22–24** | Advanced Hands-on Penetration Testing · Industry Gold Standard |

---

## 📝 Lab Writeups Archive

| Date | Phase | Target / Platform | Writeup Link |
| :--- | :---: | :--- | :--- |
| — | — | *ยังไม่มีบันทึก (รอเขียนเมื่อเริ่มเจาะ Lab หรือ CTF เครื่องแรก)* | — |
