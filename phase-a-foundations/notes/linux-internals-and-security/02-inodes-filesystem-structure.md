[← Previous](01-security-philosophy-architecture.md) | [📚 Topic Hub](../linux-internals-and-security.md) | [Next →](03-network-interfaces-configuration.md)

# Module 02: Inodes & Filesystem Structure

> **Topic:** [Linux Internals & Security Engineering](../linux-internals-and-security.md) · **Phase:** [Phase A — Core Foundations](../../) · **Status:** ✅ Completed

> [!NOTE]
> **Core Concept:** Inodes คือ Data structure ที่เก็บ Metadata ของไฟล์ (Permissions, Owner, Size, Pointer to data blocks) แต่ไม่เก็บชื่อไฟล์!

---

## 📝 Key Notes & Mindset
- **Dual-Perspective Mindset (ฝึกทั้งรุกและรับ — Offense + Defense):** นักปฏิบัติสาย Security ที่แข็งแกร่งต้องเข้าใจทั้งฝั่งโจมตี (Red Team) และฝั่งป้องกัน (Blue Team / เช่น การวาง IDS อย่าง Snort และการแกะ Log/Config) เพราะทั้งสองฝั่งคือกระจกสะท้อนกันและกัน — **รู้วิธีป้องกัน ➔ เห็นจุดบอดและวิธีหลบเลี่ยง; รู้วิธีโจมตี ➔ วางแนวรับและจุดดักจับได้ตรงจุด**, ทำให้มองเกมครบทุกมิติและพัฒนาฝีมือได้ก้าวกระโดด
- **Curse of Knowledge & Simplicity (*Less is More*):** ผู้เชี่ยวชาญมักเผลอลืมไปว่าผู้เริ่มต้นยังไม่รู้พื้นฐานอะไรบ้าง และมักทำให้สิ่งต่างๆ ซับซ้อนเกินจำเป็น — ทั้งการออกแบบเครื่องมือและการจดบันทึก/อธิบายจึงควรยึดหลัก **"เรียบง่ายที่สุดเท่าที่ทำได้ แต่ทรงพลัง"** ให้เข้าใจแก่นได้ทันทีโดยไม่ซับซ้อนเกินเหตุ
- **`/etc/apt/sources.list` (สมุดรายชื่อคลังแพ็กเกจ):** เปรียบเสมือนรายชื่อ App Store ที่ระบบใช้โหลดโปรแกรม (บรรทัดที่มี `#` นำหน้าคือปิดใช้งาน/Comment) — โดยค่ามาตรฐานของ Kali Linux ยุคใหม่จะมีเพียงบรรทัดเดียวคือ `deb https://http.kali.org/kali kali-rolling main contrib non-free non-free-firmware`
- **การแก้ปัญหาติดตั้ง `snort` / หาแพ็กเกจไม่เจอ & คำเตือน FrankenDebian:** บางเครื่องมือ (เช่น `snort`) หรือ Dependency อาจถูกถอดออกจาก `kali-rolling` ชั่วคราว ทำให้ `apt install` ฟ้องหาไม่เจอ วิธีแก้ชั่วคราวคือเพิ่ม Repo ข้ามค่าย (เช่น Debian `stable` หรือ Parrot) ลงใน `/etc/apt/sources.list` แล้วรัน `apt update` **⚠️ คำเตือนสำคัญ:** ห้ามเปิด Repo ข้ามค่ายทิ้งไว้ถาวรเด็ดขาด (*FrankenDebian*) เพราะหากเผลอรัน `apt upgrade` / `full-upgrade` จะทำให้ Library ของระบบตีกันจน OS พังได้ — เมื่อติดตั้งโปรแกรมเสร็จต้องใส่ `#` ปิด Repo เสริมทันที (หรือเลือก Compile จาก Source Code แทน)
- **การอ่านไฟล์ Config ยาว vs สั้น (`cat` vs `head` vs `tail` vs `nl` vs `more` vs `less`):** `cat` จะเทเนื้อหาทั้งหมดในไฟล์ออกมาทีเดียว (เหมาะกับไฟล์สั้นๆ อย่าง `sources.list`), `head` ดึงเฉพาะ **10 บรรทัดแรก** และ `tail` ดึงเฉพาะ **10 บรรทัดสุดท้าย** (ระบุจำนวนเองได้ด้วย `-<n>` เช่น `head -20` / `tail -20` รวมถึง `tail -f` สำหรับเฝ้าดู Log แบบ Real-time), **`nl` (Number Lines)** ใช้พิมพ์ไฟล์พร้อม**เลขบรรทัดกำกับ** (Default นับเฉพาะบรรทัดที่มีข้อความ ไม่นับบรรทัดว่าง ต่างจาก `cat -n`), **`more`** ใช้เปิดอ่านไฟล์ยาวๆ ทีละหน้าจอ (`Enter` = ลง 1 บรรทัด, `Spacebar` = ลง 1 หน้า, `q` = ออก) ส่วน **`less`** (*"less is more"* — มุขคลาสสิกในโลก UNIX ที่ตั้งชื่อล้อ `more` ตรงข้ามตรงตัว: ชื่อ "น้อย" แต่ความสามารถ "มาก" กว่า และกิน RAM น้อยกว่า Editor) คือ Pager ยุคใหม่ที่เลื่อนขึ้น-ลงอิสระ (`↑`/`↓`, `Spacebar`/`b`), ไม่โหลดทั้งไฟล์เข้า RAM (เปิด Log ขนาด GB ได้ลื่น) และค้นหาคำได้ด้วย **`/<คำที่หา>`** (`n` = ถัดไป, `N` = ย้อนกลับ, `q` = ออก)
- **การค้นหาและแทนที่ข้อความอัตโนมัติ (`sed` — Stream Editor):** เปรียบเสมือนฟังก์ชัน *Find & Replace* แต่ทำงานบน Terminal โดยไม่ต้องเปิดไฟล์ (โครงสร้างหลัก `sed 's/คำเดิม/คำใหม่/g' <file>`) — `s` ย่อมาจาก **Substitute** (แทนที่), `g` (**Global**) คือแก้ทุกจุดในบรรทัด (ถ้าไม่ใส่ `g` จะแก้แค่คำแรกของบรรทัด) และ **`-i` (In-place)** คือบันทึกทับไฟล์จริง *(**ทิป:** รันแบบไม่ใส่ `-i` ก่อนเสมอเพื่อดูตัวอย่างผลลัพธ์บนหน้าจอ และควรใส่ `'...'` ครอบ Pattern เสมอ — แม้คำสั้นๆ ที่ไม่มีช่องว่างจะรันแบบไม่ใส่ quotes ได้ แต่ `'...'` จะป้องกันไม่ให้ Shell/Zsh ตีความช่องว่างหรืออักขระพิเศษอย่าง `*`, `?`, `$` ผิดพลาด)*
- **ความสำคัญของช่องว่าง (Whitespace: Shell vs Python):** ใน Shell (Bash/Zsh) ช่องว่างเป็นแค่ตัวคั่นคำ (`cat  file` กับ `cat file` ทำงานเหมือนกันเป๊ะ) ต่างจาก **Python** ที่ใช้ระยะย่อหน้า (Indentation) กำหนดบล็อกโค้ด ถ้าเว้นวรรคผิดจะ Error ทันที *(ข้อยกเว้นใน Shell: ชื่อไฟล์ที่มีช่องว่างต้องครอบด้วย `"..."` และตอนตั้งตัวแปร `VAR="val"` ห้ามมีช่องว่างรอบ `=`)*
- **Shell, Bash vs Zsh (`zsh`) และ `kali-tweaks`:** **Shell** คือล่ามที่รับคำสั่งจากเราไปคุยกับ Kernel — **Bash** (`~/.bashrc`) คือมาตรฐานสากลของ Linux และงานเขียน Script ทุก Server, ส่วน **Zsh** (`~/.zshrc`) คือ Shell เริ่มต้นของ Kali ยุคใหม่ (ตั้งแต่ 2020.4) ที่เพิ่มความสะดวกหน้าจอ (Syntax Highlighting สีเขียว/แดง, Auto-suggestions เดาคำสั่งจากประวัติ, Tab completion แบบเลือกเมนูได้) หากต้องการสลับกลับเป็น Bash ให้ใช้เมนู **`kali-tweaks`** (Shell & Prompt) หรือ `chsh -s /bin/bash`

## 💻 Essential Commands

```bash
# ตรวจสอบและสลับ Shell (Bash vs Zsh)
echo $SHELL                        # ตรวจสอบ Shell หลักที่ใช้งานอยู่ (/bin/bash หรือ /bin/zsh)
kali-tweaks                        # เปิดเมนูตั้งค่าระบบ Kali (เลือก Shell & Prompt เพื่อสลับ Bash/Zsh)
chsh -s /bin/bash                  # เปลี่ยน Default Shell เป็น Bash ด้วยคำสั่งมาตรฐาน Linux

# อ่านไฟล์ทั้งหมด vs ส่วนหัว vs ส่วนท้าย vs ใส่เลขบรรทัด (File Inspection)
cat /etc/apt/sources.list          # แสดงเนื้อหาทั้งหมดของไฟล์ (เหมาะกับไฟล์สั้น)
head /etc/snort/snort.conf         # แสดงเฉพาะ 10 บรรทัดแรกของไฟล์ (Default)
head -20 /etc/snort/snort.conf     # แสดง 20 บรรทัดแรก (เปลี่ยนตัวเลขหลัง - ได้ตามต้องการ)
tail /etc/snort/snort.conf         # แสดงเฉพาะ 10 บรรทัดสุดท้ายของไฟล์ (Default)
tail -20 /var/log/syslog           # แสดง 20 บรรทัดสุดท้าย (เหมาะสำหรับไล่ดู Log ล่าสุด)
tail -f /var/log/auth.log          # เฝ้าดู Log ที่ถูกเขียนเพิ่มเข้ามาแบบ Real-time (Follow)
nl /etc/snort/snort.conf | head -20 # แสดงไฟล์พร้อมเลขบรรทัดกำกับ (Default ข้ามบรรทัดว่าง)
more /etc/snort/snort.conf         # เปิดอ่านไฟล์ยาวทีละหน้าจอ (Enter=ลง 1 บรรทัด, Spacebar=ลง 1 หน้า, q=ออก)
less /etc/snort/snort.conf         # อ่านไฟล์ยาวแบบเลื่อนขึ้น-ลงอิสระ + ค้นหาคำด้วย /คำที่หา (n=ถัดไป, q=ออก)

# ค้นหา/แทนที่ และกรองบรรทัดด้วย sed (Stream Editor)
sed 's/mysql/MySQL/g' config.txt              # แสดงผลตัวอย่างบนหน้าจอเฉยๆ (Dry-run ไฟล์จริงไม่เปลี่ยน)
sed -i 's/mysql/MySQL/g' config.txt           # แทนที่ทุกจุด (/g) และเขียนทับไฟล์เดิมโดยตรง (-i)
sed -i.bak 's/mysql/MySQL/g' config.txt       # สำรองต้นฉบับเป็น config.txt.bak แล้วแก้ทับไฟล์เดิม
sed 's/mysql/MySQL/g' config.txt > config.txt.bak # เก็บต้นฉบับไว้เดิม แล้วเขียนผลที่แก้ลงไฟล์ใหม่ (.bak)
sed -n '1,10p' /etc/snort/snort.conf          # ปิด auto-print (-n) แล้วพิมพ์เฉพาะบรรทัด 1–10 (p)
sed '/^#/d' /etc/apt/sources.list             # ลบบรรทัด Comment ที่ขึ้นต้นด้วย # (^#) ออกจากผลลัพธ์ (d)

# แก้ไขคลังแพ็กเกจและติดตั้ง snort (เปิด Repo เสริมชั่วคราวแล้วรีบปิด!)
sudo apt edit-sources              # เปิดแก้ /etc/apt/sources.list อย่างปลอดภัย
sudo apt update && sudo apt install -y snort   # ดึงรายชื่อแพ็กเกจใหม่แล้วติดตั้ง snort
# -> หลังติดตั้งเสร็จ ให้กลับไปใส่ # ปิด Repo เสริม แล้วรัน sudo apt update อีกรอบ

# ดู Inode Number ของแต่ละไฟล์
ls -li

# ดู Inode usage ของฮาร์ดดิสก์ (กรณีไฟล์เต็มแม้ขนาดดิสก์ยังเหลือ)
df -i

# เปรียบเทียบ Hard link vs Symbolic Link
echo "Secret Data" > original.txt
ln original.txt hardlink.txt        # ชี้ Inode เดียวกัน ลบไฟล์เดิม ข้อมูลยังอยู่
ln -s original.txt symlink.txt      # ชี้ที่ชื่อไฟล์ ลบไฟล์เดิม ลิงก์พัง (Dangling link)

# ค้นหาไฟล์ตามหมายเลข Inode
find / -inum 131072 2>/dev/null
```

### กลไก `sed` ฉบับเจาะลึก (`Dry-run` vs `-i` vs `-i.bak` vs `>` และการกรองบรรทัด)

- **Dry-run (ดูผลเฉยๆ):** การรัน `sed 's/mysql/MySQL/g' config.txt` โดยไม่ใส่ `-i` และไม่ใส่ `>` เป็นเพียงการแสดงตัวอย่างผลลัพธ์บนหน้าจอ — ไฟล์ `config.txt` จริงไม่ถูกแก้ไข
- **เปรียบเทียบวิธีบันทึกผลลัพธ์:**
  - `sed -i 's/.../.../g' config.txt` ➔ แก้ทับลงใน `config.txt` โดยตรง (เหลือ 1 ไฟล์)
  - `sed -i.bak 's/.../.../g' config.txt` ➔ **สำรองต้นฉบับเป็น `config.txt.bak`** แล้วแก้ `config.txt` ให้เป็นของใหม่
  - `sed 's/.../.../g' config.txt > config.txt.bak` ➔ **เก็บ `config.txt` ต้นฉบับไว้เหมือนเดิม** แล้วนำผลที่แก้แล้วไปสร้างไฟล์ใหม่ชื่อ `config.txt.bak` *(สลับฝั่งกันกับ `-i.bak`)*
- **⚠️ กับดักอันตราย (`> samefile`):** ห้าม Redirect ทับชื่อไฟล์เดิมเด็ดขาด (`sed '...' config.txt > config.txt`) เพราะ Shell จะสั่ง `>` ล้างไฟล์ `config.txt` ให้ว่าง (0 bytes) **ก่อน** ที่ `sed` จะทันได้อ่าน ทำให้ข้อมูลหายเกลี้ยงทั้งไฟล์
- **แกะรหัสการเลือกและกรองบรรทัด:**
  - `sed -n '1,10p'`: ปกติ `sed` จะพ่นทุกบรรทัดออกจอเสมอ — **`-n`** คือปิดการพิมพ์ปกติ, **`1,10`** คือช่วงเลขบรรทัด (ใช้ส่องช่วงกลางไฟล์อย่าง `'50,80p'` ที่ `head`/`tail` ทำไม่ได้), **`p`** = Print (ถ้าไม่ใส่ `-n` บรรทัดที่เลือกจะถูกพิมพ์เบิ้ล 2 รอบ)
  - `sed '/^#/d'`: **`/.../`** คือกรอบค้นหา Regex, **`^#`** คือขึ้นต้นบรรทัดด้วย `#`, **`d`** = Delete — ใช้กรอง Comment ออกจากไฟล์ Config ยาวๆ (`snort.conf`, `sshd_config`) ให้เหลือเฉพาะค่าที่เปิดใช้งานจริง

### เจาะลึก Shell: Bash (`bash`) vs Z Shell (`zsh`) — ต่างกันยังไง & เลือกใช้อย่างไรให้คุ้ม

- **นิยามแบบเห็นภาพ:** **Shell** คือโปรแกรม "ล่ามแปลภาษา" ที่รับคำสั่งตัวอักษรจากผู้ใช้ไปสั่งงาน **Kernel** (ตัวจัดการฮาร์ดแวร์/OS) ซึ่งคำสั่งพื้นฐานของ Linux (`cat`, `head`, `tail`, `ls`, Pipe `|`, Redirect `>`) ทำงานเหมือนกันเกือบ 100% ทั้งใน Bash และ Zsh

| หัวข้อเปรียบเทียบ | **Bash** (Bourne-Again Shell) | **Zsh** (Z Shell) |
|---|---|---|
| **บทบาทมาตรฐาน** | มาตรฐานสากลของ Linux เกือบทุก Distro (Ubuntu, Debian, RHEL, Server ทั่วไป) | ค่าเริ่มต้นใหม่ของ **Kali Linux (ตั้งแต่ 2020.4+)** และ macOS |
| **ความสะดวกหน้าจอ (Interactive UX)** | เรียบง่าย เบา ไม่มีสีสันหรือตัวช่วยเดาคำสั่ง | **Syntax Highlighting** (คำสั่งถูกขึ้นสีเขียว ผิดขึ้นสีแดง), **Auto-suggestions** (เดาคำสั่งจากประวัติ กด `→` เติมได้เลย), Smart `Tab` Completion |
| **งานเขียน Script & Payload** | มาตรฐานหลัก (`#!/bin/bash`) — รันได้บนเครื่องเป้าหมายเกือบทุกเครื่อง | ใช้เขียน Script ได้คล้าย Bash แต่ Server ทั่วไปมักไม่ได้ติดตั้ง `zsh` ไว้ |
| **ไฟล์ตั้งค่าส่วนตัว** | `~/.bashrc` | `~/.zshrc` |

- **วิธีสลับใช้งานแบบยืดหยุ่น:**
  - **เปลี่ยนถาวรบน Kali:** รัน `kali-tweaks` ➔ **Shell & Prompt** ➔ เลือก `bash` หรือ `zsh` (หรือใช้ `chsh -s /bin/bash`)
  - **สลับชั่วคราวเฉพาะหน้างาน:** หากใช้ Zsh อยู่แล้วอยากเทสต์คำสั่ง/Lab ให้เหมือน Ubuntu/Server ที่ใช้ Bash 100% แค่พิมพ์ `bash` เพื่อเข้า Subshell ชั่วคราว (พอเสร็จพิมพ์ `exit` กลับมา Zsh)
  - **เขียน Script ไม่ต้องสน Terminal หลัก:** ต่อให้เปิด Terminal เป็น Zsh แต่ถ้าบรรทัดแรกของไฟล์ `.sh` ระบุ `#!/bin/bash` (Shebang) ระบบก็จะเรียก Bash มารันสคริปต์นั้นให้อัตโนมัติ
- **⚠️ ข้อควรระวังของ Zsh สาย OffSec (`no matches found`):** เมื่อวาง URL หรือ Payload ที่มี `?`, `*`, `[ ]` (เช่น `curl http://target/page?id=1`) ตัว Zsh จะพยายามตีความเป็น Wildcard หาไฟล์แล้วฟ้อง `zsh: no matches found` — **วิธีแก้คือใส่ Single Quotes `'...'` ครอบ URL เสมอ** (เช่น `curl 'http://target/page?id=1'`) ซึ่งช่วยกัน Shell ตีความ `&` หรือ `;` ผิดพลาดใน Bash ด้วยเช่นกัน

- **ตัวอย่าง Config ภายในไฟล์ `/etc/apt/sources.list` (สำหรับแก้ปัญหาหาแพ็กเกจไม่เจอ):**

```text
# ค่ามาตรฐาน Kali Linux ยุคใหม่ (ให้เปิดบรรทัดนี้ไว้เป็นหลักเสมอ):
deb https://http.kali.org/kali kali-rolling main contrib non-free non-free-firmware
# deb-src http://http.kali.org/kali kali-rolling main contrib non-free

# [ชั่วคราว] คลัง Debian Stable (เปิดใช้เฉพาะตอนหาแพ็กเกจอย่าง snort ใน Kali ไม่เจอ — ลงเสร็จให้ใส่ # ปิด!)
deb http://ftp.debian.org/debian stable main contrib non-free

# [ทางเลือกเสริม - ปิดไว้ด้วย #] คลัง Parrot OS (เปิดทีละชุดเฉพาะกิจถ้าต้องการแพ็กเกจจากฝั่ง Parrot)
# deb https://deb.parrot.sh/parrot/ parrot main contrib non-free
# deb-src https://deb.parrot.sh/parrot/ parrot main contrib non-free
# deb https://deb.parrot.sh/parrot/ parrot-security main contrib non-free
# deb-src https://deb.parrot.sh/parrot/ parrot-security main contrib non-free
# deb https://deb.parrot.sh/parrot parrot-backports main contrib non-free
# deb-src https://deb.parrot.sh/parrot parrot-backports main contrib non-free
```

---

## 🧠 Feynman Takeaway & Reflection

> [!TIP]
> **💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)**
> 1. **Inode คือ "บัตรประชาชน" ไม่ใช่ชื่อไฟล์:** ชื่อไฟล์เป็นเพียงป้ายปักชี้ไปยัง Inode Number — ดังนั้น Hard Link (`ln`) คือการมีชื่อหลายชื่อชี้บัตรใบเดียวกัน (ลบชื่อเดิมข้อมูลยังอยู่) ส่วน Symbolic Link (`ln -s`) คือป้ายบอกทางที่ชี้ไปที่ชื่อไฟล์ (ถ้าต้นทางหาย ลิงก์พังทันที)
> 2. **File Inspection & Stream Editing (*Less is More*):** เลือกเครื่องมือให้ตรงขนาดงาน — สั้นใช้ `cat`, หัว/ท้ายใช้ `head`/`tail`, ระบุตำแหน่งใช้ `nl`, อ่านไฟล์ยาวไม่กิน RAM ใช้ `less` (`/` ค้นหา), และแก้/กรองไฟล์อัตโนมัติระดับบรรทัดด้วย `sed`
> 3. **Dual-Perspective & Tool Agnosticism:** เข้าใจทั้งฝั่งรุก (Red) และฝั่งรับ (Blue เช่น Snort IDS) เพื่อเห็นจุดบอดครบทุกด้าน และแยกให้ขาดว่า Zsh คือความคล่องตัวหน้าเครื่อง ส่วน Bash (`#!/bin/bash`) คือภาษามาตรฐานสำหรับ Script และเครื่องเป้าหมาย

> [!WARNING]
> **⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)**
> 1. **กับดัก `> samefile` ทำข้อมูลหายเกลี้ยง:** ห้ามรัน `sed '...' config.txt > config.txt` เด็ดขาด เพราะ Shell จะล้างไฟล์เป็น 0 bytes ก่อน `sed` อ่าน — ต้องใช้ `-i` (หรือ `-i.bak` เพื่อสำรอง) เสมอ และควร Dry-run แบบไม่ใส่ `-i` เช็กผลลัพธ์ก่อนทุกครั้ง
> 2. **FrankenDebian จากการเปิด Repo ข้ามค่ายทิ้งไว้:** หากเพิ่ม Debian/Parrot Repo เพื่อลงแพ็กเกจที่ขาด (เช่น `snort`) ต้องใส่ `#` ปิดแล้ว `sudo apt update` ทันทีหลังลงเสร็จ ห้ามปล่อยทิ้งไว้แล้ว `apt upgrade`
> 3. **Zsh Wildcard & Shell Whitespace:** ใน Zsh เวลาวาง URL ที่มี `?` หรือ `*` ต้องใส่ `'...'` ครอบเสมอเพื่อกัน `zsh: no matches found` และแม้ Shell จะยุบช่องว่างระหว่างคำ (`cat  file`) แต่ห้ามเว้นวรรคในชื่อไฟล์ (ต้องครอบ `"..."`) หรือรอบ `=` ตอนตั้งตัวแปร

---

[← Previous](01-security-philosophy-architecture.md) | [📚 Topic Hub](../linux-internals-and-security.md) | [Next →](03-network-interfaces-configuration.md)
