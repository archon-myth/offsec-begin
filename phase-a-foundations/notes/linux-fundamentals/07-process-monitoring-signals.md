[← Previous](06-systemd-services-daemons.md) | [📚 Topic Hub](../linux-fundamentals.md) | [Next →](08-lightweight-web-http-querying.md)

# Module 07: Process Monitoring & Signal Handling

> **Topic:** [Linux Fundamentals for Hackers](../linux-fundamentals.md) · **Phase:** [Phase A — Core Foundations](../../) · **Status:** ✅ Completed

> [!NOTE]
> **Core Concept:** การส่องและควบคุม Process: เข้าใจ Process IDs (PID), ทรัพยากร CPU/RAM และการส่งสัญญาณฆ่า Process ด้วย Signals (`SIGTERM` vs `SIGKILL`)

---

## 📝 Key Notes & Mindset
- ทุก Process มี PID และ Parent PID (PPID) สื่อสารและควบคุมกันผ่าน **Signals** (เช่น `SIGINT 2`, `SIGTERM 15`, `SIGTSTP 20`, `SIGKILL 9`)
- การทำงานใน Terminal แบ่งเป็น **Foreground** (ยึดหน้าจอ) และ **Background** (รันหลังฉากด้วย `&` ควบคุมสลับสถานะด้วย `jobs`, `fg`, `bg`)
- Signal 15 (`SIGTERM`) คือคำขอให้ปิดตัวลงอย่างสุภาพ (Graceful) ส่วน Signal 9 (`SIGKILL`) คือคำสั่งประหารเด็ดขาดโดยเคอร์เนล 100% ปฏิเสธไม่ได้

## 💻 Essential Commands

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

---

## 🧠 Feynman Takeaway & Reflection

> [!TIP]
> **💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)**
> 1. **ขอบเขตการมองเห็น Process (`ps` → `ps -u` → `ps aux`):** การเลือกคำสั่ง `ps` คือการเลือกระยะซูม ตั้งแต่เซสชัน TTY ปัจจุบัน (`ps`), ทุกโปรเซสของ User (`ps -u`), ไปจนถึงทั้งระบบ (`ps aux`)
> 2. **Job Control & Signal Transmitter:** งานหน้าฉาก-หลังฉากสลับกันได้ด้วย `&`, `Ctrl + Z`, `bg`, `fg` และคำสั่ง `kill` ไม่ได้แปลว่าฆ่าเสมอไป แต่คือตัวส่งสัญญาณควบคุม Lifecycle ของ Process ผ่าน Kernel
> 3. **Tactical Precision (`kill` → `pkill -f`):** การหยุดสคริปต์เป้าหมายในเครื่องที่มีหลาย Python/Bash Process รันอยู่ต้องใช้ `pkill -f` หรือ `kill <PID>` เพื่อไม่ให้เกิด Collateral Damage ไปฆ่า Service อื่น

> [!WARNING]
> **⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)**
> 1. **`ps aux` (BSD) vs `ps -u` (System V):** จำให้แม่นว่า `ps aux` ไม่มีขีด แต่ `ps -u <user>` ต้องมีขีด
> 2. **`ping` Infinite Loop & Background `Ctrl + C`:** บน Linux ต้องใส่ `ping -c` เสมอ และ `Ctrl + C` ใช้หยุดงานที่รันอยู่ใน Background ไม่ได้ (ต้อง `fg` ขึ้นมาก่อนหรือใช้ `kill %<job>`)
> 3. **Unkillable States (`D` & Kernel Signals `9`/`19`):** Process สถานะ `D` (รอ Disk I/O) และ `Zombie` ฆ่าด้วย `kill -9` ทันทีไม่ได้ ส่วน Signal `9` (`SIGKILL`) และ `19` (`SIGSTOP`) เป็นคำสั่งตรงจาก Kernel ที่โปรแกรมปฏิเสธไม่ได้

---

[← Previous](06-systemd-services-daemons.md) | [📚 Topic Hub](../linux-fundamentals.md) | [Next →](08-lightweight-web-http-querying.md)
