[← Previous](08-lightweight-web-http-querying.md) | [📚 Topic Hub](../linux-fundamentals.md) | [Next →](10-system-diagnostics-recovery.md)

# Module 09: Terminal Productive Workflows & Aliases

> **Topic:** [Linux Fundamentals for Hackers](../linux-fundamentals.md) · **Phase:** [Phase A — Core Foundations](../../) · **Status:** ✅ Completed

> [!NOTE]
> **Core Concept:** คีย์ลัดเร่งความเร็วในการพิมพ์คำสั่ง (Speed & Ergonomics), การสืบค้นประวัติคำสั่ง (History Manipulation), ทางลัดนำทางไดเรกทอรี และการสร้าง Custom Aliases เพื่อเปลี่ยนคำสั่งยาวให้เหลือ 1 ตัวอักษร

---

## 📝 Terminal Shortcuts Cheat Sheet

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

## 💻 Navigation, Paging & Custom Aliases Setup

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

---

## 🧠 Feynman Takeaway & Reflection

> [!TIP]
> **💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)**
> 1. **Terminal Ergonomics ลดโหลดสมอง:** การใช้ `Ctrl + R`, `!!`, `!$`, `cd -` และ Kill Ring (`Ctrl + U` + `Ctrl + Y`) ช่วยให้ไม่ต้องพิมพ์ Path หรือคำสั่งยาวๆ ซ้ำ ลด Error จากการพิมพ์ผิด
> 2. **Readline Kill Ring = คลิปบอร์ดใน Shell:** การตัดข้อความด้วย `Ctrl + U/K/W` หรือ `Alt + Backspace` ไม่ได้ทำลายข้อความ แต่ฝากไว้ใน Kill Ring เพื่อเรียกคืนด้วย `Ctrl + Y` ได้ตลอด
> 3. **เลือกเครื่องมืออ่านไฟล์ตามสถานการณ์:** ดูไฟล์เล็กใช้ `cat` · สืบสวนไฟล์ใหญ่/Incident Response ใช้ `less +F` (`Ctrl+C` หยุดค้นหา, `Shift+F` ต่อ) · ส่งท่อ Pipe ใช้ `tail -f` / `tail -F`

> [!WARNING]
> **⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)**
> 1. **อย่าตั้ง Alias ทับคำสั่งระบบ:** การตั้ง `alias cd=...` หรือ `alias rm=...` อาจทำให้สคริปต์ระบบทำงานผิดพลาด
> 2. **`tail -f` หลุดเมื่อเจอ Logrotate & `less +F` vs `-F`:** งาน Production Monitor ให้ใช้ `tail -F` (F ใหญ่) เพื่อ Reopen ไฟล์หลัง Logrotate และจำว่า Follow ใน `less` ใช้ `+F` (เครื่องหมายบวก) ไม่ใช่ `-F`
> 3. **`Ctrl + W` กวาด Path ทั้งยวง:** เวลาแก้ Path ยาวๆ ให้ใช้ `Alt + Backspace` เพื่อถอยลบทีละโฟลเดอร์แทน `Ctrl + W`

---

[← Previous](08-lightweight-web-http-querying.md) | [📚 Topic Hub](../linux-fundamentals.md) | [Next →](10-system-diagnostics-recovery.md)
