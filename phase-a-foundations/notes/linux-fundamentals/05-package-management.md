[← Previous](04-user-privileges-sudoers.md) | [📚 Topic Hub](../linux-fundamentals.md) | [Next →](06-systemd-services-daemons.md)

# Module 05: Package Management & Tool Installations

> **Topic:** [Linux Fundamentals for Hackers](../linux-fundamentals.md) · **Phase:** [Phase A — Core Foundations](../../) · **Status:** ✅ Completed

> [!NOTE]
> **Core Concept:** การติดตั้ง อัปเดต และจัดการ Toolchain บน Debian/Kali ผ่าน APT, Debian `.deb` packages, Git source compilation และ Python PIP

---

## 📝 Key Notes & Mindset
- `apt update` ไม่ได้อัปเกรดโปรแกรม แต่คือการ 'ดาวน์โหลดรายการ Package ล่าสุด' จาก Repository (`/etc/apt/sources.list`)
- `apt upgrade` คือการ 'ติดตั้งเวอร์ชันใหม่' จริง ๆ ให้กับโปรแกรมในเครื่อง

## 💻 Essential Commands

```bash
# เปิดคู่มือช่วยเหลือและสรุป Option ของคำสั่ง APT (-h = help, ไม่จำเป็นต้องใช้ sudo)
apt -h

# แก้ไขคลังแพ็กเกจอย่างปลอดภัย (เปิดแก้ /etc/apt/sources.list พร้อมตรวจเช็ค Syntax อัตโนมัติ)
sudo apt edit-sources

# อัปเดตรายชื่อแพ็กเกจและอัปเกรดระบบ
sudo apt update && sudo apt upgrade -y
sudo apt full-upgrade -y        # อัปเกรดระบบเต็มรูปแบบ (ยอมลบ/ลง Dependency ใหม่ที่ขัดแย้งกัน เหมาะกับ Kali Rolling)

# ค้นหาและตรวจสอบข้อมูลแพ็กเกจในคลัง
apt search nmap                 # ค้นหาเครื่องมือในคลัง (Search by name/description)
apt show nmap                   # ส่องดูรายละเอียดเชิงลึก (เวอร์ชัน, Dependencies, ผู้พัฒนา)
apt list                        # แสดงรายชื่อแพ็กเกจทั้งหมดในคลัง

# ตรวจสอบแพ็กเกจที่ติดตั้งอยู่ในเครื่อง และกรองหาแพ็กเกจเป้าหมาย
apt list --installed
apt list --installed | grep ^nmap       # กรองเฉพาะแพ็กเกจที่ชื่อขึ้นต้นด้วย nmap (สัญลักษณ์ ^)

# ติดตั้งและถอนการติดตั้งแพ็กเกจจากคลัง APT
sudo apt install -y gobuster    # ติดตั้งเครื่องมือ Brute-force ล่า Directory/DNS สาย OffSec
sudo apt install -y seclists    # ติดตั้งคลังแสง Wordlists & Payloads มาตรฐานสากล (อยู่ที่ /usr/share/seclists)
sudo apt remove <package_name>  # ถอนการติดตั้งโปรแกรม (แต่ยังคงไฟล์ Config ไว้ในระบบ)
sudo apt purge -y <package_name> # ถอนการติดตั้งโปรแกรมพร้อมล้างไฟล์ Config ทิ้งทั้งหมด

# สำรวจและติดตั้งแพ็กเกจระดับ Low-level ผ่านไฟล์ .deb (Modern vs Legacy)
dpkg -l                         # แสดงรายการแพ็กเกจทั้งหมดในฐานข้อมูล dpkg (ขึ้นต้นด้วยสถานะ ii)
dpkg -l | grep nmap             # ค้นหาแพ็กเกจ nmap (ไม่ใช้ ^ เพราะมีคอลัมน์สถานะ ii นำหน้าชื่อ)
sudo apt install ./<filename>.deb # [Modern แนะนำ] ติดตั้งไฟล์ .deb ในเครื่องพร้อมดึง Dependencies ให้อัตโนมัติ
sudo dpkg -i <filename>         # [Legacy] ติดตั้งไฟล์ .deb โดยตรง (หากขาด Dependency ต้องแก้ด้วยคำสั่งล่าง)
sudo apt --fix-broken install -y   # ซ่อมแซมและดึง Dependencies ที่ค้างให้สมบูรณ์หลังใช้ dpkg

# จัดการแพ็กเกจผ่าน Aptitude (Interactive Terminal UI พร้อมตัวช่วยแก้ Dependency ขัดแย้ง)
sudo aptitude                   # เปิดอินเทอร์เฟซแบบเมนูใน Terminal (TUI)
sudo aptitude install <package> # ติดตั้งพร้อมระบบเสนอทางเลือกแก้ปัญหาไลบรารีชนกัน

# ติดตั้งและเปิดใช้งานระบบ Universal Package ผ่าน Snap
sudo apt install -y snapd       # ติดตั้งระบบ Snap (แพ็กเกจชื่อ snapd ย่อมาจาก Snap Daemon ไม่ใช่ snap)
sudo systemctl enable --now snapd.socket # เปิดการทำงานของ Snap daemon socket ทันที
sudo ln -s /var/lib/snapd/snap /snap    # สร้าง Symlink เชื่อมพาธมาตรฐานสำหรับโปรแกรมแบบ --classic บน Debian/Kali
sudo snap install --classic code # ติดตั้ง VS Code แบบปลดล็อก Sandbox (--classic เพื่อให้เข้าถึงระบบไฟล์ได้)

# การอัปเดตแอปพลิเคชันเฉพาะตัว (ตัวอย่าง: VS Code ตามช่องทางที่เลือกติดตั้ง)
sudo apt update && sudo apt --only-upgrade install code -y # อัปเดตเฉพาะ VS Code (สำหรับผู้ที่ลงผ่าน .deb / APT Repo)
sudo snap refresh code          # สั่งอัปเดตเฉพาะ VS Code ผ่าน Snap (หรือ sudo snap refresh เพื่ออัปเดตทั้งหมด)
sudo snap revert code           # ย้อนกลับ (Rollback) ไปเวอร์ชันก่อนหน้าทันทีหากอัปเดตใหม่มีปัญหา

# จัดการเครื่องมือจากภายนอก (Git & Python Toolchain)
git clone https://github.com/fleetcaptain/Turbolist3r.git # โคลนคลังโค้ดเครื่องมือสาย Recon จาก GitHub
cd Turbolist3r                                           # เข้าสู่โฟลเดอร์ของเครื่องมือก่อนรัน
pip3 install -r requirements.txt                         # ติดตั้ง Python Dependencies ตามรายการในไฟล์

# จัดการข้อจำกัด Externally Managed Environment บน Kali ยุคใหม่ (PEP 668):
pip3 install -r requirements.txt --break-system-packages # บังคับติดตั้งลงระดับระบบโดยตรง (เหมาะกับ VM ทดสอบ/CTF)
python3 -m venv .venv && source .venv/bin/activate && pip install -r requirements.txt # หรือสร้าง Virtual Environment แยกเพื่อความสะอาด

# เรียกใช้งานสคริปต์เครื่องมือ OffSec (ตัวอย่าง: TurboList3r สแกนหา Subdomain)
python3 turbolist3r.py -h           # แสดงคู่มือการใช้งานและ Flags ทั้งหมด (-h = --help)
python3 turbolist3r.py -d <domain>  # สั่งสแกนหา Subdomain ของโดเมนเป้าหมาย (-d = --domain เช่น example.com)
```

- **กลไก APT & `aptitude` (`upgrade` vs `full-upgrade` & Dependency Hell):**
  - `apt upgrade`: อัปเกรดเฉพาะแพ็กเกจที่ไม่ต้องถอนการติดตั้งแพ็กเกจเดิมออก (ปลอดภัย ไม่ลบของเก่า)
  - `apt full-upgrade` (`dist-upgrade`): จัดการ Dependency ใหม่เต็มรูปแบบ ยอมลบของเก่าที่ขัดแย้งหรือเพิ่ม Dependency ใหม่ได้ (เหมาะกับ Rolling Release อย่าง Kali Linux)
  - **`aptitude` (TUI + Heuristic Resolver):** มีหน้าต่างเมนู (`sudo aptitude`) และอัลกอริทึมคำนวณทางเลือกแก้ Dependency Conflicts ทีละขั้นเมื่อ `apt` ยอมแพ้
- **สถาปัตยกรรม Snap Packages (`snapd`, `--classic` & Symlink `/snap`):**
  - ชื่อแพ็กเกจคือ `snapd` (Snap Daemon) ห้ามสั่ง `apt install snap` (เป็นโปรแกรมพันธุศาสตร์โมเลกุล)
  - Snap รวมตัวโปรแกรม+Dependencies ไว้ใน `.snap` ก้อนเดียว ปกติรันใน **Strict Confinement** (Sandbox) — IDE/Editor อย่าง VS Code ต้องใส่ `--classic` เพื่อปลดล็อกให้เข้าถึงไฟล์ระบบและเทอร์มินัลได้
  - บน Debian/Kali ระบบเก็บ Snap ไว้ที่ `/var/lib/snapd/snap` แต่แอปแบบ `--classic` มัก Hardcode พาธ `/snap/...` จึงต้องเชื่อมด้วย `sudo ln -s /var/lib/snapd/snap /snap`
- **ช่องทางการติดตั้งและอัปเดต VS Code บน Linux (5-Way Matrix):**

| วิธีการติดตั้ง | คำสั่ง / กลไกหลัก | จุดเด่น / พฤติกรรมระบบ | แนวทางการอัปเดต (Update Lifecycle) |
|---|---|---|---|
| **1. Official `.deb`** *(แนะนำที่สุด)* | `sudo apt install ./code.deb` | โหลดจาก [code.visualstudio.com](https://code.visualstudio.com); ตัวติดตั้งนำเข้า GPG key และสร้าง `/etc/apt/sources.list.d/vscode.list` ให้อัตโนมัติ | `sudo apt update && sudo apt upgrade -y` หรือเฉพาะตัวด้วย `--only-upgrade install code -y` |
| **2. Microsoft APT Repo** | `sudo apt install code` | ผูก GPG Key และคลัง Repo ด้วยตนเอง เหมาะกับ Automation/CI | `sudo apt update && sudo apt upgrade` |
| **3. Snap Package** | `sudo snap install --classic code` | จบในคำสั่งเดียว รวม Dependencies ในตัว ไม่ต้องตั้งค่า Repo | Auto-update วันละ 4 ครั้ง หรือ `sudo snap refresh code` (ถอยกลับด้วย `sudo snap revert code`) |
| **4. VSCodium** *(สาย OffSec/Privacy)* | `sudo apt install codium` | Open-Source 100% ตัด Telemetry และ Tracking ของ Microsoft ออกทั้งหมด | อัปเดตผ่านคลัง Repo ของ VSCodium |
| **5. Tarball (`.tar.gz`)** | แตกไฟล์ `tar -xzf ...` | รันตรงแบบ Portable ไม่ยุ่งกับสิทธิ์ OS | โหลดทับไฟล์เดิมด้วยตนเอง (Manual Update) |

- **วงจรติดตั้งเครื่องมือ Git & Python (`pip3`, PEP 668 & SecLists):**
  - **OffSec Git-to-Run Pipeline:** `git clone https://github.com/fleetcaptain/Turbolist3r.git` ➔ `cd Turbolist3r` ➔ `pip3 install -r requirements.txt` ➔ `python3 turbolist3r.py -h` ➔ `python3 turbolist3r.py -d target.com` *(TurboList3r ใช้สแกนหา Subdomain จาก Search Engines และฐานข้อมูลสาธารณะเช่น crt.sh, VirusTotal)*
  - **PEP 668 (`error: externally-managed-environment`):** บน Debian 12/Kali ยุคใหม่ห้าม `pip3 install` ลงระบบตรง ๆ เพื่อกันตีกับ APT — แก้ได้ 2 ทาง: (1) **Clean:** สร้าง `python3 -m venv .venv && source .venv/bin/activate` หรือ (2) **Tactical Fast (VM/CTF):** เติม `--break-system-packages`
  - **Tools vs. SecLists:** เครื่องมือ Brute-force (`gobuster` ฯลฯ) ต้องใช้คู่กับ Wordlist มาตรฐานสากลอย่าง **SecLists** (`sudo apt install -y seclists` เก็บที่ `/usr/share/seclists/`)

---

## 🧠 Feynman Takeaway & Reflection

> [!TIP]
> **💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)**
> 1. **สถาปัตยกรรม 2 ระดับชั้นของ Package Manager (Low-level vs High-level):** `dpkg` เป็นกรรมกรหน้างานที่แตกและลงไฟล์ `.deb` เดี่ยว ๆ แต่มองหา Dependency เองไม่เป็น ส่วน `apt` / `aptitude` เป็นสถาปนิกที่ติดต่อ Repo คำนวณกราฟ Dependency ดาวน์โหลดให้ครบแล้วส่งต่อให้ `dpkg` ติดตั้งตามลำดับ
> 2. **Design Pattern เดียวกันในระดับภาษาโปรแกรม:** โลกของภาษาเขียนสคริปต์ใช้รูปแบบเดียวกัน เช่น **Python ➔ `pip`** (`requirements.txt` จาก PyPI) และ **Ruby ➔ `gem`** (เครื่องมือสาย OffSec เช่น WPScan และ Metasploit)
> 3. **OffSec Toolchain Mindset:** เครื่องมือใหม่มักไม่อยู่ใน APT แต่อยู่บน GitHub — ต้องแยกให้ออกทันทีว่าเป็น **Python** (`pip` / `venv`), **Ruby** (`gem`), **`.deb`** (`apt install ./...`), หรือ **Snap** (`--classic`) เพื่อสร้างคลังอาวุธบน Kali ได้เร็วและไม่พัง

> [!WARNING]
> **⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)**
> 1. **กับดัก Regex `^` ระหว่าง `apt list` vs `dpkg -l`:** `apt list --installed` ขึ้นต้นบรรทัดด้วยชื่อแพ็กเกจ (`nmap/...`) จึงใช้ `grep ^nmap` ได้ แต่ `dpkg -l` มีคอลัมน์สถานะ `ii  nmap` นำหน้า ทำให้ `grep ^nmap` หาไม่เจอ ต้องใช้ `grep nmap` หรือ `grep "^ii  nmap"`
> 2. **ติดตั้ง `.deb` ต้องใช้ `./` ผ่าน `apt`:** ใช้ `sudo apt install ./file.deb` แทน `dpkg -i` เพื่อให้ดึง Dependencies อัตโนมัติ (ต้องมี `./` นำหน้าเสมอเพื่อบอก APT ว่าเป็นไฟล์ในเครื่อง ไม่ใช่ชื่อแพ็กเกจใน Repo)
> 3. **PEP 668 & Snap Symlink บน Kali:** อย่าฝืนลง `pip3` ระดับระบบโดยไม่รู้ตัว (เลือก `venv` หรือ `--break-system-packages`) และอย่าลืม `sudo ln -s /var/lib/snapd/snap /snap` หากใช้ Snap `--classic` บน Debian/Kali

---

[← Previous](04-user-privileges-sudoers.md) | [📚 Topic Hub](../linux-fundamentals.md) | [Next →](06-systemd-services-daemons.md)
