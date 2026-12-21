[← Dashboard](../../dashboard/index.md) | [📂 Phase Folder](../) | [📘 Style Guide](../../templates/DOCS-STYLE-GUIDE.md)

# 🌟 Professional Portfolio & GitHub Presence

> **Phase:** [Phase G — Professionalization & Portfolio](../) | **Tags:** `#portfolio` `#github` `#branding` `#career`  
> **Goal:** ทำให้ผลงานเชิงประจักษ์มองเห็นได้ชัดเจนสำหรับนายจ้างสาย Security | **Status:** ⏳ Upcoming

---

## 📑 Core Portfolio Tooling Projects (The 6 Pillars)

- [ ] **1. Custom Network Recon Scanner:** พัฒนาด้วย Python + Scapy ตรวจสอบ Open Ports และดึง Service Banners
- [ ] **2. Web Parameter Fuzzing Engine:** เครื่องมือ Fuzz หาจุดรั่วไหลของ URL Parameters รองรับ Threading
- [ ] **3. Active Directory Misconfiguration Auditor:** PowerShell Script สำหรับสแกนหา Weak ACLs และ SPN Accounts
- [ ] **4. Memory & Buffer Overflow PoC Wrapper:** พัฒนาด้วย Python + Pwntools สำหรับเจาะช่องโหว่หน่วยความจำ
- [ ] **5. Cloud IAM Misconfiguration Scanner:** ตรวจหา Over-privileged Roles บน AWS IAM
- [ ] **6. Threat Detection YARA Rule Pack:** คลังชุดกฎ YARA สำหรับตรวจจับ Web Shells และ C2 Stagers

---

## 📝 GitHub Profile Hygiene Standards
1. **Clean Code & Commits:** ใช้ Conventional Commits (`feat:`, `fix:`, `docs:`) สม่ำเสมอ
2. **README with Architecture Diagram:** ทุกโปรเจกต์ต้องมี README อธิบายปัญหา, วิธีแก้, Flowchart, และวิธีรัน
3. **No Hardcoded Secrets:** สแกน Git History ด้วย `trufflehog` หรือ `git-secrets` ก่อนปล่อยสู่สาธารณะเสมอ
