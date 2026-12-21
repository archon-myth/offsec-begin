[← Previous](07-bootloader-partitioning-mechanics.md) | [📚 Topic Hub](../linux-internals-and-security.md)

# Module 08: Shell History Audit & Forensic Control

> **Topic:** [Linux Internals & Security Engineering](../linux-internals-and-security.md) · **Phase:** [Phase A — Core Foundations](../../) · **Status:** ✅ Completed

> [!NOTE]
> **Core Concept:** การเรียกใช้และค้นหาประวัติคำสั่ง Shell (`history`, `!<num>`, `sudo !!`, `Ctrl + R`), การป้องกันไม่ให้บันทึกรหัสผ่าน, และหลักการสืบค้นด้าน Forensics

---

## 📝 Key Notes & Mindset
- **การเรียกใช้และค้นหาประวัติคำสั่งอย่างรวดเร็ว (Speed & Recall):**
  - **`history`:** แสดงรายการคำสั่งที่เคยรันทั้งหมดพร้อมเลขลำดับ (บันทึกถาวรใน `~/.bash_history` หรือ `~/.zsh_history`)
  - **`!<number>` (Event Designator):** รันคำสั่งซ้ำตามหมายเลขลำดับทันทีโดยไม่ต้องพิมพ์ใหม่ (เช่น `!227`)
  - **`sudo !!` (Bang-Bang):** รันคำสั่งล่าสุดซ้ำพร้อมเติม `sudo` นำหน้า — แก้ปัญหาเวลาลืมพิมพ์ `sudo` แล้วเจอ `Permission denied`
  - **`Ctrl + R` (Reverse-i-Search):** ค้นหาคำสั่งเก่าแบบ Real-time จากคำสำคัญ (กด `Ctrl + R` ซ้ำเพื่อย้อนดูรายการที่เก่ากว่า, กด `Enter` เพื่อรัน, หรือกด `→` เพื่อดึงมาแก้ไขก่อนรัน)

### OffSec, Credential Hunting & Forensic Control

- **ฝั่งบุก (Post-Exploitation Recon):** หลังยึดเครื่องได้ให้ตรวจสอบ `~/.bash_history`, `~/.zsh_history`, และ `/root/.bash_history` ทันที มักพบรหัสผ่าน, Database Credentials, Token, หรือ Internal Host ที่แอดมินเผลอพิมพ์ไว้ในคำสั่ง
- **ฝั่งป้องกัน & OPSEC Hygiene:**
  - `HISTCONTROL=ignorespace` (หรือ `ignoreboth`): คำสั่งที่ขึ้นต้นด้วย **เว้นวรรค 1 เคาะ** จะไม่ถูกบันทึกลง History
  - `set +o history` (Bash) หรือ `unset HISTFILE`: ปิดการบันทึก History ใน Session ปัจจุบันชั่วคราว
  - **Bash vs Zsh Persistence Trap:** ปกติ Bash เก็บ History ใน RAM แล้วค่อยเขียนลงไฟล์ตอน `exit` (หาก Session ถูก `kill -9` อาจไม่ลงไฟล์) — แต่ **Zsh บน Kali รุ่นใหม่** มักเปิด `INC_APPEND_HISTORY` ทำให้เขียนลง `~/.zsh_history` ทันทีหลังจบทุกคำสั่ง

## 💻 Essential Commands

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

---

## 🧠 Feynman Takeaway & Reflection

> [!TIP]
> **💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)**
> 1. **Terminal Velocity (`!<num>` · `sudo !!` · `Ctrl + R`):** ไม่ต้องพิมพ์คำสั่งยาวๆ ซ้ำหรือกดลูกศรขึ้นย้ำหลายสิบครั้ง — ใช้ `Ctrl + R` ค้นหาคำสั่งเก่า, `!เลข` รันตรง, และ `sudo !!` แก้ลืมสิทธิ์ `sudo` ได้ในเสี้ยววินาที
> 2. **History File คือดาบสองคม (Recon Goldmine vs OPSEC Leak):** ไฟล์ `~/.bash_history` / `~/.zsh_history` เป็นแหล่งขุดรหัสผ่านชั้นยอดในงาน Post-Exploitation และ DFIR — จึงต้องคุม `HISTCONTROL=ignorespace`, `unset HISTFILE`, และระวังพฤติกรรมการเขียนลงดิสก์ทันทีของ Zsh

> [!WARNING]
> **⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)**
> 1. **`history -c` อย่างเดียวไม่พอ:** ใน Bash การสั่ง `history -c` ล้างแค่ใน RAM เท่านั้น ข้อมูลเดิมใน `~/.bash_history` ยังอยู่ครบจนกว่าจะสั่ง `history -w` (หรือลบไฟล์) — ส่วนใน Zsh ต้องจัดการ `~/.zsh_history` โดยตรง
> 2. **อย่าพิมพ์รหัสผ่าน/Token ลง Command Line ตรงๆ:** ต่อให้ตั้ง `ignorespace` แล้ว แต่ระหว่างที่คำสั่งกำลังรัน คนอื่นบนเครื่องยังสามารถส่องเห็นผ่าน `ps aux` ในคอลัมน์ `COMMAND` ได้อยู่ดี!

---

[← Previous](07-bootloader-partitioning-mechanics.md) | [📚 Topic Hub](../linux-internals-and-security.md)
