# 🛠️ Linux Kernel Internals & Security Mechanisms

> **Phase:** `Phase A — Core Foundations` | **Tags:** `#linux` `#internals` `#kernel` `#security`  
> **Status:** ✅ Completed (8/8 Modules) | **Focus:** File Permissions, SUID/SGID, Text Manipulation, LKM & Bootloader

---

## 📑 Core Modules Overview

### หมวดที่ 1: System Internals & Permissions
- [x] [Module 01: ปรัชญาและโครงสร้างความปลอดภัยของ Linux](#module-01-security-philosophy--architecture)
- [x] [Module 02: Inodes, Hardlinks vs Symlinks](#module-02-inodes--filesystem-structure)
- [x] [Module 03: Network Interfaces, Routing Table & DNS](#module-03-network-interfaces--configuration)
- [x] [Module 04: การคอมไพล์เครื่องมือจาก Source Code](#module-04-source-compilation--toolchain-build)
- [x] [Module 05: Loadable Kernel Modules (LKM) & Environment](#module-05-kernel-modules--environment-tuning)
- [x] [Module 06: SUID/SGID, Sticky Bit & awk, sed, grep](#module-06-special-permissions--text-processing)

### หมวดที่ 2: System Boot & History Auditing
- [x] [Module 07: โครงสร้าง Bootloader & MBR/GPT Partitioning](#module-07-bootloader--partitioning-mechanics)
- [x] [Module 08: Shell History Management & Reverse Search](#module-08-shell-history-audit--forensic-control)

---

## Module 01: Security Philosophy & Architecture
- **Status:** ✅ Completed
- **Core Concept:** ปรัชญาการออกแบบความปลอดภัยของ Linux: Discretionary Access Control (DAC), Principle of Least Privilege และการแบ่ง Ring 0 (Kernel) vs Ring 3 (User)

### 🎯 ทำไมสาย Offensive Security ต้องใช้ Linux?
1. **Open Source & Transparent:** Linux เปิดเผย Source Code ทั้งหมด ทำให้นักพัฒนาและผู้เชี่ยวชาญด้านความปลอดภัยอ่านเข้าใจกลไกภายในและสร้างเครื่องมือต่อยอดบนระบบได้โดยตรง
2. **Granular Control:** ควบคุมระบบได้ละเอียดถึงระดับแกน (System/Kernel/Network) ในระดับที่ Windows และ macOS ไม่เปิดโอกาสให้ทำ
3. **90–95% ของ Hacking Tools อยู่บน Linux:** เครื่องมือสาย Offensive เกือบทั้งหมดถูกเขียนมาเพื่อ Linux โดยตรง — หากจำกัดอยู่แค่บน Windows จะขาดศักยภาพและเครื่องมือส่วนใหญ่ไปทันที
4. **Foundational Rule:** *"If you don't know Linux, you're not a hacker."* — คุณจะเป็นอะไรก็ได้ที่ไม่ใช่ Hacker ถ้าคุณไม่รู้จัก Linux (Linux และ Networking คือสองรากฐานสำคัญที่สุดที่ขาดไม่ได้ก่อนก้าวสู่เทคนิคขั้นสูง)

> **เหตุผลที่ใช้ Virtual Machine (VM) และหลักการจัดการเวอร์ชัน:**
> - สร้าง **Closed Lab** ที่เครื่องเดียวจำลองได้ทั้ง Attacker และ Target โดยไม่เสี่ยงผิดกฎหมาย
> - สลับหลาย OS / หลายเวอร์ชันของ Kali ได้ทันที *(ยกเว้นงาน Radio/SDR Hacking ที่ต่อฮาร์ดแวร์ตรงบนเครื่องจริง)*
> - **Don't Chase Latest Versions:** ถ้าสภาพแวดล้อม/Kali เวอร์ชันเดิมทำงานได้เสถียรและเครื่องมือครบอยู่แล้ว **ไม่จำเป็นต้องอัปเดตเป็นเวอร์ชันล่าสุดเสมอไป** (เวอร์ชันใหม่อาจทำ Tool เดิมพังหรือเปลี่ยน Dependency จนใช้งานไม่ได้) — ให้อัปเดตเฉพาะเมื่อมี **ประเด็นด้านความปลอดภัย (Security Patch)** หรือมีงานที่บังคับใช้เวอร์ชันใหม่จริง ๆ เท่านั้น

### 📝 Key Notes & Mindset
- **Everything in Linux is a File (ทุกอย่างใน Linux คือไฟล์):** ไม่ใช่แค่เอกสารหรือโค้ด แต่ **โฟลเดอร์ (Directory), อุปกรณ์ฮาร์ดแวร์ (`/dev`), Socket, Pipe ไปจนถึงสถานะของ Process และ Kernel (`/proc`, `/sys`)** ล้วนถูกมองเป็นไฟล์ทั้งหมด — ข้อดีสำหรับสาย OffSec คือสามารถใช้คำสั่งพื้นฐานอย่าง `cat`, `echo`, `ls`, `chmod` เพื่ออ่าน ตรวจสอบ และควบคุมทั้งระบบได้แบบเดียวกันหมด
- ทุกสิ่งทุกอย่างมี Owner (User, Group, Others)
- Root (UID 0) มีอำนาจข้ามผ่านข้อกำหนด DAC ทุกประการ เป้าหมายของ Red Teamer คือการไต่ระดับสิทธิ์จาก User ทั่วไปขึ้นไปสู่ Root
- **Binaries (= Executables):** ในระบบ Linux คำว่า *Binary* มีความหมายเดียวกับไฟล์ที่สั่งรันได้ (Executable / `.exe` บน Windows) — ทั้งคำสั่งพื้นฐานอย่าง `ps`, `cat`, `ls`, `cd` ไปจนถึงเครื่องมือ Hacking ต่าง ๆ ล้วนเป็นไฟล์ Binary ที่ถูกเรียกใช้งานผ่าน Shell
- **Case Sensitivity (พิมพ์เล็ก-พิมพ์ใหญ่คือคนละตัว):** Linux แยกความแตกต่างระหว่างตัวพิมพ์เล็กและตัวพิมพ์ใหญ่อย่างเคร่งครัด (`Desktop` ≠ `desktop`) — หากพิมพ์ `cd desktop` ระบบจะฟ้อง `No such file or directory` ทันทีเพราะโฟลเดอร์จริงขึ้นต้นด้วย `D` พิมพ์ใหญ่
- **Directory & Path (Absolute vs Relative):** คำว่า *Directory* คือ Folder ใน Windows — การอ้างอิงที่อยู่แบ่งเป็น **Absolute Path** (ขึ้นต้นด้วย `/` เช่น `cd /etc` เริ่มจาก Root เสมอ) และ **Relative Path** (ไม่ขึ้นต้นด้วย `/` เช่น `cd etc` ค้นหาจากตำแหน่งปัจจุบัน)

### 🗂️ Linux Filesystem Hierarchy (โครงสร้าง Directory หลัก)
ระบบไฟล์ Linux ไม่มีไดรฟ์ `C:\` หรือ `D:\` แต่ทุกอย่างแตกแขนงออกจากจุดสูงสุดจุดเดียวคือ **`/` (Root)**:

| Directory | หน้าที่หลักในระบบ | นัยสำคัญด้าน OffSec |
|---|---|---|
| **`/`** | Root directory จุดเริ่มต้นสูงสุดของระบบไฟล์ทั้งหมด | จุดตั้งต้นของ Absolute Path ทุกเส้นทาง |
| **`/root`** | Home directory ของ Super-user (`root`) | เป้าหมายหลักหลังไต่ระดับสิทธิ์ได้ (เก็บ Flag / SSH Key / History ของ Root) |
| **`/home`** | Home directory ของผู้ใช้งานทั่วไป (เช่น `/home/kali`) | จุดเริ่มต้นค้นหาไฟล์ส่วนตัว, `.ssh/`, `.zsh_history` ของ User |
| **`/etc`** | System configuration files (ไฟล์ตั้งค่าระบบทั้งหมด) | แหล่งข้อมูลสำคัญ (`/etc/passwd`, `/etc/shadow`, `/etc/sudoers`, `/etc/hosts`) |
| **`/boot`** | เก็บ Kernel image และไฟล์สำหรับบูตระบบ (Bootloader) | ตรวจสอบเวอร์ชัน Kernel / Config ที่ใช้บูต |
| **`/mnt`** | General-purpose mount point (จุด Mount อุปกรณ์/ดิสก์ภายนอก) | จุดเชื่อมต่อ Shared Folder, USB, หรือ Partition เพิ่มเติม |
| **`/proc`** | Virtual filesystem แสดงข้อมูลภายใน Kernel และ Process ที่กำลังรัน | อ่านข้อมูลระบบแบบ Real-time (`/proc/cpuinfo`, `/proc/<PID>/cmdline`) |
| **`/sys`** | มุมมองของ Kernel ที่มีต่อ Hardware ในเครื่อง | ตรวจสอบและปรับแต่งพารามิเตอร์อุปกรณ์/Kernel |
| **`/dev`** | Special device files (ไฟล์แทนอุปกรณ์ฮาร์ดแวร์ เช่น ดิสก์, TTY) | อ้างอิง Partition (`/dev/sda1`), `/dev/null`, อุปกรณ์ต่อพ่วง |
| **`/bin`** | User executables (Binary พื้นฐานที่ผู้ใช้ทั่วไปรันได้) | คำสั่งหลักอย่าง `ls`, `cat`, `ps`, `sh`, `bash` |
| **`/sbin`** | System binaries (Binary สำหรับผู้ดูแลระบบ / `root`) | เครื่องมือจัดการระบบ/เครือข่ายระดับแอดมิน |
| **`/lib`** | System libraries ที่ Binary ใน `/bin` และ `/sbin` เรียกใช้ | Shared libraries พื้นฐาน (`.so`) — เกี่ยวข้องกับเทคนิค Library Hijacking |
| **`/lib32` / `/lib64` / `/libx32`** | ไลบรารีระบบแยกตามสถาปัตยกรรม (32-bit, 64-bit, x32 ABI) | ใช้ตรวจสอบสถาปัตยกรรมของโปรแกรมและตอน Compile Exploit |
| **`/usr`** | เก็บ **`/usr/bin`**, **`/usr/sbin`** (*More executables*) และ **`/usr/lib`** (*More libraries*) | ที่อยู่หลักของโปรแกรมและ Hacking Tools ส่วนใหญ่ที่ติดตั้งเพิ่มในระบบ |
| **`/opt`** | Optional third-party software (โปรแกรม/เครื่องมือเสริมที่ติดตั้งแยก) | แหล่งเก็บเครื่องมือเสริมภายนอก (เช่น Burp, Custom Tools, Wordlists เสริม) |
| **`/var`** | Variable data — ไฟล์ที่เปลี่ยนแปลงขนาดตลอดเวลา เช่น Logs, Cache, Web root | จุดตรวจ Log (`/var/log`) และ Web root (`/var/www/html`) เพื่อหาข้อมูล/ช่องโหว่ |
| **`/tmp`** | Temporary files — พื้นที่ไฟล์ชั่วคราวที่ทุก User เขียนไฟล์ได้ (มักถูกล้างเมื่อรีบูต) | จุดยอดฮิตสำหรับอัปโหลด/พัก Payload หรือสคริปต์ระหว่างทำ Post-Exploitation |
| **`/media`** | จุด Mount อัตโนมัติสำหรับอุปกรณ์พกพา (USB Drive, SD Card, CD/DVD) | ตรวจสอบอุปกรณ์ที่เสียบค้างไว้กับเครื่องเป้าหมาย |
| **`/srv`** | Service data — ข้อมูลเฉพาะสำหรับบริการที่เครื่องเปิดให้ภายนอก (เช่น HTTP, FTP) | จุดตรวจหาไฟล์ที่ถูกแชร์ผ่าน Service ของระบบ |
| **`/run`** | ข้อมูล Runtime ชั่วคราวของ Service และ PID files ตั้งแต่เริ่มบูตเครื่อง | ตรวจสอบ Socket/PID ของ Service ที่กำลังรันอยู่ |
| **`/lost+found`** | พื้นที่เก็บกู้ไฟล์ที่เสียหายจากการตรวจซ่อม Filesystem (`fsck`) | มักเข้าถึงได้เฉพาะ `root` สำหรับงาน Forensics/กู้คืนข้อมูล |

### 🔍 การอ่านตัวอักษรตัวแรกจาก `ls -l` (File Type Indicator)
เมื่อรัน `ls -l` ตัวอักษรตัวแรกสุดของแต่ละบรรทัด (ก่อนสิทธิ์ `rwxrwxrwx`) จะบอกประเภทของสิ่งนั้น:
- **`-`** = Regular File (ไฟล์ปกติทั่วไป เช่น Text, Script, Binary)
- **`d`** = Directory (โฟลเดอร์)
- **`l`** = Symbolic Link (ลิงก์ที่ชี้ไปยังไฟล์หรือ Directory อื่น)
- *(เพิ่มเติมที่พบใน `/dev` หรือระบบ)*: **`c`** = Character device · **`b`** = Block device · **`s`** = Socket · **`p`** = Named pipe (FIFO)

**โครงสร้างสิทธิ์ 9 หลักถัดมา (`rwxrwxrwx`):**
แบ่งเป็น 3 กลุ่ม กลุ่มละ 3 ตัวอักษรเรียงตามลำดับ: **Owner (เจ้าของ) | Group (กลุ่ม) | Others (ผู้อื่น)**
- **`r` (Read):** สิทธิ์ในการอ่านไฟล์ หรือดูรายชื่อไฟล์ใน Directory
- **`w` (Write):** สิทธิ์ในการแก้ไข/ลบไฟล์ หรือสร้าง-ลบไฟล์ภายใน Directory
- **`x` (Execute):** สิทธิ์ในการสั่งรันไฟล์/สคริปต์ (Binary/Script) หรือ `cd` เข้าไปใน Directory (`-` = ไม่มีสิทธิ์นั้น)

### 🐚 Shell & Scripting Environment (Bash, Zsh & Python)
- **Bash vs Zsh (Z Shell):** โดยมาตรฐานระบบ Linux ส่วนใหญ่ใช้ **Bash (`Bourne-Again Shell`)** เป็น Shell หลัก แต่ **Kali Linux รุ่นใหม่เลือกใช้ Zsh (`Z Shell`)** เป็นค่าเริ่มต้น (เด่นเรื่อง Auto-suggestion และ Syntax Highlighting) — ทั้งนี้คำสั่งพื้นฐานและการรันสคริปต์ `#!/bin/bash` ยังทำงานได้ตามปกติ
- **Bash Scripting:** เหมาะสำหรับเชื่อมคำสั่ง Linux, ทำ Automation, และงาน Recon/Parsing บนเครื่องเป้าหมายได้ทันทีโดยไม่ต้องลงโปรแกรมเพิ่ม
- **Python for Hacking Scripts:** Linux เกือบทุก Distribution (และเครื่อง Server เป้าหมายส่วนใหญ่) มักมี **Python ติดตั้งมาให้เป็นค่าเริ่มต้น** ทำให้เป็นภาษายอดนิยมอันดับต้น ๆ สำหรับเขียน Exploit, Network Tool, และ Payload เฉพาะทาง

### 💻 Essential Commands (Orientation)
```bash
# ล้างหน้าจอ Terminal ให้สะอาด (หรือกด Ctrl + L)
clear

# ตรวจสอบตำแหน่ง Directory ปัจจุบัน (Print Working Directory)
pwd

# ตรวจสอบชื่อบัญชีผู้ใช้ที่กำลังใช้งานอยู่ในระบบ (เช่น kali หรือ root)
whoami

# ย้ายเข้าไปยัง Directory เก็บไฟล์ตั้งค่าระบบ (/etc) และตรวจดูรายการแบบละเอียดพร้อมไฟล์ซ่อน
cd /etc
ls -l                           # แสดง Type, Permissions, Owner, Group, Size และ Timestamp
ls -la                          # เพิ่มเติมไฟล์/โฟลเดอร์ที่ซ่อน (ขึ้นต้นด้วย .)

# รันคำสั่งด้วยสิทธิ์ Root เฉพาะคำสั่งนั้น (ต้องมีสิทธิ์ใน /etc/sudoers)
sudo <command>

# ตรวจสอบว่าผู้ใช้ปัจจุบันได้รับสิทธิ์รันคำสั่งใดผ่าน sudo ได้บ้าง (PrivEsc Check)
sudo -l

# เปิดดูคู่มือและ Option ทั้งหมดของคำสั่งหรือเครื่องมือใหม่ ๆ
<command> --help                # ใช้กับเครื่องมือที่รับ Double Dash (เช่น aircrack-ng --help)
<command> -h                    # ใช้กับเครื่องมือที่รับ Single Dash (เช่น nmap -h)
man <command>                   # เปิด Manual Page ฉบับเต็ม (ละเอียดกว่า -h / --help มาก · กด q เพื่อออก)

# ค้นหาไฟล์หรือคำอ้างอิงทั้งหมดทั่วระบบไฟล์ (ผ่าน Index Database)
locate <keyword>
locate wordlists                # ค้นหาตำแหน่ง Wordlist / Password List ทั้งหมดในระบบ (เช่น rockyou.txt)

# ค้นหาตำแหน่ง Binary, Source และ Man Page ของคำสั่ง (เช่น whereis aircrack-ng)
whereis <command>

# ตรวจสอบตำแหน่ง Binary ที่ถูกเรียกใช้งานจริงภายใน $PATH
which <command>

# แสดงรายชื่อ Directory ทั้งหมดที่ระบบใช้ค้นหา Binary อัตโนมัติ
echo $PATH

# เพิ่ม Directory เข้า $PATH ชั่วคราวใน Session ปัจจุบัน (หรือเขียนลง ~/.zshrc / ~/.bashrc เพื่อใช้ถาวร)
export PATH="$PATH:<directory>"

# ค้นหาไฟล์แบบ Real-time จากตำแหน่งเริ่มต้น (ระบุประเภทและชื่อไฟล์ — ใช้ sudo เพื่อลด Permission denied)
sudo find / -type f -name "apache2"

# ตัวอย่างแบบครบทุกเงื่อนไข: ประเภทไฟล์ + ชื่อ + ขนาด + เวลาแก้ไข + สิทธิ์ไฟล์
sudo find /etc -type f -name "*.conf" -size +1k -mtime -30 -perm 644

# ค้นหาไฟล์แบบระบุช่วงวันที่เจาะจง (เช่น ตั้งแต่ 2026-11-01 ถึง 2026-11-15)
sudo find /etc -type f -newermt "2026-11-01" ! -newermt "2026-11-16"

# จัดการ Service ด้วย systemd (มาตรฐานใหม่แทนคำสั่ง service แบบเก่า)
sudo systemctl start apache2

# แสดง Process ทั้งหมดแล้วส่งต่อผ่าน Pipe (|) ให้ grep กรองเฉพาะคำที่ต้องการ
ps aux | grep apache2
```

- **`sudo` & `/etc/sudoers` (Temporary Root Escalation):** Kali Linux รุ่นใหม่ไม่ล็อกอินเป็น `root` ตลอดเวลาแล้ว (เปลี่ยนจากยุคเก่าเพื่อความปลอดภัย) จึงต้องใช้ `sudo` นำหน้าคำสั่งเพื่อ **ยืมสิทธิ์ `root` เฉพาะคำสั่งเดียว** (แก้ปัญหา `Permission denied`) — ผู้ใช้ต้องมีรายชื่ออยู่ในไฟล์ตั้งค่า `/etc/sudoers` และกรอกรหัสผ่านของตนเองเพื่อยืนยันตัวตน *(ในมุม OffSec การตรวจ `sudo -l` คือจุดตั้งต้นสำคัญของการทำ Privilege Escalation)*
- **การสำรวจ `/etc` (`cd /etc` & `ls -l`):** `/etc` เป็นศูนย์รวมไฟล์ตั้งค่าของระบบและบริการต่าง ๆ เช่น `/etc/sudoers` หรือ `/etc/snort` — ใช้ `ls -l` เพื่อดูสิทธิ์และเจ้าของไฟล์ครบถ้วน (ต่างจาก `ls` ที่แสดงแค่ชื่อ) และใช้ `ls -la` เพื่อตรวจหาไฟล์ที่ถูกซ่อน (`.filename`) ด้วย
- **Tools Overview (เครื่องมือที่พบบ่อยใน OffSec):**
  - **`snort` (Intrusion Detection System — IDS):** ระบบตรวจจับการบุกรุกแบบ Open-Source (ปัจจุบันอยู่ภายใต้ Cisco แต่ยังมีรุ่น Community ให้ใช้งานฟรี) ใช้ตรวจจับทราฟฟิกหรือการโจมตีที่เป็นอันตรายต่อเครือข่าย/ระบบ — บน Kali Linux รุ่นใหม่ไม่ได้ติดตั้งมาให้เป็นค่าเริ่มต้น ต้องติดตั้งเพิ่มเติมเอง
  - **`aircrack-ng` (Wi-Fi Security Auditing Suite):** เครื่องมือมาตรฐานสาย Wi-Fi Hacking/Auditing ที่พัฒนาต่อยอดจาก `aircrack` รุ่นดั้งเดิม
  - **`nmap` (Network Mapper):** เครื่องมือ Port Scanner & Reconnaissance ระดับมาตรฐานสำหรับสำรวจเป้าหมายว่าเปิด Port ใด, รัน Service ใด, และใช้ Operating System อะไร — ปัจจุบันทรงพลังขึ้นมากด้วยระบบ Scripts (NSE) สำหรับสแกนเชิงลึกและตรวจหาช่องโหว่
  - **`kr` (Kiterunner):** เครื่องมือสาย Web Recon / API Discovery สำหรับ Brute-force ค้นหา API Endpoints และ Hidden Routes บน Web Application
- **Terminal Navigation (`↑` / `↓` & `Tab`):** กดปุ่มลูกศร **ขึ้น/ลง (`↑` / `↓`)** เพื่อเลื่อนเรียกคำสั่งเก่าในประวัติ (Command History) มาใช้ซ้ำหรือแก้ไขโดยไม่ต้องพิมพ์ใหม่ และกด **`Tab`** เพื่อ **Autocomplete** ชื่อคำสั่งหรือ Path อัตโนมัติเมื่อพิมพ์ตัวอักษรนำหน้ามากพอจนไม่ซ้ำ (ช่วยลดโอกาสพิมพ์ผิดจาก Case Sensitivity)
- **Naming & Switch Conventions (`-ng`, `-` vs `--`):**
  - **`-ng` (New Generation):** เป็นเพียงคำต่อท้ายที่ผู้พัฒนาตั้งให้เป็น **ส่วนหนึ่งของชื่อโปรแกรมรุ่นใหม่** (เช่น `aircrack-ng`, `syslog-ng`) ไม่ใช่ Flag กลางของ Linux จึงไม่สามารถนำไปต่อท้ายเครื่องมืออื่นได้เอง (เช่น ไม่มี `nmap-ng`)
  - **`-` (Single Dash):** ใช้กับ Option **ตัวอักษรเดียว** (เช่น `-l`, `-a`, `-h`)
  - **`--` (Double Dash):** ใช้กับ Option **คำเต็ม** (เช่น `--help`, `--version`)
  - *(หมายเหตุ)*: ธรรมเนียม `-` / `--` มีแอปพลิเคชัน ~80% ที่ยึดตามนี้แต่ไม่เสมอไปทุกตัว เช่น การเรียก Help บางเครื่องมือใช้ `-h` (`nmap -h`), บางตัวบังคับ `--help` (`aircrack-ng --help`), หรือพิมพ์ชื่อ Binary เปล่า ๆ ก็แสดงหน้า Help ทันที (เช่น พิมพ์ `aircrack-ng`)
- **`man` (Manual Pages):** ย่อมาจาก *Manual* — คำสั่ง `man <command>` (เช่น `man nmap`) ใช้เปิดคู่มือฉบับเต็มของเครื่องมือ ซึ่ง **ให้ข้อมูลละเอียดกว่าหน้า Help ทั่วไป (`-h` / `--help`) มาก** ทั้งคำอธิบายการทำงาน Option ทั้งหมด และตัวอย่างการใช้งาน *(กด `Enter` / ลูกศรเพื่อเลื่อนอ่าน และกด `q` เพื่อออก)*
- **การค้นหาไฟล์, Binary และ `$PATH` (`locate`, `whereis`, `which`, `echo $PATH`):**
  - **`locate`:** กวาดหาทุกไฟล์ที่มีชื่อตรงกับคีย์เวิร์ดทั่วทั้งระบบไฟล์ (มักให้ผลลัพธ์เยอะมากหากมีไฟล์อ้างอิงหลายจุด)
  - **`whereis` vs `which`:** `whereis` ค้นหา **Binary, Include และ Man Page** ในโฟลเดอร์มาตรฐานของระบบ Linux โดยไม่สน `$PATH` ส่วน `which` จะเช็กเฉพาะ **Binary ตัวที่จะถูกรันจริงภายใน `$PATH` ของ Session ปัจจุบันเท่านั้น** *(เช่น `whereis kr` เจอที่ `/usr/local/bin/kr` แต่ `which kr` ไม่คืนค่า หาก Directory นั้นไม่ได้อยู่ใน `$PATH`)*
  - **`$PATH` (Environment Variable):** ตัวแปรที่เก็บรายชื่อ Directory สำหรับค้นหา Binary เวลาพิมพ์คำสั่ง (ระบบจึงไม่เสียเวลาไปหาใน `/etc` หรือ `/dev`) — *ข้อควรระวัง:* หากติดตั้ง Tool ใหม่แล้วขึ้น `command not found` ไม่ได้แปลว่าไม่มีไฟล์ในเครื่อง แต่อาจเพราะ Binary ยังไม่ได้อยู่ใน `$PATH` (ตรวจดูด้วย `echo $PATH`)
    - **วิธีรันชั่วคราว:** เรียกผ่าน Absolute Path (`/usr/local/bin/kr`) หรือ `cd` เข้าโฟลเดอร์นั้นแล้วรัน `./kr`
    - **วิธีเพิ่มโฟลเดอร์เข้า `$PATH`:** รัน `export PATH="$PATH:<directory>"` สำหรับ Session ปัจจุบัน — หากต้องการให้จำถาวร ให้นำ `export PATH="$PATH:<directory>"` ไปต่อท้ายไฟล์ `~/.zshrc` (Kali) หรือ `~/.bashrc` (Bash) แล้วรัน `source ~/.zshrc` เพื่อโหลดค่าใหม่ทันที *(ต้องมี `export` นำหน้าเสมอเพื่อให้ Child Process/Script ทุกตัวที่รันจาก Shell สืบทอดค่า `$PATH` นี้ได้)*
- **Wordlists & Password Cracking (`locate wordlists`):**
  - ใน Kali Linux มีคลัง Wordlist / Password List ติดตั้งไว้หลายร้อยรายการ (รวมถึง `rockyou.txt` ยอดนิยม) — สามารถใช้ `locate wordlists` เพื่อหาตำแหน่งไฟล์ทั้งหมดสำหรับทำ Dictionary / Brute-Force Attack
  - **ศาสตร์และศิลป์ของการถอดรหัสผ่าน (Science vs. Art):**
    > *"Password cracking is both a science and an art — the science is the scripts and tools we use; the art is selecting or creating the proper password list, which comes with experience."*
    - **ศาสตร์ (Science):** สคริปต์และเครื่องมือที่ใช้ในการยิงถอดรหัส
    - **ศิลป์ (Art):** การเลือกหรือสร้าง **Wordlist ที่เหมาะสมกับเป้าหมาย** ซึ่งเป็นทักษะที่อาศัยประสบการณ์ (ไม่ใช่แค่โยนเครื่องมือและไฟล์สุ่ม ๆ เข้าไป — เช่น การเริ่มคัดกรองจากชุดรหัสผ่านยอดฮิตที่พบบ่อยใน Data Leaks ก่อน)
- **`find` (Real-time Deep File Search):** ทรงพลังกว่า `locate` / `whereis` / `which` เพราะค้นหา **สดจาก Filesystem จริง** และกรองเงื่อนไขซับซ้อนได้ทั้ง **ชื่อ (`-name`), ประเภท (`-type`), ขนาด (`-size`), เวลาสร้าง/แก้ไข และสิทธิ์ไฟล์** (เหมาะมากเวลาหาไฟล์ Config เช่น `apache2`)
  - **โครงสร้างคำสั่ง (`sudo find / -type f -name "apache2"`):**
    - **`/` (Start Path):** จุดเริ่มต้นการค้นหา (เช่น `/` เริ่มจาก Root หรือ `.` เริ่มจากตำแหน่งปัจจุบัน)
    - **`-type f`:** กรองเฉพาะ **Regular File** (`f`) หรือเปลี่ยนเป็น **`d`** สำหรับ **Directory**
    - **`-name "apache2"`:** ค้นหาตามชื่อไฟล์ (รองรับ Wildcard เช่น `"*apache2*"` หรือใช้ `-iname` เพื่อไม่สนตัวพิมพ์เล็ก-ใหญ่)
    - **`-size +1k`:** กรองตามขนาดไฟล์ (`+` = ใหญ่กว่า, `-` = เล็กกว่า · หน่วยเช่น `c` bytes, `k` KB, `M` MB, `G` GB)
    - **`-mtime -30` / `-newermt`:** กรองตามเวลาแก้ไขเนื้อหาล่าสุด (`-30` = ภายใน 30 วัน, `+30` = เกิน 30 วัน · มี `-atime` เปิดอ่าน และ `-ctime` เปลี่ยน Metadata) — หากต้องการ **ระบุวันที่/เวลาเจาะจง** ใช้ `-newermt "YYYY-MM-DD"` (แปลว่า *ตั้งแต่วันนั้นเป็นต้นไปจนถึงปัจจุบัน*) และประกบด้วย `! -newermt "YYYY-MM-DD"` เพื่อกำหนดวันสิ้นสุด *(หากต้องการหา **วันเดียวตรงๆ** เช่น เฉพาะวันที่ 15 ต้องประกบหัว-ท้ายเป็น `-newermt "2026-11-15" ! -newermt "2026-11-16"` · ใช้บ่อยในงาน DFIR / Incident Response)*
    - **`-perm 644`:** กรองตามสิทธิ์ไฟล์ (เช่น `644` = `rw-r--r--` หรือใช้ `-perm -4000` เพื่อหาไฟล์ SUID ในงาน PrivEsc)
  - *ข้อควรระวัง:* `find` ใช้ `-h` ไม่ได้ (`unknown predicate`) ต้องใช้ `find --help` หรือ `man find` และหากค้นหาตั้งแต่ `/` มักเจอ `Permission denied` ให้เติม `sudo` นำหน้า (หรือซ่อน Error ด้วย `2>/dev/null`)
- **`sudo systemctl` (Service Management):** คำสั่งมาตรฐานยุคใหม่สำหรับควบคุม Service/Daemon (`start`, `stop`, `restart`, `status`) ใช้แทนคำสั่ง `service` แบบดั้งเดิม *(เช่น `sudo systemctl start apache2` เพื่อเปิด Apache2 Web Server)*
- **Pipe (`|`) & `grep` Filtering (`ps aux | grep <keyword>`):**
  - **Pipe (`|`):** ส่ง Output ของคำสั่งฝั่งซ้าย (`ps aux` ที่แสดง Process ทั้งหมดในระบบ) ไปเป็น Input ให้คำสั่งฝั่งขวา
  - **`grep`:** ตัวกรอง (Filter) ที่ดึงเฉพาะบรรทัดที่มี Keyword ตรงกันออกมา — *ข้อสังเกต:* ใน `ps aux | grep apache2` จะเห็น Process ของ Apache (`root` / `www-data`) พร้อมบรรทัดของคำสั่ง `grep apache2` ที่กำลังรันค้นหาอยู่ติดมาด้วยเสมอ *(หากต้องการซ่อนบรรทัด `grep` เอง ใช้ `grep [a]pache2`)*

### 🧠 Feynman Takeaway & Reflection
#### 💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)
1. **Everything Flows From `/` & Everything Has an Owner:** ระบบ Linux ไม่มีไดรฟ์แยกแบบ Windows แต่แตกแขนงออกจากจุดเดียวคือ `/` (Root) และทุกไฟล์/Process อยู่ภายใต้กรอบสิทธิ์ `Owner | Group | Others` (`rwx`) โดยมี `root` (UID 0) เป็นผู้มีอำนาจสูงสุด — การเข้าใจโครงสร้าง FHS (`/etc`, `/var`, `/tmp`, `/proc`, `/usr/bin`) และการแยก **Absolute Path (`/etc`) vs Relative Path (`etc`)** คือเข็มทิศหลักในการสำรวจเครื่องเป้าหมาย
2. **Layered Discovery (`which` → `whereis` → `locate` → `find`):** เครื่องมือค้นหาไม่ได้แทนที่กันแต่เสริมกันคนละระดับ — `which` ตรวจ Binary ที่ Shell เรียกใช้จริงใน `$PATH`, `whereis` หาตำแหน่ง Binary/Man Page มาตรฐาน, `locate` กวาดหาทั้งระบบผ่าน Index, และ `find` ค้นหาสดบน Filesystem พร้อมกรองเงื่อนไขเชิงลึก (`-type`, `-name`, `-size`, `-mtime`/`-newermt`, `-perm`) สำหรับงาน Recon และ DFIR
3. **Composable Pipeline (`|` + `grep`) & Privilege Hygiene (`sudo`):** จุดแข็งของ Linux คือการเชื่อมคำสั่งเล็ก ๆ ผ่าน Pipe (`ps aux | grep`) เพื่อสกัดข้อมูลที่ต้องการออกจาก Noise จำนวนมาก ควบคู่กับการใช้ `sudo` เพื่อยืมสิทธิ์ `root` เฉพาะคำสั่งที่จำเป็นแทนการล็อกอินเป็น `root` ตลอดเวลา

#### ⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)
1. **Case Sensitivity & Missing `$PATH`:** Linux แยกพิมพ์เล็ก-พิมพ์ใหญ่เด็ดขาด (`Desktop` ≠ `desktop`) และเมื่อติดตั้ง Tool ใหม่แล้วขึ้น `command not found` มักไม่ใช่เพราะไม่มีไฟล์ แต่เป็นเพราะ Directory ของ Binary นั้นยังไม่อยู่ใน `$PATH` (ตรวจด้วย `echo $PATH` / `whereis` หรือเพิ่มถาวรด้วย `export PATH="$PATH:<dir>"`)
2. **Switch & Help Inconsistency:** `-` (ตัวอักษรเดียว) กับ `--` (คำเต็ม) เป็นเพียงธรรมเนียมปฏิบัติ ~80% เท่านั้น ไม่ใช่กฎตายตัว — เช่น `nmap -h` ใช้ได้แต่ `aircrack-ng` ต้องใช้ `--help` หรือพิมพ์ชื่อเพียว ๆ ส่วน `find -h` จะ Error ต้องใช้ `find --help` หรือ `man find`
3. **`-newermt` Date-Range Trap:** `-newermt "YYYY-MM-DD"` เพียงตัวเดียวหมายถึง *ตั้งแต่วันนั้นเป็นต้นไปจนถึงปัจจุบัน* — หากต้องการค้นหาไฟล์ภายในช่วงวันหรือ **วันเดียวตรงๆ** ต้องประกบหัว-ท้ายด้วย `! -newermt` เสมอ (เช่น `-newermt "2026-11-15" ! -newermt "2026-11-16"`)

---

## Module 02: Inodes & Filesystem Structure
- **Status:** ✅ Completed
- **Core Concept:** Inodes คือ Data structure ที่เก็บ Metadata ของไฟล์ (Permissions, Owner, Size, Pointer to data blocks) แต่ไม่เก็บชื่อไฟล์!

### 📝 Key Notes & Mindset
- **Dual-Perspective Mindset (ฝึกทั้งรุกและรับ — Offense + Defense):** นักปฏิบัติสาย Security ที่แข็งแกร่งต้องเข้าใจทั้งฝั่งโจมตี (Red Team) และฝั่งป้องกัน (Blue Team / เช่น การวาง IDS อย่าง Snort และการแกะ Log/Config) เพราะทั้งสองฝั่งคือกระจกสะท้อนกันและกัน — **รู้วิธีป้องกัน ➔ เห็นจุดบอดและวิธีหลบเลี่ยง; รู้วิธีโจมตี ➔ วางแนวรับและจุดดักจับได้ตรงจุด**, ทำให้มองเกมครบทุกมิติและพัฒนาฝีมือได้ก้าวกระโดด
- **Curse of Knowledge & Simplicity (*Less is More*):** ผู้เชี่ยวชาญมักเผลอลืมไปว่าผู้เริ่มต้นยังไม่รู้พื้นฐานอะไรบ้าง และมักทำให้สิ่งต่างๆ ซับซ้อนเกินจำเป็น — ทั้งการออกแบบเครื่องมือและการจดบันทึก/อธิบายจึงควรยึดหลัก **"เรียบง่ายที่สุดเท่าที่ทำได้ แต่ทรงพลัง"** ให้เข้าใจแก่นได้ทันทีโดยไม่ซับซ้อนเกินเหตุ
- **`/etc/apt/sources.list` (สมุดรายชื่อคลังแพ็กเกจ):** เปรียบเสมือนรายชื่อ App Store ที่ระบบใช้โหลดโปรแกรม (บรรทัดที่มี `#` นำหน้าคือปิดใช้งาน/Comment) — โดยค่ามาตรฐานของ Kali Linux ยุคใหม่จะมีเพียงบรรทัดเดียวคือ `deb https://http.kali.org/kali kali-rolling main contrib non-free non-free-firmware`
- **การแก้ปัญหาติดตั้ง `snort` / หาแพ็กเกจไม่เจอ & คำเตือน FrankenDebian:** บางเครื่องมือ (เช่น `snort`) หรือ Dependency อาจถูกถอดออกจาก `kali-rolling` ชั่วคราว ทำให้ `apt install` ฟ้องหาไม่เจอ วิธีแก้ชั่วคราวคือเพิ่ม Repo ข้ามค่าย (เช่น Debian `stable` หรือ Parrot) ลงใน `/etc/apt/sources.list` แล้วรัน `apt update` **⚠️ คำเตือนสำคัญ:** ห้ามเปิด Repo ข้ามค่ายทิ้งไว้ถาวรเด็ดขาด (*FrankenDebian*) เพราะหากเผลอรัน `apt upgrade` / `full-upgrade` จะทำให้ Library ของระบบตีกันจน OS พังได้ — เมื่อติดตั้งโปรแกรมเสร็จต้องใส่ `#` ปิด Repo เสริมทันที (หรือเลือก Compile จาก Source Code แทน)
- **การอ่านไฟล์ Config ยาว vs สั้น (`cat` vs `head` vs `tail` vs `nl` vs `more` vs `less`):** `cat` จะเทเนื้อหาทั้งหมดในไฟล์ออกมาทีเดียว (เหมาะกับไฟล์สั้นๆ อย่าง `sources.list`), `head` ดึงเฉพาะ **10 บรรทัดแรก** และ `tail` ดึงเฉพาะ **10 บรรทัดสุดท้าย** (ระบุจำนวนเองได้ด้วย `-<n>` เช่น `head -20` / `tail -20` รวมถึง `tail -f` สำหรับเฝ้าดู Log แบบ Real-time), **`nl` (Number Lines)** ใช้พิมพ์ไฟล์พร้อม**เลขบรรทัดกำกับ** (Default นับเฉพาะบรรทัดที่มีข้อความ ไม่นับบรรทัดว่าง ต่างจาก `cat -n`), **`more`** ใช้เปิดอ่านไฟล์ยาวๆ ทีละหน้าจอ (`Enter` = ลง 1 บรรทัด, `Spacebar` = ลง 1 หน้า, `q` = ออก) ส่วน **`less`** (*"less is more"* — มุขคลาสสิกในโลก UNIX ที่ตั้งชื่อล้อ `more` ตรงข้ามตรงตัว: ชื่อ "น้อย" แต่ความสามารถ "มาก" กว่า และกิน RAM น้อยกว่า Editor) คือ Pager ยุคใหม่ที่เลื่อนขึ้น-ลงอิสระ (`↑`/`↓`, `Spacebar`/`b`), ไม่โหลดทั้งไฟล์เข้า RAM (เปิด Log ขนาด GB ได้ลื่น) และค้นหาคำได้ด้วย **`/<คำที่หา>`** (`n` = ถัดไป, `N` = ย้อนกลับ, `q` = ออก)
- **การค้นหาและแทนที่ข้อความอัตโนมัติ (`sed` — Stream Editor):** เปรียบเสมือนฟังก์ชัน *Find & Replace* แต่ทำงานบน Terminal โดยไม่ต้องเปิดไฟล์ (โครงสร้างหลัก `sed 's/คำเดิม/คำใหม่/g' <file>`) — `s` ย่อมาจาก **Substitute** (แทนที่), `g` (**Global**) คือแก้ทุกจุดในบรรทัด (ถ้าไม่ใส่ `g` จะแก้แค่คำแรกของบรรทัด) และ **`-i` (In-place)** คือบันทึกทับไฟล์จริง *(**ทิป:** รันแบบไม่ใส่ `-i` ก่อนเสมอเพื่อดูตัวอย่างผลลัพธ์บนหน้าจอ และควรใส่ `'...'` ครอบ Pattern เสมอ — แม้คำสั้นๆ ที่ไม่มีช่องว่างจะรันแบบไม่ใส่ quotes ได้ แต่ `'...'` จะป้องกันไม่ให้ Shell/Zsh ตีความช่องว่างหรืออักขระพิเศษอย่าง `*`, `?`, `$` ผิดพลาด)*
- **ความสำคัญของช่องว่าง (Whitespace: Shell vs Python):** ใน Shell (Bash/Zsh) ช่องว่างเป็นแค่ตัวคั่นคำ (`cat  file` กับ `cat file` ทำงานเหมือนกันเป๊ะ) ต่างจาก **Python** ที่ใช้ระยะย่อหน้า (Indentation) กำหนดบล็อกโค้ด ถ้าเว้นวรรคผิดจะ Error ทันที *(ข้อยกเว้นใน Shell: ชื่อไฟล์ที่มีช่องว่างต้องครอบด้วย `"..."` และตอนตั้งตัวแปร `VAR="val"` ห้ามมีช่องว่างรอบ `=`)*
- **Shell, Bash vs Zsh (`zsh`) และ `kali-tweaks`:** **Shell** คือล่ามที่รับคำสั่งจากเราไปคุยกับ Kernel — **Bash** (`~/.bashrc`) คือมาตรฐานสากลของ Linux และงานเขียน Script ทุก Server, ส่วน **Zsh** (`~/.zshrc`) คือ Shell เริ่มต้นของ Kali ยุคใหม่ (ตั้งแต่ 2020.4) ที่เพิ่มความสะดวกหน้าจอ (Syntax Highlighting สีเขียว/แดง, Auto-suggestions เดาคำสั่งจากประวัติ, Tab completion แบบเลือกเมนูได้) หากต้องการสลับกลับเป็น Bash ให้ใช้เมนู **`kali-tweaks`** (Shell & Prompt) หรือ `chsh -s /bin/bash`

### 💻 Essential Commands
```bash
# ตรวจสอบและสลับ Shell (Bash vs Zsh)
echo $SHELL                        # ตรวจสอบ Shell หลักที่ใช้งานอยู่ (/bin/bash หรือ /bin/zsh)
kali-tweaks                        # เปิดเมนูตั้งค่าระบบ Kali (เลือก Shell & Prompt เพื่อสลับ Bash/Zsh)
chsh -s /bin/bash                  # เปลี่ยน Default Shell เป็น Bash ด้วยคำสั่งมาตรฐาน Linux

# อ่านไฟล์ทั้งหมด vs ส่วนหัว vs ส่วนท้าย vs ใส่เลขบรรทัด (File Inspection)
cat /etc/apt/sources.list          # แสดงเนื้อหาทั้งหมดของไฟล์ (เหมาะกับไฟล์สั้น)
head /etc/snort/snort.conf         # แสดงเฉพาะ 10 บรรทัดแรกของไฟล์ (Default)
head -20 /etc/snort/snort.conf     # แสดง 20 บรรทัดแรก (เปลี่ยนตัวเลขหลัง - ได้ตามต้องการ)
tail /etc/snort/snort.conf         # แสดงเฉพาะ 10 บรรทัดสุดท้ายของไฟล์ (Default)
tail -20 /var/log/syslog           # แสดง 20 บรรทัดสุดท้าย (เหมาะสำหรับไล่ดู Log ล่าสุด)
tail -f /var/log/auth.log          # เฝ้าดู Log ที่ถูกเขียนเพิ่มเข้ามาแบบ Real-time (Follow)
nl /etc/snort/snort.conf | head -20 # แสดงไฟล์พร้อมเลขบรรทัดกำกับ (Default ข้ามบรรทัดว่าง)
more /etc/snort/snort.conf         # เปิดอ่านไฟล์ยาวทีละหน้าจอ (Enter=ลง 1 บรรทัด, Spacebar=ลง 1 หน้า, q=ออก)
less /etc/snort/snort.conf         # อ่านไฟล์ยาวแบบเลื่อนขึ้น-ลงอิสระ + ค้นหาคำด้วย /คำที่หา (n=ถัดไป, q=ออก)

# ค้นหา/แทนที่ และกรองบรรทัดด้วย sed (Stream Editor)
sed 's/mysql/MySQL/g' config.txt              # แสดงผลตัวอย่างบนหน้าจอเฉยๆ (Dry-run ไฟล์จริงไม่เปลี่ยน)
sed -i 's/mysql/MySQL/g' config.txt           # แทนที่ทุกจุด (/g) และเขียนทับไฟล์เดิมโดยตรง (-i)
sed -i.bak 's/mysql/MySQL/g' config.txt       # สำรองต้นฉบับเป็น config.txt.bak แล้วแก้ทับไฟล์เดิม
sed 's/mysql/MySQL/g' config.txt > config.txt.bak # เก็บต้นฉบับไว้เดิม แล้วเขียนผลที่แก้ลงไฟล์ใหม่ (.bak)
sed -n '1,10p' /etc/snort/snort.conf          # ปิด auto-print (-n) แล้วพิมพ์เฉพาะบรรทัด 1–10 (p)
sed '/^#/d' /etc/apt/sources.list             # ลบบรรทัด Comment ที่ขึ้นต้นด้วย # (^#) ออกจากผลลัพธ์ (d)

# แก้ไขคลังแพ็กเกจและติดตั้ง snort (เปิด Repo เสริมชั่วคราวแล้วรีบปิด!)
sudo apt edit-sources              # เปิดแก้ /etc/apt/sources.list อย่างปลอดภัย
sudo apt update && sudo apt install -y snort   # ดึงรายชื่อแพ็กเกจใหม่แล้วติดตั้ง snort
# -> หลังติดตั้งเสร็จ ให้กลับไปใส่ # ปิด Repo เสริม แล้วรัน sudo apt update อีกรอบ

# ดู Inode Number ของแต่ละไฟล์
ls -li

# ดู Inode usage ของฮาร์ดดิสก์ (กรณีไฟล์เต็มแม้ขนาดดิสก์ยังเหลือ)
df -i

# เปรียบเทียบ Hard link vs Symbolic Link
echo "Secret Data" > original.txt
ln original.txt hardlink.txt        # ชี้ Inode เดียวกัน ลบไฟล์เดิม ข้อมูลยังอยู่
ln -s original.txt symlink.txt      # ชี้ที่ชื่อไฟล์ ลบไฟล์เดิม ลิงก์พัง (Dangling link)

# ค้นหาไฟล์ตามหมายเลข Inode
find / -inum 131072 2>/dev/null
```

- **กลไก `sed` ฉบับเจาะลึก (`Dry-run` vs `-i` vs `-i.bak` vs `>` และการกรองบรรทัด):**
  - **Dry-run (ดูผลเฉยๆ):** การรัน `sed 's/mysql/MySQL/g' config.txt` โดยไม่ใส่ `-i` และไม่ใส่ `>` เป็นเพียงการแสดงตัวอย่างผลลัพธ์บนหน้าจอ — ไฟล์ `config.txt` จริงไม่ถูกแก้ไข
  - **เปรียบเทียบวิธีบันทึกผลลัพธ์:**
    - `sed -i 's/.../.../g' config.txt` ➔ แก้ทับลงใน `config.txt` โดยตรง (เหลือ 1 ไฟล์)
    - `sed -i.bak 's/.../.../g' config.txt` ➔ **สำรองต้นฉบับเป็น `config.txt.bak`** แล้วแก้ `config.txt` ให้เป็นของใหม่
    - `sed 's/.../.../g' config.txt > config.txt.bak` ➔ **เก็บ `config.txt` ต้นฉบับไว้เหมือนเดิม** แล้วนำผลที่แก้แล้วไปสร้างไฟล์ใหม่ชื่อ `config.txt.bak` *(สลับฝั่งกันกับ `-i.bak`)*
  - **⚠️ กับดักอันตราย (`> samefile`):** ห้าม Redirect ทับชื่อไฟล์เดิมเด็ดขาด (`sed '...' config.txt > config.txt`) เพราะ Shell จะสั่ง `>` ล้างไฟล์ `config.txt` ให้ว่าง (0 bytes) **ก่อน** ที่ `sed` จะทันได้อ่าน ทำให้ข้อมูลหายเกลี้ยงทั้งไฟล์
  - **แกะรหัสการเลือกและกรองบรรทัด:**
    - `sed -n '1,10p'`: ปกติ `sed` จะพ่นทุกบรรทัดออกจอเสมอ — **`-n`** คือปิดการพิมพ์ปกติ, **`1,10`** คือช่วงเลขบรรทัด (ใช้ส่องช่วงกลางไฟล์อย่าง `'50,80p'` ที่ `head`/`tail` ทำไม่ได้), **`p`** = Print (ถ้าไม่ใส่ `-n` บรรทัดที่เลือกจะถูกพิมพ์เบิ้ล 2 รอบ)
    - `sed '/^#/d'`: **`/.../`** คือกรอบค้นหา Regex, **`^#`** คือขึ้นต้นบรรทัดด้วย `#`, **`d`** = Delete — ใช้กรอง Comment ออกจากไฟล์ Config ยาวๆ (`snort.conf`, `sshd_config`) ให้เหลือเฉพาะค่าที่เปิดใช้งานจริง

- **เจาะลึก Shell: Bash (`bash`) vs Z Shell (`zsh`) — ต่างกันยังไง & เลือกใช้อย่างไรให้คุ้ม:**
  - **นิยามแบบเห็นภาพ:** **Shell** คือโปรแกรม "ล่ามแปลภาษา" ที่รับคำสั่งตัวอักษรจากผู้ใช้ไปสั่งงาน **Kernel** (ตัวจัดการฮาร์ดแวร์/OS) ซึ่งคำสั่งพื้นฐานของ Linux (`cat`, `head`, `tail`, `ls`, Pipe `|`, Redirect `>`) ทำงานเหมือนกันเกือบ 100% ทั้งใน Bash และ Zsh
  
  | หัวข้อเปรียบเทียบ | **Bash** (Bourne-Again Shell) | **Zsh** (Z Shell) |
  |---|---|---|
  | **บทบาทมาตรฐาน** | มาตรฐานสากลของ Linux เกือบทุก Distro (Ubuntu, Debian, RHEL, Server ทั่วไป) | ค่าเริ่มต้นใหม่ของ **Kali Linux (ตั้งแต่ 2020.4+)** และ macOS |
  | **ความสะดวกหน้าจอ (Interactive UX)** | เรียบง่าย เบา ไม่มีสีสันหรือตัวช่วยเดาคำสั่ง | **Syntax Highlighting** (คำสั่งถูกขึ้นสีเขียว ผิดขึ้นสีแดง), **Auto-suggestions** (เดาคำสั่งจากประวัติ กด `→` เติมได้เลย), Smart `Tab` Completion |
  | **งานเขียน Script & Payload** | มาตรฐานหลัก (`#!/bin/bash`) — รันได้บนเครื่องเป้าหมายเกือบทุกเครื่อง | ใช้เขียน Script ได้คล้าย Bash แต่ Server ทั่วไปมักไม่ได้ติดตั้ง `zsh` ไว้ |
  | **ไฟล์ตั้งค่าส่วนตัว** | `~/.bashrc` | `~/.zshrc` |
  - **วิธีสลับใช้งานแบบยืดหยุ่น:**
    - **เปลี่ยนถาวรบน Kali:** รัน `kali-tweaks` ➔ **Shell & Prompt** ➔ เลือก `bash` หรือ `zsh` (หรือใช้ `chsh -s /bin/bash`)
    - **สลับชั่วคราวเฉพาะหน้างาน:** หากใช้ Zsh อยู่แล้วอยากเทสต์คำสั่ง/Lab ให้เหมือน Ubuntu/Server ที่ใช้ Bash 100% แค่พิมพ์ `bash` เพื่อเข้า Subshell ชั่วคราว (พอเสร็จพิมพ์ `exit` กลับมา Zsh)
    - **เขียน Script ไม่ต้องสน Terminal หลัก:** ต่อให้เปิด Terminal เป็น Zsh แต่ถ้าบรรทัดแรกของไฟล์ `.sh` ระบุ `#!/bin/bash` (Shebang) ระบบก็จะเรียก Bash มารันสคริปต์นั้นให้อัตโนมัติ
  - **⚠️ ข้อควรระวังของ Zsh สาย OffSec (`no matches found`):** เมื่อวาง URL หรือ Payload ที่มี `?`, `*`, `[ ]` (เช่น `curl http://target/page?id=1`) ตัว Zsh จะพยายามตีความเป็น Wildcard หาไฟล์แล้วฟ้อง `zsh: no matches found` — **วิธีแก้คือใส่ Single Quotes `'...'` ครอบ URL เสมอ** (เช่น `curl 'http://target/page?id=1'`) ซึ่งช่วยกัน Shell ตีความ `&` หรือ `;` ผิดพลาดใน Bash ด้วยเช่นกัน

- **ตัวอย่าง Config ภายในไฟล์ `/etc/apt/sources.list` (สำหรับแก้ปัญหาหาแพ็กเกจไม่เจอ):**
  ```text
  # ค่ามาตรฐาน Kali Linux ยุคใหม่ (ให้เปิดบรรทัดนี้ไว้เป็นหลักเสมอ):
  deb https://http.kali.org/kali kali-rolling main contrib non-free non-free-firmware
  # deb-src http://http.kali.org/kali kali-rolling main contrib non-free

  # [ชั่วคราว] คลัง Debian Stable (เปิดใช้เฉพาะตอนหาแพ็กเกจอย่าง snort ใน Kali ไม่เจอ — ลงเสร็จให้ใส่ # ปิด!)
  deb http://ftp.debian.org/debian stable main contrib non-free

  # [ทางเลือกเสริม - ปิดไว้ด้วย #] คลัง Parrot OS (เปิดทีละชุดเฉพาะกิจถ้าต้องการแพ็กเกจจากฝั่ง Parrot)
  # deb https://deb.parrot.sh/parrot/ parrot main contrib non-free
  # deb-src https://deb.parrot.sh/parrot/ parrot main contrib non-free
  # deb https://deb.parrot.sh/parrot/ parrot-security main contrib non-free
  # deb-src https://deb.parrot.sh/parrot/ parrot-security main contrib non-free
  # deb https://deb.parrot.sh/parrot parrot-backports main contrib non-free
  # deb-src https://deb.parrot.sh/parrot parrot-backports main contrib non-free
  ```

### 🧠 Feynman Takeaway & Reflection
#### 💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)
1. **Inode คือ "บัตรประชาชน" ไม่ใช่ชื่อไฟล์:** ชื่อไฟล์เป็นเพียงป้ายปักชี้ไปยัง Inode Number — ดังนั้น Hard Link (`ln`) คือการมีชื่อหลายชื่อชี้บัตรใบเดียวกัน (ลบชื่อเดิมข้อมูลยังอยู่) ส่วน Symbolic Link (`ln -s`) คือป้ายบอกทางที่ชี้ไปที่ชื่อไฟล์ (ถ้าต้นทางหาย ลิงก์พังทันที)
2. **File Inspection & Stream Editing (*Less is More*):** เลือกเครื่องมือให้ตรงขนาดงาน — สั้นใช้ `cat`, หัว/ท้ายใช้ `head`/`tail`, ระบุตำแหน่งใช้ `nl`, อ่านไฟล์ยาวไม่กิน RAM ใช้ `less` (`/` ค้นหา), และแก้/กรองไฟล์อัตโนมัติระดับบรรทัดด้วย `sed`
3. **Dual-Perspective & Tool Agnosticism:** เข้าใจทั้งฝั่งรุก (Red) และฝั่งรับ (Blue เช่น Snort IDS) เพื่อเห็นจุดบอดครบทุกด้าน และแยกให้ขาดว่า Zsh คือความคล่องตัวหน้าเครื่อง ส่วน Bash (`#!/bin/bash`) คือภาษามาตรฐานสำหรับ Script และเครื่องเป้าหมาย

#### ⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)
1. **กับดัก `> samefile` ทำข้อมูลหายเกลี้ยง:** ห้ามรัน `sed '...' config.txt > config.txt` เด็ดขาด เพราะ Shell จะล้างไฟล์เป็น 0 bytes ก่อน `sed` อ่าน — ต้องใช้ `-i` (หรือ `-i.bak` เพื่อสำรอง) เสมอ และควร Dry-run แบบไม่ใส่ `-i` เช็กผลลัพธ์ก่อนทุกครั้ง
2. **FrankenDebian จากการเปิด Repo ข้ามค่ายทิ้งไว้:** หากเพิ่ม Debian/Parrot Repo เพื่อลงแพ็กเกจที่ขาด (เช่น `snort`) ต้องใส่ `#` ปิดแล้ว `sudo apt update` ทันทีหลังลงเสร็จ ห้ามปล่อยทิ้งไว้แล้ว `apt upgrade`
3. **Zsh Wildcard & Shell Whitespace:** ใน Zsh เวลาวาง URL ที่มี `?` หรือ `*` ต้องใส่ `'...'` ครอบเสมอเพื่อกัน `zsh: no matches found` และแม้ Shell จะยุบช่องว่างระหว่างคำ (`cat  file`) แต่ห้ามเว้นวรรคในชื่อไฟล์ (ต้องครอบ `"..."`) หรือรอบ `=` ตอนตั้งตัวแปร

---

## Module 03: Network Interfaces & Configuration
- **Status:** ✅ Completed
- **Core Concept:** การสำรวจและตั้งค่า Network Interface, IPv4, Subnet Mask และ Routing บน Linux ผ่านทั้งคำสั่งคลาสสิก (`ifconfig`) และคำสั่งยุคใหม่ (`ip`, `ss`)

### 📝 Key Notes & Mindset
- **`ifconfig` vs `ip`:** `ifconfig` (จากชุด `net-tools`) เป็นคำสั่งคลาสสิกที่ยังพบบ่อยในตำรา/แล็บเก่า ส่วน Linux ยุคใหม่ใช้ `ip addr` (`iproute2`) ซึ่งเร็วกว่าและรองรับฟีเจอร์ครบกว่า
- **💡 หลักสำคัญ — IP ถูกกำหนดให้ "Interface" ไม่ใช่ "ตัวเครื่อง":** เครื่อง 1 เครื่องมีได้หลาย IP พร้อมกันตามจำนวน Interface (เช่น `lo`, `eth0`, `wlan0`, `tun0`) — *มุมมอง OffSec:* (1) เวลาตั้ง Reverse Shell ต้องใส่ IP ของ **ขาที่คุยกับเป้าหมายถึง** (เช่น `tun0` ในแล็บ VPN ไม่ใช่ `eth0`), และ (2) เครื่องที่มีหลายขาข้าม 2 วง (Dual-Homed Host) คือจุดสำคัญสำหรับทำ **Pivoting** เข้าวงใน
- **Network Interfaces หลักที่ต้องรู้จัก:**
  - **`eth0` (Ethernet 0):** การ์ดแลนแบบมีสายใบแรก (หรือชื่อใหม่เช่น `enp0s3`, `ens33`) ใช้เชื่อมต่อ Network หลัก/ออกอินเทอร์เน็ต
  - **`lo` (Loopback):** Interface เสมือนที่ชี้กลับเข้า **เครื่องตัวเอง (`127.0.0.1` / `localhost`)** ใช้คุยกับ Service ภายในเครื่องโดยไม่ออกสู่สายแลน — *มุมมอง OffSec:* Service ที่ผูกกับ `127.0.0.1` จะกันคนนอกเข้าตรงๆ แต่เป็นเป้าหลักหลังได้ Shell เพื่อทำ Port Forwarding / Pivoting
  - **`wlan0` (Wireless LAN):** การ์ด Wi-Fi (พบบ่อยในงาน Wireless Auditing เช่น สลับเป็น `wlan0mon` ด้วย `airmon-ng` / `airodump-ng`)
    - **⚠️ ทำไมต่อ Wi-Fi อยู่ แต่ใน VM พิมพ์ `iwconfig` แล้วไม่มี `wlan0` (`no wireless extensions`)?** เพราะ Hypervisor (VMware/VirtualBox) จะแปลงเน็ตจาก Wi-Fi ของเครื่องหลักให้กลายเป็น **สายแลนเสมือน (`eth0`)** ผ่าน NAT/Bridged แทน — ดังนั้นใน VM ถ้าไม่มี USB Wi-Fi แยก ก็จะเห็นแค่ `eth0` (ต่างจากเครื่องจริง/Bare Metal ที่เห็น `wlan0` โดยตรง)
    - **`eth0` vs `wlan0` ในงานแฮ็กไร้สาย:** `eth0` เป็นขา **สายแลน (Wired)** ไม่มีคลื่นวิทยุ (`no wireless extensions`) จึงใช้ทำ Wireless Hacking ไม่ได้ — หากจะฝึกแฮ็ก Wi-Fi (`Monitor Mode` + `Packet Injection`) ใน VM ต้องเสียบ **USB Wi-Fi Adapter ภายนอก** แล้วทำ **USB Passthrough** เข้า VM ให้ขึ้น **`wlan0`** ก่อน แล้วจึงระบุ `wlan0` ในคำสั่ง (หรือบูต Kali แบบ Live USB / Bare Metal)
  - **`tun0` (Tunnel):** Interface เสมือนจาก **VPN** (เช่น OpenVPN ตอนต่อแล็บ Pentest — เวลาตั้ง Listener / Reverse Shell ต้องใช้ IP ของ `tun0` ไม่ใช่ `eth0`)
- **องค์ประกอบสำคัญใน Output (`ifconfig` / `ip addr`):**
  - **`inet` (IPv4):** ที่อยู่ IP 32-bit แบบ 4 ชุด (เช่น `192.168.1.50`) — *ใช้ระบุตัวตนเครื่องใน Layer 3*
  - **`netmask`:** Subnet Mask (เช่น `255.255.255.0` หรือ `/24`) — *ตัวแบ่งขอบเขตว่าส่วนไหนคือ Network ID และ Host ID*
  - **`broadcast`:** ที่อยู่สำหรับส่ง Packet กระจายให้ทุกเครื่องใน Subnet เดียวกัน
  - **`ether` / `HWaddr` (MAC Address):** ที่อยู่ระดับ Hardware / Layer 2 (48-bit เลขฐานสิบหก 6 คู่ เช่น `00:0c:29:xx:xx:xx` — 3 คู่แรกบอกยี่ห้อผู้ผลิต/OUI, 3 คู่หลังคือรหัสการ์ด; *หมายเหตุ:* ใน `ifconfig` รุ่นเก่าจะขึ้นว่า **`HWaddr` (Hardware Address)** ส่วนรุ่นใหม่ขึ้น **`ether`** และ `ip link` ขึ้น **`link/ether`**) ใช้ระบุตัวตนใน **วง LAN เดียวกัน** (ต่างจาก **IP Address** ที่เป็น Logical Address เปลี่ยนตามวงเน็ต/DHCP)
    - **MAC Filtering (Wi-Fi Access Control) & วิธี Bypass (Deauth + MAC Spoofing):** การตั้ง Whitelist บน Wi-Fi AP ให้เฉพาะ MAC ที่อนุญาตเชื่อมต่อได้ — *ขั้นตอนเจาะ (3 สเต็ป):* (1) ดักฟังในอากาศด้วย `airodump-ng` เพื่อหา **MAC Address** ของเครื่องที่ต่ออยู่ (ส่งแบบ Plaintext), (2) ยิง **Deauth Attack (`aireplay-ng`)** เตะ/ปิดการเชื่อมต่อของเครื่องเหยื่อชั่วคราวไม่ให้ MAC ชนกัน, และ (3) ใช้ **MAC Spoofing** (`ifconfig wlan0 hw ether <MAC_เหยื่อ>` หรือ `macchanger -m <MAC_เหยื่อ>`) สวมรอยเข้า Wi-Fi ทันที (ต้องปิดขา `down` ก่อนเปลี่ยน แล้วค่อย `up`)
  - **`inet6` (IPv6):** ที่อยู่ IP ยุคใหม่ขนาด 128-bit (สร้างมาแก้ปัญหา IPv4 32-bit เต็ม)
- **เจาะลึกโครงสร้าง IPv4 (4 ชุด / 4 Octets):**
  - **32-bit แบ่งเป็น 4 ชุด:** ชุดละ **8 bits (1 Octet)** คั่นด้วยจุด เช่น `192.168.1.50`
  - **ช่วงค่าต่อ 1 ชุด = `0 – 255`:** มาจากเลขฐานสอง 8 หลัก ($2^8 = 256$ ค่า: `00000000` = `0` ถึง `11111111` = `255`) จึงไม่มีวันเห็น IP อย่าง `192.168.300.1`
  - **Network ID vs Host ID:** ชุดเลขจะแบ่งเป็น **ชื่อวงเครือข่าย (Network)** + **หมายเลขเครื่อง (Host)** โดยมี **Subnet Mask** เป็นตัวตัดแบ่ง (เช่น `255.255.255.0` หรือ `/24` หมายถึง 3 ชุดแรก = ชื่อวง, ชุดที่ 4 = หมายเลขเครื่อง `1–254`)
  - **IP พิเศษที่เจอทุกวันในสาย OffSec:**
    - `127.0.0.1` = Loopback (`lo` — เครื่องตัวเอง)
    - `10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16` = **Private IP** (วงภายในบ้าน/องค์กร/VM/VPN — ต้องผ่าน NAT เพื่อออกเน็ต)
    - `0.0.0.0` = ทุก Interface บนเครื่อง (Wildcard — เช่น `ss -tulpn` เห็น `0.0.0.0:80` แปลว่ารับทราฟฟิกจากทุกขาทั้ง `eth0`, `lo`, `tun0`; ต่างจาก `127.0.0.1:80` ที่รับเฉพาะในเครื่องตัวเองเท่านั้น)
- **เจาะลึกโครงสร้าง IPv6 (8 กลุ่ม / 8 Hextets):**
  - **128-bit แบ่งเป็น 8 กลุ่ม:** กลุ่มละ **16 bits (1 Hextet)** คั่นด้วย `:` เช่น `2001:0db8:85a3:0000:0000:8a2e:0370:7334`
  - **เลขฐานสิบหก (Hex) 4 ตัวต่อ 1 กลุ่ม:** ใช้ `0–9` และ `a–f` (ตัวละ 4 bits × 4 ตัว = 16 bits; ช่วงค่าต่อกลุ่ม `0000 – ffff`)
  - **กฎย่อให้สั้น (2 ข้อ):** (1) ตัด `0` นำหน้าในแต่ละกลุ่มได้ (`0db8` → `db8`, `0000` → `0`) และ (2) ยุบกลุ่ม `0` ที่ติดกันเป็น `::` ได้ **1 ครั้งต่อ 1 IP** (เช่น `2001:db8:85a3::8a2e:370:7334`)
  - **Network Prefix vs Interface ID (มาตรฐาน `/64`):** ครึ่งหน้า **64 bits (4 กลุ่มแรก)** = ชื่อวงเครือข่าย (Network Prefix), ครึ่งหลัง **64 bits (4 กลุ่มหลัง)** = หมายเลขเครื่อง (Interface ID)
  - **IPv6 พิเศษ & มุมมอง OffSec:**
    - `::1` = Loopback (`lo` — เทียบเท่า `127.0.0.1`)
    - `fe80::/10` = **Link-Local** (IP อัตโนมัติสำหรับคุยเฉพาะในวง LAN เดียวกัน — เจอบน `eth0` แทบทุกเครื่อง)
    - `::` = ทุก Interface บนเครื่อง (Wildcard — เทียบเท่า `0.0.0.0`)
    - *Dual-Stack Blind Spot:* หลายระบบคุม Firewall แค่ IPv4 แต่เปิด IPv6 ทิ้งไว้ จึงใช้เทคนิคอย่าง MITM6 / DNSv6 Spoofing เจาะผ่านฝั่ง IPv6 ได้
- **DHCP (Dynamic Host Configuration Protocol):**
  - **หน้าที่:** แจก **IP Address, Subnet Mask, Default Gateway และ DNS** ให้เครื่องในวงแบบ **อัตโนมัติ** พร้อมกำหนดอายุการเช่า (**Lease Time**) — ทำงานบน **UDP Port 67 (Server) / 68 (Client)**
  - **ขั้นตอนการทำงาน (DORA):** **D**iscover (เครื่องลูก Broadcast หา Server) ➔ **O**ffer (Server เสนอ IP) ➔ **R**equest (ลูกขอยืนยันใช้ IP นั้น) ➔ **A**cknowledge (Server อนุมัติ + ให้ Lease Time)
  - *มุมมอง OffSec (Dual-Perspective):*
    - **Offense:** ทำ **Rogue DHCP Server (DHCP Spoofing)** แจก Gateway/DNS ปลอมเพื่อดึงทราฟฟิกเข้าเครื่องตัวเอง (MITM) หรือทำ **DHCP Starvation** ยิงขอ IP ด้วย MAC ปลอมจน IP ในวงหมด (DoS)
    - **Defense:** เปิด **DHCP Snooping** บน Switch เพื่ออนุญาตให้แจก IP ได้เฉพาะพอร์ตที่เชื่อถือได้ (Trusted Port) เท่านั้น
- **Static IP vs Dynamic IP:**
  - **Dynamic IP (รับจาก DHCP):** เปลี่ยนแปลงได้ตาม Lease Time — สะดวก ไม่ต้องตั้งเอง เหมาะกับ **เครื่อง Client / Laptop / VM ทั่วไป**
  - **Static IP (ตั้งค่าคงที่):** IP เดิมตลอดไม่เปลี่ยน (แอดมินต้องกำหนด IP, Netmask, Gateway, DNS เอง) — จำเป็นสำหรับ **Server, Router, DNS และเครื่องในแล็บ** ที่ต้องให้คนอื่นต่อเข้ามาหาที่ IP เดิมตลอด
  - **การตั้งค่าบน Linux:** ตั้งชั่วคราวด้วย `ip addr add` / `ifconfig` (รีบูตแล้วหาย) หรือตั้งถาวรผ่าน `/etc/network/interfaces` / `nmcli` (NetworkManager)
- **DNS (Domain Name System) & Host Resolution:**
  - **หน้าที่:** แปลชื่อโดเมน (`google.com`, `app.internal`) เป็น **IP Address** (ทำงานบน **Port 53** ทั้ง **UDP** และ **TCP**)
  - **UDP 53 vs TCP 53 ต่างกันยังไง?**
    - **UDP Port 53 (ปกติ):** ใช้ถาม-ตอบ DNS Query ทั่วไปที่ขนาดสั้น (< 512 bytes) เพราะเร็ว ไม่ต้องเสียเวลา Handshake
    - **TCP Port 53 (ข้อมูลใหญ่/Zone Transfer):** ใช้เมื่อ (1) ทำ **DNS Zone Transfer (`AXFR`)** ซิงก์รายชื่อทั้งโดเมน และ (2) คำตอบใหญ่เกิน 512 bytes (เช่น DNSSEC / TXT record ยาวๆ) — *มุมมอง OffSec:* ถ้าสแกนเจอ **TCP Port 53** เปิดอยู่ ให้ลอง `dig axfr` ทันที และระวังเทคนิค **DNS Tunneling** ที่ลักลอบส่งข้อมูล C2 ผ่าน Port 53 เพื่อทะลุ Firewall!
- **TCP/IP Model (4 ชั้น — แผนที่เชื่อมทุกคำสั่งใน Module 03):**

| ชั้น (Layer) | หน้าที่หลัก | สิ่งที่เจอใน Module 03 |
|---|---|---|
| **4. Application** | โปรแกรม/บริการปลายทาง | HTTP (80), HTTPS (443), SSH (22), DNS (53), DHCP (67/68) |
| **3. Transport** | กำหนด **Port (0–65,535)** & วิธีส่ง | **TCP** (3-Way Handshake), **UDP**, `ss -tulpn`, `nmap -sS/-sU -p` |
| **2. Internet** | กำหนด **IP Address** & เส้นทางข้ามวง | **IPv4 / IPv6**, **ICMP (`ping`)**, `ip route` |
| **1. Link / Network Access** | ส่งข้อมูลในวง LAN ผ่าน Hardware | `eth0`, `wlan0`, **MAC Address**, **ARP (`ip neigh`)** |

  - **💡 ทำไมต้องเข้าใจ TCP/IP?** พอแยก 4 ชั้นออก เราจะรู้ทันทีว่าต้องกำหนด Port (`-p`) และโปรโตคอล (`TCP` vs `UDP`) ยังไงใน Nmap, อ่าน Packet ใน Wireshark รู้เรื่อง, และไล่แก้ปัญหาหรือหาช่องโหว่ได้ตรงชั้น!
  - **โครงสร้าง IP Header & TCP Header (หัวใจของ Nmap & Wireshark):**
    - **IP Header:** เก็บ `Source Address` / `Destination Address` (IP), `Protocol = 6` (บอกว่าเป็น TCP; ถ้า `17`=UDP, `1`=ICMP), และ **`Time to Live (TTL)`** *(Nmap/Ping ใช้ค่า TTL ช่วยเดา OS เช่น Linux ~64, Windows ~128)*
    - **TCP Header:** เก็บ `Source Port` / `Destination Port`, `Sequence Number` / `Acknowledgment Number`, `Window` (ขนาด Buffer — ที่ `-sW` ใช้เช็ก), และ **6 ธงควบคุม (`URG · ACK · PSH · RST · SYN · FIN`)** ➔ เทคนิคสแกน Nmap ทั้งหมด (`-sS`, `-sA`, `-sM`, `-sX`) คือการสลับเปิด-ปิดธง 6 ตัวนี้ ก่อนจบเป็นสถานะ **`ESTABLISHED`**!
- **TCP vs UDP (Transport Layer — Layer 3 ใน TCP/IP / Layer 4 ใน OSI):**
  - **TCP (เน้นชัวร์ / ครบถ้วน):** แบบ **Connection-oriented** ต้องจับมือก่อนส่ง (**3-Way Handshake:** `SYN ➔ SYN-ACK ➔ ACK`) มีตัวเช็กและส่งซ้ำหาก Packet หาย (เช่น HTTP/S, SSH, FTP, DNS Zone Transfer) — *OffSec:*
    - **กลไก 3-Way Handshake:** (1) Client ส่ง `SYN` ("ขอคุยด้วย") ➔ (2) Server ตอบ `SYN-ACK` ("พร้อมแล้ว") ➔ (3) Client ส่ง `ACK` ("เริ่มส่งข้อมูล")
    - **`ping` (ICMP) vs `SYN` (TCP):** `ping` ใช้โปรโตคอล **ICMP** เช็กแค่ว่าเครื่องเปิดอยู่ไหม (ไม่เกี่ยวกับพอร์ต); แต่ตอน Nmap ทำ Host Discovery (`-sn`) มันจะส่งทั้ง **ICMP Ping + TCP `SYN` (พอร์ต 443) + TCP `ACK` (พอร์ต 80)** เผื่อเครื่องเป้าหมายบล็อก ICMP ไว้ — ส่วน `-sS` (SYN Scan) จะส่ง `SYN` แล้วพอได้ `SYN-ACK` ก็ส่ง `RST` ตัดบทไม่จบ Handshake!
  - **UDP (เน้นเร็ว / เบา):** แบบ **Connectionless (Fire & Forget)** ยิงส่งทันทีไม่มี Handshake และไม่เช็กว่าถึงปลายทางไหม (เช่น DNS Query 53, DHCP 67/68, SNMP 161, Streaming) — *OffSec:* สแกนช้า (`nmap -sU` จึงมักถูกมองข้ามทั้งที่มีช่องโหว่บ่อยอย่าง SNMP) และปลอม Source IP ทำ **UDP Amplification DDoS** ได้ง่าย
- **Nmap vs Shodan (Active vs Passive Recon):**
  - **Nmap ใช้ทำอะไร & ทำไมต้องใช้?** เป็นเครื่องมือ **Active Scanning** สำหรับทำแผนที่เครือข่าย (หา Live Hosts, Open Ports, Service/Version, OS) — *ทำไมต้องใช้:* เพราะก่อนโจมตีหรืออุดช่องโหว่ เราต้องเห็น **Attack Surface** จริง ณ เวลานั้นก่อน และใน **วง LAN ภายใน / แล็บ VPN** ไม่มี Search Engine ไหนสแกนให้ เราต้องใช้ Nmap ยิงสำรวจเอง
  - **Shodan (`shodan.io`) คืออะไร?** Search Engine สำหรับอุปกรณ์ที่ต่ออินเทอร์เน็ตทั่วโลก (Server, Router, Webcam, IoT) โดย Shodan **สแกนเก็บ Banner ไว้ล่วงหน้าแล้ว** ➔ เราค้นหาได้ทันทีแบบ **Passive (ไม่ทิ้ง Log/Packet บนเครื่องเป้าหมาย)** แต่ข้อมูลอาจไม่ Real-time 100% และ **มองไม่เห็นเครื่องหลัง Firewall/Internal LAN** (ต้องใช้ Nmap สแกนต่อ)
- **การย้าย Service ไป Non-Default Port (Security by Obscurity — Dual-Perspective):**
  - **Defense (ทำไมควรทำ):** การย้ายพอร์ต (เช่น SSH `22 ➔ 2222`) ช่วยหลบการสแกน 1,000 พอร์ตเริ่มต้นของ Nmap และลด Noise/Bot ยิง Brute-force อัตโนมัติ ทำให้ Log สะอาดขึ้น
  - **Offense (ข้อจำกัด):** **ไม่ใช่ความปลอดภัยที่แท้จริง** — หากผู้โจมตีรัน `nmap -p- -sV` (สแกนครบ 65,535 พอร์ต + เช็ก Banner/Version) ก็จะเจออยู่ดี จึงต้องใช้คู่กับ Key-based Auth / Firewall เสมอ!
- **Apache Web Server & Web Ports (`80` / `443` vs `:8080`):**
  - เมื่อรัน `nmap -sT -A` ใส่เครื่องเป้าหมายที่เปิดเว็บ: Nmap จะดึง **เวอร์ชัน Apache, OS, และชื่อหน้าเว็บเริ่มต้น (`"It works!"`)** ออกมาให้เห็นทันที
  - **พอร์ตใน Browser:** หากเว็บเปิดบนพอร์ตมาตรฐาน **`80` (HTTP)** หรือ **`443` (HTTPS)** พิมพ์แค่ IP ได้เลยไม่ต้องระบุพอร์ต — แต่ถ้าอยู่พอร์ตอื่นต้องต่อท้ายด้วย `:port` เสมอ (เช่น `http://192.168.1.50:8080`)
  - *มุมมอง OffSec:* Apache เป็น Web Server ที่ใช้แพร่หลายที่สุดคู่กับ Nginx / IIS / LiteSpeed; ฝั่ง Attacker สามารถเปิด `apache2` บน Kali เพื่อโฮสต์ Payload หรือหน้าเว็บจำลองโจมตีในแล็บได้ทันที
- **Wireshark & การพิสูจน์ทฤษฎีระดับ Packet (Top Security Tool):**
  - **หน้าที่:** โปรแกรมดักจับและวิเคราะห์ Packet แบบ Real-time (เปิดผ่าน CLI ด้วย `wireshark` แล้วเลือก Interface เช่น `eth0`) — หน้าจอแบ่งเป็น 3 ส่วน: **Packet List** (รายการสด), **Packet Details** (เจาะลึก IP/TCP/UDP Header), และ **Packet Bytes** (เลข **Hex** คู่กับ **ASCII**)
    - **ASCII (Human-readable text):** รหัสมาตรฐานแปลง Byte/Hex (`0x00–0x7F`) เป็นตัวอักษรที่คนอ่านออก (เช่น `0x47 0x45 0x54` = `GET`) — *OffSec:* ถ้าดักจับโปรโตคอลที่ไม่เข้ารหัส (เช่น HTTP, FTP, Telnet) ฝั่ง ASCII ใน Wireshark จะโชว์ **Username/Password หรือ Payload** ออกมาให้อ่านตรงๆ เลย!
  - **ทราฟฟิกจริงที่เห็นเมื่อดักจับ:**
    - **`ping` (ICMP Echo Request / Reply):** บน Linux/Unix จะยิงต่อเนื่องจนกว่าจะกด `Ctrl+C` (ต่างจาก Windows ที่ยิง 4 ครั้งแล้วหยุด)
    - **`ARP`:** เห็นการถาม-ตอบจับคู่ `IP <-> MAC Address` ในวง LAN
    - **`DHCP`:** เห็นทราฟฟิก **UDP** (`Src Port 68 ➔ Dst Port 67`)
    - **`Nmap` TCP Scan:** เห็นธง `SYN`, `SYN-ACK`, `ACK`, `FIN-ACK` วิ่งไล่สแกนพอร์ตจริง
  - **⚡ ความจริงเรื่อง `-sS` (Stealth Scan Myth) ที่พิสูจน์ด้วย Wireshark:** ตำรามักเรียก `-sS` ว่า *Stealth Scan* เพราะไม่จบ 3-Way Handshake (ทำให้ Web Server อาจไม่ลง App Log) **แต่เมื่อเปิด Wireshark / IDS / Firewall ดู จะเห็น IP Address ของผู้สแกนติดอยู่ใน IP Header ของทุก Packet ชัดเจนเท่ากับ `-sT` ทุกประการ!** (`-sS` จึงไม่ได้ซ่อน IP/ตัวตนจริง)
  - **ลำดับการค้นหาบน Linux (เช็ก 2 ด่านเรียงตามลำดับ):**
    1. **`/etc/hosts` (เช็กก่อนเสมอ!):** ไฟล์จับคู่ `IP <-> ชื่อโดเมน` แบบ Local ในเครื่อง — *มุมมอง OffSec:* ใช้ประจำตอนทำแล็บ HTB/THM เพื่อผูก IP เป้าหมายกับ Virtual Host (`10.10.10.5 target.htb`) และเป็นจุดที่ผู้โจมตีใช้ Redirect ทราฟฟิกถ้าแก้ไฟล์นี้ได้
    2. **`/etc/resolv.conf` (ถาม DNS Server):** ระบุ `nameserver <IP>` ที่เครื่องใช้ถามเมื่อไม่เจอใน `/etc/hosts` (เช่น `8.8.8.8` หรือ IP ของ AD Domain Controller — บนระบบที่ใช้ `systemd-resolved` อาจชี้ไป `127.0.0.53` และถูก DHCP เขียนทับได้)
  - *มุมมอง OffSec (DNS Recon & Attack):* ใช้ `dig` / `nslookup` สืบหา IP, Subdomain, Mail Server (`MX`), หรือลองขอ **Zone Transfer (`axfr`)** เพื่อดูรายชื่อเครื่องทั้งหมดในองค์กร รวมถึงระวัง **DNS Spoofing / Cache Poisoning**
  - **Text Editor ที่ใช้แก้ไฟล์เครือข่าย (`/etc/`):**
    - **`mousepad`:** Text Editor แบบหน้าต่าง (GUI) ที่ติดมากับ Kali Linux (XFCE) — ใช้งานง่ายเหมือน Notepad บน Windows (เช่น `sudo mousepad /etc/resolv.conf`)
    - **`nano` / `vim`:** Text Editor บน Terminal ล้วน — จำเป็นมากเมื่อ SSH เข้าเครื่องเป้าหมายที่ไม่มีหน้าต่าง GUI
    - **ทำไมต้องใส่ `sudo`?** เพราะไฟล์ใน `/etc/` เป็นของ `root` — และระวังว่าหากรับ IP แบบ **DHCP** ระบบอาจเขียนทับ `/etc/resolv.conf` กลับเป็นค่า Router ทุกครั้งที่ต่อเน็ตใหม่ (หากต้องการล็อกถาวรให้ตั้งผ่าน NetworkManager หรือ `chattr +i`)

### 💻 Essential Commands
```bash
# ดู Interface ทั้งหมดและ IPv4/MAC แบบคลาสสิก
ifconfig

# ดูเฉพาะ Wireless Interface (SSID, คลื่นความถี่, Mode: Managed/Monitor)
iwconfig
iw dev                        # คำสั่งยุคใหม่แทน iwconfig

# ดู IP Address และ MAC Address ของทุก Interface (แบบยุคใหม่ พร้อมสี)
ip -c addr
ip -c -br addr                # แบบย่อ อ่านง่าย บรรทัดเดียวต่อ 1 Interface

# ดูเฉพาะ Interface ที่ระบุ (เช่น eth0 หรือ lo)
ip addr show eth0

# เปิด / ปิด Interface (Layer 2)
sudo ip link set eth0 down
sudo ip link set eth0 up

# เพิ่ม / ลบ / ตั้ง IP ชั่วคราวบน Interface (หายเมื่อรีบูต)
sudo ifconfig eth0 192.168.1.99
sudo ifconfig eth0 192.168.1.99 netmask 255.255.255.0 up
sudo ip addr add 192.168.1.99/24 dev eth0
sudo ip addr del 192.168.1.99/24 dev eth0

# เปลี่ยน MAC Address ชั่วคราว (MAC Spoofing — ต้องปิดขา down ก่อนเปลี่ยนแล้วค่อย up)
sudo ifconfig eth0 down && sudo ifconfig eth0 hw ether 00:11:22:33:44:55 && sudo ifconfig eth0 up
sudo ip link set dev eth0 down && sudo ip link set dev eth0 address 00:11:22:33:44:55 && sudo ip link set dev eth0 up
sudo macchanger -r eth0        # สุ่ม MAC ใหม่แบบอัตโนมัติ (Random)
sudo macchanger -p eth0        # คืนค่า MAC จริงของโรงงาน (Permanent)

# คืนและขอ IP ใหม่จาก DHCP Server
sudo dhclient -r eth0
sudo dhclient eth0

# ดู Routing Table (Gateway หลัก — ใช้แทน route -n)
ip route show

# ดูตาราง ARP / Neighbor Cache (เครื่องข้างเคียงในวง LAN — ใช้แทน arp -a)
ip neigh show

# ตรวจสอบ Sockets ที่เปิดรับการเชื่อมต่อ (Listening Ports) พร้อม Process ID
ss -tulpn

# สำรวจเครือข่ายและสแกนพอร์ตด้วย Nmap (เชื่อมโยง TCP/UDP)
nmap -h                        # ดูคู่มือ/Flags ทั้งหมดของ Nmap แบ่งตามหมวด
nmap -sn 192.168.1.0/24        # Ping Sweep หาเครื่องที่เปิดอยู่ทั้งวง (ไม่สแกนพอร์ต)
sudo nmap -sS -p 22,53,80 <ip> # TCP SYN Scan (Half-open เร็ว/เนียน)
sudo nmap -sU -p 53,161 <ip>   # UDP Scan (สแกนพอร์ต UDP เช่น DNS/SNMP)
nmap -p- <ip>                  # สแกนครบทุก 65,535 พอร์ต (ไม่พลาดพอร์ตแปลกนอก 1,000 พอร์ตแรก)
nmap -sV <ip>                  # ตรวจ Service & Version บนพอร์ตที่เปิด
nmap -sT -A <ip>               # TCP Connect Scan + Aggressive (-O, -sV, -sC, traceroute) เจาะลึกเป้าหมาย
nmap -v -A scanme.nmap.org     # Aggressive Scan (-O, -sV, -sC, traceroute) บนเซิร์ฟเวอร์ฝึกของ Nmap

# ทดลองเปิดพอร์ตจำลองด้วย Netcat เพื่อทดสอบ Nmap
sudo nc -l -p 53               # เปิด Listen พอร์ต 53 (ต้องใช้ sudo เพราะพอร์ต < 1024)

# ทดสอบการเชื่อมต่อและวิเคราะห์ Packet สดด้วย Wireshark
ping <ip>                      # ส่ง ICMP Echo Request ต่อเนื่อง (กด Ctrl+C เพื่อหยุด)
wireshark &                    # เปิด Wireshark จาก Terminal เพื่อดักจับทราฟฟิกบน eth0/tun0

# ตรวจสอบและแก้ไข DNS Resolver / Local Hosts (ใช้ mousepad ใน GUI หรือ nano ใน Terminal)
cat /etc/hosts
cat /etc/resolv.conf
sudo mousepad /etc/resolv.conf   # แก้ไข nameserver (เช่น 8.8.8.8 / 1.1.1.1)
sudo mousepad /etc/hosts         # ผูก IP <-> ชื่อโดเมนแบบ Local
resolvectl status
dig example.com               # สืบค้น DNS Record (ค่าเริ่มต้น = A record / IPv4)
dig example.com ns            # หา Authoritative Name Server (NS) ของโดเมน
dig example.com mx            # หา Mail Server (MX) ของโดเมน
dig axfr @<ns-ip> target.com  # ทดสอบ DNS Zone Transfer จาก NS ของเป้าหมาย
nslookup example.com          # สืบค้น IP ของโดเมน (ใช้ได้ทั้ง Windows & Linux)
nslookup -type=ns example.com # หา Name Server (NS) ของโดเมน
nslookup -type=mx example.com # หา Mail Server (MX) ของโดเมน
nslookup -type=txt example.com # หา TXT record (SPF, DMARC, Verification tokens)
nslookup <target-ip>          # Reverse DNS Lookup (หาชื่อโดเมน/PTR จาก IP)
nslookup example.com 8.8.8.8  # ระบุ DNS Server ปลายทางที่ต้องการถามเอง
```

- **`ifconfig`:** แสดงค่า `inet` (IPv4), `netmask`, `broadcast`, `inet6` (IPv6), และ `ether` (MAC) ของทุก Interface ที่เปิดใช้งานอยู่ (เพิ่ม `-a` เพื่อดูตัวที่ปิดอยู่ด้วย) และใช้ `sudo ifconfig eth0 <ip>` เพื่อเปลี่ยน/ตั้งค่า IP ชั่วคราว (รีบูตแล้วหาย — ถ้าเน็ตหลุดให้ใช้ `sudo dhclient eth0` ดึงค่า DHCP กลับมา)
- **`iwconfig` / `iw dev`:** ใช้กับ Wireless Interface โดยเฉพาะ (ดูชื่อ Wi-Fi/ESSID, คลื่นความถี่, และโหมด **`Managed`** สำหรับต่อเน็ตทั่วไป vs **`Monitor`** สำหรับดักจับ Handshake/PMKID ในงาน Wi-Fi Auditing)
- **`ip -c addr` (`ip a`):** คำสั่งยุคใหม่จากชุด `iproute2` แทน `ifconfig` (`-c` = ใส่สี, `-br` = brief แสดงสรุปบรรทัดเดียว)
- **`ip link` (`ip l`):** จัดการระดับ Layer 2 (เปิด/ปิด Interface `up`/`down` หรือเปลี่ยน MAC Address สำหรับ MAC Spoofing)
- **`macchanger`:** เครื่องมือช่วยเปลี่ยน MAC Address อัตโนมัติ (`-r` สุ่ม MAC ใหม่, `-p` คืนค่าโรงงาน, `-s` ดู MAC ปัจจุบัน)
- **`ip route` (`ip r`):** ดูเส้นทางวิ่งของ Packet และ Default Gateway (สำคัญมากตอน **Pivoting** เพื่อดูว่าเครื่องเชื่อมต่อไป Subnet ไหนได้อีก)
- **`ip neigh` (`ip n`):** ดูตาราง ARP Cache เพื่อเช็ก IP + MAC ของเครื่องอื่นในวง LAN ที่เคยคุยกัน (หาเป้าหมายแบบเงียบๆ ไม่ต้อง Scan)
- **`dhclient`:** สั่งคืน IP (`-r` = Release) หรือขอ IP ใหม่ (`sudo dhclient eth0`) จาก DHCP Server ทันที (เช็กประวัติการเช่าได้ที่ `/var/lib/dhcp/`)
- **`/etc/hosts` & `/etc/resolv.conf` & `dig`:** `/etc/hosts` คือด่านแรกที่ Linux เช็กก่อนถาม DNS Server จริงใน `/etc/resolv.conf` (`nameserver 8.8.8.8`); ใช้ `sudo mousepad` (GUI Editor บน Kali) หรือ `sudo nano` แก้ไขไฟล์ระบบได้ (ระวัง DHCP อาจเขียนทับ `/etc/resolv.conf` เมื่อต่อเน็ตใหม่); ใช้ `dig` สืบค้น DNS Record (`A`, `AAAA`, `NS`, `MX`, `TXT`) หรือทดสอบ Zone Transfer (`axfr`)
- **`ss -tulpn`:** เช็ก Port ที่เปิดฟังอยู่ (`t`=TCP, `u`=UDP, `l`=Listening, `p`=Process, `n`=Numeric port) เพื่อดูว่า Service ไหนเปิดรับจาก `0.0.0.0` (ทุกขา) หรือ `127.0.0.1` (`lo` อย่างเดียว)
- **`nmap` (Network Mapper):** เครื่องมือสำรวจเครือข่ายและสแกนพอร์ต (ใช้ `nmap -h` เพื่อดูโครงสร้างคำสั่ง `nmap [Scan Type] [Options] {target}`)
  - **Scan Techniques:** `-sn` (Ping Sweep), `-sS` (TCP SYN/Half-open ต้องใช้ `sudo`), `-sT` (TCP Connect ครบ 3-Way Handshake), `-sU` (UDP Scan เช่น DNS 53 / SNMP 161), `-sA` (ACK Scan เช็กกฎ Firewall Filtered/Unfiltered), `-sW` (Window Scan ดู TCP Window Size), `-sM` (Maimon Scan เปิด `FIN+ACK`), `-sX` (Xmas Scan เปิดธง `FIN+PSH+URG` สว่างเหมือนต้นคริสต์มาส ใช้หลบ Firewall Stateless รุ่นเก่า — พอร์ตปิดตอบ `RST`, เปิด/กรองจะเงียบ `open|filtered` · ใช้ไม่ได้กับ Windows)
  - **Discovery & Output Flags:** `-v` (Verbose แสดงผล Real-time), `-p-` (สแกนครบ 65,535 พอร์ต — *หากไม่ระบุ `-p` Nmap จะสแกนแค่ 1,000 พอร์ตยอดนิยม*), `-sV` (ส่ง Probe เช็ก Service & Version จริง — *สำคัญมาก เพราะปกติ Nmap แค่เดาชื่อ Service จากตาราง `/etc/services` เช่น เห็นพอร์ต 53 ก็เดาว่า `domain` ทั้งที่อาจเป็น `nc -l -p 53`!*), `-A` (Aggressive = `-O` OS + `-sV` Version + `-sC` Default Scripts + `--traceroute`; เช่น `nmap -v -A scanme.nmap.org`)
  - **`nmap -sT -A <ip>`:** รวม `-sT` (TCP Connect Scan ครบ 3-Way Handshake — ไม่ต้องใช้ `sudo` และผ่าน Proxy ได้ชัวร์) + `-A` (ตรวจ OS `-O`, Version `-sV`, Default Scripts `-sC`, `--traceroute`) — *⚠️ ข้อควรระวัง:* เสียงดังและติด Log ชัดเจน ใช้ตอนล็อกเป้าแล้วอยากขุดลึกเท่านั้น
- **`nc -l -p 53` (Netcat Listener):** เปิดรับการเชื่อมต่อบนพอร์ต 53 เพื่อทดสอบการสแกน (พอร์ต `0–1023` เป็น Privileged Ports ต้องใช้ `sudo` เสมอ)

### 🧠 Feynman Takeaway & Reflection
- **IP ผูกกับ "ขา" (Interface) ไม่ใช่ "ตัวเครื่อง":** เครื่องเดียวมีได้หลาย IP พร้อมกันตามขา (`lo`, `eth0`, `wlan0`, `tun0`) — เวลาตั้ง Reverse Shell ต้องเลือก IP ของขาที่วิ่งถึงเหยื่อ และเครื่องที่มีหลายขาข้ามวงคือจุดทองของ **Pivoting**
- **ทุกคำสั่ง Networking ทำงานคนละชั้นใน TCP/IP:** ล่างสุด (`MAC` / `ARP` / `ip link` / `macchanger`) คุยกันในวง LAN; ชั้นกลาง (`IPv4/6` / `DHCP` / `ip route`) ส่งข้ามวง; ชั้นขนส่ง (`TCP 3-Way Handshake` vs `UDP` / `Port` / `nmap` / `ss`) เลือกประตู; ชั้นบน (`DNS` `/etc/hosts ➔ /etc/resolv.conf` / `Apache`) คือตัวโปรแกรมจริง
- **อย่าเชื่อทฤษฎีในหนังสือจนกว่าจะเปิด Wireshark ดูเอง:** `-sS` ที่เรียกกันว่า *Stealth Scan* แค่ไม่จบ Handshake กับ Web App แต่ใน **IP Header** ยังติด IP ต้นทางของเราชัด 100% เท่ากับ `-sT` — และ **MAC Filtering** ก็กันแฮ็กเกอร์ไม่ได้จริงเพราะ MAC ส่งแบบ Plaintext จนโดน `airodump-ng` + Deauth + MAC Spoofing ทะลุได้ทันที!

---

## Module 04: Source Compilation & Toolchain Build
- **Status:** ✅ Completed
- **Core Concept:** การจัดการแพ็กเกจและติดตั้งเครื่องมือ OffSec นอกเหนือจากคลังมาตรฐาน (`apt` / `dpkg` → `git` → `pip` → `gem` → คอมไพล์โค้ดต้นฉบับ C/C++ เป็น Binary Executable)

### 📝 Key Notes & Mindset
- **Debian Lineage & `apt` vs Red Hat (`rpm` / `yum` / `dnf`):** **Kali Linux** และ **Ubuntu** ต่างก็พัฒนาต่อยอดมาจาก **Debian** (Debian-based Distros) จึงใช้ระบบจัดการแพ็กเกจเดียวกันทั้งหมดคือไฟล์ `.deb` + **`dpkg`** (ระดับล่าง) + **`apt`** (ระดับสูง) — ส่วนฝั่ง **Red Hat (RHEL) / CentOS / Fedora** จะใช้ไฟล์ **`.rpm`** + **`rpm`** (ระดับล่าง) + **`yum` / `dnf`** (ระดับสูง) แทน:

  | ตระกูล Linux | ฟอร์แมตไฟล์ | ตัวจัดการระดับล่าง *(ไม่แก้ Dependency)* | ตัวจัดการระดับสูง *(แก้ Dependency + ต่อ Repo)* |
  |---|---|---|---|
  | **Debian / Ubuntu / Kali** | `.deb` | `dpkg` (`dpkg -i file.deb`) | **`apt`** (`apt install <pkg>`) |
  | **RHEL / CentOS / Fedora** | `.rpm` | `rpm` (`rpm -ivh file.rpm`) | **`yum`** *(รุ่นเก่า)* / **`dnf`** *(รุ่นใหม่)* |
  | **Arch / Manjaro** | `.pkg.tar.zst` | — | **`pacman`** (`pacman -S <pkg>`) |

  *(ซอฟต์แวร์บน Debian/Kali ถูกเก็บไว้ใน **Repository** ส่วนกลางที่ `/etc/apt/sources.list` แทนการโหลดตัวติดตั้งแยกเว็บแบบ `.exe` บน Windows)*
- **ทำไมแต่ละ OS / Distro ต้องมี Repository ของตัวเอง:**
  - **Compatibility & Curation:** แต่ละ Distro มีเวอร์ชันของ Kernel และไลบรารี (`glibc` ฯลฯ) ต่างกัน ทีมผู้ดูแลจึงต้องทดสอบและ Compile แพ็กเกจให้เข้ากับระบบของตน — เช่น **Kali Repo** (`http.kali.org`) จะคัดสรรและแพ็กเกจ **Hacking Tools** เป็นหลัก ทำให้บางครั้งเมื่อต้องการ **เครื่องมือดูแลระบบ/บริการทั่วไป (Admin/Service Tools)** ที่ไม่มีในคลัง Kali จึงต้องเพิ่ม Repository เสริม (เช่น Debian/Ubuntu Repo) ลงใน **`/etc/apt/sources.list`** แล้วรัน `sudo apt update` *(⚠️ ข้อควรระวังจาก Module 02: หลังติดตั้งเสร็จควรใส่ `#` ปิด Repo เสริมทันทีเพื่อป้องกันไลบรารีตีกันหรือ **FrankenDebian**)*
  - **Trust & Integrity (ห้ามเพิ่ม Repo แปลกปลอม):** Official Repo มี **GPG Key** กำกับแพ็กเกจเพื่อยืนยันว่าไฟล์มาจากผู้ดูแลจริง ไม่ถูกแอบดัดแปลงระหว่างทาง — **ข้อควรระวังระดับวิกฤต:** ให้เพิ่มเฉพาะ **Official / Main Repository ที่เชื่อถือได้** (เช่น Official Kali/Debian/Ubuntu) เท่านั้น **ห้ามเพิ่ม Repo จากแหล่งอื่นที่ไม่น่าเชื่อถือ** เพราะเวลาสั่ง `sudo apt install` ตัวสคริปต์ติดตั้งในแพ็กเกจ (`.deb`) จะรันด้วยสิทธิ์ **`root`** โดยตรง เสี่ยงต่อการถูกฝัง Backdoor หรือ Malware เต็มรูปแบบ
- **`apt` vs `dpkg`:**
  - **`dpkg`:** ตัวจัดการแพ็กเกจระดับล่าง ติดตั้งไฟล์ `.deb` ในเครื่องโดยตรง (`sudo dpkg -i <file>.deb`) — **ไม่ดึง Dependencies ให้อัตโนมัติ** (หากขาดไลบรารีจะ Error)
  - **`apt` (Advanced Package Tool):** ตัวจัดการระดับสูงที่เชื่อมต่อ Repository และแก้ **Dependency Tree** (ดาวน์โหลด/ติดตั้งไลบรารีที่โปรแกรมต้องใช้ทั้งหมด) ให้อัตโนมัติ
- **`update` vs `upgrade`, `search` และ `remove` vs `purge`:**
  - `sudo apt update` วิ่งไปดึง **ดัชนี/รายชื่อแพ็กเกจล่าสุด (Package Index)** จากทุก Repo ใน `/etc/apt/sources.list` มาเก็บใน Local Cache (`/var/lib/apt/lists/`) เพื่อเช็กว่ามีแพ็กเกจใดออกใหม่บ้าง (**ตัวโปรแกรมในเครื่องยังไม่ถูกเปลี่ยน** จนกว่าจะรัน `sudo apt upgrade`) — ควรรันก่อน `search` / `install` / `upgrade` เสมอ เพื่อป้องกัน Error `404 Not Found` จากการอ้างอิงเวอร์ชันเก่าบน Server
  - `sudo apt upgrade` (มักรันต่อกันเป็น `sudo apt update && sudo apt upgrade`) ทำหน้าที่ **ดาวน์โหลดและอัปเกรดตัวโปรแกรมจริง** ในเครื่องให้เป็นเวอร์ชันใหม่ตามดัชนีที่ได้มา (โดยไม่ลบแพ็กเกจเก่า — หากเป็น Kali Rolling ที่ต้องปรับเปลี่ยน Dependency/Kernel ด้วยจะใช้ `sudo apt full-upgrade`)
  - `apt search <name>` ค้นหาจาก **Local Cache ในเครื่อง** ที่ได้จากการรัน `apt update` (ไม่ต้องใส่ `sudo` ก็รันได้ แต่ถ้าใส่ก็ทำงานปกติ)
  - `apt remove` ถอดตัวโปรแกรมแต่ยังเก็บไฟล์ Config เดิมไว้ / `apt purge` ลบเกลี้ยงทั้งโปรแกรมและไฟล์ Config
- **ตัวอย่างเครื่องมือที่สาธิต (`BlueZ` & `Synaptic`):**
  - **BlueZ (`bluez`):** **Official Linux Bluetooth Protocol Stack** — ชุดไดรเวอร์/Daemon (`bluetoothd`) และเครื่องมือ CLI มาตรฐานของ Linux สำหรับจัดการ Bluetooth ทั้ง Classic และ BLE (`bluetoothctl`, `hcitool`, `l2ping`, `sdptool`) ซึ่งเป็นพื้นฐานสำคัญสำหรับงาน **Bluetooth / BLE Reconnaissance & IoT Exploitation**
  - **Synaptic (`synaptic`):** **GUI Front-end สำหรับ `apt` / `dpkg`** — หน้าต่างกราฟิกสำหรับค้นหา, ดูหมวดหมู่, เช็ก Dependencies, ติดตั้ง, ลบ, และล็อกเวอร์ชันแพ็กเกจ (Version Lock) แทนการพิมพ์คำสั่งใน Terminal เหมาะมากเวลาต้องการ **Browse หาเครื่องมือโดยยังไม่รู้ชื่อแพ็กเกจตรงๆ** (`sudo apt install synaptic` → เปิดด้วย `sudo synaptic`)
- **การติดตั้งเครื่องมือจาก GitHub (`git clone`):**
  - เมื่อเครื่องมือหรือ Exploit ไม่มีใน `apt` Repository จะใช้ **`git clone <url>`** ดึง Source Code ทั้งโปรเจกต์จาก GitHub ลงมา (เช่น `https://github.com/balle/bluediving.git` ซึ่งเป็น **Bluetooth Penetration Testing Suite** ใช้ทดสอบช่องโหว่ Bluetooth/RFCOMM)
  - **ตำแหน่งวางไฟล์ & `sudo`:** หาก Clone ลงโฟลเดอร์ระบบอย่าง **`/opt`** (พื้นที่มาตรฐานสำหรับ Third-party Tools) ต้องใช้ `sudo git clone ...` แต่ถ้า Clone ลง Home (`~/tools`) **ไม่ต้องใช้ `sudo`** — และหลัง Clone เสร็จให้ตรวจดูไฟล์ **`README.md`**, **`INSTALL`**, หรือ **`requirements.txt`** เสมอเพื่อดูวิธีรัน/ติดตั้ง Dependencies หรือ Compile ต่อ *(ข้อควรระวัง: โค้ด GitHub ไม่ได้ผ่าน Official Repo ควรอ่านตรวจสอบโค้ดคร่าวๆ ก่อนรันด้วยสิทธิ์ `root`)*
- **การจัดการแพ็กเกจ Python ด้วย `pip` (`python3-pip`):**
  - **`pip` (Pip Installs Packages):** Package Manager ของภาษา Python สำหรับดึงไลบรารีและเครื่องมือจากคลัง **PyPI (Python Package Index)** — ติดตั้งตัวจัดการบน Debian/Kali ด้วย `sudo apt install python3-pip`
  - **การใช้งานร่วมกับ GitHub Tools:** เครื่องมือ OffSec ที่เขียนด้วย Python มักแนบไฟล์ **`requirements.txt`** มาด้วย สามารถติดตั้งไลบรารีทั้งหมดในครั้งเดียวด้วย `pip install -r requirements.txt`
  - **⚠️ กับดัก Kali ยุคใหม่ (PEP 668 — `externally-managed-environment`):** Kali/Debian รุ่นใหม่จะบล็อกการรัน `pip install` ลงระบบหลักโดยตรง เพื่อกันไม่ให้ไลบรารี Python ชนกับของ `apt` — **วิธีแก้ที่ถูกต้อง:** ใช้ **`python3 -m venv venv`** (สร้าง Virtual Environment แยก) หรือใช้ **`pipx`** สำหรับติดตั้ง CLI Tools แยกสัดส่วนอัตโนมัติ
  - **ตัวอย่างเครื่องมือที่สาธิต (`shodan` & `port:502`):** **Shodan** คือ Search Engine สำหรับสแกนอุปกรณ์/Server/IoT ที่เปิดออกอินเทอร์เน็ต (**Passive Recon / OSINT** — ดึงข้อมูลจากฐานข้อมูลที่ Shodan สแกนไว้แล้วโดยไม่แตะต้องเป้าหมายโดยตรง)
    - สามารถติดตั้งแบบ Global ด้วย `sudo pip3 install shodan` เพื่อเรียกใช้ได้ทั้งระบบ *(แต่ใน Kali ยุคใหม่แนะนำ **`pipx install shodan`** หรือ **`venv`** แทน `sudo pip3` เพื่อเลี่ยง PEP 668 และลดความเสี่ยงการรันแพ็กเกจด้วยสิทธิ์ `root`)*
    - **การใช้งานกับ API (`shodan init` & `shodan search port:502`):** ใช้ `shodan init <API_KEY>` เพื่อผูก API Key (เก็บไว้ที่ `~/.shodan/api_key`) แล้วค้นหาด้วย `shodan search port:502` — โดย **Port 502 คือโปรโตคอล Modbus/TCP** สำหรับควบคุมระบบอุตสาหกรรม (**ICS / SCADA / PLC**) เช่น โรงงาน โรงไฟฟ้า หรือระบบสาธารณูปโภค ซึ่งโดยมาตรฐาน **ไม่มี Authentication และไม่เข้ารหัส** ทำให้การพบ Port 502 เปิดสู่อินเทอร์เน็ตเป็นช่องโหว่ระดับวิกฤตในสาย OT/ICS Security
- **การจัดการแพ็กเกจ Ruby ด้วย `gem` (RubyGems):**
  - **`gem`:** Package Manager ประจำภาษา **Ruby** (เทียบเท่า `pip` ของ Python — ดึงแพ็กเกจที่เรียกว่า *Gems* จาก `rubygems.org`) — สำคัญในสาย OffSec เพราะเครื่องมือใหญ่อย่าง Metasploit และ Utility เฉพาะทางหลายตัวเขียนด้วย Ruby
  - **ตัวอย่าง (`sudo gem install modbus-cli`):** ติดตั้ง **`modbus-cli`** เครื่องมือสำหรับสื่อสาร/อ่าน-เขียนค่า Coil และ Register บนอุปกรณ์ **Modbus/TCP (Port 502)** ในงานทดสอบระบบ ICS/SCADA (ต่อยอดจากผลค้นหา `shodan search port:502`)
- **OS Repository vs External Repositories (ข้อจำกัดของ `apt` สำหรับสาย OffSec):**
  - **OS Repo:** สาย Debian/Kali ใช้ **`apt`** (`/etc/apt/sources.list` และ `/etc/apt/sources.list.d/`) · สาย Red Hat ใช้ **`yum`/`dnf`** · สาย Arch ใช้ **`pacman`**
  - **คลังนอก OS:** เครื่องมือแฮกเกอร์หรือ Exploit ใหม่ๆ มักไม่มีใน OS Repo จึงต้องใช้ตัวจัดการเฉพาะทาง ได้แก่ **PyPI (Python)** ใช้ **`pip` / `pipx`**, **GitHub (Source Code)** ใช้ **`git clone`**, หรือ **คอมไพล์จาก Source Code** เอง
- **VMware vs VirtualBox (เปรียบเทียบ Lab Hypervisor):** **VMware** เสถียรและลื่นกว่าเล็กน้อย โดยเฉพาะเรื่อง **USB Passthrough** (Wi-Fi Adapter / Bluetooth / Hardware Hacking), I/O และ Virtual Networking (`VMnet`) — ในอดีต VMware Workstation Pro ต้องเสียเงิน (รุ่น Player ฟรีถูกตัด Snapshot) จึงมักใช้ **VirtualBox** ที่ฟรี Open Source ครบเครื่องแทน *(อัปเดตปัจจุบัน: VMware Workstation Pro เปิดให้ใช้ฟรีสำหรับ Personal Use แล้วตั้งแต่ปลายปี 2024)*

### 💻 Essential Commands
```bash
# จัดการแพ็กเกจด้วย APT & DPKG
sudo apt update                        # อัปเดตดัชนีรายชื่อแพ็กเกจล่าสุดจาก Repository
apt search <name>                      # ค้นหาแพ็กเกจจาก Local Cache ในเครื่อง (ไม่ต้องใช้ sudo ก็ได้, หรือใช้ apt-cache search)
sudo apt install <package>             # ติดตั้งแพ็กเกจพร้อม Dependencies อัตโนมัติ (ต้องใช้ sudo เพราะเขียนลง /usr/bin, /etc · เติม -y เพื่อข้ามการถาม Y/n)
sudo apt remove <name>                 # ถอดโปรแกรมออก เช่น sudo apt remove bluez (ยังเก็บไฟล์ Config ไว้ · หากต้องการลบเกลี้ยงให้ใช้ purge)
sudo apt purge <name>                  # ถอดโปรแกรมออกทั้งหมดพร้อมลบไฟล์ Config
sudo apt autoremove                    # ลบ Dependencies ที่ไม่ถูกใช้งานแล้วหลังถอดโปรแกรม (หรือใช้ purge --autoremove <name>)
sudo apt upgrade                       # อัปเกรดแพ็กเกจที่ติดตั้งไว้แล้ว (ไม่ลบแพ็กเกจเก่า)
sudo apt update && sudo apt upgrade    # รันต่อเนื่อง: อัปเดตดัชนีล่าสุดก่อน แล้วค่อยอัปเกรดโปรแกรมจริง
sudo apt full-upgrade                  # อัปเกรดใหญ่ระดับ Kernel/Dependency บน Kali Rolling (ยอมลบ/สลับแพ็กเกจที่ขัดแย้ง)
sudo dpkg -i <file>.deb                # ติดตั้งไฟล์ .deb เดี่ยวๆ (ไม่แก้ Dependency อัตโนมัติ)
sudo apt install synaptic && sudo synaptic  # ติดตั้งและเปิด Synaptic (GUI Package Manager สำหรับ apt)

# ดึงเครื่องมือและ Source Code จาก GitHub (Git)
sudo git clone https://github.com/balle/bluediving.git   # Clone เครื่องมือ Bluetooth Pentest (ใช้ sudo เมื่อวางใน /opt)
cd bluediving && ls -la && cat README                    # ตรวจดูไฟล์คู่มือ/วิธีติดตั้ง/Dependencies หลัง Clone เสมอ
git pull                                                 # ดึงอัปเดตโค้ดเวอร์ชันล่าสุดจาก Repo เดิม

# จัดการแพ็กเกจ Python ด้วย PIP
sudo apt install python3-pip                             # ติดตั้ง pip สำหรับ Python 3
sudo pip3 install shodan                                 # ติดตั้ง Shodan CLI แบบ Global (บน Kali รุ่นใหม่แนะนำ pipx install shodan)
shodan init <API_KEY>                                    # ผูก Shodan API Key เข้ากับ CLI (เก็บที่ ~/.shodan/api_key)
shodan search port:502                                   # ค้นหาอุปกรณ์ ICS/SCADA (Modbus/TCP Port 502) ที่เปิดออกเน็ตแบบ Passive Recon
shodan search port:502 country:fr                        # กรองผลลัพธ์เฉพาะประเทศฝรั่งเศส (ใช้ Filter อื่นได้ เช่น city:, org:, net:, os:)
pip install <package>                                    # ติดตั้งแพ็กเกจ Python จาก PyPI (หรือ pip3 install)
pip install -r requirements.txt                          # ติดตั้ง Dependencies ทั้งหมดของเครื่องมือจากไฟล์ requirements.txt
python3 -m venv venv && source venv/bin/activate         # สร้าง/เปิด Virtual Environment (แก้ปัญหา PEP 668 บน Kali รุ่นใหม่)

# จัดการแพ็กเกจ Ruby ด้วย GEM (RubyGems)
sudo gem install modbus-cli                              # ติดตั้งเครื่องมือสื่อสาร Modbus/TCP (Port 502) สำหรับงาน ICS/SCADA

# ขั้นตอนมาตรฐานในการคอมไพล์ซอฟต์แวร์
tar -xzvf exploit_tool.tar.gz
cd exploit_tool
./configure
make
sudo make install

# คอมไพล์ไฟล์ C ตัวเดียวด้วย GCC
gcc -Wall -O2 exploit.c -o exploit
```

### 📡 Bluetooth OffSec Primer (เชื่อมโยง `BlueZ` & `bluediving`)
1. **กลไกพื้นฐาน (RF & Addressing):**
   - **2.4 GHz + FHSS:** ทำงานบนย่าน 2.4 GHz (เดียวกับ Wi-Fi) แต่ใช้ **Frequency Hopping Spread Spectrum (FHSS)** กระโดดเปลี่ยนช่องสัญญาณ **~1,600 ครั้ง/วินาที** ทำให้ดักจับแพ็กเกจกลางอากาศยากกว่า Wi-Fi (ต้องใช้ฮาร์ดแวร์เฉพาะอย่าง *Ubertooth One* หรือ *nRF52840* ช่วย Sniff)
   - **`BD_ADDR` (Bluetooth MAC):** Address ขนาด 48-bit (`AA:BB:CC:DD:EE:FF`) — 3 ไบต์แรกบอกผู้ผลิต (**OUI**) ทำให้สแกนแล้วระบุยี่ห้ออุปกรณ์ได้ทันที (มือถือ, รถยนต์, Smart Lock)
2. **Classic Bluetooth vs BLE (Bluetooth Low Energy):**

   | ประเภท | การใช้งานหลัก | โปรโตคอลสำคัญ | นัยสำคัญด้าน OffSec |
   |---|---|---|---|
   | **Classic (BR/EDR)** | หูฟัง, ลำโพง, ส่งไฟล์, ต่อมือถือ | **SDP** (หา Service), **L2CAP**, **RFCOMM** (จำลอง Serial Port), **OBEX** | เป้าหมายหลักของเครื่องมืออย่าง `bluediving` / `hcitool` / `l2ping` |
   | **BLE (4.0+)** | Smartwatch, Smart Lock, IoT, Sensor | **GAP** (Advertising), **GATT** (Services & Characteristics) | ส่ง Advertising Packet ตลอดเวลา; มักเจอ Smart Lock/IoT ที่ลืมล็อกสิทธิ์ Read/Write บน GATT |

3. **Attack Surface ที่สาย OffSec ใช้โจมตีจริง:**
   - **Discovery & Fingerprinting:** สแกนหาอุปกรณ์ใกล้เคียง (`bluetoothctl scan on` / `hcitool scan` / `lescan`) รวมถึง Brute-force หาอุปกรณ์ที่ซ่อนโหมด Discoverable ด้วย `l2ping`
   - **Classic Attacks (ตระกูลใน `bluediving`):**
     - **Bluejacking:** ส่งไฟล์/ข้อความ (vCard) ยัดเข้าเครื่องเป้าหมายผ่าน OBEX
     - **Bluesnarfing:** แอบดูดข้อมูล (Contacts, ไฟล์) ผ่านช่องโหว่ OBEX/RFCOMM โดยไม่ต้อง Pair
     - **Bluebugging:** ยึด Serial Profile (RFCOMM) เพื่อส่ง **AT Commands** ควบคุมเครื่องเป้าหมาย
   - **BLE / GATT Exploitation:** ใช้ `gatttool` หรือ `bluetoothctl` เชื่อมต่อเข้าไปอ่าน/เขียน **GATT Characteristics** ที่ไม่ตรวจ Authentication (เช่น สั่งเปิดประตู Smart Lock หรือ Replay Packet)
   - **Stack-Level Exploits (เช่น BlueBorne):** โจมตีช่องโหว่ในตัว **Bluetooth Stack ของ OS** (รวมถึง BlueZ/Android/Windows รุ่นเก่า) เพื่อทำ **RCE (Remote Code Execution)** โดยเป้าหมายแค่เปิด Bluetooth ทิ้งไว้ ไม่ต้องกด Pair

### 🧠 Feynman Takeaway & Reflection
#### 💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)
1. **Tool Acquisition Hierarchy (ลำดับขั้นการหาเครื่องมือ):** เริ่มจาก **Official OS Repo** (`apt` / `yum` / `dnf` / `pacman`, หรือ Browse ผ่าน `synaptic`) ➔ **Language Package Managers** (`pip` / `pipx` สำหรับ Python, `gem` สำหรับ Ruby) ➔ **Source Repos** (`git clone` จาก GitHub) และ **Compile from Source** (`./configure && make && sudo make install` หรือ `gcc`) เมื่อไม่มี Binary สำเร็จรูปในคลัง
2. **Ecosystem Synergy (การต่อจิ๊กซอว์ในโลกจริง):** แต่ละเครื่องมือไม่ได้อยู่แยกกัน — เช่น ใน Ep 4 เราใช้ **`pip`** ลง **`shodan`** เพื่อทำ Passive Recon หาอุปกรณ์ **ICS/SCADA (`port:502` Modbus/TCP)** แล้วใช้ **`gem`** ลง **`modbus-cli`** เพื่อเข้าไปสื่อสารกับเป้าหมายนั้นต่อ หรือใช้ `apt` ลง **`bluez`** แล้ว `git clone` **`bluediving`** มาทดสอบ Bluetooth
3. **Update Before Act (`update` ➔ `upgrade` / `install`):** `apt update` แค่อัปเดต *ดัชนีรายชื่อแพ็กเกจ* ใน Local Cache ส่วน `apt upgrade` / `install` ถึงจะแตะ *ตัวโปรแกรมจริง* — จึงต้องอัปเดตดัชนีก่อนเสมอ

#### ⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)
1. **Root Execution & Untrusted Repos:** คำสั่ง `sudo apt install`, `sudo pip3 install`, หรือการรันโค้ดจาก `git clone` ด้วย `sudo` ล้วนเปิดทางให้โค้ดภายนอกรันด้วยสิทธิ์ **`root`** ได้ทั้งสิ้น — **ห้ามเพิ่ม Repo แปลกปลอมลง `/etc/apt/sources.list`** และหลังเปิด Repo เสริมต่างค่ายต้องใส่ `#` ปิดทันที (กัน **FrankenDebian**)
2. **PEP 668 บน Kali รุ่นใหม่:** อย่าฝืนรัน `sudo pip3 install` ลงระบบหลักเพราะจะชนกับไลบรารีของ `apt` — ให้ใช้ **`python3 -m venv venv`** หรือ **`pipx`** แยก Environment แทน

---

## Module 05: Kernel Modules & Environment Tuning
- **Status:** ✅ Completed
- **Core Concept:** Loadable Kernel Modules (LKM), Permissions Anatomy (`ls -l`), และ Environment Tuning สำหรับงาน OffSec

### 📝 Key Notes & Mindset
- **การอ่านผลลัพธ์ `ls -l` ครบทั้ง 7 คอลัมน์** *(ตัวอย่าง: `-rwxr-xr-- 1 kali kali 4096 Nov 18 05:30 exploit.sh`)*:
  1. **`-rwxr-xr--` (File Type + Permissions):** ตัวแรกบอกประเภท (`-` ไฟล์, `d` โฟลเดอร์, `l` Symlink) + สิทธิ์ 9 หลักเรียงตาม **Owner | Group | Others** (`r`=4 Read, `w`=2 Write, `x`=1 Execute)
     - *File vs Directory:* บน **ไฟล์** (`r` อ่าน, `w` แก้/เขียนทับ, `x` สั่งรัน) — แต่บน **Directory** (`r` `ls` ดูชื่อไฟล์ข้างใน, `w` สร้าง/ลบไฟล์ข้างใน, **`x` สิทธิ์ `cd` เข้าไปในโฟลเดอร์**)
  2. **`1` (Hard Link Count):** จำนวน Hard Link ที่ชี้ไป Inode เดียวกัน *(ไฟล์ปกติ = `1`, Directory = อย่างน้อย `2` และเพิ่มตามจำนวน Subdirectory)*
  3. **`kali` (Owner):** ผู้ใช้งานที่เป็นเจ้าของไฟล์ (User)
  4. **`kali` (Group):** กลุ่มผู้ใช้งานที่เป็นเจ้าของไฟล์ (Group)
  5. **`4096` (File Size):** ขนาดไฟล์ในหน่วย Bytes *(ใช้ `ls -lh` เพื่อแปลงเป็น KB/MB/GB อัตโนมัติ)*
  6. **`Nov 18 05:30` (Timestamp / `mtime`):** วัน-เวลาที่แก้ไขเนื้อหาไฟล์ล่าสุด *(ใช้ไล่ไทม์ไลน์ในงาน DFIR / Incident Response)*
  7. **`exploit.sh` (Filename):** ชื่อไฟล์ (หากเป็น Symlink จะแสดงเป็น `link -> target`)
- **การคำนวณสิทธิ์ Linux แบบ Decimal (`4-2-1`) vs Binary (`1/0`) (UGO Triad Derivation):**
  - สิทธิ์ 9 หลักแบ่งเป็น 3 กลุ่ม (**User / Owner** · **Group** · **Others**) โดยแต่ละกลุ่มมี 3 บิต (`r w x`) ซึ่งแปลงเป็นตัวเลข **Octal (0–7)** ได้ 2 วิธีที่ให้ค่าตรงกันเป๊ะ:
    - **วิธี Decimal (`4-2-1`):** **`r = 4`**, **`w = 2`**, **`x = 1`**, **`- = 0`** ➔ นำค่าที่เปิดมาบวกกัน (เช่น `rwx` = `4+2+1 = 7`, `r-x` = `4+0+1 = 5`, `rw-` = `4+2+0 = 6`)
      - *ทริคจำเร็ว (Parity Rule):* **เมื่อต้องการให้สิทธิ์ Execute (`x=1`) ตัวเลขหลักนั้นจะเป็น "เลขคี่" เสมอ** (`1, 3, 5, 7`) เพราะ `4` และ `2` เป็นเลขคู่ — ส่วนสิทธิ์ที่ไม่มี Execute จะเป็น **"เลขคู่" เสมอ** (`0, 2, 4, 6` เช่น `644`, `600`)
    - **วิธี Binary (ฐาน 2 ➔ ฐาน 10):** มองตัวที่เปิดเป็น **`1`** และ `-` เป็น **`0`** ➔ เช่น `r-x` = `101₂` = $(1\times4)+(0\times2)+(1\times1) = 5$ · `rwx` = `111₂` = `7`
  - **ตัวอย่างที่ใช้บ่อยใน OffSec:** `chmod 777` (`rwxrwxrwx` — เปิดหมดทุกกลุ่ม, อันตราย) · `chmod 755` (`rwxr-xr-x` — มาตรฐาน Script/Executable) · `chmod 644` (`rw-r--r--` — มาตรฐานไฟล์ Config) · `chmod 600` (`rw-------` — มาตรฐาน SSH Private Key)
- **คำสั่ง `chmod` (`change mode`) — Symbolic Mode vs Octal Mode และการใช้ `sudo`:**
  - **`chmod` ย่อมาจาก `change mode`** (เปลี่ยน File Mode Bits / สิทธิ์ของไฟล์)
  - **Symbolic Mode (`[u/g/o/a][+/-/=][r/w/x]`):** เหมาะสำหรับ **เพิ่ม/ลดสิทธิ์เฉพาะจุด** โดยไม่แตะสิทธิ์เดิมของกลุ่มอื่น — เช่น `chmod g+x <filename>` (เพิ่ม Execute ให้ **Group**), `chmod o-r <filename>` (ถอด Read จาก **Others**), `chmod u+x <filename>` (เพิ่ม Execute ให้ **Owner**), `chmod +x <filename>` (เพิ่ม Execute)
  - **ต้องใช้ `sudo` ทุกครั้งไหม? — ไม่ต้อง!** หากคุณเป็น **Owner ของไฟล์** (เช่น สคริปต์ใน `~/`) สามารถรัน `chmod` ได้ทันทีโดยไม่ต้องใช้ `sudo` — **ต้องใช้ `sudo chmod` เฉพาะเมื่อไฟล์นั้นเป็นของ `root` หรือ User อื่น** (เช่น ไฟล์ใน `/opt`, `/usr/local/bin`, `/etc` เพราะมีเพียง *เจ้าของไฟล์* หรือ *`root`* เท่านั้นที่สั่ง `chmod` ได้)
- **Special Permissions (สิทธิ์พิเศษ 3 ตัว — หลักที่ 4 หน้าเลข 3 หลัก เช่น `4755`, `1777`):**
  - **SUID (`4` / `4000` — Set User ID / กำหนดรหัสผู้ใช้):** รันไฟล์แล้ว **ได้สิทธิ์ของ Owner ของไฟล์นั้นชั่วคราว** (ถ้า `root` เป็นเจ้าของ ➔ จุดทองของการทำ **Privilege Escalation**)
  - **SGID (`2` / `2000` — Set Group ID / กำหนดรหัสกลุ่ม):** รันไฟล์ด้วยสิทธิ์ของ **Group เจ้าของไฟล์** (หรือบน Directory ทำให้ไฟล์ใหม่สืบทอด Group เดียวกันอัตโนมัติ)
  - **Sticky Bit (`1` / `1000` — `+t`):** ใช้กับ Directory สาธารณะ (เช่น `/tmp` ที่เป็น `1777` / `drwxrwxrwt`) — **ทุกคนสร้างไฟล์ได้ แต่ลบได้เฉพาะไฟล์ของตัวเองเท่านั้น** *(เจาะลึก SUID Hunting ต่อใน Module 06)*
    - *หมายเหตุ ("สิทธิ์ชั่วคราว" ≠ Sticky Bit):* การรัน Binary ด้วยสิทธิ์ `root` (Owner) ชั่วคราว คือกลไกของ **SUID (`4000` / `s`)** (เช่น `passwd`, `sudo`) — ส่วน **Sticky Bit (`1000` / `t`)** ใช้กับ Directory สาธารณะอย่าง `/tmp` เพื่อป้องกันการลบไฟล์ของผู้อื่น
- **ทำไม `find / -user root -perm -4000 2>/dev/null` ถึงสำคัญที่สุดในการยกระดับสิทธิ์ (Privilege Escalation):**
  - เมื่อเจาะเข้าเครื่องเป้าหมายได้ในสิทธิ์ User ธรรมดา (เช่น `www-data`) เป้าหมายถัดไปคือการไต่ขึ้นเป็น **`root`**
  - หากแอดมินเผลอตั้ง **SUID (`4000`)** ให้กับ Binary ที่ `root` เป็นเจ้าของ (`-user root`) และ Binary นั้นมีความสามารถ **เปิด Shell, แก้ไฟล์ระบบ, หรือรันคำสั่งต่อได้** (เช่น `find`, `vim`, `python3`, `bash`, `cp`) ➔ User ธรรมดาสามารถสั่งรัน Binary นั้นเพื่อ **สวมสิทธิ์ `root` (EUID=0) แล้วแตกตัวเป็น `root` Shell ทันที** (ตรวจเช็กท่าโจมตีของแต่ละ Binary ได้ที่ **GTFOBins**)
  - **`2>/dev/null`:** File Descriptor `2` คือ `stderr` (Error) — ใช้โยนข้อความ `Permission denied` ทั้งหมดทิ้งลง `/dev/null` เพื่อไม่ให้บังผลลัพธ์จริงบนหน้าจอ
- **การจัดการกลุ่มและเปลี่ยนเจ้าของไฟล์ (`chgrp` & `chown`):**
  - **User Private Group (UPG):** เวลาสร้าง User ใหม่บน Debian/Kali ระบบจะสร้าง **Primary Group ชื่อเดียวกับ User** ให้อัตโนมัติ (เช่น สร้าง `kali` ➔ ได้กลุ่ม `kali` ที่มีเราอยู่คนเดียว จึงเห็นเป็น `kali kali` ใน `ls -l`) เพื่อป้องกันไม่ให้ User อื่นในเครื่องแอบเข้าถึงไฟล์ของเราผ่านสิทธิ์ Group
  - **`chgrp` (`change group`):** ใช้เปลี่ยน **Group เจ้าของไฟล์/โฟลเดอร์** (คอลัมน์ 4 ของ `ls -l`) เพื่อให้คนในกลุ่มทำงานร่วมกันได้โดยไม่ต้องเปิดสิทธิ์ให้ `Others` (เช่น กลุ่ม `www-data`, `wireshark`, `sudo`) — *หากเราไม่ได้เป็นสมาชิกของกลุ่มปลายทางหรือไฟล์เป็นของ `root` ต้องใส่ `sudo chgrp`*
  - **`chown` (`change owner`):** ใช้เปลี่ยน **Owner (คอลัมน์ 3)** หรือเปลี่ยน **ทั้ง Owner และ Group พร้อมกัน** (`sudo chown <user>:<group> <file>`) — เติม `-R` (Recursive) เพื่อเปลี่ยนทั้งโฟลเดอร์และไฟล์ย่อยทั้งหมด
- **ตัวอย่างเครื่องมือที่สาธิต (`BlueDucky` — Bluetooth HID Keystroke Injection):**
  - **BlueDucky** คือเครื่องมือเจาะระบบไร้สายที่ใช้ช่องโหว่ **CVE-2023-45866** (กระทบ Android, Linux/BlueZ, macOS/iOS ที่ยังไม่ได้แพตช์)
  - **กลไกการทำงาน:** ใช้ **Bluetooth HID Protocol** ปลอมตัวเป็น **คีย์บอร์ดไร้สาย (Wireless Rubber Ducky)** แล้วลักลอบเชื่อมต่อเพื่อ **ฉีด Keystrokes (DuckyScript / คำสั่ง Terminal)** เข้าไปพิมพ์บนเครื่องเป้าหมาย **แบบไม่ต้อง Pair และไม่ต้องกดยืนยัน** (ขอแค่เปิด Bluetooth ทิ้งไว้ในระยะ) — เชื่อมโยงกับการเช็กสิทธิ์ `ls -l` / `chmod +x` เพื่อสั่งรันสคริปต์เครื่องมือหลังโหลดลงเครื่อง

### 💻 Essential Commands
```bash
# ตรวจสอบสิทธิ์ เจ้าของ ขนาด และเวลาแก้ไขของไฟล์แบบละเอียด
ls -l                          # แสดง 7 คอลัมน์มาตรฐาน (ขนาดเป็น Bytes)
ls -lh                         # Human-readable (แปลงขนาดเป็น KB/MB/GB)
ls -la                         # แสดงรวมไฟล์ซ่อน (ขึ้นต้นด้วย .)

# เปลี่ยนสิทธิ์ไฟล์ด้วย chmod (Octal 4-2-1 & Symbolic)
chmod 755 <filename>         # เช่น chmod 755 exploit.sh ➔ rwxr-xr-x (Owner=7 ทำได้ทุกอย่าง, Group/Others=5 อ่าน+รันได้แต่แก้ไม่ได้)
chmod 600 id_rsa               # rw------- (เฉพาะ Owner อ่าน/เขียนได้ — บังคับสำหรับ SSH Key)
chmod g+x <filename>           # Symbolic Mode: เพิ่มสิทธิ์ Execute (+) ให้เฉพาะ Group (g) โดยไม่กระทบสิทธิ์อื่น
chmod o-w <filename>           # Symbolic Mode: ถอดสิทธิ์ Write (-) ออกจาก Others (o)
chmod +x BlueDucky.py          # เพิ่มสิทธิ์ Execute (x) ให้สคริปต์รันได้ทันที (ไม่ต้องใช้ sudo ถ้าเราเป็น Owner)

# ค้นหา SUID Binaries ที่ root เป็นเจ้าของ (PrivEsc Hunting)
find / -user root -perm -4000 2>/dev/null   # หาทุกไฟล์ที่ root เป็นเจ้าของและเปิดบิต SUID (4000) · 2>/dev/null ซ่อน Permission denied

# เปลี่ยนกลุ่มและเจ้าของไฟล์ (chgrp / chown)
sudo chgrp <group> <filename>                # เปลี่ยน Group เจ้าของไฟล์ (คอลัมน์ 4 ใน ls -l)
sudo chown <user>:<group> <filename>         # เปลี่ยนทั้ง Owner และ Group พร้อมกันในคำสั่งเดียว (เติม -R เพื่อทำทั้งโฟลเดอร์)

# ตรวจสอบโมดูล Kernel ที่กำลังโหลดทำงานอยู่ทั้งหมด
lsmod

# ดูข้อมูลรายละเอียดของโมดูลเฉพาะเจาะจง
modinfo overlay

# โหลดโมดูลเข้า Kernel หรือถอดโมดูลออก
sudo modprobe <module_name>
sudo rmmod <module_name>
```

### 🧠 Feynman Takeaway & Reflection
#### 💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)
1. **`ls -l` 7 คอลัมน์ & กฎเลขคี่-เลขคู่ (`4-2-1`):** อ่านสิทธิ์ `User | Group | Others` จากค่า `r=4, w=2, x=1` ได้ทันทีทั้งแบบบวก Decimal และ Binary — จำง่ายๆ ว่า **ถ้ามี Execute (`x=1`) เลขหลักนั้นจะเป็น "เลขคี่" เสมอ (`1,3,5,7`)** และบน Directory สิทธิ์ `x` คือสิทธิ์ `cd` เข้าโฟลเดอร์
2. **แยกหน้าที่ `chmod` vs `chgrp` / `chown` + UPG:** `chmod` (`change mode`) เปลี่ยน *สิทธิ์การเข้าถึง* (ไม่ต้องใช้ `sudo` ถ้าเราเป็น Owner) ส่วน `chgrp` / `chown` เปลี่ยน *เจ้าของ* (`Owner` / `Group`) โดยปกติระบบสร้าง **User Private Group** ชื่อเดียวกับ User ให้เพื่อกันการเข้าถึงข้าม User
3. **SUID PrivEsc Enumeration (`-4000`):** `find / -user root -perm -4000 2>/dev/null` คือคำสั่งเปิดฉากหา Binary ที่ `root` เป็นเจ้าของและรันด้วยสิทธิ์ `root` ชั่วคราวได้ (นำไปเทียบ **GTFOBins** เพื่อหาทางแตกเป็น `root` Shell)

#### ⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)
1. **SUID (`4000`) ≠ Sticky Bit (`1000`):** การรัน Binary ด้วยสิทธิ์ `root` ชั่วคราวคือกลไกของ **SUID (`4000` / `s`)** (เช่น `passwd`, `sudo`) — ส่วน **Sticky Bit (`1000` / `t`)** ใช้กับ Directory สาธารณะอย่าง `/tmp` เพื่อกันคนอื่นลบไฟล์ของเรา
2. **`-perm -4000` ต้องมีขีด `-` เสมอ:** ถ้าขาดขีด `-` (`-perm 4000`) ระบบจะหาเฉพาะไฟล์ที่สิทธิ์เป็น `4000` เป๊ะๆ เท่านั้น ไม่เจอไฟล์อย่าง `4755`

---

## Module 06: Special Permissions & Text Processing
- **Status:** ✅ Completed
- **Core Concept:** Daemons & Process Control, พิชิต SUID (`4000`), SGID (`2000`), Sticky Bit (`1000`) และคำสั่งจัดการข้อความระดับเทพ (`awk`, `sed`, `grep`, `cut`, `sort`, `uniq`)

### 📝 Key Notes & Mindset
- **Daemons (Background Processes):**
  - **นิยาม:** โปรแกรม/เซอร์วิสที่รันทำงานอยู่ **เบื้องหลัง (Background)** ตลอดเวลาโดยไม่ผูกกับหน้าจอ Terminal โดยตรง — ชื่อมักลงท้ายด้วยตัว **`d`** (เช่น `sshd`, `httpd`, `mysqld`, `bluetoothd`, `systemd`)
  - **นัยสำคัญด้าน OffSec:**
    - **Attack Surface:** Network Service ที่เปิด Port รอรับการเชื่อมต่อ (Web, SSH, DB) ล้วนเป็น Daemon — ยิ่งเปิดทิ้งไว้มาก ช่องทางโจมตียิ่งเยอะ (เช็กด้วย `ss -tulpn` / `ps aux`)
    - **Privilege Escalation & Persistence:** Daemon จำนวนมากรันด้วยสิทธิ์ **`root`** หากมีช่องโหว่หรือตั้งค่าผิดพลาดจะใช้ไต่สิทธิ์ได้ทันที และมักถูกใช้เป็นจุดฝังตัวถาวร (Persistence) ผ่าน `systemd`
- **การตรวจสอบ Process ด้วย `ps` (`Process Status`):**
  - **`ps` vs `ps aux` vs `ps -ef`:** พิมพ์ `ps` เฉยๆ จะเห็นเฉพาะ Process ใน Terminal ปัจจุบัน — ต้องใช้ **`ps aux`** (`a`=ทุก User, `u`=แสดงชื่อ User/%CPU/%MEM, `x`=รวม Background Daemons ที่ไม่มี TTY) หรือ **`ps -ef`** (แสดง `PPID` เพื่อไล่ดู Parent Process ที่สร้างมันขึ้นมา)
  - **การถอดรหัสคอลัมน์ `STAT` ใน `ps aux` (`Ss`, `S`, `S+`, `I`, `R+`):**
    - *ตัวหลัก (State):* **`R`** = Running · **`S`** = Sleeping · **`I`** = **Idle Kernel Thread** (Kernel Thread ที่พักว่างอยู่) · **`D`** = รอ I/O · **`T`** = Stopped · **`Z`** = Zombie
    - *ตัวต่อท้าย (Modifier):* **`s`** (ตัวเล็ก) = **Session Leader** (ตัวแม่ของ Session/Daemon) · **`+`** = **Foreground** (รันอยู่หน้า Terminal ปัจจุบัน) · **`l`** = Multi-threaded · **`<`** / **`N`** = High / Low Priority
    - *ตัวอย่างที่พบบ่อย:* **`Ss`** (Daemon ตัวแม่รอรับงาน) · **`S`** (Worker ลูกที่รอ Request) · **`S+`** (โปรแกรมหน้า Terminal ที่รอ Input) · **`R+`** (ตัวคำสั่ง `ps aux` เองที่กำลังรันหน้าจอ)
  - **จุดส่องสาย OffSec:** ดูคอลัมน์ **`USER`** (Daemon ตัวไหนรันเป็น `root`), **`PID`** (ใช้สั่ง `kill`), และ **`COMMAND`** (บางครั้งพบรหัสผ่าน/Token ที่ถูกส่งผ่าน Command-line Arguments)
- **Baseline Awareness & Real-Time Monitoring (`top`):**
  - **กฎทองของการดูแลและเจาะระบบ (*"รู้ปกติ ➔ เห็นผิดปกติทันที"*):** ถ้าเข้าใจว่าสภาพปกติของเครื่อง (Baseline) มี Process/Daemon ตัวไหนรันอยู่บ้างและกินทรัพยากรเท่าไหร่ ทันทีที่มี **Malware, Cryptominer, หรือ Rogue Daemon** แปลกปลอมโผล่ขึ้นมา เราจะจับสังเกตได้ทันที
  - **`ps` vs `top`:** `ps aux` เป็น **ภาพนิ่ง (Snapshot)** ณ วินาทีที่รัน ส่วน **`top`** แสดงสถานะ **Real-time** (เรียงตามการกิน CPU/RAM, ดู Load Average, และกด `k` เพื่อ Kill PID หรือ `q` เพื่อออกได้ทันที) — ใช้คู่กับ `sudo systemctl start/status <service>` เพื่อเปิด-ตรวจ Daemon แล้วเช็กซ้ำด้วย `ps aux | grep <service>`
  - **ความหมายครบทั้ง 12 คอลัมน์ใน `top`:**

    | คอลัมน์ | ชื่อเต็ม | ความหมาย |
    |---|---|---|
    | **`PID`** | Process ID | รหัสประจำตัว Process (ใช้สั่ง `kill <PID>` หรือ `renice`) |
    | **`USER`** | User Owner | ชื่อผู้ใช้งานที่ Process นี้กำลังรันอยู่ภายใต้สิทธิ์นั้น (เช่น `root`, `www-data`, `kali`) |
    | **`PR`** | Priority | ลำดับความสำคัญที่ Kernel Scheduler ใช้จัดคิว CPU (ค่ายิ่งน้อยยิ่งได้คิวก่อน; `rt` = Real-time) |
    | **`NI`** | Nice Value | ค่าความ "ใจดี" (`-20` ถึง `+19`): **ติดลบ** = แย่ง CPU เก่ง (ต้องใช้ `sudo`) · **บวก** = ยอมหลีกทางให้ Process อื่น |
    | **`VIRT`** | Virtual Memory | พื้นที่หน่วยความจำเสมือนทั้งหมดที่ Process จองไว้ (รวม Shared Libs + Swap) |
    | **`RES`** | Resident Memory | **RAM จริง (Physical RAM)** ที่ Process กำลังใช้จริงอยู่ตอนนี้ (ตัวเลขที่ควรดูเวลาวัดการกิน RAM) |
    | **`SHR`** | Shared Memory | หน่วยความจำที่ Process สามารถแชร์ร่วมกับตัวอื่นได้ (เช่น `.so` libraries) |
    | **`S`** | Status | สถานะ: **`R`** (Running), **`S`** (Sleeping — ขอพักรอ Event/I/O และ **ตื่นเองได้** ปกติของ Daemon), **`D`** (รอ Disk/I/O), **`T`** (Stopped — **โดน `SIGSTOP` `19` หรือ `Ctrl+Z` แช่แข็ง ตื่นเองไม่ได้** ต้องปลุกด้วย `kill -18` / `fg`/`bg`), **`Z`** (Zombie) |
    | **`%CPU`** | CPU Usage | เปอร์เซ็นต์การใช้ CPU *(เครื่อง Multi-core สามารถเกิน 100% ได้ เช่น 4 Cores = สูงสุด 400%)* |
    | **`%MEM`** | Memory Usage | เปอร์เซ็นต์การใช้ **RAM จริง (`RES`)** เทียบกับ RAM ทั้งเครื่อง |
    | **`TIME+`** | CPU Time | เวลาสะสมทั้งหมดที่ Process นี้ใช้พลัง CPU ไปแล้ว (หน่วย `นาที:วินาที.เสี้ยววินาที` — ถ้า Process แปลกปลอมมี `TIME+` สูงผิดปกติมักเป็น Cryptominer/Scanner) |
    | **`COMMAND`** | Command Name | ชื่อโปรแกรมหรือคำสั่งที่กำลังรันอยู่ (กด `c` ใน `top` เพื่อสลับดู Path และ Arguments เต็ม) |
- **การปรับลำดับความสำคัญ CPU (`nice` & `renice`):**
  - **ช่วงค่า Nice (`-20` ถึง `+19`, ค่าเริ่มต้น = `0`):** ยิ่งเลข **ติดลบมาก (`-20`)** ยิ่ง "ใจร้าย" แย่ง CPU มาก่อน · ยิ่งเลข **เป็นบวกมาก (`+19`)** ยิ่ง "ใจดี" ยอมหลีกทางให้ Process อื่นใช้ CPU ก่อน
  - **`nice` (ใช้ตอนเปิด Process ใหม่):** กำหนดค่า Nice ตั้งแต่ตอนสั่งรันคำสั่ง เช่น `nice -n 10 <command>` (รันงานหนักแบบเบาๆ ไม่ให้เครื่องค้าง)
  - **`renice` (ใช้ปรับ Process ที่กำลังรันอยู่แล้ว):** เปลี่ยนค่า Nice ด้วย **`PID`** เช่น `renice +10 <PID>` หรือ `sudo renice -10 <PID>` *(User ธรรมดาปรับได้เฉพาะค่าบวกเพื่อลดความสำคัญของตัวเอง; การตั้งค่าติดลบเพื่อเร่งความสำคัญต้องใช้ **`sudo`** เสมอ)*
- **การส่งสัญญาณหยุดและควบคุม Process (`kill` Signals):**
  - คำสั่ง `kill` ไม่ได้แปลว่า "ฆ่าอย่างเดียว" แต่คือการ **ส่งสัญญาณ (Signal)** ไปยัง `PID` (ดูทั้งหมด 64 สัญญาณด้วย `kill -l`) — สัญญาณหลักที่ต้องจำ 5 ตัว:

    | เบอร์ | ชื่อ Signal | ผลลัพธ์การทำงาน | ใช้เมื่อไหร่ |
    |:---:|---|---|---|
    | **`1`** | **`SIGHUP`** (Hangup) | สั่งให้โปรแกรม **Reload Config ใหม่** โดยไม่ปิดตัว | แก้ Config Daemon (เช่น `sshd`, `nginx`) แล้วอยากให้โหลดค่าใหม่ทันที |
    | **`2`** | **`SIGINT`** (Interrupt) | ขัดจังหวะให้หยุด (**เหมือนกด `Ctrl + C`**) | หยุดงานที่กำลังรันอยู่แบบทันที |
    | **`3`** | **`SIGQUIT`** (Quit) | สั่งหยุดพร้อมสร้าง **Core Dump** (`Ctrl + \`) | ใช้ตอนต้องการเก็บข้อมูล Memory มา Debug |
    | **`15`** | **`SIGTERM`** (Terminate) | **ค่าเริ่มต้นของ `kill <PID>`** — ขอให้ปิดตัวอย่างสุภาพ | ให้โปรแกรมเซฟข้อมูลและปิด Connection ให้เรียบร้อยก่อนดับ *(ใช้ตัวนี้ก่อนเสมอ)* |
    | **`9`** | **`SIGKILL`** (Kill) | **Kernel บังคับดับทันที** (ห้ามจับ/ห้ามปฏิเสธ) | **ไม้ตายสุดท้าย** เมื่อโปรแกรมค้างจน `kill -15` เอาไม่อยู่ (เสี่ยงข้อมูลเสียหาย) |
    | **`19`** | **`SIGSTOP`** (Stop) | **แช่แข็ง/หยุด Process ชั่วคราว** (Kernel บังคับ ปฏิเสธไม่ได้) | หยุด Process น่าสงสัยกลางอากาศไว้ตรวจ Memory/Forensics ก่อนค่อยตัดสินใจฆ่า |
    | **`18`** | **`SIGCONT`** (Continue) | **ปลุก Process ให้รันต่อ** จากจุดที่ค้างไว้ | ใช้ปลุก Process ที่ถูกแช่ด้วย `SIGSTOP` (`19`) หรือ `Ctrl + Z` (`SIGTSTP` = `20`) |
    | **`11`** | **`SIGSEGV`** (SegFault) | แจ้งเตือน **เข้าถึง Memory ผิดกฎหมาย** (Segmentation Fault) | พบประจำตอนทำ **Fuzzing / Buffer Overflow** (สัญญาณว่าเราทำ Memory ของโปรแกรมพังได้แล้ว) |
  - **⚠️ กับดัก Zombie Process (`Z` / `defunct`):** **`kill -9` ฆ่า Zombie Process ไม่ได้!** เพราะ Zombie คือ Process ที่ *ตายไปแล้ว* เหลือแค่ Exit Status รอให้ **Parent Process (`PPID`)** มาเก็บซาก — วิธีแก้คือหา `PPID` (`ps -ef | grep defunct`) แล้ว **`kill` ตัว Parent (`PPID`)** แทน (`systemd` PID 1 จะเข้ามาเก็บกวาดให้ทันที)
  - **`kill` vs `killall` vs `pkill`:** `kill` รับค่าเป็น **`PID`** (ฆ่าทีละตัว) · **`killall <name>`** รับค่าเป็น **ชื่อโปรแกรมตรงๆ** เพื่อส่ง Signal กวาดทุก Process ที่มีชื่อนั้นพร้อมกัน (เช่น `sudo killall apache2`) · **`pkill <pattern>`** คล้าย `killall` แต่รองรับ **Partial Match / Flag `-f`** จับคู่จาก Command-line เต็ม *(ระวัง: `sudo killall python3` จะฆ่าสคริปต์ Python ทุกตัวบนเครื่อง)*
- **Job Control — Foreground vs Background (`&`, `jobs`, `fg`, `bg`):**
  - **`mousepad` (Foreground ปกติ):** เปิดโปรแกรมแล้วยึด Terminal ไว้ ทำให้พิมพ์คำสั่งอื่นต่อไม่ได้จนกว่าจะปิดหน้าต่างโปรแกรม
  - **`mousepad &` / `sudo myhackingscript &` (Background):** เติม **`&`** ท้ายคำสั่งเพื่อโยนงานไปรันเบื้องหลัง และ **คืน Prompt Terminal ให้ใช้งานต่อได้ทันที** *(ข้อควรระวัง: หาก `sudo` ยังไม่เคยใส่รหัสผ่านใน Session นั้น การโยน `sudo ... &` ไปเบื้องหลังอาจค้างรอรับรหัสผ่าน — ให้รัน `sudo -v` ยืนยันรหัสก่อน)*
  - **ดึงกลับ/สลับงาน (`jobs`, `fg`, `bg`, `Ctrl+Z`):** ใช้ `jobs` ดูเลขงานที่รันเบื้องหลัง (`[1]`), ใช้ **`fg`** (เช่น `fg %1` หรือ `fg mousepad`) ดึงงานกลับมา Foreground, หรือกด `Ctrl + Z` แล้วพิมพ์ `bg` เพื่อโยนงานที่ค้างหน้าจอไปรันเบื้องหลังแทน
- **การเข้าถึงระยะไกลอย่างปลอดภัยด้วย SSH (`Secure Shell` · TCP Port `22`):**
  - **กลไก:** โปรโตคอลเข้ารหัส (Encrypted) สำหรับควบคุม Terminal ระยะไกลและโอนไฟล์ (`scp` / `sftp`) ใช้แทน **Telnet** (ซึ่งส่งข้อมูลและรหัสผ่านแบบ Plaintext จนโดน Sniff ด้วย Wireshark ได้ง่าย)
  - **Client (`ssh`) vs Daemon (`sshd`):** ฝั่งเครื่องเราใช้คำสั่ง `ssh <user>@<ip>` (Client) วิ่งไปหา Daemon **`sshd`** ที่เปิดรับการเชื่อมต่อบน **Port 22** ของเครื่องปลายทาง (ไฟล์ตั้งค่าหลักอยู่ที่ `/etc/ssh/sshd_config`)
  - **OffSec & Hardening:** ใช้เป็นช่องทาง Remote Access หลักเมื่อยึด Credential หรือ **SSH Private Key (`~/.ssh/id_rsa`)** ของเป้าหมายได้ — ฝั่งป้องกันควรปิด Root Login (`PermitRootLogin no`) และเปลี่ยนจากรหัสผ่านเป็น **SSH Key-based Authentication** เพื่อกัน Hydra/Brute-force
- **การตั้งเวลาทำงานล่วงหน้า (`at` vs `cron`):**
  - **`at` (รันครั้งเดียวในเวลาที่กำหนด — One-shot):** ใช้ตั้งเวลาให้โปรแกรมหรือสคริปต์ทำงาน **ครั้งเดียว** ในอนาคต (ติดตั้งด้วย `sudo apt install at` และเปิด Daemon `atd`) — พิมพ์ `at 9:00pm` ➔ ใส่คำสั่ง ➔ กด **`Ctrl + D`** เพื่อบันทึก (`Ctrl + C` = ยกเลิกไม่บันทึก; ดูคิวด้วย `atq`, ลบด้วย `atrm <id>`)

    | รูปแบบคำสั่ง (`Time format`) | ความหมาย (`Meaning`) |
    |---|---|
    | `at 7:20pm` | รันเวลา 19:20 น. ของวันนี้ |
    | `at 7:20pm June 25` / `at 7:20pm 06/25/2019` | รันเวลา 19:20 น. ของวันที่ระบุ |
    | `at noon` / `at midnight` | รันตอนเที่ยงวัน (12:00) / เที่ยงคืน (00:00) |
    | `at noon June 25` | รันตอนเที่ยงวันของวันที่ระบุ |
    | `at tomorrow` | รันวันพรุ่งนี้ (เวลาเดียวกับตอนนี้) |
    | `at now + 20 minutes` / `at now + 10 hours` | รันในอีก 20 นาที / 10 ชั่วโมงข้างหน้า |
    | `at now + 5 days` / `at now + 3 weeks` | รันในอีก 5 วัน / 3 สัปดาห์ข้างหน้า |
  - **`cron` (`crontab -e` — รันซ้ำเป็นประจำ):** ใช้ตั้งงานที่ทำซ้ำตามรอบเวลาโดย Daemon `cron` / `crond` (แก้ของตัวเองด้วย `crontab -e`, ดูรายการด้วย `crontab -l`, ดูของระบบที่ `/etc/crontab`)
    - **วิธีเปิด–ปิดใช้งาน:** *ระดับรายบรรทัด:* เปิดไฟล์ด้วย `crontab -e` แล้วใส่ **`#`** หน้าบรรทัดเพื่อปิดชั่วคราว (ลบ `#` เพื่อเปิดใหม่) หรือลบทั้งหมดด้วย `crontab -r` · *ระดับ Service ทั้งระบบ:* เปิด/ปิด Daemon ด้วย `sudo systemctl start/stop cron` (ตั้งเปิดถาวรตอนบูต: `sudo systemctl enable --now cron`)
    - **โครงสร้าง 5 ช่องเวลา (`m h dom mon dow <command>`):** เรียงจาก **นาที (0–59) | ชั่วโมง (0–23) | วันที่ (1–31) | เดือน (1–12) | วันในสัปดาห์ (0–7)** — เช่น `*/5 * * * *` (ทุก 5 นาที), `0 2 * * *` (ทุกวันตี 2), หรือใช้ `@reboot` (ทุกครั้งที่บูตเครื่อง)
    - **นัยสำคัญด้าน OffSec:** ทั้ง `cron` และ `at` ใช้เป็นกลไก **Persistence** (เช่น `@reboot`) และเป็นจุดเช็ก **Privilege Escalation** ยอดนิยม (ส่อง `/etc/crontab` และ `/etc/cron.d/` หาก `root` ตั้งเวลาให้รันสคริปต์ที่ User ธรรมดาเขียนทับได้ ก็ยัด Reverse Shell รอรับสิทธิ์ `root` ทันที)
- **Metasploit Framework & PostgreSQL Daemon (`msfconsole`):**
  - **ความเชื่อมโยงกับ Daemons:** **Metasploit** (สุดยอด Exploitation Framework สาย OffSec) อาศัย **PostgreSQL Daemon (`postgresql`)** ทำงานเบื้องหลังเพื่อเก็บฐานข้อมูล Targets, Services, และ Credentials ทำให้ค้นหา Exploit และเชื่อมผลสแกน (เช่น Nmap) ได้รวดเร็วมาก
  - **ลำดับการเปิดใช้งาน:** เปิด Daemon `sudo systemctl start postgresql` ➔ (ครั้งแรก) `sudo msfdb init` ➔ รัน `msfconsole` แล้วเช็กสถานะ DB ด้วย `db_status`
- **RF & Hardware Hacking (`SDR` vs `Flipper Zero`):**
  - **SDR (Software Defined Radio):** วิทยุที่ย้ายหน้าที่ประมวลผลคลื่น (Filter, Modulate/Demodulate) มาทำใน **ซอฟต์แวร์** ทำให้ฮาร์ดแวร์ตัวเดียวรับ-ส่งคลื่นได้กว้างมาก (เช่น **RTL-SDR** สำหรับดักฟัง/วิเคราะห์ หรือ **HackRF One** สำหรับทั้งรับและส่ง — ครอบคลุม 1 MHz–6 GHz เช่น รีโมท 433 MHz, ADS-B, GPS, GSM) ใช้คู่กับเครื่องมือบน Linux อย่าง `gqrx`, `GNU Radio`, `rtl_433`, `urh` *(มักรันบน Linux Bare-metal เพื่อลด Latency)*
    - *Satellite & RF Hacking:* ใช้ **SDR + Linux** (`SatDump` / `GNU Radio`) ดักรับ-ถอดรหัสสัญญาณ **ดาวเทียมพยากรณ์อากาศ (NOAA)**, **Iridium/Inmarsat (L-band)** หรือทดสอบ **GPS Spoofing (1575.42 MHz)** ในแล็บปิด/Faraday Cage *(Flipper Zero ทำไม่ได้เพราะจำกัดแค่ Sub-GHz ระยะใกล้)*
  - **Flipper Zero:** อุปกรณ์พกพาสาย Physical/RF Pentesting (Sub-GHz, RFID/NFC, Infrared, BadUSB, GPIO) — **จุดเด่น:** พกง่าย Capture & Replay สัญญาณรีโมท/คีย์การ์ดได้ทันที · **ข้อจำกัดเทียบ SDR:** ช่วงความถี่แคบกว่า (เน้น Sub-GHz) และวิเคราะห์สัญญาณดิบ (I/Q Spectrum) ได้ไม่ลึกเท่า HackRF/GNU Radio บน Linux

### 📝 Special Permissions Matrix
| Bit | Name | Octal | Effect on Execution | Privilege Escalation Value |
| :---: | :--- | :---: | :--- | :--- |
| **SUID** | Set User ID | `4000` | รันโปรแกรมด้วยสิทธิ์ของเจ้าของไฟล์ (เช่น root) | ⭐⭐⭐⭐⭐ ล่าสุดยอดช่องโหว่ PrivEsc |
| **SGID** | Set Group ID | `2000` | รันโปรแกรมด้วยสิทธิ์ของกลุ่มเจ้าของไฟล์ | ⭐⭐⭐ ยึดสิทธิ์ระดับกลุ่ม |
| **Sticky**| Sticky Bit | `1000` | ลบไฟล์ได้เฉพาะเจ้าของเท่านั้น (เช่น `/tmp`) | ⭐ ป้องกันการแอบลบไฟล์คนอื่น |

### 💻 SUID Hunt & Text Manipulation Commands
```bash
# ตรวจสอบ Process & Daemons ที่กำลังรันอยู่ (Process Status)
ps                             # แสดงเฉพาะ Process ใน Terminal ปัจจุบัน
ps aux                         # แสดง Process ทั้งหมดในระบบรวม Daemons (สไตล์ BSD — ใช้บ่อยสุด)
ps -ef                         # แสดง Process ทั้งหมดพร้อม PPID (Parent PID)
ps aux | grep [s]shd           # กรองหาเฉพาะ Daemon ที่ต้องการโดยซ่อนบรรทัด grep เอง
sudo systemctl start apache2   # เปิด Service/Daemon apache2 แล้วเช็กซ้ำด้วย ps aux | grep apache2
sudo systemctl stop apache2    # ปิด Service/Daemon apache2 อย่างสุภาพผ่าน systemd
top                            # ดู Process และการใช้ CPU/RAM แบบ Real-time (กด q เพื่อออก, k เพื่อ Kill PID)
nice -n 10 <command>           # สั่งรันโปรแกรมใหม่พร้อมกำหนดค่า Nice (เช่น +10 ให้รันเบาๆ ไม่แย่ง CPU)
sudo renice -10 <PID>          # ปรับค่า Nice (NI) ของ Process ที่กำลังรันอยู่ (-20 ถึง +19 · ค่าติดลบต้องใช้ sudo)
kill -l                        # แสดงรายชื่อ Signals ทั้งหมดในระบบ
kill <PID>                     # ส่ง SIGTERM (15) ขอให้ปิดตัวอย่างสุภาพ (ค่าเริ่มต้น)
kill -1 <PID>                  # ส่ง SIGHUP (1) สั่ง Daemon Reload Config ใหม่โดยไม่ปิดตัว
kill -9 <PID>                  # ส่ง SIGKILL (9) บังคับดับทันทีเมื่อค้างสนิท (ใช้เป็นทางเลือกสุดท้าย)
sudo killall <process_name>    # ส่ง Signal (ค่าเริ่มต้น -15) ไปยังทุก Process ที่มีชื่อตรงกัน (เช่น sudo killall apache2)
pkill -f "<pattern>"           # ค้นหาและฆ่า Process จากข้อความใน Command-line เต็ม (ไม่ต้องตรงชื่อเป๊ะ)

# Job Control (รันโปรแกรม/สคริปต์เบื้องหลังด้วย &)
mousepad &                     # เปิด GUI Editor แบบรันเบื้องหลัง (คืน Terminal ให้พิมพ์ต่อได้ทันที)
sudo ./myhackingscript &       # รันสคริปต์ OffSec เบื้องหลัง (แนะนำรัน sudo -v ก่อนหากยังไม่เคยใส่รหัสผ่าน)
jobs                           # ดูรายการงานเบื้องหลังทั้งหมดใน Terminal นี้
fg %1                          # ดึงงานหมายเลข 1 (หรือ fg mousepad) กลับมาหน้า Terminal (Foreground)

# การเชื่อมต่อระยะไกลด้วย SSH (TCP Port 22)
sudo systemctl start ssh       # เปิด SSH Daemon (sshd) เพื่อรับการเชื่อมต่อจากระยะไกล
ssh <user>@<target_ip>         # รีโมทเข้า Shell ของเครื่องเป้าหมาย (เพิ่ม -p <port> หากไม่ได้ใช้พอร์ต 22)
ssh -i id_rsa <user>@<ip>      # ล็อกอินด้วย SSH Private Key (ต้องตั้งสิทธิ์ chmod 600 id_rsa ก่อนเสมอ)
scp file.txt <user>@<ip>:/tmp/ # โอนไฟล์ข้ามเครื่องผ่านช่องทางเข้ารหัสของ SSH

# ตั้งเวลาทำงานล่วงหน้าแบบครั้งเดียวด้วย at (และ atd)
sudo apt install at            # ติดตั้งแพ็กเกจ at (มาพร้อม Daemon atd)
at 9:00pm                      # เข้าสู่ prompt at> แล้วพิมพ์คำสั่ง เช่น /home/kali/<script.sh>
# -> กด Ctrl + D (EOF) เพื่อ "บันทึกคิว" · กด Ctrl + C เพื่อ "ยกเลิกไม่บันทึก"
at 7:20pm July 4               # ระบุเวลา + วันที่ (หรือใช้ตัวเลข: at 7:20pm 06/25/2019)
at noon July 4                 # ใช้คีย์เวิร์ดเวลาได้: noon (เที่ยงวัน), midnight (เที่ยงคืน), tomorrow (พรุ่งนี้)
at now + 3 hours               # ตั้งเวลาแบบนับจากปัจจุบัน (minutes / hours / days / weeks)
atq                            # ดูรายการคิวงาน at ที่รอทำงานอยู่
atrm <job_id>                  # ยกเลิกคิวงาน at ตามหมายเลข ID

# ตั้งเวลาทำงานซ้ำตามรอบด้วย crontab (m h dom mon dow command)
crontab -e                     # แก้ไขตาราง cron ของ User (ใส่ # หน้าบรรทัดเพื่อปิดชั่วคราว · เซฟ nano: Ctrl+O, Enter, Ctrl+X)
crontab -l                     # แสดงรายการ cron jobs ของ User ปัจจุบัน
crontab -ri                    # ลบ cron jobs ทั้งหมดของ User ปัจจุบัน (ใส่ -i เพื่อให้ถามยืนยันก่อนลบ)
sudo systemctl enable --now cron  # เปิด Daemon cron ทันทีและให้รันอัตโนมัติทุกครั้งที่บูต (ปิดด้วย stop / disable)
cat /etc/crontab               # ส่อง System-wide cron jobs (จุดตรวจหา PrivEsc ของ root)

# เปิด Database Daemon สำหรับ Metasploit Framework
sudo systemctl start postgresql # เปิด PostgreSQL Daemon ให้ Metasploit ใช้งานฐานข้อมูล
sudo msfdb init                 # สร้างฐานข้อมูล Metasploit (ทำครั้งแรกครั้งเดียว)
msfconsole                      # เข้าสู่ Metasploit Console (เช็กการเชื่อม DB ด้วย db_status)

# [คำสั่งระดับตำนาน] ค้นหา SUID Binaries ที่ Root เป็นเจ้าของทั้งหมดในเครื่อง
find / -perm -u=s -type f 2>/dev/null

# Text Parsing: กรองเฉพาะ Username และ Shell จาก /etc/passwd
cut -d: -f1,7 /etc/passwd | grep "/bin/bash"

# AWK: คัดเลือกเฉพาะคอลัมน์ IP และ Port จากผลลัพธ์
ss -ant | awk '{print $4, $5}'

# SED: ค้นหาและแทนที่ข้อความในไฟล์ทันที
sed -i 's/DEBUG=True/DEBUG=False/g' config.env
```

### 🧠 Feynman Takeaway & Reflection
#### 💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)
1. **Baseline Awareness & Process Inspection (`ps aux` + `top`):** *"รู้ปกติ ➔ เห็นผิดปกติทันที"* — ใช้ `ps aux` ดู Snapshot รวม Daemons (ถอดรหัส `STAT`: `Ss`, `S+`, `I`, `R+`) และใช้ `top` (12 คอลัมน์) เฝ้าดู Real-time โดยโฟกัสที่ **`RES`** (RAM จริง) และ **`TIME+`** (เวลา CPU สะสมเพื่อจับ Cryptominer/Scanner)
2. **Process Control (`nice`/`renice` · `kill` · `&` / `fg`):** คุมคิว CPU ด้วย `nice`/`renice` (`-20` ถึง `+19`), สื่อสารกับ Process ด้วย `kill` Signals (`1` Reload, `2` Ctrl+C, `15` Graceful, `9` Force, `19`/`18` Stop/Cont, `11` SegFault) และสลับงานหน้า-หลังด้วย `&`, `jobs`, `fg`, `bg`
3. **Remote Access, Scheduling, Daemons & RF (`ssh` · `at`/`cron` · `msfconsole` · `SDR`/`Flipper Zero`):** ใช้ `ssh` (Port 22) เข้าควบคุมเครื่องแบบเข้ารหัส, ตั้งเวลารันงานครั้งเดียวด้วย `at` (`Ctrl+D` เซฟ) หรือเป็นรอบด้วย `cron` (จุดตรวจ Persistence/PrivEsc), เปิด `postgresql` Daemon คู่กับ `msfconsole`, และเข้าใจความต่างระหว่าง **Flipper Zero** (พกพา Replay) vs **SDR** (วิเคราะห์ I/Q Spectrum ระดับลึกบน Linux)

#### ⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)
1. **Zombie (`Z`) & `S` vs `T`:** `kill -9` ฆ่า Zombie ไม่ได้ ต้องไป `kill` ที่ **Parent (`PPID`)** แทน — และ `S` (Sleeping — ตื่นเองได้เมื่อมี I/O) ต่างจาก `T` (Stopped — โดน `SIGSTOP` `19` แช่แข็ง ตื่นเองไม่ได้ ต้องปลุกด้วย `18` `SIGCONT` หรือ `fg`/`bg`)
2. **`sudo ... &` ใน Background:** หากยังไม่เคยยืนยันรหัสผ่าน `sudo` ใน Session นั้น การโยน `sudo script &` ไปเบื้องหลังจะค้างรอรับรหัสผ่าน — ให้รัน `sudo -v` ก่อนเสมอ

---

## Module 07: Bootloader & Partitioning Mechanics
- **Status:** ✅ Completed
- **Core Concept:** กระบวนการ Boot ของ Linux: BIOS/UEFI $\rightarrow$ GRUB2 $\rightarrow$ Kernel (`vmlinuz`) $\rightarrow$ Initramfs $\rightarrow$ Systemd และการทำ Dual Boot Windows + Linux อย่างปลอดภัย

### 📝 Key Notes & Mindset
- **Linux Boot Chain (5 ขั้นตอนจากกดปุ่ม Power ถึง Login):**
  1. **`BIOS / UEFI`:** ตรวจเช็กฮาร์ดแวร์ (**POST**) แล้ววิ่งไปอ่าน Bootloader จาก **EFI System Partition (ESP · `/boot/efi`)**
  2. **`GRUB2` (Grand Unified Bootloader v2):** แสดงเมนูเลือก OS / Kernel — สามารถกดปุ่ม **`e`** เพื่อแก้ไข Kernel Boot Parameters ชั่วคราวก่อนบูตได้
  3. **`Kernel (vmlinuz)`:** โหลดแกนกลางของ Linux OS เข้าสู่หน่วยความจำ (RAM)
  4. **`initramfs` (Initial RAM Filesystem):** ระบบไฟล์จำลองชั่วคราวใน RAM ทำหน้าที่โหลด Driver ของดิสก์/RAID/Encryption เพื่อให้ Kernel Mount Root Filesystem (`/`) จริงได้
  5. **`systemd (PID 1)`:** Process ตัวแรกของ Userspace ที่ปลุก Daemons, Mount Filesystem และเปิดหน้า Login ทั้งหมด
- **MBR vs GPT Partitioning & โครงสร้าง Partition หลัก:**

  | หัวข้อ | MBR (Legacy BIOS) | GPT (UEFI — มาตรฐานปัจจุบัน) |
  |---|---|---|
  | **ขีดจำกัดขนาดดิสก์** | สูงสุด **2 TB** | มากกว่า 2 TB ได้ (ระดับ ZB) |
  | **จำนวน Partition** | สูงสุด **4 Primary** (หรือ Extended) | สูงสุด **128 Partitions** (ใน Windows/Linux ทั่วไป) |
  | **ที่เก็บ Bootloader** | 512 Bytes แรกของดิสก์ (โดนเขียนทับง่าย) | **EFI System Partition (FAT32 · `/boot/efi`)** แยกเก็บไฟล์ `.efi` ของแต่ละ OS เป็นโฟลเดอร์ (`Microsoft/`, `ubuntu/`, `kali/`) |

  - **Partition หลักที่ควรรู้จัก:** **`/boot/efi`** (ESP · FAT32 สำหรับ UEFI), **`/`** (Root · `ext4` ที่อยู่ของ OS), **`/home`** (แยกเก็บข้อมูลส่วนตัว — รีลง OS ใหม่ข้อมูลไม่หาย), และ **`swap`** (พื้นที่ดิสก์เสริม RAM ยามเต็ม)
- **ขั้นตอนเตรียมความพร้อมก่อนทำ Dual Boot (Pre-flight Checks):**
  - **Backup ข้อมูลสำคัญก่อนเสมอ:** การปรับขนาด Partition มีความเสี่ยงต่อข้อมูลหากไฟดับหรือพลาดขั้นตอน
  - **ปิด BitLocker บน Windows ก่อน (บังคับ):** เข้า `Control Panel → System and Security → BitLocker Drive Encryption` แล้วสั่ง Turn Off ให้เรียบร้อย — หากเปิด BitLocker ค้างไว้ ตัวติดตั้ง Linux จะอ่าน/ปรับขนาด Partition ไม่ได้
  - **ปิด Fast Startup บน Windows (แนะนำ):** ป้องกันไม่ให้ Windows ล็อก Partition NTFS แบบ Hibernate จน Linux เข้าไปอ่าน-เขียนไม่ได้
  - **Secure Boot:** ไม่จำเป็นต้องปิด (Ubuntu LTS รองรับ Secure Boot คู่กับ Windows 11 ได้ตามปกติ)
  - **สเปกขั้นต่ำ (Ubuntu Desktop 26.04 LTS):** CPU Dual-core 2 GHz+, RAM 6 GB, พื้นที่ว่างอย่างน้อย 25 GB (แนะนำแบ่ง 100–500 GB หากใช้งานจริงจัง)
- **วิธีการสร้างสื่อติดตั้งและแบ่งพื้นที่ Disk (USB & Partitioning):**
  1. **สร้าง Bootable USB:** โหลดไฟล์ `.iso` ให้ตรงสถาปัตยกรรม (`x64` Intel/AMD หรือ `ARM`) แล้วเขียนลง Flash Drive ด้วย **Rufus** — เลือก **`ISO Mode`** เป็นหลัก *(หากบูตไม่ผ่านให้ลองเขียนใหม่ด้วย **`DD Image Mode`**)*
  2. **แบ่งพื้นที่ Disk ล่วงหน้าบน Windows (`Disk Management`):** คลิกขวาปุ่ม Start → `Disk Management` → จด/แคปโครงสร้าง Partition เดิม (`System EFI`, `NTFS`, `Recovery`) → คลิกขวาที่ไดรฟ์ Windows (NTFS) → **`Shrink Volume`** เพื่อสร้างพื้นที่ว่าง (**Unallocated Space**) รอไว้ให้ Linux
- **ขั้นตอนบูตเข้าตัวติดตั้งและวาง Bootloader (`GRUB2`):**
  1. **เข้า Boot Device Menu แบบไม่ต้องเดาปุ่ม BIOS:** บน Windows ให้กด **`Shift` ค้างไว้แล้วกด `Restart`** ➔ เลือก **`Use a device`** ➔ เลือก USB Flash Drive *(หรือกดปุ่ม BIOS/Boot Menu ประจำเครื่อง เช่น `Esc`, `F12`, `F2`)*
  2. **ตั้งค่าตัวติดตั้ง (Installer):** เลือก *Interactive Installation* → ติ๊กติดตั้ง *Third-party software for graphics and Wi-Fi hardware* → ในหน้า Disk Setup ให้เลือก **`Install Ubuntu alongside Windows Boot Manager`** *(⚠️ ห้ามเลือก Erase entire disk เพราะจะล้าง Windows ทิ้งทั้งลูก)*
  3. **หลังติดตั้งเสร็จ (GRUB2 Dual Boot):** ถอด USB ออกแล้วกด `Enter` เครื่องจะบูตเข้าเมนู **GRUB2** ที่มีทั้ง **Ubuntu** และ **Windows Boot Manager** ให้เลือกสลับ OS ได้ทุกครั้งที่เปิดเครื่อง
- **OffSec & Hardening มุม Physical Security (GRUB2 Attack & Defense):**
  - **GRUB2 Root Shell Bypass:** หากเครื่อง Linux ไม่ได้ตั้ง **LUKS Full Disk Encryption** และไม่ได้ล็อกรหัสผ่าน GRUB — ผู้ที่เข้าถึงหน้าเครื่องได้สามารถกด **`e`** ในเมนู GRUB2, เปลี่ยน `ro` เป็น `rw` และเติม **`init=/bin/bash`** ท้ายบรรทัด `linux` แล้วกด `Ctrl+X` เพื่อบูตเข้า **Root Shell ทันทีโดยไม่ต้องรู้รหัสผ่าน**
  - **การป้องกัน:** ตั้งรหัสผ่าน GRUB2 และเปิดใช้งาน **Full Disk Encryption (LUKS)** สำหรับเครื่องทำงานจริง

### 💻 Essential Commands
```bash
# ดูรายการพาร์ติชันดิสก์และ Filesystem Type (ตรวจสอบ EFI, NTFS, ext4)
lsblk -f

# ดู Partition Table แบบละเอียด (MBR vs GPT)
sudo fdisk -l

# ตรวจสอบลำดับและรายการบูตของ UEFI Firmware
efibootmgr -v

# อัปเดตการตั้งค่า GRUB2 Bootloader (เช่น หลังแก้ /etc/default/grub หรือตรวจหา OS อื่นด้วย os-prober)
sudo update-grub
```

### 🧠 Feynman Takeaway & Reflection
#### 💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)
1. **Boot Chain 5 ขั้น (`UEFI` ➔ `GRUB2` ➔ `Kernel` ➔ `initramfs` ➔ `systemd`):** เข้าใจลำดับส่งไม้ต่อตั้งแต่ Firmware ตรวจฮาร์ดแวร์จนถึง PID 1 — ถ้าบูตพังที่ขั้นไหน (Bootloader หาย, Mount `/` ไม่ได้, Service ค้าง) จะไล่แก้ได้ถูกจุดทันที
2. **GPT + ESP (`/boot/efi`) ทำให้ Dual Boot สะอาดกว่ายุค MBR:** UEFI เก็บไฟล์ `.efi` ของแต่ละ OS แยกเป็นโฟลเดอร์ใน FAT32 เดียวกันได้โดยไม่เหยียบกัน (ต่างจาก MBR ที่ต้องเขียนทับ Boot Sector 512 Bytes)
3. **ความปลอดภัยระดับ Physical (`BitLocker` / `LUKS` / `GRUB Password`):** ก่อนทำ Dual Boot ต้องปิด BitLocker เพื่อปรับ Partition ได้ แต่บนเครื่องใช้งานจริงต้องมี Disk Encryption (LUKS) + รหัสผ่าน GRUB เพื่อกันการกด `e` เติม `init=/bin/bash` เข้า Root Shell

#### ⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)
1. **Windows Update สลับ Boot Order:** หลัง Windows อัปเดตใหญ่ บางครั้ง UEFI จะดึง Windows Boot Manager ขึ้นอันดับ 1 ทับ GRUB2 — แก้ได้โดยเข้าไปสลับลำดับใน BIOS หรือใช้ `efibootmgr`
2. **ห้ามข้าม Backup & ตรวจตัวเลือก Disk ใน Installer:** ห้ามกด *Erase entire disk* ในหน้าติดตั้ง Ubuntu เด็ดขาดหากทำ Dual Boot ให้เลือก **`Install alongside Windows Boot Manager`** เสมอ

---

## Module 08: Shell History Audit & Forensic Control
- **Status:** ✅ Completed
- **Core Concept:** การเรียกใช้และค้นหาประวัติคำสั่ง Shell (`history`, `!<num>`, `sudo !!`, `Ctrl + R`), การป้องกันไม่ให้บันทึกรหัสผ่าน, และหลักการสืบค้นด้าน Forensics

### 📝 Key Notes & Mindset
- **การเรียกใช้และค้นหาประวัติคำสั่งอย่างรวดเร็ว (Speed & Recall):**
  - **`history`:** แสดงรายการคำสั่งที่เคยรันทั้งหมดพร้อมเลขลำดับ (บันทึกถาวรใน `~/.bash_history` หรือ `~/.zsh_history`)
  - **`!<number>` (Event Designator):** รันคำสั่งซ้ำตามหมายเลขลำดับทันทีโดยไม่ต้องพิมพ์ใหม่ (เช่น `!227`)
  - **`sudo !!` (Bang-Bang):** รันคำสั่งล่าสุดซ้ำพร้อมเติม `sudo` นำหน้า — แก้ปัญหาเวลาลืมพิมพ์ `sudo` แล้วเจอ `Permission denied`
  - **`Ctrl + R` (Reverse-i-Search):** ค้นหาคำสั่งเก่าแบบ Real-time จากคำสำคัญ (กด `Ctrl + R` ซ้ำเพื่อย้อนดูรายการที่เก่ากว่า, กด `Enter` เพื่อรัน, หรือกด `→` เพื่อดึงมาแก้ไขก่อนรัน)
- **OffSec, Credential Hunting & Forensic Control:**
  - **ฝั่งบุก (Post-Exploitation Recon):** หลังยึดเครื่องได้ให้ตรวจสอบ `~/.bash_history`, `~/.zsh_history`, และ `/root/.bash_history` ทันที มักพบรหัสผ่าน, Database Credentials, Token, หรือ Internal Host ที่แอดมินเผลอพิมพ์ไว้ในคำสั่ง
  - **ฝั่งป้องกัน & OPSEC Hygiene:**
    - `HISTCONTROL=ignorespace` (หรือ `ignoreboth`): คำสั่งที่ขึ้นต้นด้วย **เว้นวรรค 1 เคาะ** จะไม่ถูกบันทึกลง History
    - `set +o history` (Bash) หรือ `unset HISTFILE`: ปิดการบันทึก History ใน Session ปัจจุบันชั่วคราว
    - **Bash vs Zsh Persistence Trap:** ปกติ Bash เก็บ History ใน RAM แล้วค่อยเขียนลงไฟล์ตอน `exit` (หาก Session ถูก `kill -9` อาจไม่ลงไฟล์) — แต่ **Zsh บน Kali รุ่นใหม่** มักเปิด `INC_APPEND_HISTORY` ทำให้เขียนลง `~/.zsh_history` ทันทีหลังจบทุกคำสั่ง

### 💻 Essential Commands
```bash
# เรียกดูและรันคำสั่งย้อนหลังอย่างรวดเร็ว
history                        # แสดงประวัติคำสั่งทั้งหมดพร้อมเลขลำดับ
!<number>                      # รันคำสั่งตามหมายเลขใน history ทันที (เช่น !227)
sudo !!                        # รันคำสั่งล่าสุดซ้ำพร้อมสิทธิ์ sudo
history | grep -i "ssh"        # ค้นหาคำสั่งที่เคยพิมพ์ (กด Ctrl + R เพื่อ Reverse Search แบบ Interactive)

# ตั้งค่าไม่ให้บันทึกคำสั่งที่ขึ้นต้นด้วยเว้นวรรค (Bash)
export HISTCONTROL=ignorespace

# ปิดไม่ให้บันทึก History ชั่วคราวใน Session ปัจจุบัน
set +o history                 # ปิดบันทึก (เปิดกลับด้วย set -o history)
unset HISTFILE                 # ไม่เขียน History ลงไฟล์เมื่อปิด Session

# ล้างประวัติคำสั่งใน Session ปัจจุบัน (Bash)
history -c && history -w       # ล้างใน RAM (-c) แล้วเขียนทับไฟล์ (-w)
```

### 🧠 Feynman Takeaway & Reflection
#### 💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)
1. **Terminal Velocity (`!<num>` · `sudo !!` · `Ctrl + R`):** ไม่ต้องพิมพ์คำสั่งยาวๆ ซ้ำหรือกดลูกศรขึ้นย้ำหลายสิบครั้ง — ใช้ `Ctrl + R` ค้นหาคำสั่งเก่า, `!เลข` รันตรง, และ `sudo !!` แก้ลืมสิทธิ์ `sudo` ได้ในเสี้ยววินาที
2. **History File คือดาบสองคม (Recon Goldmine vs OPSEC Leak):** ไฟล์ `~/.bash_history` / `~/.zsh_history` เป็นแหล่งขุดรหัสผ่านชั้นยอดในงาน Post-Exploitation และ DFIR — จึงต้องคุม `HISTCONTROL=ignorespace`, `unset HISTFILE`, และระวังพฤติกรรมการเขียนลงดิสก์ทันทีของ Zsh

#### ⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)
1. **`history -c` อย่างเดียวไม่พอ:** ใน Bash การสั่ง `history -c` ล้างแค่ใน RAM เท่านั้น ข้อมูลเดิมใน `~/.bash_history` ยังอยู่ครบจนกว่าจะสั่ง `history -w` (หรือลบไฟล์) — ส่วนใน Zsh ต้องจัดการ `~/.zsh_history` โดยตรง
2. **อย่าพิมพ์รหัสผ่าน/Token ลง Command Line ตรงๆ:** ต่อให้ตั้ง `ignorespace` แล้ว แต่ระหว่างที่คำสั่งกำลังรัน คนอื่นบนเครื่องยังสามารถส่องเห็นผ่าน `ps aux` ในคอลัมน์ `COMMAND` ได้อยู่ดี!
