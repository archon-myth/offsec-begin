[← Dashboard](../../dashboard/index.md) | [📂 Phase 0](../) | [📘 Style Guide](../../templates/DOCS-STYLE-GUIDE.md)

# Host Setup Playbook: Windows 11 Tools, Package Managers & Dev Stack

> **Repository:** [offsec-begin](../../README.md) | **Phase:** [Phase 0 — Setup & Mindset](../)  
> **Environment:** Host Windows 11 | **Package Managers:** Chocolatey (`choco`) + `winget`  
> **Purpose:** คู่มือติดตั้งเครื่องมือพื้นฐาน, ภาษาโปรแกรมมิ่ง, เครื่องมือสาย Cyber Security, การตั้งค่า `PATH`, และวิธีแก้ปัญหาหลังติดตั้งบน Windows 11

---

## 📦 1. Package Manager Setup (`Chocolatey` & `winget`)

ใช้ **Chocolatey (`choco`)** เป็นตัวหลักสำหรับ CLI/OffSec Tools และใช้ **`winget`** (ติดมากับ Windows 11) สำหรับแอป GUI มาตรฐาน

### 1.1 ติดตั้ง Chocolatey ตั้งแต่ศูนย์
เปิด **PowerShell แบบ Run as Administrator** แล้วรันคำสั่งเดียว:
```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force; [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072; iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
```

### 1.2 คำสั่งดูแล Chocolatey ที่ใช้บ่อย
```powershell
choco list                # ดูแพ็กเกจทั้งหมดที่ติดตั้งในเครื่อง
choco outdated            # เช็กว่ามีตัวไหนมีเวอร์ชันใหม่กว่าบ้าง
choco upgrade all -y      # อัปเดตทุกแพ็กเกจพร้อมกัน (ต้องรันใน Admin)
choco uninstall <pkg>     # ถอนการติดตั้งแพ็กเกจ
```

---

## 🛠️ 2. General & Dev Essential Stack (ใช้งานทั่วไป + การพัฒนา)

เครื่องมือพื้นฐานที่ควรมีติดเครื่องสำหรับทำงานทั่วไป, Automation, และเขียนสคริปต์:

```powershell
# 1. เครื่องมือพื้นฐาน & CLI Utilities
choco install 7zip.install curl jq git gh vscode -y

# 2. ภาษาโปรแกรมมิ่งหลัก (เรียงตามความจำเป็น)
choco install python3 golang nodejs-lts mingw rust temurin -y

# 3. Container & Windows C++ Build Tools (สำหรับรัน Lab / คอมไพล์ไลบรารี)
choco install docker-desktop visualstudio2026buildtools -y
```

| หมวดหมู่ | เครื่องมือ | บทบาทหลัก (General & OffSec) |
| :--- | :--- | :--- |
| **Utilities** | `7zip`, `curl`, `jq`, `git`, `gh`, `vscode` | แตกไฟล์, ยิง HTTP/API, แกะ JSON, จัดการ Repo/PR, แก้โค้ด |
| **Python 3** (`pip` + `uv`) | `python3` (+ `pip install uv`) | **อันดับ 1:** Scapy, Exploit Scripting, Automation, Data/AI |
| **C / C++** | `mingw` (`gcc/g++`) + `VS Build Tools` | Buffer Overflow, Shellcode, คอมไพล์ Native Exploits (Phase D–G) |
| **Go (Golang)** | `golang` | เขียน Cross-compile Recon/C2 Tools & รันเครื่องมือ Bug Bounty |
| **Node.js (LTS)** | `nodejs-lts` | รัน/ทดสอบ Web App, Frontend Tooling, JavaScript Payloads |
| **Rust** | `rust` (`rustc`/`cargo`) | Systems Programming & Modern Offensive Tooling |
| **Java (Temurin OpenJDK)** | `temurin` | จำเป็นสำหรับรัน **Ghidra**, Burp Extensions, และ Java-based Tools |

---

## 🛡️ 3. Cyber Security & OffSec Host Arsenal

เครื่องมือฝั่ง **Windows Host** ที่ใช้คู่กับ Kali Linux VM (เน้น Packet Analysis, Web Proxy, และ Windows Internals):

```powershell
choco install wireshark nmap burp-suite-free-edition sysinternals -y
```

| เครื่องมือ | บทบาทในสาย Cyber Security | หมายเหตุ |
| :--- | :--- | :--- |
| **Wireshark + Npcap** | ดักจับและแกะ Packet ระดับ Wire (`PCAP`) | ใช้คู่กับ Npcap (อ่านข้อควรระวัง Loopback ด้านล่าง) |
| **Nmap** | Network Discovery & Port/Service Scanner | หากเรียกใน PowerShell ไม่เจอ ต้องเพิ่มเข้า `PATH` |
| **Burp Suite (Free)** | Intercepting Web Proxy & Request Tampering | ใช้หนักใน Phase C (Web Pentesting) |
| **Sysinternals Suite** | `Process Explorer`, `Autoruns`, `TCPView`, `Strings` | เครื่องมือเจาะ/ตรวจสอบ Windows Internals & Forensics |
| **VirtualBox** | Hypervisor สำหรับรัน Kali Linux & Target VMs | ดูคู่มือแยกที่ [Setup-VirtualBox](Setup-VirtualBox.md) |

> **⚠️ กฎเหล็ก OPSEC / ขอบเขต:** ห้ามใช้ `nmap` หรือเครื่องมือสแกนยิงใส่วง LAN หอพักหรือระบบที่ไม่ได้รับอนุญาตเด็ดขาด — ใช้เฉพาะใน Isolated VirtualBox Network หรือแพลตฟอร์มที่มี Scope อนุญาต (TryHackMe / HackTheBox) เท่านั้น

---

## 🔧 4. Post-Install Setup & Troubleshooting (แก้ปัญหาที่พบบ่อย)

### 4.1 วิธีเพิ่ม `PATH` ให้เรียก `nmap` / `tshark` / `wireshark` จาก PowerShell ได้ตรงๆ
การติดตั้งผ่าน `choco` บางแพ็กเกจ (เช่น `nmap`, `wireshark`) จะลงไฟล์ไว้ใน `Program Files` **โดยไม่ได้เพิ่มเข้า PowerShell `PATH` ให้อัตโนมัติ** (ทำให้พิมพ์ `nmap --version` แล้วขึ้น *not recognized*)

- **วิธีที่ 1: เพิ่มแบบถาวรด้วยคำสั่ง PowerShell (Run as Administrator):**
```powershell
$extraPaths = @(
    "C:\Program Files (x86)\Nmap",
    "C:\Program Files\Wireshark"
)
$currentPath = [Environment]::GetEnvironmentVariable("Path", "Machine")
foreach ($p in $extraPaths) {
    if ((Test-Path $p) -and ($currentPath -notlike "*$p*")) {
        $currentPath = "$currentPath;$p"
    }
}
[Environment]::SetEnvironmentVariable("Path", $currentPath, "Machine")
```
*(ปิดแล้วเปิด Terminal ใหม่ 1 ครั้งเพื่อให้ `PATH` มีผล)*

- **วิธีที่ 2: เพิ่มแบบ GUI (Windows UI):**
  1. กด `Win + R` พิมพ์ `sysdm.cpl` $\rightarrow$ กด Enter
  2. แท็บ **Advanced** $\rightarrow$ ปุ่ม **Environment Variables...**
  3. ในช่อง **System variables** ดับเบิลคลิก **`Path`** $\rightarrow$ **New** $\rightarrow$ เพิ่ม `C:\Program Files (x86)\Nmap` และ `C:\Program Files\Wireshark` $\rightarrow$ **OK**

### 4.2 ทำไมไม่มี `Npcap Loopback Adapter` ใน Network Connections หลังลงผ่าน Choco?
- **สาเหตุ:** `choco install wireshark` / `nmap` รันตัวติดตั้ง Npcap แบบ **Silent Install** ซึ่งค่าเริ่มต้นจะเกาะไดรเวอร์ลงบนการ์ดแลนจริง (Wi-Fi / Ethernet / VirtualBox) **โดยไม่สร้าง Virtual Loopback Adapter**
- **ต้องแก้ไหม?**
  - **ไม่จำเป็นต้องแก้** หากใช้งานทั่วไป (จับ LAN, Wi-Fi, Kali VM) — ทุกอย่างทำงานได้ 100% และบน Kali Linux มี `lo` interface สำหรับ `localhost` อยู่แล้ว
  - **กรณีจำเป็นต้องจับ `127.0.0.1 / localhost` บน Windows:** ให้ดาวน์โหลดตัวติดตั้ง Npcap จาก `https://npcap.com/` มารันทับ 1 ครั้ง แล้วติ๊ก **`Support loopback traffic ('Npcap Loopback Adapter')`**

### 4.3 ปัญหา Chocolatey รันสคริปต์ไม่ได้ / Permission Error
- **Error `running scripts is disabled`:** รัน `Set-ExecutionPolicy Bypass -Scope Process -Force` ก่อนติดตั้ง
- **Error `Access is denied` / Lock file ค้าง:** ตรวจสอบว่าเปิด PowerShell ด้วย **Run as Administrator** และปิดโปรแกรมที่กำลังเปิดใช้งานอยู่ (เช่น Wireshark) ก่อนสั่ง `choco upgrade`

---

## ✅ 5. Verification Checklist (เช็กความพร้อมหลังติดตั้ง)
รันคำสั่งนี้ใน PowerShell (หลังปิด-เปิด Terminal ใหม่) เพื่อยืนยันว่าทุกตัวอยู่ใน `PATH` และพร้อมใช้งาน:
```powershell
git --version; python --version; go version; node --version; rustc --version; nmap --version | Select-Object -First 2; tshark --version | Select-Object -First 1
```
