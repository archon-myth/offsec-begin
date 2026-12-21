[← Previous](01-shebang-permissions-first-script.md) | [📚 Topic Hub](../bash-scripting-mastery.md) | [Next →](03-environment-variables-arithmetic.md)

# Module 02: Variables, User Input & CLI Arguments

> **Topic:** [Bash Scripting Mastery & Automation](../bash-scripting-mastery.md) · **Phase:** [Phase A — Core Foundations](../../) · **Status:** ✅ Completed

> [!NOTE]
> **Core Concept:** การประกาศตัวแปร, การรับ Input จากผู้ใช้ด้วย `read`, และการส่ง Argument เข้ามาในสคริปต์ (`$1`, `$2`, `$@`)

---

## 📝 Key Notes & Mindset
- การตั้งชื่อตัวแปรใน Bash ห้ามมีเว้นวรรคข้างเครื่องหมายเท่ากับ (`NAME="Alice"` ห้าม `NAME = "Alice"`)
- Double Quotes (`"..."`) ยอมให้เกิด Variable Expansion (`$VAR`), Single Quotes (`'...'`) มองทุกอย่างเป็นตัวอักษรตายตัว (Literal)
- Argument ตัวแทน: `$0` = ชื่อไฟล์สคริปต์, `$1` = Target IP, `$#` = จำนวน Argument ทั้งหมด, `$@` = รายการ Argument ทั้งหมด

## 💻 Practical Script: Target Selection Bot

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

## 💻 Practical Script: System & API Info Fetcher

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

---

## 🧠 Feynman Takeaway & Reflection

> [!TIP]
> **💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)**
> 1. **Declare Without `$`, Reference With `$`:** ใน Bash ทุกคำคือ String ปกติ — `$var` คือการเปิดกล่องตัวแปร ส่วน `$(cmd)` คือการรันคำสั่งแล้วนำผลลัพธ์มาแทนที่
> 2. **CLI Arguments & Interactive Fallback:** รับค่าด้วย `$1`/`$2` สำหรับ Automation และใช้ `read -p` (`-s` สำหรับ Secret) เป็น Fallback เมื่อผู้ใช้ไม่ได้ส่ง Argument เข้ามา

> [!WARNING]
> **⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)**
> 1. **ห้ามเว้นวรรครอบ `=`:** `name = "ReconBot"` จะพังด้วย `command not found` เพราะ Bash คิดว่า `name` คือคำสั่ง
> 2. **กับดัก Quotes (`"$file"` vs `'$file'` vs `$file`):** หาก `file="my target.txt"` — `'$file'` ไม่ดึงค่า, `$file` ไร้ Quote จะแตกเป็น 2 ไฟล์ (`my` และ `target.txt`), ต้องครอบ **`"$file"`** เสมอเพื่อให้เป็นไฟล์เดียว

---

[← Previous](01-shebang-permissions-first-script.md) | [📚 Topic Hub](../bash-scripting-mastery.md) | [Next →](03-environment-variables-arithmetic.md)
