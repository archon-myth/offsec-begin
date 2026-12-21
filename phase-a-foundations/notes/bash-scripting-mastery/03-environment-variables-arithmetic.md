[← Previous](02-variables-user-input-arguments.md) | [📚 Topic Hub](../bash-scripting-mastery.md) | [Next →](04-conditionals-flow-control.md)

# Module 03: Environment Variables & Arithmetic

> **Topic:** [Bash Scripting Mastery & Automation](../bash-scripting-mastery.md) · **Phase:** [Phase A — Core Foundations](../../) · **Status:** ✅ Completed

> [!NOTE]
> **Core Concept:** System Variables (`$USER`, `$PWD`, `$SHELL`, `$HOSTNAME`, `$PATH`, `$RANDOM`), การคำนวณเลขคณิตด้วย `$(( ))`

---

## 📝 Key Notes & Mindset
- Built-in Environment Variables ของระบบจะใช้ **ตัวพิมพ์ใหญ่ทั้งหมด (UPPERCASE)** เสมอ (ดูทั้งหมดได้ด้วยคำสั่ง `env` หรือ `printenv`)
- `$RANDOM` สร้างตัวเลขสุ่ม 0 – 32767 มีประโยชน์มากในการสร้าง Port สุ่ม, รหัสชั่วคราว, หรือการสุ่มโจมตี
- การคำนวณเลขคณิตใน Bash ใช้ไวยากรณ์ `$(( expression ))` เช่น `$(( 10 * 5 ))`

## 💻 Essential Commands

```bash
# แสดงและค้นหาตัวแปร Environment Variables ทั้งหมดใน Session ปัจจุบัน
env                             # แสดง Environment Variables ทั้งหมด
printenv PATH                   # แสดงค่าของตัวแปรที่ระบุแบบเจาะจง

# ประกาศตัวแปรให้ Subshell / Child Process มองเห็น และลบตัวแปร
export TARGET_IP="10.10.10.1"   # ส่งต่อตัวแปรไปยัง Child Process ที่ถูกเรียกจาก Shell นี้
unset TARGET_IP                 # ลบตัวแปรออกจาก Environment

# โหลดไฟล์คอนฟิกของ Shell ใหม่ทันทีหลังเพิ่ม export แบบถาวร (Kali ใช้ .zshrc / Ubuntu ใช้ .bashrc)
source ~/.zshrc                 # สำหรับ Zsh (Kali Linux)
source ~/.bashrc                # สำหรับ Bash (Ubuntu / Debian)

# เรียกดู Built-in Environment Variables สำคัญ (ต้องพิมพ์ตัวใหญ่ทั้งหมด)
echo "$PWD"                     # ไดเรกทอรีปัจจุบัน (Present Working Directory)
echo "$USER"                    # ชื่อผู้ใช้งานปัจจุบัน
echo "$UID"                     # User ID (0 = root)
echo "$SHELL"                   # Default Login Shell ของผู้ใช้
echo "$HOSTNAME"                # ชื่อเครื่อง (Host Name)
echo "$HOME"                    # Home Directory ของผู้ใช้
echo "$PATH"                    # รายชื่อโฟลเดอร์ที่ระบบใช้ค้นหาคำสั่ง
echo "$RANDOM"                  # ตัวเลขสุ่ม 0 - 32767
echo "$?"                       # Exit Code ของคำสั่งล่าสุด (0 = สำเร็จ)

# การคำนวณเลขคณิตด้วย Arithmetic Expansion (เว้นวรรคหรือไม่เว้นวรรคก็ได้)
echo $(( 10 + 5 ))              # 15 (บวก)
echo $((10+5))                  # 15 (ไม่เว้นวรรคก็ทำงานได้เหมือนกัน)
echo $(( 10 % 3 ))              # 1 (Modulo หาเศษจากการหาร)
echo $(( 2 ** 8 ))              # 256 (ยกกำลัง)

# สุ่มตัวเลขในช่วงกว้างเกินเพดาน 32767 ของ $RANDOM ด้วย shuf (Shuffle)
shuf -i 10000-65535 -n 1        # -i (input-range) ช่วงตัวเลข 10000-65535, -n 1 สุ่มออกมา 1 ค่า
```

## 💻 Practical Code: Random Generator & Math

```bash
#!/bin/bash

# สุ่มพอร์ต Listener สำหรับ Reverse Shell (ช่วง 10000 - 29999 ด้วย $RANDOM และ 10000 - 65535 ด้วย shuf)
RANDOM_PORT=$(( (RANDOM % 20000) + 10000 ))
FULL_PORT=$(shuf -i 10000-65535 -n 1)
echo "[+] Generated Dynamic Listener Port: $RANDOM_PORT (Full range: $FULL_PORT)"

# คำนวณ Subnet Host Count: 2^(32 - CIDR) - 2
CIDR=24
HOSTS=$(( (2 ** (32 - CIDR)) - 2 ))
echo "[+] Subnet /$CIDR contains: $HOSTS usable host addresses"
```

- **Environment Variables & Scope (`export`, Parent/Child Subshell, `~/.zshrc` vs `~/.bashrc`):**
  - **Case-Sensitive (`$PWD` vs `$pwd`):** ตัวแปรระบบใช้ตัวใหญ่ทั้งหมด (`$PWD`, `$USER`, `$SHELL`, `$HOSTNAME`) ส่วน `$pwd` เป็นตัวแปรที่ไม่ได้ประกาศ (ว่าง) และคำสั่งต้องเรียกด้วย `$(pwd)`
  - **`export` (Local vs Environment):** การรัน `./script.sh` คือการเปิด **"ห้องทำงานใหม่" (Child Subshell)** แยกจากห้องหลัก — ตัวแปรปกติจะถูกขังอยู่ในห้อง Parent เท่านั้น ต้องสั่ง `export` เพื่อส่งผ่านกำแพงแบบทางเดียว (Parent → Child) · บน Kali ให้เขียนลง `~/.zshrc` แล้ว `source ~/.zshrc` (ไม่อ่าน `~/.bashrc`; ค่าที่ `export` ใน `~/.zshrc` จะส่งต่อให้สคริปต์ `#!/bin/bash` ที่รันจาก Zsh ได้ตามปกติ)
- **Arithmetic Mode `$(( ... ))` & การสุ่มช่วง (`$RANDOM` vs `shuf`):**
  - `$(( ... ))` เป็น Arithmetic Mode จึงไม่ต้องเว้นวรรค (`$((5+3))`) และไม่ควรใส่ `$` หน้าตัวแปร (`$(( 10 + x ))` ตีความ `x` ว่างเป็น `0` แต่ `$(( 10 + $x ))` จะ Error ทันที · ยกเว้น `$1`, `$2`) — รองรับเฉพาะจำนวนเต็ม (Integer) ถ้าเอาทศนิยมให้ใช้ `bc` หรือ `awk`
  - **สูตรสุ่มช่วง `[min, max]`:** `(( (RANDOM % (max - min + 1)) + min ))` (`% N` ได้เศษ `0..N-1` แล้ว `+ min`) — เพดาน `$RANDOM` คือ `0–32767` ถ้าสุ่มพอร์ตสูงถึง `65535` ให้ใช้ `shuf -i 10000-65535 -n 1`

---

## 🧠 Feynman Takeaway & Reflection

> [!TIP]
> **💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)**
> 1. **Parent → Child Subshell Boundary:** สคริปต์ที่รันขึ้นใหม่คือ Child Process — เฉพาะตัวแปรที่ `export` เท่านั้นจึงจะข้ามกำแพงจาก Shell หลักลงไปได้
> 2. **Arithmetic Mode vs Test Command:** `$(( ... ))` ใช้กฎคณิตศาสตร์ (ไม่สนเว้นวรรค, เรียกตัวแปรไร้ `$`, จำนวนเต็มล้วน) ต่างจาก `[ ... ]` ที่เป็นคำสั่ง Shell

> [!WARNING]
> **⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)**
> 1. **อย่าตั้งตัวแปรส่วนตัวเป็นตัวพิมพ์ใหญ่ล้วน:** อาจเขียนทับตัวแปรระบบอย่าง `$PATH` จนคำสั่ง `ls`/`cat` พังทั้ง Terminal
> 2. **`$((...))` vs `[ ... ]` Spacing & `~/.zshrc`:** `$((5+3))` ติดกันได้ แต่ `[ -z "$VAR" ]` บังคับเว้นวรรครอบ `[` `]` เสมอ และบน Kali ต้องแก้ `~/.zshrc` (ไม่ใช่ `~/.bashrc`)
> 3. **เพดาน 15-bit ของ `$RANDOM` (`32767`):** สุ่มพอร์ต `10000–65535` ไม่ครบทั้งช่วง ต้องใช้ `shuf -i 10000-65535 -n 1` แทน

---

[← Previous](02-variables-user-input-arguments.md) | [📚 Topic Hub](../bash-scripting-mastery.md) | [Next →](04-conditionals-flow-control.md)
