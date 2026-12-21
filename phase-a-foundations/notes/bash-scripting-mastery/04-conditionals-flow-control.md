[← Previous](03-environment-variables-arithmetic.md) | [📚 Topic Hub](../bash-scripting-mastery.md) | [Next →](05-loops-automation-iteration.md)

# Module 04: Conditionals & Flow Control

> **Topic:** [Bash Scripting Mastery & Automation](../bash-scripting-mastery.md) · **Phase:** [Phase A — Core Foundations](../../) · **Status:** ✅ Completed

> [!NOTE]
> **Core Concept:** การตัดสินใจเงื่อนไข: `if-elif-else`, ตรวจสอบตัวเลข, String, การมีอยู่ของไฟล์ และการใช้ `case` Statement

---

## 📝 Key Comparison Operators Cheat Sheet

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

## 💻 Practical Script: Port Scan Decision Engine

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

## 💻 Practical Code: `case` Multi-Pattern & Word Matching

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

## 💻 Practical Code: `if` / `if-else` / `if-elif-else` Patterns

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

---

## 🧠 Feynman Takeaway & Reflection

> [!TIP]
> **💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)**
> 1. **เลือก Test Construct ให้ตรง Target:** สคริปต์ Bash ทั่วไปใช้ `[[ ... ]]` (String/File) และ `(( ... ))` (Number) เพื่อความปลอดภัย — แต่ถ้าต้อง Portable บน `#!/bin/sh` ให้ใช้ `[ "$var" = "val" ]` และ `case`
> 2. **Exit Code = สัญญาณจราจรของ Automation:** ทุกคำสั่งคืนค่า `0–255` (`$?`) — การกำหนด `exit 0` / `exit 1` ให้ชัดเจนช่วยให้สคริปต์ต่อท่อด้วย `&&` / `||` ได้แม่นยำ

> [!WARNING]
> **⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)**
> 1. **บังคับเว้นวรรคหลัง `[` และก่อน `]`:** เพราะ `[` คือชื่อคำสั่ง (`test`) — พิมพ์ `[$ans == "y"]` จะพังด้วย `command not found` ทันที
> 2. **ลืม `"` ใน `[ ... ]`:** ถ้าใช้ Single Bracket `[ $ans = "y" ]` แล้วผู้ใช้กด Enter เปล่าๆ จะพังทันที (ต้องครอบ `"$ans"` หรือใช้ `[[ ... ]]`)
> 3. **Nested `if` ลืมปิด `fi`:** เปิด `if` กี่ชั้นต้องปิด `fi` ให้ครบจากในออกนอก (หรือยุบด้วย `&&` / `exit 1` Early Return)

---

[← Previous](03-environment-variables-arithmetic.md) | [📚 Topic Hub](../bash-scripting-mastery.md) | [Next →](05-loops-automation-iteration.md)
