[← Dashboard](../../dashboard/index.md) | [📂 Phase A](../) | [🛠️ Scripts](../scripts/) | [📘 Style Guide](../../templates/DOCS-STYLE-GUIDE.md)

# 🔒 Linux Internals & Security Engineering

> **Phase:** [Phase A — Core Foundations](../) | **Tags:** `#linux` `#internals` `#suid` `#awk` `#sed` `#forensics`  
> **Status:** ✅ Complete | **Focus:** Inodes, Networking, Source Build, LKM, SUID/Text Processing, Bootloader & History Control

> [!NOTE]
> โน้ตชุดนี้จัดโครงสร้างแบบ **Hub-and-Spoke** ตาม [`DOCS-STYLE-GUIDE.md`](../../templates/DOCS-STYLE-GUIDE.md) โดยแยกแต่ละ Module ออกเป็นไฟล์ย่อยให้อ่านสบายตาบน GitHub (เนื้อหา, คำสั่ง, diagram และ Feynman Takeaway อยู่ครบ 100%)

---

## 📑 Modules

| # | Module | Core Focus | Status |
| :---: | :--- | :--- | :---: |
| **01** | [Security Philosophy & Architecture](linux-internals-and-security/01-security-philosophy-architecture.md) | ปรัชญาและโครงสร้างความปลอดภัยของ Linux | ✅ Completed |
| **02** | [Inodes & Filesystem Structure](linux-internals-and-security/02-inodes-filesystem-structure.md) | Inodes, Hardlinks vs Symlinks | ✅ Completed |
| **03** | [Network Interfaces & Configuration](linux-internals-and-security/03-network-interfaces-configuration.md) | Network Interfaces, Routing Table & DNS | ✅ Completed |
| **04** | [Source Compilation & Toolchain Build](linux-internals-and-security/04-source-compilation-toolchain.md) | การคอมไพล์เครื่องมือจาก Source Code | ✅ Completed |
| **05** | [Kernel Modules & Environment Tuning](linux-internals-and-security/05-kernel-modules-environment-tuning.md) | Loadable Kernel Modules (LKM) & Environment | ✅ Completed |
| **06** | [Special Permissions & Text Processing](linux-internals-and-security/06-special-permissions-text-processing.md) | SUID/SGID, Sticky Bit, awk/sed/grep, SSH & Cron | ✅ Completed |
| **07** | [Bootloader & Partitioning Mechanics](linux-internals-and-security/07-bootloader-partitioning-mechanics.md) | โครงสร้าง Bootloader & MBR/GPT Partitioning | ✅ Completed |
| **08** | [Shell History Audit & Forensic Control](linux-internals-and-security/08-shell-history-audit-forensics.md) | Shell History Management & Reverse Search | ✅ Completed |

---

## 🛠️ Related Lab Scripts

- [`nmap-parse.sh`](../scripts/nmap-parse.sh)

---

[← Dashboard](../../dashboard/index.md) | [📂 Phase A](../) | [🛠️ Scripts](../scripts/) | [📘 Style Guide](../../templates/DOCS-STYLE-GUIDE.md)
