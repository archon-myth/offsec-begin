# 💻 Bash Scripting & Automation Mastery

> **Phase:** `Phase A — Core Foundations` | **Tags:** `#bash` `#scripting` `#automation` `#tool-building`  
> **Status:** ✅ Completed | **Focus:** Bash Automation, Variables, Conditionals, Loops & Functions

---

## 📑 Core Modules Overview

- [x] [Module 01: Shebang, Permissions & First Script](#module-01-shebang-permissions--first-script)
- [x] [Module 02: Variables & Arguments ($1, $@)](#module-02-variables-user-input--cli-arguments)
- [x] [Module 03: Environment Variables & Math Operations](#module-03-environment-variables--arithmetic)
- [x] [Module 04: if, elif, case Flow Control (Game Engine)](#module-04-conditionals--flow-control)
- [x] [Module 05: while, until, for Loops (Network Scanner)](#module-05-loops--automation-iteration)

---

## Module 01: Shebang, Permissions & First Script
- **Status:** ✅ Completed
- **Core Concept:** โครงสร้างพื้นฐานของ Bash script: Shebang (`#!/bin/bash`), สิทธิ์การรัน (`chmod +x`), และการเรียกใช้งาน (`./script.sh`)

### 📝 Key Notes & Mindset
- Shebang (`#!`) คือตัวบอก Kernel ว่าต้องใช้ Interpreter ตัวไหนมารันสคริปต์นี้
- คำสั่ง `chmod +x` เป็นการเพิ่มสิทธิ์ Execute ให้ไฟล์สคริปต์สามารถทำงานได้เหมือนโปรแกรม Binary
- Exit Code: `$?` คืนค่า `0` เมื่อคำสั่งก่อนหน้าทำงานสำเร็จ และค่าที่ไม่ใช่ `0` (เช่น `1`, `127`) เมื่อเกิด Error

### 💻 Essential Commands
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

### 💻 Template Code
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

### 🧠 Feynman Takeaway & Reflection
#### 💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)
1. **Interpreter vs Login Shell:** Shebang บรรทัดแรกแยกขาดจาก Interactive Shell ที่พิมพ์อยู่ — เขียนสคริปต์ให้เลือก Interpreter ที่ Target รองรับ (`#!/bin/bash` หรือ `#!/bin/sh`) ไม่ใช่ตาม `$SHELL`
2. **Read vs Execute Privilege:** `bash script.sh` ต้องการแค่สิทธิ์ `r` (Bypass `noexec`) แต่ `./script.sh` ให้ Kernel รันตรงจึงบังคับสิทธิ์ `x`
3. **Target Portability (`sh` vs `bash`):** ในงาน Post-Exploitation บน Container/Embedded ให้เขียน POSIX `#!/bin/sh` (`[ "$var" = ... ]`) เพื่อไม่ให้สคริปต์ตายเพราะขาด `/bin/bash`

#### ⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)
1. **อย่าใส่ `#!/usr/bin/zsh` ตาม `which $SHELL`:** พฤติกรรม Array (Zsh เริ่ม Index 1, Bash เริ่ม 0) และความเข้ากันได้บน Server ที่ไม่มี Zsh จะทำให้สคริปต์พัง
2. **`bad interpreter` บนระบบเก่า:** เครื่องรุ่นเก่าที่ยังไม่ทำ `usr-merge` อาจไม่มี `/usr/bin/bash` — ให้ยึด `#!/bin/bash` หรือ `#!/usr/bin/env bash` เสมอ

---

## Module 02: Variables, User Input & CLI Arguments
- **Status:** ✅ Completed
- **Core Concept:** การประกาศตัวแปร, การรับ Input จากผู้ใช้ด้วย `read`, และการส่ง Argument เข้ามาในสคริปต์ (`$1`, `$2`, `$@`)

### 📝 Key Notes & Mindset
- การตั้งชื่อตัวแปรใน Bash ห้ามมีเว้นวรรคข้างเครื่องหมายเท่ากับ (`NAME="Alice"` ห้าม `NAME = "Alice"`)
- Double Quotes (`"..."`) ยอมให้เกิด Variable Expansion (`$VAR`), Single Quotes (`'...'`) มองทุกอย่างเป็นตัวอักษรตายตัว (Literal)
- Argument ตัวแทน: `$0` = ชื่อไฟล์สคริปต์, `$1` = Target IP, `$#` = จำนวน Argument ทั้งหมด, `$@` = รายการ Argument ทั้งหมด

### 💻 Practical Script: Target Selection Bot
```bash
#!/bin/bash

# การประกาศตัวแปร (ห้ามมีเว้นวรรคข้างเครื่องหมาย =)
name="ReconBot"
echo "[+] Active Tool: $name"        # ใช้ $name เพื่อดึงค่าภายในตัวแปรออกมา (ถ้าไม่ใส่ $ จะพิมพ์คำว่า name ตรงๆ)

# Command Substitution: รันคำสั่งข้างใน $() แล้วนำ Output มาเก็บใส่ตัวแปร
user=$(whoami)
echo "[+] Running as: $user"

# การรับค่าจากผู้ใช้ (User Input) — แบบแยกบรรทัด vs แบบบรรทัดเดียว (-p)
echo "My name:"                     # echo จะขึ้นบรรทัดใหม่ ทำให้ผู้ใช้ต้องพิมพ์คำตอบในบรรทัดถัดไป
read name

read -p "My name: " name            # -p (prompt) แสดงข้อความถามแล้วรอรับค่าต่อท้ายในบรรทัดเดียวกันทันที

# รับค่า Target ผ่าน Argument แรก หรือถามผ่าน read
TARGET=$1

if [ -z "$TARGET" ]; then
    read -p "Enter Target IP / Domain: " TARGET
fi

read -p "Enter Target Port [Default 80]: " PORT
PORT=${PORT:-80}

echo "[+] Initializing scan against Target: $TARGET on Port: $PORT"
echo "[+] Command that will be executed: nc -zv $TARGET $PORT"
```

### 💻 Practical Script: System & API Info Fetcher
```bash
#!/bin/bash

# ดึงข้อมูล Private/Public IP, สภาพอากาศ และ API ด้วย Command Substitution
PRIVATE_IP=$(hostname -I | awk '{print $1}')
PUBLIC_IP=$(curl -s ifconfig.me)
WEATHER=$(curl -s "wttr.in/?0")
JOKE=$(curl -s -H "Accept: text/plain" https://icanhazdadjoke.com/)

echo "Your Private IP Address is $PRIVATE_IP and your Public IP Address is $PUBLIC_IP"
echo "The weather today is:"
echo "$WEATHER"
echo ""
echo "Here is your dad joke of the day: $JOKE"
```

- **กลไก Variable Expansion (`name="..."` vs `$name`) & Command Substitution (`$(...)`):**
  - กำหนดค่าใช้ `name="..."` (อ้างตัวกล่อง) · เรียกใช้ต้องใส่ `$` (`$name`) เพื่อทำ Variable Expansion (ไม่งั้น Bash มองเป็น Literal String)
  - ครอบคำสั่งด้วย **`$(command)`** (เช่น `user=$(whoami)`) เพื่อรันคำสั่งแล้วเก็บผลลัพธ์ `stdout` ลงตัวแปร (หากเขียน `"whoami"` จะได้แค่ข้อความตรงๆ)
- **การรับ Input (`echo` + `read` vs `read -p` / `-s`) & Positional Parameters (`$0`, `$1`, `$2`):**
  - `echo` ขึ้นบรรทัดใหม่ทำให้ `read` รับค่าบรรทัดล่าง ส่วน **`read -p "Prompt: " var`** ถามและรับค่าต่อท้ายในบรรทัดเดียวกัน *(เพิ่ม `-s` เป็น `read -sp` เพื่อซ่อนรหัสผ่าน/Token)*
  - เมื่อรัน `./name.sh Alice 8080`: `$0` = `./name.sh`, `$1` = `Alice`, `$2` = `8080` — นิยมตั้ง `name=$1` เพื่อให้อ่านโค้ดง่าย

### 🧠 Feynman Takeaway & Reflection
#### 💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)
1. **Declare Without `$`, Reference With `$`:** ใน Bash ทุกคำคือ String ปกติ — `$var` คือการเปิดกล่องตัวแปร ส่วน `$(cmd)` คือการรันคำสั่งแล้วนำผลลัพธ์มาแทนที่
2. **CLI Arguments & Interactive Fallback:** รับค่าด้วย `$1`/`$2` สำหรับ Automation และใช้ `read -p` (`-s` สำหรับ Secret) เป็น Fallback เมื่อผู้ใช้ไม่ได้ส่ง Argument เข้ามา

#### ⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)
1. **ห้ามเว้นวรรครอบ `=`:** `name = "ReconBot"` จะพังด้วย `command not found` เพราะ Bash คิดว่า `name` คือคำสั่ง
2. **กับดัก Quotes (`"$file"` vs `'$file'` vs `$file`):** หาก `file="my target.txt"` — `'$file'` ไม่ดึงค่า, `$file` ไร้ Quote จะแตกเป็น 2 ไฟล์ (`my` และ `target.txt`), ต้องครอบ **`"$file"`** เสมอเพื่อให้เป็นไฟล์เดียว

---

## Module 03: Environment Variables & Arithmetic
- **Status:** ✅ Completed
- **Core Concept:** System Variables (`$USER`, `$PWD`, `$SHELL`, `$HOSTNAME`, `$PATH`, `$RANDOM`), การคำนวณเลขคณิตด้วย `$(( ))`

### 📝 Key Notes & Mindset
- Built-in Environment Variables ของระบบจะใช้ **ตัวพิมพ์ใหญ่ทั้งหมด (UPPERCASE)** เสมอ (ดูทั้งหมดได้ด้วยคำสั่ง `env` หรือ `printenv`)
- `$RANDOM` สร้างตัวเลขสุ่ม 0 – 32767 มีประโยชน์มากในการสร้าง Port สุ่ม, รหัสชั่วคราว, หรือการสุ่มโจมตี
- การคำนวณเลขคณิตใน Bash ใช้ไวยากรณ์ `$(( expression ))` เช่น `$(( 10 * 5 ))`

### 💻 Essential Commands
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

### 💻 Practical Code: Random Generator & Math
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

### 🧠 Feynman Takeaway & Reflection
#### 💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)
1. **Parent → Child Subshell Boundary:** สคริปต์ที่รันขึ้นใหม่คือ Child Process — เฉพาะตัวแปรที่ `export` เท่านั้นจึงจะข้ามกำแพงจาก Shell หลักลงไปได้
2. **Arithmetic Mode vs Test Command:** `$(( ... ))` ใช้กฎคณิตศาสตร์ (ไม่สนเว้นวรรค, เรียกตัวแปรไร้ `$`, จำนวนเต็มล้วน) ต่างจาก `[ ... ]` ที่เป็นคำสั่ง Shell

#### ⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)
1. **อย่าตั้งตัวแปรส่วนตัวเป็นตัวพิมพ์ใหญ่ล้วน:** อาจเขียนทับตัวแปรระบบอย่าง `$PATH` จนคำสั่ง `ls`/`cat` พังทั้ง Terminal
2. **`$((...))` vs `[ ... ]` Spacing & `~/.zshrc`:** `$((5+3))` ติดกันได้ แต่ `[ -z "$VAR" ]` บังคับเว้นวรรครอบ `[` `]` เสมอ และบน Kali ต้องแก้ `~/.zshrc` (ไม่ใช่ `~/.bashrc`)
3. **เพดาน 15-bit ของ `$RANDOM` (`32767`):** สุ่มพอร์ต `10000–65535` ไม่ครบทั้งช่วง ต้องใช้ `shuf -i 10000-65535 -n 1` แทน

---

## Module 04: Conditionals & Flow Control
- **Status:** ✅ Completed
- **Core Concept:** การตัดสินใจเงื่อนไข: `if-elif-else`, ตรวจสอบตัวเลข, String, การมีอยู่ของไฟล์ และการใช้ `case` Statement

### 📝 Key Comparison Operators Cheat Sheet
| Operator          | Type   | Meaning                                                                        |
| :---------------- | :----- | :----------------------------------------------------------------------------- |
| `-eq`, `-ne`      | Number | เท่ากับ (`equal`), ไม่เท่ากับ (`not equal`)                                    |
| `-gt`, `-lt`      | Number | มากกว่า (`greater than`), น้อยกว่า (`less than`)                               |
| `-ge`, `-le`      | Number | มากกว่าหรือเท่ากับ (`greater or equal`), น้อยกว่าหรือเท่ากับ (`less or equal`) |
| `=` / `==`, `!=`  | String | ข้อความตรงกัน, ไม่ตรงกัน                                                       |
| `-z`, `-n`        | String | ข้อความว่างเปล่า (`zero length`), ข้อความไม่ว่าง (`non-zero`)                  |
| `-e`              | File   | มีอยู่จริง (ทั้งไฟล์, โฟลเดอร์, หรือ Symlink)                                  |
| `-f`              | File   | ไฟล์นี้มีอยู่จริงและเป็น Regular file                                          |
| `-d`              | File   | โฟลเดอร์นี้มีอยู่จริง                                                          |
| `-s`              | File   | ไฟล์มีขนาดมากกว่า 0 bytes (ไม่ว่างเปล่า)                                       |
| `-r`, `-w`, `-x`  | File   | มีสิทธิ์ อ่าน (`read`), เขียน (`write`), รัน (`execute`)                       |
| `-L`              | File   | เป็น Symbolic Link (Symlink)                                                   |
| `&&`, `\|\|`, `!` | Logic  | และ (`AND`), หรือ (`OR`), นิเสธ (`NOT`)                                        |

> **POSIX `#!/bin/sh` Note:** ตัวดำเนินการ Number (`-eq`..`-le`), File (`-e`..`-L`), และ `-z`, `-n`, `!=` ใช้ใน `#!/bin/sh` ได้ **เหมือนเดิมทั้งหมด** ยกเว้น 2 จุด: เทียบ String เท่ากันต้องใช้ **`=`** ตัวเดียว (ห้าม `==`) และ `&&` / `||` ต้องเชื่อมข้างนอก `[ ... ] && [ ... ]` เท่านั้น

### 💻 Practical Script: Port Scan Decision Engine
```bash
#!/bin/bash

TARGET=$1

if [ -z "$TARGET" ]; then
    echo "Usage: $0 <target-ip>"
    exit 1
fi

echo "Select Scan Profile:"
echo "1) Fast Scan (Top 100 ports)"
echo "2) Comprehensive Full Scan (All 65535 ports)"
echo "3) Vulnerability Script Scan"
read -p "Option [1-3]: " CHOICE

case $CHOICE in
    1)
        echo "[*] Launching Fast Scan on $TARGET..."
        nmap -F "$TARGET"
        ;;
    2)
        echo "[*] Launching Comprehensive Scan on $TARGET..."
        nmap -p- -T4 "$TARGET"
        ;;
    3)
        echo "[*] Launching Vuln Script Scan on $TARGET..."
        nmap --script=vuln "$TARGET"
        ;;
    *)
        echo "[-] Invalid option selected."
        exit 1
        ;;
esac
```

### 💻 Practical Code: `case` Multi-Pattern & Word Matching
```bash
#!/bin/bash

read -p "Action [start/stop/status] or confirm (y/n): " ACTION

case "$ACTION" in
    start|START)                    # คำทั่วไปที่ไม่มีเว้นวรรค ไม่ต้องใส่ "" ก็ได้ (คั่นหลายค่าด้วย |)
        echo "[+] Service started"
        ;;
    y|Y|yes|YES)                    # จับหลายคำตอบพร้อมกันในเคสเดียว
        echo "[+] Confirmed"
        ;;
    "dry run")                      # คำที่มีเว้นวรรค ต้องครอบ "" ไว้
        echo "[*] Simulating..."
        ;;
    10.*)                           # รองรับ Wildcard (จับ IP ที่ขึ้นต้นด้วย 10.)
        echo "[+] Internal lab subnet matched"
        ;;
    *)                              # Default Case (เหมือน else)
        echo "[-] Unknown action: $ACTION"
        ;;
esac
```

### 💻 Practical Code: `if` / `if-else` / `if-elif-else` Patterns
```bash
#!/bin/bash

read -p "Confirm target scope? (y/n): " ans

# โครงสร้าง if-else (ใช้ [[ ... ]] ที่ปลอดภัยต่อค่าว่างและเว้นวรรค)
if [[ $ans == "y" ]]; then
    echo "[+] Scope confirmed. Proceeding..."
elif [[ $ans == "n" ]]; then
    echo "[-] Aborted by operator."
    exit 0
else
    echo "[!] Invalid input."
    exit 1
fi

# การเชื่อมหลายเงื่อนไข (AND / OR / NOT) — เลือกใช้ตามลักษณะข้อมูล
num=110
if (( num > 100 && num < 120 )); then                 # 1. ตัวเลขล้วน: ใช้ (( ... )) เขียนเหมือน C/Java ได้เลย
    echo "[+] Numeric range matched"
fi

if [[ $num -gt 100 && $num -lt 120 ]]; then           # 2. ทั่วไป (String/File/Number): ใช้ [[ ... ]] เชื่อม &&, || ข้างในได้
    echo "[+] Double-bracket condition matched"
fi

if [ "$num" -gt 100 ] && [ "$num" -lt 120 ]; then     # 3. POSIX [ ... ]: ต้องแยกวงเล็บแล้วเชื่อม &&, || ข้างนอก
    echo "[+] POSIX condition matched"
fi

# Nested if (if ซ้อน if) — เปิด if กี่ตัว ต้องปิดด้วย fi ครบทุกตัว (ตัวในปิดก่อน ตัวนอกปิดทีหลัง)
if [[ $EUID -eq 0 ]]; then
    if [[ -f "/etc/shadow" ]]; then
        echo "[+] Running as root and /etc/shadow is accessible"
    else
        echo "[!] Running as root, but target file missing"
    fi
fi
```

- **โครงสร้าง `if` / `[ ... ]` / `[[ ... ]]` / `(( ... ))` / `case` & Exit Codes:**
  - **`; then` & `fi` / `esac`:** `; then` ใช้คั่นคำสั่งเมื่อเขียน `then` บรรทัดเดียวกับ `if` · `fi` (`if` กลับหลัง) ปิดบล็อก `if`, `esac` (`case` กลับหลัง) ปิดบล็อก `case`
  - **`[ ... ]` vs `[[ ... ]]` vs `(( ... ))`:** `[ ... ]` คือคำสั่ง `test` (POSIX) ต้องครอบ `"$var"` และเชื่อมเงื่อนไขข้างนอก (`[ c1 ] && [ c2 ]`) · `[[ ... ]]` (Bash/Zsh) ปลอดภัยต่อค่าว่าง/เว้นวรรค เชื่อม `&&`/`||` ข้างในได้ และรองรับ Wildcard/Regex (`=~`) · `(( ... ))` ใช้เทียบตัวเลขล้วนแบบ C/Java (`>`, `<`, `==` ไม่ต้องใส่ `$`) — *เฉพาะ `#!/bin/bash`*
  - **`case` Statement (รองรับทั้ง `bash` และ `sh`):** จับคู่ได้ทั้งตัวเลข/คำ/Wildcard (`10.*)`), คั่นหลายค่าด้วย `|`, ปิดแต่ละเคสด้วย `;;`, และมี `*)` เป็น Default — คำทั่วไปไม่มีเว้นวรรคไม่ต้องใส่ `""` แต่ถ้ามีเว้นวรรคหรือจับ `*` ตรงๆ ต้องใส่ `""` (`"dry run"`, `"*"`)
  - **Exit Codes (`0–255`):** `0` = Success (`&&` ทำต่อ), `≠ 0` = Failure (`1` General Error, `2` Syntax, `126` No `x`, `127` Not Found, `130` `Ctrl+C`, `137` `kill -9`, `143` `kill` — *กฎ `128 + Signal`*)

### 🧠 Feynman Takeaway & Reflection
#### 💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)
1. **เลือก Test Construct ให้ตรง Target:** สคริปต์ Bash ทั่วไปใช้ `[[ ... ]]` (String/File) และ `(( ... ))` (Number) เพื่อความปลอดภัย — แต่ถ้าต้อง Portable บน `#!/bin/sh` ให้ใช้ `[ "$var" = "val" ]` และ `case`
2. **Exit Code = สัญญาณจราจรของ Automation:** ทุกคำสั่งคืนค่า `0–255` (`$?`) — การกำหนด `exit 0` / `exit 1` ให้ชัดเจนช่วยให้สคริปต์ต่อท่อด้วย `&&` / `||` ได้แม่นยำ

#### ⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)
1. **บังคับเว้นวรรคหลัง `[` และก่อน `]`:** เพราะ `[` คือชื่อคำสั่ง (`test`) — พิมพ์ `[$ans == "y"]` จะพังด้วย `command not found` ทันที
2. **ลืม `"` ใน `[ ... ]`:** ถ้าใช้ Single Bracket `[ $ans = "y" ]` แล้วผู้ใช้กด Enter เปล่าๆ จะพังทันที (ต้องครอบ `"$ans"` หรือใช้ `[[ ... ]]`)
3. **Nested `if` ลืมปิด `fi`:** เปิด `if` กี่ชั้นต้องปิด `fi` ให้ครบจากในออกนอก (หรือยุบด้วย `&&` / `exit 1` Early Return)

---

## Module 05: Loops & Automation Iteration
- **Status:** ✅ Completed
- **Core Concept:** การวนซ้ำ: `while`, `until`, `for` loop และการอ่านข้อมูลจากไฟล์ทีละบรรทัดสำหรับงานสแกนเป้าหมายจำนวนมาก

### 💻 Essential Commands
```bash
# ตรวจสอบว่า Port ปลายทางเปิดอยู่หรือไม่ด้วย Netcat (ใช้บ่อยคู่กับ until/if)
nc -z -w 1 10.10.10.5 80 2>/dev/null    # -z สแกนไม่ส่งข้อมูล, -w 1 รอไม่เกิน 1 วินาที, 2>/dev/null ทิ้ง Error

# สร้างชุดลำดับตัวเลขสำหรับ Loop (หรือใช้ Brace Expansion {1..254})
seq 1 254                       # สร้างเลข 1-254 (รองรับตัวแปร เช่น seq 1 "$MAX" และใช้ใน #!/bin/sh ได้)
seq 1 2 10                      # นับทีละ 2 (1, 3, 5, 7, 9)
seq -w 1 10                     # เติม 0 นำหน้าให้หลักเท่ากัน (01..10)

# ควบคุมการทำงานภายใน Loop
continue                        # ข้ามรอบปัจจุบันไปเริ่มรอบถัดไปทันที
break                           # หยุดและออกจาก Loop ทันที
```

### 💻 Practical Script: Ping Sweeper (Host Discovery)
```bash
#!/bin/bash

# สแกน Subnet /24 เพื่อค้นหา Host ที่เปิดอยู่ (Host Discovery)
SUBNET="192.168.1"

echo "[*] Scanning active hosts in $SUBNET.0/24..."

for ip in $(seq 1 254); do
    # ส่ง Ping 1 ครั้ง รอไม่เกิน 1 วินาที ถ้ารอดให้แสดงผล
    ping -c 1 -W 1 "$SUBNET.$ip" > /dev/null 2>&1 && echo "[+] Host is UP: $SUBNET.$ip" &
done

# รอ Background processes ทั้งหมดทำงานเสร็จ
wait
echo "[*] Sweep completed."
```

### 💻 Practical Code: `while`, `until`, `for` & File Line-by-Line Patterns
```bash
#!/bin/bash

# 1. while loop: วนซ้ำ "ตราบใดที่" เงื่อนไขเป็นจริง (True)
count=1
while (( count <= 5 )); do
    echo "[+] Attempt #$count"
    ((count++))
done

# 2. until loop: วนซ้ำ "จนกว่า" เงื่อนไขจะเป็นจริง (ตรงข้ามกับ while — เหมาะกับการรอ Service เปิด)
until nc -z -w 1 10.10.10.5 80 2>/dev/null; do
    echo "[*] Waiting for target port 80..."
    sleep 2
done
echo "[+] Port 80 is OPEN!"

# 3. for loop: วนตามรายการค่าที่กำหนด หรือช่วงตัวเลข {start..end}
for port in 21 22 80 443 445 3389; do
    echo "[*] Checking port $port..."
done

for i in {1..5}; do
    echo "[+] Iteration $i"
done

# 4. อ่านไฟล์ทีละบรรทัดแบบพื้นฐาน (นับเลขบรรทัดแสดงผล)
x=1
while read -r line; do
    echo "Line $x: $line"
    (( x ++ ))
done < targets.txt

# 5. อ่านไฟล์เป้าหมายทีละบรรทัดแบบ Production (เก็บช่องว่างครบ + ข้ามบรรทัดว่าง/Comment)
TARGET_FILE="targets.txt"
while IFS= read -r target; do
    [[ -z "$target" || "$target" == \#* ]] && continue    # ข้ามบรรทัดว่างและบรรทัดที่ขึ้นต้นด้วย #
    echo "[*] Scanning $target..."
    nmap -F "$target"
done < "$TARGET_FILE"

# 6. ตรวจสอบสถานะหลายเป้าหมายด้วย for + if ping (เช็ค Exit Code โดยตรงและทิ้ง Output ลง /dev/null)
for host in 10.10.10.1 10.10.10.2 google.com; do
    if ping -q -c 2 -W 1 "$host" > /dev/null 2>&1; then
        echo "[+] $host is UP"
    else
        echo "[-] $host is DOWN"
    fi
done

# 7. break vs continue: ควบคุมจังหวะ Loop (continue = ข้ามรอบนี้, break = ออกจาก Loop ทันที)
for port in 21 22 80 443 8080; do
    if [[ $port -eq 22 ]]; then
        continue                # ข้ามรอบนี้ (Skip port 22) ไม่ทำคำสั่งด้านล่างแล้วไปพอร์ตถัดไปทันที
    fi
    if nc -z -w 1 10.10.10.5 "$port" 2>/dev/null; then
        echo "[+] Found open port: $port — stopping scan."
        break                   # เจอพอร์ตเปิดแล้วหยุด Loop ทันที (ถ้า Loop ซ้อน Loop ใช้ break 2 ได้)
    fi
done
```

- **กลไกอ่านไฟล์ทีละบรรทัด (`while IFS= read -r target ... done < "$TARGET_FILE"`):**
  - `done < "$TARGET_FILE"` ป้อนข้อมูลทีละบรรทัดเข้า `stdin` ของ Loop จนถึง EOF (`read` คืน False แล้วจบ Loop)
  - `IFS=` ป้องกัน `read` ตัดเว้นวรรคหัว-ท้ายบรรทัด · `-r` (Raw) ป้องกันการกิน Backslash (`\`) · `target` รับค่าทีละบรรทัด (เปลี่ยนชื่อได้)
  - `[[ -z "$target" || "$target" == \#* ]] && continue` ข้ามบรรทัดว่างและ Comment (`\#*` ต้องใส่ `\` หน้า `#`)
- **Netcat Check, Sequence Generation & Loop Conditions:**
  - **`nc -z -w 1 <ip> <port> 2>/dev/null`:** `-z` (Zero-I/O) เช็กแค่ Port เปิดไหม, `-w 1` Timeout 1 วินาที, ใช้ Exit Code `0` ใน `until`
  - **`{1..254}` vs `$(seq 1 "$MAX")`:** `{1..254}` เร็วกว่าแต่ใส่ตัวแปรไม่ได้ (`{1..$MAX}` พัง) · `$(seq 1 "$MAX")` ใส่ตัวแปรได้และใช้ใน `#!/bin/sh` ได้
  - **เงื่อนไข Loop:** `while` / `until` รับเงื่อนไขเหมือน `if` 100% (`(( ))`, `[[ ]]`, `[ ]`, หรือคำสั่ง Linux ตรงๆ) · `for` ใช้ `for x in ...` หรือ `for (( i=1; i<=5; i++ ))` (`#!/bin/bash` เท่านั้น)
- **Redirection & `/dev/null` (`1` = `stdout`, `2` = `stderr`):**
  - **`/dev/null` คือ "หลุมดำ"** ที่ส่งอะไรเข้าไปก็จะหายวับไปเลย — **`> /dev/null`** (`1>/dev/null`) ทิ้งผลลัพธ์ปกติ (`stdout`) แต่ยังแสดง Error (`stderr`) · **`2>/dev/null`** ทิ้งเฉพาะ Error แต่ยังแสดงผลลัพธ์ปกติ (เช่น `find / -perm -4000 2>/dev/null`) · **`> /dev/null 2>&1`** (`&>/dev/null`) เอาท่อ `2` มาต่อเข้าหลุมดำเดียวกับท่อ `1` ทำให้เงียบสนิท 100% โดย `if`/`until` ยังตรวจ Exit Code ได้ตามปกติ

### 🧠 Feynman Takeaway & Reflection
#### 💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)
1. **Line-by-Line Streaming (`while IFS= read -r`):** เป็นมาตรฐานเดียวในการอ่านไฟล์ Target List อย่างปลอดภัย ประหยัด RAM และไม่แตกบรรทัดที่มีช่องว่าง
2. **Loop Control & Silent Probing (`continue`, `break`, `/dev/null`):** ผสม `continue`/`break` เพื่อควบคุมจังหวะสแกน และส่ง Noise ลง `/dev/null` โดยยังใช้ Exit Code ตัดสินผลใน `if`/`until` ได้

#### ⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)
1. **ห้ามใช้ `for line in $(cat file)`:** จะโหลดทั้งไฟล์เข้า RAM และหั่นข้อความทุกช่องว่างจน IP/String พัง
2. **ไฟล์ไม่มี Newline ปิดท้าย:** บรรทัดสุดท้ายอาจถูกข้าม — แก้ด้วย `while IFS= read -r target || [[ -n "$target" ]]; do`
3. **`count++` ลอยๆ พัง (`command not found`):** ต้องครอบด้วย `((count++))` (หรือ `count=$(( count + 1 ))` สำหรับ `#!/bin/sh`)
