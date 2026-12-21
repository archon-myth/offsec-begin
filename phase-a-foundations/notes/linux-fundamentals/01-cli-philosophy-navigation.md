[📚 Topic Hub](../linux-fundamentals.md) | [Next →](02-filesystem-hierarchy.md)

# Module 01: Linux CLI Philosophy & Navigation

> **Topic:** [Linux Fundamentals for Hackers](../linux-fundamentals.md) · **Phase:** [Phase A — Core Foundations](../../) · **Status:** ✅ Completed

> [!NOTE]
> **Core Concept:** ทำไมแฮกเกอร์ถึงใช้ Linux? (Open-source, ควบคุมระดับ Kernel, น้ำหนักเบา, Automate ผ่าน CLI ได้ 100%)

---

## 📝 Key Notes & Mindset
- Linux ไม่ใช่แค่ OS เดียว แต่คือ **Kernel** ที่ถูกนำมาแจกจ่ายเป็น Distributions (Distros) เช่น Debian, Kali, Ubuntu, Arch
- วิศวกรความปลอดภัยใช้ CLI เพราะรวดเร็ว, ใช้ทรัพยากรน้อย, และสามารถส่ง Output จากคำสั่งหนึ่งต่อไปยังอีกคำสั่งหนึ่งผ่าน Pipe (`|`) ได้

## 💻 Essential Commands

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

---

## 🧠 Feynman Takeaway & Reflection

> [!TIP]
> **💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)**
> 1. **สัจธรรมของ Linux และการตัดทิ้ง GUI:** Linux เป็นทั้ง Kernel และสถาปัตยกรรมระบบปฏิบัติการที่เน้นความเร็วและประสิทธิภาพระดับฮาร์ดแวร์ การตัดการพึ่งพา Graphical User Interface (GUI) แล้วควบคุมผ่าน Command Line Interface (CLI) 100% ทำให้ใช้ทรัพยากรน้อย ปราศจาก Overhead และสามารถควบคุมเครื่องเซิร์ฟเวอร์จากระยะไกลผ่าน SSH ได้อย่างสมบูรณ์แบบ
> 2. **สถาปัตยกรรมอำนาจและการนำทาง (Terminal Situational Awareness):** การรู้ตัวตน (`whoami`), ตำแหน่งที่ยืนอยู่ (`pwd`), รายละเอียดสเปกเคอร์เนลและสถาปัตยกรรมของเครื่อง (`uname -a`) คือก้าวแรกของการประเมินสถานการณ์ ไม่ว่าจะในฐานะผู้ดูแลระบบหรือแฮกเกอร์ที่เพิ่งเจาะเข้าระบบได้สำเร็จ

> [!WARNING]
> **⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)**
> 1. การทำงานบน Linux CLI มีความเป็น Case-sensitive สูงมาก (ตัวพิมพ์เล็ก-ใหญ่มีผลต่างกันโดยสิ้นเชิง)
> 2. สัญลักษณ์ `..` (Parent Directory) สำคัญมาก เพราะเป็นรากฐานของช่องโหว่ Directory Traversal (`../../../../etc/passwd`) ในสาย Web App Pentest
> 3. **กายวิภาคของคำสั่ง `ls`: `plain` vs `-l` vs `-la`:**
>    - `ls` เดี่ยวๆ: แสดงเฉพาะชื่อไฟล์ทั่วไป ไม่บอกขนาด ไม่บอกสิทธิ์ และไม่เห็นไฟล์ซ่อน (Dotfiles)
>    - `ls -l` (Long Listing): แสดงรายละเอียดโครงสร้าง 7 คอลัมน์ (Permissions, Links, Owner, Group, Size, Timestamp, Name) แต่ยังคงซ่อนไฟล์ดอต
>    - `ls -la`: ผนวกแฟล็ก `-a` เพื่อเปิดเผยไฟล์คอนฟิกซ่อนทั้งหมด (เช่น `.bashrc`, `.ssh`, `.env`) ซึ่งเป็นขุมทรัพย์สำคัญของสาย OffSec ในการค้นหา Credentials

---

[📚 Topic Hub](../linux-fundamentals.md) | [Next →](02-filesystem-hierarchy.md)
