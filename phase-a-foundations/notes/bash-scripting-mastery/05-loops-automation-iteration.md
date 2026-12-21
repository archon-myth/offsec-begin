[← Previous](04-conditionals-flow-control.md) | [📚 Topic Hub](../bash-scripting-mastery.md)

# Module 05: Loops & Automation Iteration

> **Topic:** [Bash Scripting Mastery & Automation](../bash-scripting-mastery.md) · **Phase:** [Phase A — Core Foundations](../../) · **Status:** ✅ Completed

> [!NOTE]
> **Core Concept:** การวนซ้ำ: `while`, `until`, `for` loop และการอ่านข้อมูลจากไฟล์ทีละบรรทัดสำหรับงานสแกนเป้าหมายจำนวนมาก

---

## 💻 Essential Commands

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

## 💻 Practical Script: Ping Sweeper (Host Discovery)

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

## 💻 Practical Code: `while`, `until`, `for` & File Line-by-Line Patterns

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

---

## 🧠 Feynman Takeaway & Reflection

> [!TIP]
> **💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)**
> 1. **Line-by-Line Streaming (`while IFS= read -r`):** เป็นมาตรฐานเดียวในการอ่านไฟล์ Target List อย่างปลอดภัย ประหยัด RAM และไม่แตกบรรทัดที่มีช่องว่าง
> 2. **Loop Control & Silent Probing (`continue`, `break`, `/dev/null`):** ผสม `continue`/`break` เพื่อควบคุมจังหวะสแกน และส่ง Noise ลง `/dev/null` โดยยังใช้ Exit Code ตัดสินผลใน `if`/`until` ได้

> [!WARNING]
> **⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)**
> 1. **ห้ามใช้ `for line in $(cat file)`:** จะโหลดทั้งไฟล์เข้า RAM และหั่นข้อความทุกช่องว่างจน IP/String พัง
> 2. **ไฟล์ไม่มี Newline ปิดท้าย:** บรรทัดสุดท้ายอาจถูกข้าม — แก้ด้วย `while IFS= read -r target || [[ -n "$target" ]]; do`
> 3. **`count++` ลอยๆ พัง (`command not found`):** ต้องครอบด้วย `((count++))` (หรือ `count=$(( count + 1 ))` สำหรับ `#!/bin/sh`)

---

[← Previous](04-conditionals-flow-control.md) | [📚 Topic Hub](../bash-scripting-mastery.md)
