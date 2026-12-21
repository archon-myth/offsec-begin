[📚 Topic Hub](../bash-scripting-mastery.md) | [Next →](02-variables-user-input-arguments.md)

# Module 01: Shebang, Permissions & First Script

> **Topic:** [Bash Scripting Mastery & Automation](../bash-scripting-mastery.md) · **Phase:** [Phase A — Core Foundations](../../) · **Status:** ✅ Completed

> [!NOTE]
> **Core Concept:** โครงสร้างพื้นฐานของ Bash script: Shebang (`#!/bin/bash`), สิทธิ์การรัน (`chmod +x`), และการเรียกใช้งาน (`./script.sh`)

---

## 📝 Key Notes & Mindset
- Shebang (`#!`) คือตัวบอก Kernel ว่าต้องใช้ Interpreter ตัวไหนมารันสคริปต์นี้
- คำสั่ง `chmod +x` เป็นการเพิ่มสิทธิ์ Execute ให้ไฟล์สคริปต์สามารถทำงานได้เหมือนโปรแกรม Binary
- Exit Code: `$?` คืนค่า `0` เมื่อคำสั่งก่อนหน้าทำงานสำเร็จ และค่าที่ไม่ใช่ `0` (เช่น `1`, `127`) เมื่อเกิด Error

## 💻 Essential Commands

```bash
# ตรวจสอบ Path ของ Default Login Shell ที่ใช้งานอยู่ (บน Kali มักจะได้ /usr/bin/zsh)
which $SHELL

# ตรวจสอบ Path ของ Bash Interpreter สำหรับใช้อ้างอิงใน Shebang
which bash

# ตรวจสอบว่า /bin เป็น Symlink ไปยัง /usr/bin หรือไม่ (แนวคิด usr-merge)
ls -ld /bin                     # ถ้าเห็น /bin -> usr/bin แสดงว่า /bin/bash และ /usr/bin/bash คือไฟล์เดียวกัน

# สร้างหรือเปิดแก้ไขไฟล์สคริปต์ด้วย Text Editor (nano)
nano name.sh                    # กด Ctrl+O เพื่อบันทึก (Save) แล้วกด Ctrl+X เพื่อออก

# รันสคริปต์ผ่าน Interpreter โดยตรง (ไม่ต้องตั้งสิทธิ์ Execute และข้ามการใช้ Shebang)
bash name.sh

# ตั้งสิทธิ์ Execute ให้ไฟล์ แล้วรันแบบ Executable (Kernel จะอ่าน Shebang เพื่อเลือก Interpreter)
chmod +x name.sh
./name.sh
```

## 💻 Template Code

```bash
#!/bin/bash

# สคริปต์เริ่มต้น: แสดงข้อความและเวอร์ชัน Shell
echo "=== OffSec Automation Engine Initialized ==="
sleep n                         # หน่วงเวลา n วินาที (sleep <n>) ก่อนทำงานคำสั่งถัดไป

echo "Running on Shell: $BASH_VERSION"
sleep 5                         # ตัวอย่างการหน่วงเวลา 5 วินาที

echo "Current Date: $(date)"

# Exit ด้วย status code 0 (Success)
exit 0
```

- **กลไก Shebang (`#!`) & Path (`usr-merge`, `#!/bin/sh` vs `#!/bin/bash`):**
  - **Shebang (`#!`) คือตัวกำหนด Interpreter:** แม้บน Kali `which $SHELL` จะคืน `/usr/bin/zsh` แต่สคริปต์ Bash ต้องใส่ `#!/bin/bash` (หรือ `#!/usr/bin/env bash`) เพื่อสั่ง Kernel ให้เรียก Bash มารัน
  - **`/bin/bash` vs `/usr/bin/bash` (`usr-merge`):** `/usr` ย่อมาจาก *Unix System Resources* (ไม่ใช่ `/home/<user>`) — Linux ยุคใหม่เชื่อม `/bin` เป็น Symlink ชี้ไป `/usr/bin` จึงใช้ Binary ตัวเดียวกัน
  - **`bash name.sh` vs `./name.sh`:** `bash name.sh` เหมือนยื่นกระดาษให้ล่าม (`bash`) อ่านทีละบรรทัด จึงใช้แค่สิทธิ์ Read (`r`) และไม่สนใจ Shebang · ส่วน `./name.sh` คือการสั่งให้ Kernel รันไฟล์นั้นเป็นโปรแกรมจริง จึงบังคับตรวจสิทธิ์ Execute (`x`) และอ่าน Shebang บรรทัดแรก *(หาก Mount แบบ `noexec` ให้รันผ่าน `bash name.sh` ได้เสมอ)*
  - **`#!/bin/sh` vs `#!/bin/bash` (OffSec Portability):** `#!/bin/sh` (POSIX/`dash`) มีแค่ `[ ... ]` และ `=` แต่มีอยู่บน Target เล็กๆ อย่าง **Alpine Docker, IoT, Router, BusyBox** ที่มักไม่มี `/bin/bash` — ส่วน `#!/bin/bash` มี `[[ ... ]]`, `(( ... ))`, Array, Regex `=~`, `{1..10}`

---

## 🧠 Feynman Takeaway & Reflection

> [!TIP]
> **💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)**
> 1. **Interpreter vs Login Shell:** Shebang บรรทัดแรกแยกขาดจาก Interactive Shell ที่พิมพ์อยู่ — เขียนสคริปต์ให้เลือก Interpreter ที่ Target รองรับ (`#!/bin/bash` หรือ `#!/bin/sh`) ไม่ใช่ตาม `$SHELL`
> 2. **Read vs Execute Privilege:** `bash script.sh` ต้องการแค่สิทธิ์ `r` (Bypass `noexec`) แต่ `./script.sh` ให้ Kernel รันตรงจึงบังคับสิทธิ์ `x`
> 3. **Target Portability (`sh` vs `bash`):** ในงาน Post-Exploitation บน Container/Embedded ให้เขียน POSIX `#!/bin/sh` (`[ "$var" = ... ]`) เพื่อไม่ให้สคริปต์ตายเพราะขาด `/bin/bash`

> [!WARNING]
> **⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)**
> 1. **อย่าใส่ `#!/usr/bin/zsh` ตาม `which $SHELL`:** พฤติกรรม Array (Zsh เริ่ม Index 1, Bash เริ่ม 0) และความเข้ากันได้บน Server ที่ไม่มี Zsh จะทำให้สคริปต์พัง
> 2. **`bad interpreter` บนระบบเก่า:** เครื่องรุ่นเก่าที่ยังไม่ทำ `usr-merge` อาจไม่มี `/usr/bin/bash` — ให้ยึด `#!/bin/bash` หรือ `#!/usr/bin/env bash` เสมอ

---

[📚 Topic Hub](../bash-scripting-mastery.md) | [Next →](02-variables-user-input-arguments.md)
