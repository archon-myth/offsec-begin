[📚 Topic Hub](../linux-internals-and-security.md) | [Next →](02-inodes-filesystem-structure.md)

# Module 01: Security Philosophy & Architecture

> **Topic:** [Linux Internals & Security Engineering](../linux-internals-and-security.md) · **Phase:** [Phase A — Core Foundations](../../) · **Status:** ✅ Completed

> [!NOTE]
> **Core Concept:** ปรัชญาการออกแบบความปลอดภัยของ Linux: Discretionary Access Control (DAC), Principle of Least Privilege และการแบ่ง Ring 0 (Kernel) vs Ring 3 (User)

---

## 🎯 ทำไมสาย Offensive Security ต้องใช้ Linux?
1. **Open Source & Transparent:** Linux เปิดเผย Source Code ทั้งหมด ทำให้นักพัฒนาและผู้เชี่ยวชาญด้านความปลอดภัยอ่านเข้าใจกลไกภายในและสร้างเครื่องมือต่อยอดบนระบบได้โดยตรง
2. **Granular Control:** ควบคุมระบบได้ละเอียดถึงระดับแกน (System/Kernel/Network) ในระดับที่ Windows และ macOS ไม่เปิดโอกาสให้ทำ
3. **90–95% ของ Hacking Tools อยู่บน Linux:** เครื่องมือสาย Offensive เกือบทั้งหมดถูกเขียนมาเพื่อ Linux โดยตรง — หากจำกัดอยู่แค่บน Windows จะขาดศักยภาพและเครื่องมือส่วนใหญ่ไปทันที
4. **Foundational Rule:** *"If you don't know Linux, you're not a hacker."* — คุณจะเป็นอะไรก็ได้ที่ไม่ใช่ Hacker ถ้าคุณไม่รู้จัก Linux (Linux และ Networking คือสองรากฐานสำคัญที่สุดที่ขาดไม่ได้ก่อนก้าวสู่เทคนิคขั้นสูง)

> **เหตุผลที่ใช้ Virtual Machine (VM) และหลักการจัดการเวอร์ชัน:**
> - สร้าง **Closed Lab** ที่เครื่องเดียวจำลองได้ทั้ง Attacker และ Target โดยไม่เสี่ยงผิดกฎหมาย
> - สลับหลาย OS / หลายเวอร์ชันของ Kali ได้ทันที *(ยกเว้นงาน Radio/SDR Hacking ที่ต่อฮาร์ดแวร์ตรงบนเครื่องจริง)*
> - **Don't Chase Latest Versions:** ถ้าสภาพแวดล้อม/Kali เวอร์ชันเดิมทำงานได้เสถียรและเครื่องมือครบอยู่แล้ว **ไม่จำเป็นต้องอัปเดตเป็นเวอร์ชันล่าสุดเสมอไป** (เวอร์ชันใหม่อาจทำ Tool เดิมพังหรือเปลี่ยน Dependency จนใช้งานไม่ได้) — ให้อัปเดตเฉพาะเมื่อมี **ประเด็นด้านความปลอดภัย (Security Patch)** หรือมีงานที่บังคับใช้เวอร์ชันใหม่จริง ๆ เท่านั้น

## 📝 Key Notes & Mindset
- **Everything in Linux is a File (ทุกอย่างใน Linux คือไฟล์):** ไม่ใช่แค่เอกสารหรือโค้ด แต่ **โฟลเดอร์ (Directory), อุปกรณ์ฮาร์ดแวร์ (`/dev`), Socket, Pipe ไปจนถึงสถานะของ Process และ Kernel (`/proc`, `/sys`)** ล้วนถูกมองเป็นไฟล์ทั้งหมด — ข้อดีสำหรับสาย OffSec คือสามารถใช้คำสั่งพื้นฐานอย่าง `cat`, `echo`, `ls`, `chmod` เพื่ออ่าน ตรวจสอบ และควบคุมทั้งระบบได้แบบเดียวกันหมด
- ทุกสิ่งทุกอย่างมี Owner (User, Group, Others)
- Root (UID 0) มีอำนาจข้ามผ่านข้อกำหนด DAC ทุกประการ เป้าหมายของ Red Teamer คือการไต่ระดับสิทธิ์จาก User ทั่วไปขึ้นไปสู่ Root
- **Binaries (= Executables):** ในระบบ Linux คำว่า *Binary* มีความหมายเดียวกับไฟล์ที่สั่งรันได้ (Executable / `.exe` บน Windows) — ทั้งคำสั่งพื้นฐานอย่าง `ps`, `cat`, `ls`, `cd` ไปจนถึงเครื่องมือ Hacking ต่าง ๆ ล้วนเป็นไฟล์ Binary ที่ถูกเรียกใช้งานผ่าน Shell
- **Case Sensitivity (พิมพ์เล็ก-พิมพ์ใหญ่คือคนละตัว):** Linux แยกความแตกต่างระหว่างตัวพิมพ์เล็กและตัวพิมพ์ใหญ่อย่างเคร่งครัด (`Desktop` ≠ `desktop`) — หากพิมพ์ `cd desktop` ระบบจะฟ้อง `No such file or directory` ทันทีเพราะโฟลเดอร์จริงขึ้นต้นด้วย `D` พิมพ์ใหญ่
- **Directory & Path (Absolute vs Relative):** คำว่า *Directory* คือ Folder ใน Windows — การอ้างอิงที่อยู่แบ่งเป็น **Absolute Path** (ขึ้นต้นด้วย `/` เช่น `cd /etc` เริ่มจาก Root เสมอ) และ **Relative Path** (ไม่ขึ้นต้นด้วย `/` เช่น `cd etc` ค้นหาจากตำแหน่งปัจจุบัน)

## 🗂️ Linux Filesystem Hierarchy (โครงสร้าง Directory หลัก)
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

## 🔍 การอ่านตัวอักษรตัวแรกจาก `ls -l` (File Type Indicator)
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

## 🐚 Shell & Scripting Environment (Bash, Zsh & Python)
- **Bash vs Zsh (Z Shell):** โดยมาตรฐานระบบ Linux ส่วนใหญ่ใช้ **Bash (`Bourne-Again Shell`)** เป็น Shell หลัก แต่ **Kali Linux รุ่นใหม่เลือกใช้ Zsh (`Z Shell`)** เป็นค่าเริ่มต้น (เด่นเรื่อง Auto-suggestion และ Syntax Highlighting) — ทั้งนี้คำสั่งพื้นฐานและการรันสคริปต์ `#!/bin/bash` ยังทำงานได้ตามปกติ
- **Bash Scripting:** เหมาะสำหรับเชื่อมคำสั่ง Linux, ทำ Automation, และงาน Recon/Parsing บนเครื่องเป้าหมายได้ทันทีโดยไม่ต้องลงโปรแกรมเพิ่ม
- **Python for Hacking Scripts:** Linux เกือบทุก Distribution (และเครื่อง Server เป้าหมายส่วนใหญ่) มักมี **Python ติดตั้งมาให้เป็นค่าเริ่มต้น** ทำให้เป็นภาษายอดนิยมอันดับต้น ๆ สำหรับเขียน Exploit, Network Tool, และ Payload เฉพาะทาง

## 💻 Essential Commands (Orientation)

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

### การค้นหาไฟล์, Binary และ `$PATH` (`locate`, `whereis`, `which`, `echo $PATH`)

- **`locate`:** กวาดหาทุกไฟล์ที่มีชื่อตรงกับคีย์เวิร์ดทั่วทั้งระบบไฟล์ (มักให้ผลลัพธ์เยอะมากหากมีไฟล์อ้างอิงหลายจุด)
- **`whereis` vs `which`:** `whereis` ค้นหา **Binary, Include และ Man Page** ในโฟลเดอร์มาตรฐานของระบบ Linux โดยไม่สน `$PATH` ส่วน `which` จะเช็กเฉพาะ **Binary ตัวที่จะถูกรันจริงภายใน `$PATH` ของ Session ปัจจุบันเท่านั้น** *(เช่น `whereis kr` เจอที่ `/usr/local/bin/kr` แต่ `which kr` ไม่คืนค่า หาก Directory นั้นไม่ได้อยู่ใน `$PATH`)*
- **`$PATH` (Environment Variable):** ตัวแปรที่เก็บรายชื่อ Directory สำหรับค้นหา Binary เวลาพิมพ์คำสั่ง (ระบบจึงไม่เสียเวลาไปหาใน `/etc` หรือ `/dev`) — *ข้อควรระวัง:* หากติดตั้ง Tool ใหม่แล้วขึ้น `command not found` ไม่ได้แปลว่าไม่มีไฟล์ในเครื่อง แต่อาจเพราะ Binary ยังไม่ได้อยู่ใน `$PATH` (ตรวจดูด้วย `echo $PATH`)
  - **วิธีรันชั่วคราว:** เรียกผ่าน Absolute Path (`/usr/local/bin/kr`) หรือ `cd` เข้าโฟลเดอร์นั้นแล้วรัน `./kr`
  - **วิธีเพิ่มโฟลเดอร์เข้า `$PATH`:** รัน `export PATH="$PATH:<directory>"` สำหรับ Session ปัจจุบัน — หากต้องการให้จำถาวร ให้นำ `export PATH="$PATH:<directory>"` ไปต่อท้ายไฟล์ `~/.zshrc` (Kali) หรือ `~/.bashrc` (Bash) แล้วรัน `source ~/.zshrc` เพื่อโหลดค่าใหม่ทันที *(ต้องมี `export` นำหน้าเสมอเพื่อให้ Child Process/Script ทุกตัวที่รันจาก Shell สืบทอดค่า `$PATH` นี้ได้)*

### Wordlists & Password Cracking (`locate wordlists`)

- ใน Kali Linux มีคลัง Wordlist / Password List ติดตั้งไว้หลายร้อยรายการ (รวมถึง `rockyou.txt` ยอดนิยม) — สามารถใช้ `locate wordlists` เพื่อหาตำแหน่งไฟล์ทั้งหมดสำหรับทำ Dictionary / Brute-Force Attack
- **ศาสตร์และศิลป์ของการถอดรหัสผ่าน (Science vs. Art):**
  > *"Password cracking is both a science and an art — the science is the scripts and tools we use; the art is selecting or creating the proper password list, which comes with experience."*
  - **ศาสตร์ (Science):** สคริปต์และเครื่องมือที่ใช้ในการยิงถอดรหัส
  - **ศิลป์ (Art):** การเลือกหรือสร้าง **Wordlist ที่เหมาะสมกับเป้าหมาย** ซึ่งเป็นทักษะที่อาศัยประสบการณ์ (ไม่ใช่แค่โยนเครื่องมือและไฟล์สุ่ม ๆ เข้าไป — เช่น การเริ่มคัดกรองจากชุดรหัสผ่านยอดฮิตที่พบบ่อยใน Data Leaks ก่อน)

### `find` (Real-time Deep File Search)

ทรงพลังกว่า `locate` / `whereis` / `which` เพราะค้นหา **สดจาก Filesystem จริง** และกรองเงื่อนไขซับซ้อนได้ทั้ง **ชื่อ (`-name`), ประเภท (`-type`), ขนาด (`-size`), เวลาสร้าง/แก้ไข และสิทธิ์ไฟล์** (เหมาะมากเวลาหาไฟล์ Config เช่น `apache2`)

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

---

## 🧠 Feynman Takeaway & Reflection

> [!TIP]
> **💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)**
> 1. **Everything Flows From `/` & Everything Has an Owner:** ระบบ Linux ไม่มีไดรฟ์แยกแบบ Windows แต่แตกแขนงออกจากจุดเดียวคือ `/` (Root) และทุกไฟล์/Process อยู่ภายใต้กรอบสิทธิ์ `Owner | Group | Others` (`rwx`) โดยมี `root` (UID 0) เป็นผู้มีอำนาจสูงสุด — การเข้าใจโครงสร้าง FHS (`/etc`, `/var`, `/tmp`, `/proc`, `/usr/bin`) และการแยก **Absolute Path (`/etc`) vs Relative Path (`etc`)** คือเข็มทิศหลักในการสำรวจเครื่องเป้าหมาย
> 2. **Layered Discovery (`which` → `whereis` → `locate` → `find`):** เครื่องมือค้นหาไม่ได้แทนที่กันแต่เสริมกันคนละระดับ — `which` ตรวจ Binary ที่ Shell เรียกใช้จริงใน `$PATH`, `whereis` หาตำแหน่ง Binary/Man Page มาตรฐาน, `locate` กวาดหาทั้งระบบผ่าน Index, และ `find` ค้นหาสดบน Filesystem พร้อมกรองเงื่อนไขเชิงลึก (`-type`, `-name`, `-size`, `-mtime`/`-newermt`, `-perm`) สำหรับงาน Recon และ DFIR
> 3. **Composable Pipeline (`|` + `grep`) & Privilege Hygiene (`sudo`):** จุดแข็งของ Linux คือการเชื่อมคำสั่งเล็ก ๆ ผ่าน Pipe (`ps aux | grep`) เพื่อสกัดข้อมูลที่ต้องการออกจาก Noise จำนวนมาก ควบคู่กับการใช้ `sudo` เพื่อยืมสิทธิ์ `root` เฉพาะคำสั่งที่จำเป็นแทนการล็อกอินเป็น `root` ตลอดเวลา

> [!WARNING]
> **⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)**
> 1. **Case Sensitivity & Missing `$PATH`:** Linux แยกพิมพ์เล็ก-พิมพ์ใหญ่เด็ดขาด (`Desktop` ≠ `desktop`) และเมื่อติดตั้ง Tool ใหม่แล้วขึ้น `command not found` มักไม่ใช่เพราะไม่มีไฟล์ แต่เป็นเพราะ Directory ของ Binary นั้นยังไม่อยู่ใน `$PATH` (ตรวจด้วย `echo $PATH` / `whereis` หรือเพิ่มถาวรด้วย `export PATH="$PATH:<dir>"`)
> 2. **Switch & Help Inconsistency:** `-` (ตัวอักษรเดียว) กับ `--` (คำเต็ม) เป็นเพียงธรรมเนียมปฏิบัติ ~80% เท่านั้น ไม่ใช่กฎตายตัว — เช่น `nmap -h` ใช้ได้แต่ `aircrack-ng` ต้องใช้ `--help` หรือพิมพ์ชื่อเพียว ๆ ส่วน `find -h` จะ Error ต้องใช้ `find --help` หรือ `man find`
> 3. **`-newermt` Date-Range Trap:** `-newermt "YYYY-MM-DD"` เพียงตัวเดียวหมายถึง *ตั้งแต่วันนั้นเป็นต้นไปจนถึงปัจจุบัน* — หากต้องการค้นหาไฟล์ภายในช่วงวันหรือ **วันเดียวตรงๆ** ต้องประกบหัว-ท้ายด้วย `! -newermt` เสมอ (เช่น `-newermt "2026-11-15" ! -newermt "2026-11-16"`)

---

[📚 Topic Hub](../linux-internals-and-security.md) | [Next →](02-inodes-filesystem-structure.md)
