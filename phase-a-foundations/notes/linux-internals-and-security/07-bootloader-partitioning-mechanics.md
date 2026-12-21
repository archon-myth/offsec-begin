[← Previous](06-special-permissions-text-processing.md) | [📚 Topic Hub](../linux-internals-and-security.md) | [Next →](08-shell-history-audit-forensics.md)

# Module 07: Bootloader & Partitioning Mechanics

> **Topic:** [Linux Internals & Security Engineering](../linux-internals-and-security.md) · **Phase:** [Phase A — Core Foundations](../../) · **Status:** ✅ Completed

> [!NOTE]
> **Core Concept:** กระบวนการ Boot ของ Linux: BIOS/UEFI $\rightarrow$ GRUB2 $\rightarrow$ Kernel (`vmlinuz`) $\rightarrow$ Initramfs $\rightarrow$ Systemd และการทำ Dual Boot Windows + Linux อย่างปลอดภัย

---

## 📝 Key Notes & Mindset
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

## 💻 Essential Commands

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

---

## 🧠 Feynman Takeaway & Reflection

> [!TIP]
> **💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)**
> 1. **Boot Chain 5 ขั้น (`UEFI` ➔ `GRUB2` ➔ `Kernel` ➔ `initramfs` ➔ `systemd`):** เข้าใจลำดับส่งไม้ต่อตั้งแต่ Firmware ตรวจฮาร์ดแวร์จนถึง PID 1 — ถ้าบูตพังที่ขั้นไหน (Bootloader หาย, Mount `/` ไม่ได้, Service ค้าง) จะไล่แก้ได้ถูกจุดทันที
> 2. **GPT + ESP (`/boot/efi`) ทำให้ Dual Boot สะอาดกว่ายุค MBR:** UEFI เก็บไฟล์ `.efi` ของแต่ละ OS แยกเป็นโฟลเดอร์ใน FAT32 เดียวกันได้โดยไม่เหยียบกัน (ต่างจาก MBR ที่ต้องเขียนทับ Boot Sector 512 Bytes)
> 3. **ความปลอดภัยระดับ Physical (`BitLocker` / `LUKS` / `GRUB Password`):** ก่อนทำ Dual Boot ต้องปิด BitLocker เพื่อปรับ Partition ได้ แต่บนเครื่องใช้งานจริงต้องมี Disk Encryption (LUKS) + รหัสผ่าน GRUB เพื่อกันการกด `e` เติม `init=/bin/bash` เข้า Root Shell

> [!WARNING]
> **⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)**
> 1. **Windows Update สลับ Boot Order:** หลัง Windows อัปเดตใหญ่ บางครั้ง UEFI จะดึง Windows Boot Manager ขึ้นอันดับ 1 ทับ GRUB2 — แก้ได้โดยเข้าไปสลับลำดับใน BIOS หรือใช้ `efibootmgr`
> 2. **ห้ามข้าม Backup & ตรวจตัวเลือก Disk ใน Installer:** ห้ามกด *Erase entire disk* ในหน้าติดตั้ง Ubuntu เด็ดขาดหากทำ Dual Boot ให้เลือก **`Install alongside Windows Boot Manager`** เสมอ

---

[← Previous](06-special-permissions-text-processing.md) | [📚 Topic Hub](../linux-internals-and-security.md) | [Next →](08-shell-history-audit-forensics.md)
