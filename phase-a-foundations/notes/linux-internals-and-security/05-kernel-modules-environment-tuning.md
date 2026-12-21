[← Previous](04-source-compilation-toolchain.md) | [📚 Topic Hub](../linux-internals-and-security.md) | [Next →](06-special-permissions-text-processing.md)

# Module 05: Kernel Modules & Environment Tuning

> **Topic:** [Linux Internals & Security Engineering](../linux-internals-and-security.md) · **Phase:** [Phase A — Core Foundations](../../) · **Status:** ✅ Completed

> [!NOTE]
> **Core Concept:** Loadable Kernel Modules (LKM), Permissions Anatomy (`ls -l`), และ Environment Tuning สำหรับงาน OffSec

---

## 📝 Key Notes & Mindset

### การอ่านผลลัพธ์ `ls -l` ครบทั้ง 7 คอลัมน์

*(ตัวอย่าง: `-rwxr-xr-- 1 kali kali 4096 Nov 18 05:30 exploit.sh`)*:

1. **`-rwxr-xr--` (File Type + Permissions):** ตัวแรกบอกประเภท (`-` ไฟล์, `d` โฟลเดอร์, `l` Symlink) + สิทธิ์ 9 หลักเรียงตาม **Owner | Group | Others** (`r`=4 Read, `w`=2 Write, `x`=1 Execute)
   - *File vs Directory:* บน **ไฟล์** (`r` อ่าน, `w` แก้/เขียนทับ, `x` สั่งรัน) — แต่บน **Directory** (`r` `ls` ดูชื่อไฟล์ข้างใน, `w` สร้าง/ลบไฟล์ข้างใน, **`x` สิทธิ์ `cd` เข้าไปในโฟลเดอร์**)
2. **`1` (Hard Link Count):** จำนวน Hard Link ที่ชี้ไป Inode เดียวกัน *(ไฟล์ปกติ = `1`, Directory = อย่างน้อย `2` และเพิ่มตามจำนวน Subdirectory)*
3. **`kali` (Owner):** ผู้ใช้งานที่เป็นเจ้าของไฟล์ (User)
4. **`kali` (Group):** กลุ่มผู้ใช้งานที่เป็นเจ้าของไฟล์ (Group)
5. **`4096` (File Size):** ขนาดไฟล์ในหน่วย Bytes *(ใช้ `ls -lh` เพื่อแปลงเป็น KB/MB/GB อัตโนมัติ)*
6. **`Nov 18 05:30` (Timestamp / `mtime`):** วัน-เวลาที่แก้ไขเนื้อหาไฟล์ล่าสุด *(ใช้ไล่ไทม์ไลน์ในงาน DFIR / Incident Response)*
7. **`exploit.sh` (Filename):** ชื่อไฟล์ (หากเป็น Symlink จะแสดงเป็น `link -> target`)

### การคำนวณสิทธิ์ Linux แบบ Decimal (`4-2-1`) vs Binary (`1/0`) (UGO Triad Derivation)

**สิทธิ์ 9 หลักแบ่งเป็น 3 กลุ่ม (**User / Owner** · **Group** · **Others**) โดยแต่ละกลุ่มมี 3 บิต (`r w x`) ซึ่งแปลงเป็นตัวเลข **Octal (0–7)** ได้ 2 วิธีที่ให้ค่าตรงกันเป๊ะ::**

- **วิธี Decimal (`4-2-1`):** **`r = 4`**, **`w = 2`**, **`x = 1`**, **`- = 0`** ➔ นำค่าที่เปิดมาบวกกัน (เช่น `rwx` = `4+2+1 = 7`, `r-x` = `4+0+1 = 5`, `rw-` = `4+2+0 = 6`)
  - *ทริคจำเร็ว (Parity Rule):* **เมื่อต้องการให้สิทธิ์ Execute (`x=1`) ตัวเลขหลักนั้นจะเป็น "เลขคี่" เสมอ** (`1, 3, 5, 7`) เพราะ `4` และ `2` เป็นเลขคู่ — ส่วนสิทธิ์ที่ไม่มี Execute จะเป็น **"เลขคู่" เสมอ** (`0, 2, 4, 6` เช่น `644`, `600`)
- **วิธี Binary (ฐาน 2 ➔ ฐาน 10):** มองตัวที่เปิดเป็น **`1`** และ `-` เป็น **`0`** ➔ เช่น `r-x` = `101₂` = $(1\times4)+(0\times2)+(1\times1) = 5$ · `rwx` = `111₂` = `7`
- **ตัวอย่างที่ใช้บ่อยใน OffSec:** `chmod 777` (`rwxrwxrwx` — เปิดหมดทุกกลุ่ม, อันตราย) · `chmod 755` (`rwxr-xr-x` — มาตรฐาน Script/Executable) · `chmod 644` (`rw-r--r--` — มาตรฐานไฟล์ Config) · `chmod 600` (`rw-------` — มาตรฐาน SSH Private Key)
- **คำสั่ง `chmod` (`change mode`) — Symbolic Mode vs Octal Mode และการใช้ `sudo`:**
  - **`chmod` ย่อมาจาก `change mode`** (เปลี่ยน File Mode Bits / สิทธิ์ของไฟล์)
  - **Symbolic Mode (`[u/g/o/a][+/-/=][r/w/x]`):** เหมาะสำหรับ **เพิ่ม/ลดสิทธิ์เฉพาะจุด** โดยไม่แตะสิทธิ์เดิมของกลุ่มอื่น — เช่น `chmod g+x <filename>` (เพิ่ม Execute ให้ **Group**), `chmod o-r <filename>` (ถอด Read จาก **Others**), `chmod u+x <filename>` (เพิ่ม Execute ให้ **Owner**), `chmod +x <filename>` (เพิ่ม Execute)
  - **ต้องใช้ `sudo` ทุกครั้งไหม? — ไม่ต้อง!** หากคุณเป็น **Owner ของไฟล์** (เช่น สคริปต์ใน `~/`) สามารถรัน `chmod` ได้ทันทีโดยไม่ต้องใช้ `sudo` — **ต้องใช้ `sudo chmod` เฉพาะเมื่อไฟล์นั้นเป็นของ `root` หรือ User อื่น** (เช่น ไฟล์ใน `/opt`, `/usr/local/bin`, `/etc` เพราะมีเพียง *เจ้าของไฟล์* หรือ *`root`* เท่านั้นที่สั่ง `chmod` ได้)

### Special Permissions (สิทธิ์พิเศษ 3 ตัว — หลักที่ 4 หน้าเลข 3 หลัก เช่น `4755`, `1777`)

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

## 💻 Essential Commands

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

---

## 🧠 Feynman Takeaway & Reflection

> [!TIP]
> **💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)**
> 1. **`ls -l` 7 คอลัมน์ & กฎเลขคี่-เลขคู่ (`4-2-1`):** อ่านสิทธิ์ `User | Group | Others` จากค่า `r=4, w=2, x=1` ได้ทันทีทั้งแบบบวก Decimal และ Binary — จำง่ายๆ ว่า **ถ้ามี Execute (`x=1`) เลขหลักนั้นจะเป็น "เลขคี่" เสมอ (`1,3,5,7`)** และบน Directory สิทธิ์ `x` คือสิทธิ์ `cd` เข้าโฟลเดอร์
> 2. **แยกหน้าที่ `chmod` vs `chgrp` / `chown` + UPG:** `chmod` (`change mode`) เปลี่ยน *สิทธิ์การเข้าถึง* (ไม่ต้องใช้ `sudo` ถ้าเราเป็น Owner) ส่วน `chgrp` / `chown` เปลี่ยน *เจ้าของ* (`Owner` / `Group`) โดยปกติระบบสร้าง **User Private Group** ชื่อเดียวกับ User ให้เพื่อกันการเข้าถึงข้าม User
> 3. **SUID PrivEsc Enumeration (`-4000`):** `find / -user root -perm -4000 2>/dev/null` คือคำสั่งเปิดฉากหา Binary ที่ `root` เป็นเจ้าของและรันด้วยสิทธิ์ `root` ชั่วคราวได้ (นำไปเทียบ **GTFOBins** เพื่อหาทางแตกเป็น `root` Shell)

> [!WARNING]
> **⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)**
> 1. **SUID (`4000`) ≠ Sticky Bit (`1000`):** การรัน Binary ด้วยสิทธิ์ `root` ชั่วคราวคือกลไกของ **SUID (`4000` / `s`)** (เช่น `passwd`, `sudo`) — ส่วน **Sticky Bit (`1000` / `t`)** ใช้กับ Directory สาธารณะอย่าง `/tmp` เพื่อกันคนอื่นลบไฟล์ของเรา
> 2. **`-perm -4000` ต้องมีขีด `-` เสมอ:** ถ้าขาดขีด `-` (`-perm 4000`) ระบบจะหาเฉพาะไฟล์ที่สิทธิ์เป็น `4000` เป๊ะๆ เท่านั้น ไม่เจอไฟล์อย่าง `4755`

---

[← Previous](04-source-compilation-toolchain.md) | [📚 Topic Hub](../linux-internals-and-security.md) | [Next →](06-special-permissions-text-processing.md)
