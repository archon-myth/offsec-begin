[← Previous](03-system-manuals-troubleshooting.md) | [📚 Topic Hub](../linux-fundamentals.md) | [Next →](05-package-management.md)

# Module 04: User Privileges & Sudoers Architecture

> **Topic:** [Linux Fundamentals for Hackers](../linux-fundamentals.md) · **Phase:** [Phase A — Core Foundations](../../) · **Status:** ✅ Completed

> [!NOTE]
> **Core Concept:** สถาปัตยกรรมสิทธิ์ผู้ใช้งาน (Access Control): Root (UID 0) คือพระเจ้า การบริหารจัดการ Users, Groups และกลไกยกระดับสิทธิ์ผ่าน `sudo`

---

## 📝 Key Notes & Mindset
- ข้อมูลผู้ใช้เก็บใน `/etc/passwd` (อ่านได้ทุกคน) และ Hash รหัสผ่านเก็บใน `/etc/shadow` (อ่านได้เฉพาะ root)
- การให้สิทธิ์คำสั่งแบบไม่ถามรหัสผ่าน (NOPASSWD) ใน `/etc/sudoers` คือช่องโหว่ Privilege Escalation อันดับต้น ๆ

## 💻 Essential Commands

```bash
# ดู UID, GID และ Groups ของ User ปัจจุบัน
id

# แสดงรายชื่อกลุ่มทั้งหมดที่สังกัดอยู่ (Group Memberships)
groups
groups operator1                # ตรวจสอบกลุ่มที่ User อื่นสังกัดอยู่

# ตรวจสอบรายชื่อผู้ใช้งานและโครงสร้างสิทธิ์ทั้งหมดในระบบ (อ่านได้ทุกคน)
cat /etc/passwd

# ตรวจสอบรายชื่อกลุ่มและสมาชิกในแต่ละกลุ่มทั้งหมดในระบบ (อ่านได้ทุกคน)
cat /etc/group

# ตรวจสอบโครงสร้างไฟล์จัดเก็บ Hash รหัสผ่าน (ต้องใช้สิทธิ์ sudo / root เท่านั้นในการเปิดอ่าน)
sudo cat /etc/shadow

# สร้าง User ใหม่แบบ Interactive Wizard (สร้าง Home dir, ถามรหัสผ่าน และข้อมูลผู้ใช้ให้อัตโนมัติ)
sudo adduser operator1

# สร้าง User ใหม่ระดับ Low-level Command (ต้องระบุ Flag สร้าง Home dir และ Default Shell เอง)
sudo useradd -m operator1               # สร้าง User พร้อมสร้าง Home Directory (-m = create home)
sudo useradd -m -s /bin/bash operator1  # สร้าง User พร้อม Home Directory และกำหนด Default Shell

# ตั้งรหัสผ่านหรือเปลี่ยนรหัสผ่านให้ User
sudo passwd operator1

# สร้างกลุ่มผู้ใช้งานใหม่ในระบบ (บันทึกข้อมูลกลุ่มลงใน /etc/group)
sudo groupadd secops

# แก้ไขข้อมูลผู้ใช้ (User Modify: เพิ่ม User เข้ากลุ่มรอง -aG = append to supplementary group)
sudo usermod -aG sudo operator1
sudo usermod --shell /bin/bash operator1 # แก้ไข Default Shell ประจำตัวผู้ใช้ (-s หรือ --shell)
sudo usermod -l newname oldname         # เปลี่ยนชื่อบัญชี Login ใหม่ (-l <ชื่อใหม่> <ชื่อเดิม>)
sudo usermod -L operator1               # สั่งล็อคบัญชีผู้ใช้ (Lock: ใส่ ! ใน /etc/shadow)
sudo usermod -U operator1               # สั่งปลดล็อคบัญชีผู้ใช้ (Unlock: เอา ! ออกจาก /etc/shadow)

# ถอดผู้ใช้งานออกจากกลุ่ม (Remove User from Group: -d <ชื่อผู้ใช้> <ชื่อกลุ่ม>)
sudo gpasswd -d operator1 secops

# สลับเป็น Root เต็มรูปแบบ (เมื่อไม่ระบุชื่อ User ระบบจะ Default เป็น root เสมอ)
sudo su -                       # สลับเป็น root ผ่าน sudo (หรือใช้ su - หากรู้รหัสผ่าน root)

# สลับไปยัง User อื่น (เครื่องหมาย - เพื่อโหลด Environment และ Home ของ User นั้น)
su - operator1

# ออกจาก Session ของผู้ใช้ที่สลับมา เพื่อกลับสู่ผู้ใช้เดิม (หรือกด Ctrl + D)
exit

# ตรวจสอบสิทธิ์ sudo ที่ตัวเองสามารถรันได้ (หัวใจของ Privilege Escalation Recon)
sudo -l

# แก้ไขไฟล์กำหนดสิทธิ์ sudo อย่างปลอดภัย (visudo มี Syntax Check ป้องกันระบบล็อคตาย)
sudo visudo

# ลบ User พร้อมลบ Home Directory ทิ้งทั้งหมด
sudo userdel -r operator1

# ลบกลุ่มผู้ใช้งานออกจากระบบ
sudo groupdel secops
```

- **ผ่าโครงสร้าง 7 ฟิลด์ของ `/etc/passwd` (`username:password:UID:GID:GECOS:home_dir:shell`):** เมื่อใช้ `cat /etc/passwd` เช่น `user:x:1000:1000:User Name,,,:/home/user:/bin/bash`
  - `user` (Username): ชื่อบัญชีสำหรับล็อกอิน
  - `x` (Password Field): รหัสผ่านถูกแยกไปเก็บที่ `/etc/shadow` (ในอดีตเคยเก็บ Hash ไว้ที่นี่โดยตรง แต่ `/etc/passwd` เป็น `644` World-readable จึงเสี่ยงถูก Dump ไป Crack — หากฟิลด์นี้ไม่ใช่ `x` แต่เป็น Hash หรือว่างเปล่า ถือเป็นช่องโหว่ระดับ Critical)
  - `1000` (UID): หมายเลขระบุตัวตน (`0` = root เสมอ, `1–999` = System/Daemon Accounts, `1000+` = Regular Users)
  - `1000` (GID): หมายเลขกลุ่มหลัก (Primary Group) ตรงกับ `/etc/group`
  - `GECOS` (`User Name,,,`): ข้อมูลทั่วไป (Full Name, Room, Phone) คั่นด้วยคอมม่า
  - `/home/user` (Home Directory): ไดเรกทอรีตั้งต้นเมื่อล็อกอิน
  - `/bin/bash` (Default Shell): Shell เริ่มต้น — หากเป็น `/usr/sbin/nologin` หรือ `/bin/false` จะห้าม Interactive Login (ใช้กับบัญชีระบบ)

### ผ่าโครงสร้าง 9 ฟิลด์ของ `/etc/shadow` (`username:password:lastchanged:min:max:warn:inactive:expire:reserved`)

เปิดดูด้วย `sudo cat /etc/shadow`

- `username`: ชื่อบัญชีผู้ใช้ (ตรงกับ `/etc/passwd`)
- `password` (Hash Field):
  - **`!` (Exclamation Mark):** บัญชีถูกล็อค (Account Locked / Password Disabled) มักพบใน System daemons (`bin:!:...`) หรือบัญชีที่ยังไม่ตั้งรหัสผ่าน
  - **`*` (Asterisk):** ปิดการใช้งานรหัสผ่านเช่นเดียวกับ `!`
  - **`!$6$...` หรือ `!*`:** บัญชีเคยมีรหัสผ่านแต่ถูกสั่งล็อคชั่วคราว (เช่น `sudo passwd -l <user>`) โดยแปะ `!` หน้า Hash เพื่อไม่ให้ตรงกับการคำนวณใด ๆ แต่ยังเก็บ Hash เดิมไว้ปลดล็อคได้
  - **สตริง Hash (`$id$salt$hash`):** `$id$` ระบุอัลกอริทึม (`$1$` = MD5, `$2a$`/`$2y$` = Blowfish, `$5$` = SHA-256, `$6$` = SHA-512 มาตรฐานยอดนิยม, `$y$` = yescrypt มาตรฐานใหม่ใน Debian 12/Kali ป้องกัน GPU Cracking) · `salt` = ข้อความสุ่มกัน Rainbow Tables · `hash` = ค่าผลลัพธ์สุดท้าย
  - **เว้นว่างระหว่าง `:`:** ไม่มีรหัสผ่าน ใครก็ล็อกอินได้ทันที (ช่องโหว่รุนแรง)
- `lastchanged`: วันที่เปลี่ยนรหัสผ่านล่าสุด (นับเป็นวันจาก Unix Epoch: 1 ม.ค. 1970)
- `min` / `max` / `warn`: จำนวนวันขั้นต่ำก่อนเปลี่ยนใหม่ (`0` = เปลี่ยนได้ทันที) / อายุสูงสุดของรหัสผ่าน (`99999` = ไม่หมดอายุ) / วันแจ้งเตือนล่วงหน้า (มาตรฐาน `7` วัน)
- `inactive` / `expire` / `reserved`: วันผ่อนผันหลังหมดอายุก่อนระงับสิทธิ์ถาวร / วันหมดอายุบัญชีถาวร (จาก Unix Epoch) / ฟิลด์สำรอง
- *(มุมมอง OffSec)*: เมื่อได้ทั้ง `/etc/passwd` และ `/etc/shadow` จะรวมไฟล์ด้วย `unshadow /etc/passwd /etc/shadow > unshadowed.txt` แล้วส่งต่อให้ `john` หรือ `hashcat -m 1800` (SHA-512) เพื่อทำ Offline Cracking
- **การจัดการบัญชีผู้ใช้, การสลับสิทธิ์ และ `/etc/sudoers`:**
  - **`adduser` vs `useradd`:** `adduser` เป็น High-level Script ที่สร้าง Home Directory และถามรหัสผ่านอัตโนมัติแบบ Interactive ส่วน `useradd` เป็น Low-level Binary หากไม่ใส่ `-m` จะไม่สร้าง Home ให้ (`No directory, logging in with HOME=/`)
  - **`usermod -aG`:** การเพิ่มเข้ากลุ่มเสริมต้องใช้ `-a` (append) คู่กับ `-G` เสมอ หากใส่แค่ `-G` จะลบผู้ใช้ออกจากกลุ่มเสริมเดิมทั้งหมด
  - **`su` (Switch User):** `su -` (ไม่ระบุชื่อ) ถือว่าสลับเป็น `root` (`su - root`) · `su user` สลับแค่ตัวตนแต่ค้าง Environment เดิม ส่วน `su - user` โหลด Login Shell (`$PATH`, `$HOME`) ใหม่ทั้งหมด · กด `Ctrl + D` (EOF) หรือพิมพ์ `exit` เพื่อกลับบัญชีเดิม
  - **กฎลำดับไวยากรณ์ (Standard vs GNU Permutation):** มาตรฐานสากลตาม `man` คือ `คำสั่ง [Options] <Target>` (เช่น `usermod --shell /bin/bash user`) — แม้ GNU `getopt` บน Linux จะอนุโลมให้วาง Flag ข้างหลังได้ แต่ระบบ Unix อื่น ๆ (macOS, BSD, BusyBox) จะ Error
  - **สถาปัตยกรรม `/etc/sudoers` และ `visudo`:** ห้ามแก้ไขด้วย Editor ทั่วไปเพราะหากผิด Syntax ระบบ `sudo` จะล็อคตายทันที ต้องใช้ `sudo visudo` (ตรวจ Syntax + File Locking) — โครงสร้าง 4 ส่วนคือ `who where=(as_whom) what` (เช่น `%sudo ALL=(ALL:ALL) ALL` โดย `%` นำหน้าคือกลุ่ม) จุดเสี่ยงวิกฤตคือ `NOPASSWD:` (รันด้วยสิทธิ์ Root ได้โดยไม่ต้องใส่รหัส) ซึ่งตรวจเจอได้ด้วย `sudo -l` แล้วนำไปหาวิธี Spawn Root Shell บน **GTFOBins**

---

## 🧠 Feynman Takeaway & Reflection

> [!TIP]
> **💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)**
> 1. **สถาปัตยกรรมสิทธิ์ผูกติดกับตัวเลข UID (`UID 0` is King):** ในระบบ Linux อำนาจไม่ได้ขึ้นกับชื่อ `"root"` แต่ผูกกับหมายเลข UID — บัญชีใดที่มี `UID 0` จะมีอำนาจระดับ Root ทันทีในสายตา Kernel
> 2. **การแยกข้อมูลสาธารณะและข้อมูลลับ (`/etc/passwd` vs `/etc/shadow`):** `/etc/passwd` เปิดอ่านได้ทั่วไป (`644`) เพื่อให้ทุกโปรแกรมแปลง UID/GID เป็นชื่อได้ ส่วน Salted Hash ถูกแยกไปเก็บใน `/etc/shadow` (`640`/`600`) เพื่อป้องกัน Offline Cracking
> 3. **เส้นทาง PrivEsc จาก `sudo -l`:** การยกระดับสิทธิ์ไม่ได้แปลว่าต้องเจาะ Kernel เสมอไป — บ่อยครั้งเพียงแค่ตรวจ `sudo -l` เพื่อหาสิทธิ์ `NOPASSWD:` ที่ตั้งค่าไว้หละหลวม ก็สามารถต่อยอดผ่าน GTFOBins ขึ้นเป็น Root ได้ทันที

> [!WARNING]
> **⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)**
> 1. **`usermod -G` ขาด `-a`:** สั่ง `usermod -G sudo user` โดยไม่มี `-a` จะลบกลุ่มเสริมเดิมของ User นั้นทิ้งทั้งหมดทันที
> 2. **`useradd` ขาด `-m` & `su` ขาด `-`:** `useradd` ไม่สร้าง Home Directory ให้อัตโนมัติ ส่วน `su user` (ไม่มีขีด) ยังใช้ `$PATH` และตัวแปรของ User เดิมค้างอยู่ เสี่ยงต่อ Path Hijacking
> 3. **ห้ามแก้ `/etc/sudoers` ตรง ๆ & กับดัก GNU Permutation:** แก้ `/etc/sudoers` ต้องผ่าน `sudo visudo` เสมอ และควรวาง Options ไว้หน้า Target (`คำสั่ง [Options] <Target>`) เพื่อให้สคริปต์พกพาข้ามระบบ Unix/BSD ได้ไม่ Error

---

[← Previous](03-system-manuals-troubleshooting.md) | [📚 Topic Hub](../linux-fundamentals.md) | [Next →](05-package-management.md)
