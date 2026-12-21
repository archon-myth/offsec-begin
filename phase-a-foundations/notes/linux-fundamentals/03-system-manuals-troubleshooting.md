[← Previous](02-filesystem-hierarchy.md) | [📚 Topic Hub](../linux-fundamentals.md) | [Next →](04-user-privileges-sudoers.md)

# Module 03: System Manuals & Troubleshooting

> **Topic:** [Linux Fundamentals for Hackers](../linux-fundamentals.md) · **Phase:** [Phase A — Core Foundations](../../) · **Status:** ✅ Completed

> [!NOTE]
> **Core Concept:** การหาตัวช่วยเมื่อจำคำสั่งหรือ Flag ไม่ได้ แฮกเกอร์ตัวจริงไม่ได้จำทุกตัวอักษร แต่ 'ค้นหาคู่มือเป็นในเสี้ยววินาที'

---

## 📝 Key Notes & Mindset
- `man` คือคู่มือทางการที่สมบูรณ์ที่สุด แบ่งเป็น Sections:
  - Section 1: User Commands (`man 1 ls`)
  - Section 5: File Formats (`man 5 passwd`)
  - Section 8: System Administration (`man 8 useradd`)
- เมื่อไม่มี `man` ให้ลอง `--help` หรือ `-h` สำหรับ Quick Option Cheatsheet
- การอ่านคู่มือคำสั่ง `ps` (`man ps`): ตัวอย่างคลาสสิกของคำสั่งที่มี 2 ไวยากรณ์ คือ Unix/POSIX Style (มีขีด เช่น `ps -ef`) และ BSD Style (ไม่มีขีด เช่น `ps aux`)
- **OffSec Situational Awareness:** คำสั่งสำรวจระบบเบื้องต้นที่รวมอยู่ในบทนี้ ไม่ใช่แค่คำสั่งจำทั่วไป แต่คือชุดคำสั่ง **"Initial Triage Checklist"** ที่แฮกเกอร์ใช้สำรวจเครื่องเหยื่อทันทีที่ได้ Initial Shell (ใคร, ที่ไหน, รันอะไร, มีใครเฝ้าจออยู่, มีพอร์ตไหนเปิดภายใน)

## 💻 Essential Commands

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

---

## 🧠 Feynman Takeaway & Reflection

> [!TIP]
> **💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)**
> 1. **สัญลักษณ์แห่งอำนาจบน Terminal (`$` vs `#`):** อักขระตัวสุดท้ายของ Shell Prompt สะท้อนระดับสิทธิ์ในการควบคุมเครื่องอย่างชัดเจน เครื่องหมาย `$` บ่งบอกถึงผู้ใช้ธรรมดา (Standard User) ที่มีขอบเขตจำกัด ขณะที่เครื่องหมาย `#` บ่งบอกถึง `root` ผู้ถือครองสิทธิ์เด็ดขาดสูงสุดในการอ่าน เขียน และสั่งการระบบ
> 2. **ศาสตร์แห่ง Host Situational Awareness (60 วินาทีแรกหลังเจาะระบบ):** แฮกเกอร์และผู้ดูแลระบบไม่ได้จำคำสั่งทุกตัวในโลก แต่มีความชำนาญในการเปิดคู่มือ (`man`, `whatis`, `apropos`) และใช้ชุดคำสั่งตรวจจับสภาพแวดล้อม (`uname -r`, `id`, `ip a`, `ss`, `env`, `ps`) เพื่อทำความเข้าใจสภาพแวดล้อมและค้นหาช่องโหว่ของเป้าหมายในทันที

> [!WARNING]
> **⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)**
> 1. คำสั่งสำรวจสถานะเครื่องคือ "ขุมทรัพย์ข่าวกรอง": `uname -r` ใช้หาช่องโหว่ Kernel เพื่อยกระดับสิทธิ์, `id` ส่องว่าอยู่ในกลุ่มที่แอบมีสิทธิ์พิเศษไหม, `ss -tulpn` ส่องหาเซอร์วิสภายในเครื่องที่แอบรันอยู่ (เช่น Database ที่ไม่เปิดให้โลกภายนอกเห็น), และ `env` ส่องหา Credentials / API Keys ที่แอดมินลืมทิ้งไว้
> 2. ในวงการลินุกซ์กำลังเปลี่ยนผ่านจากคำสั่งยุคเก่าสู่ยุคใหม่: `ifconfig` $\rightarrow$ `ip a` และ `netstat` $\rightarrow$ `ss` โดยคำสั่งใหม่ทำงานเร็วกว่าและเป็นมาตรฐานปัจจุบัน แต่ข้อสอบและระบบ Enterprise เก่า ๆ ยังคงมีให้ใช้ทั้งสองแบบ
> 3. คำสั่งตรวจสอบอุปกรณ์ USB สะกดว่า `lsusb` (ย่อมาจาก List USB)

---

[← Previous](02-filesystem-hierarchy.md) | [📚 Topic Hub](../linux-fundamentals.md) | [Next →](04-user-privileges-sudoers.md)
