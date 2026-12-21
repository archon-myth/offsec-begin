[← Previous](03-network-interfaces-configuration.md) | [📚 Topic Hub](../linux-internals-and-security.md) | [Next →](05-kernel-modules-environment-tuning.md)

# Module 04: Source Compilation & Toolchain Build

> **Topic:** [Linux Internals & Security Engineering](../linux-internals-and-security.md) · **Phase:** [Phase A — Core Foundations](../../) · **Status:** ✅ Completed

> [!NOTE]
> **Core Concept:** การจัดการแพ็กเกจและติดตั้งเครื่องมือ OffSec นอกเหนือจากคลังมาตรฐาน (`apt` / `dpkg` → `git` → `pip` → `gem` → คอมไพล์โค้ดต้นฉบับ C/C++ เป็น Binary Executable)

---

## 📝 Key Notes & Mindset
- **Debian Lineage & `apt` vs Red Hat (`rpm` / `yum` / `dnf`):** **Kali Linux** และ **Ubuntu** ต่างก็พัฒนาต่อยอดมาจาก **Debian** (Debian-based Distros) จึงใช้ระบบจัดการแพ็กเกจเดียวกันทั้งหมดคือไฟล์ `.deb` + **`dpkg`** (ระดับล่าง) + **`apt`** (ระดับสูง) — ส่วนฝั่ง **Red Hat (RHEL) / CentOS / Fedora** จะใช้ไฟล์ **`.rpm`** + **`rpm`** (ระดับล่าง) + **`yum` / `dnf`** (ระดับสูง) แทน:

| ตระกูล Linux | ฟอร์แมตไฟล์ | ตัวจัดการระดับล่าง *(ไม่แก้ Dependency)* | ตัวจัดการระดับสูง *(แก้ Dependency + ต่อ Repo)* |
|---|---|---|---|
| **Debian / Ubuntu / Kali** | `.deb` | `dpkg` (`dpkg -i file.deb`) | **`apt`** (`apt install <pkg>`) |
| **RHEL / CentOS / Fedora** | `.rpm` | `rpm` (`rpm -ivh file.rpm`) | **`yum`** *(รุ่นเก่า)* / **`dnf`** *(รุ่นใหม่)* |
| **Arch / Manjaro** | `.pkg.tar.zst` | — | **`pacman`** (`pacman -S <pkg>`) |

  *(ซอฟต์แวร์บน Debian/Kali ถูกเก็บไว้ใน **Repository** ส่วนกลางที่ `/etc/apt/sources.list` แทนการโหลดตัวติดตั้งแยกเว็บแบบ `.exe` บน Windows)*
- **ทำไมแต่ละ OS / Distro ต้องมี Repository ของตัวเอง:**
  - **Compatibility & Curation:** แต่ละ Distro มีเวอร์ชันของ Kernel และไลบรารี (`glibc` ฯลฯ) ต่างกัน ทีมผู้ดูแลจึงต้องทดสอบและ Compile แพ็กเกจให้เข้ากับระบบของตน — เช่น **Kali Repo** (`http.kali.org`) จะคัดสรรและแพ็กเกจ **Hacking Tools** เป็นหลัก ทำให้บางครั้งเมื่อต้องการ **เครื่องมือดูแลระบบ/บริการทั่วไป (Admin/Service Tools)** ที่ไม่มีในคลัง Kali จึงต้องเพิ่ม Repository เสริม (เช่น Debian/Ubuntu Repo) ลงใน **`/etc/apt/sources.list`** แล้วรัน `sudo apt update` *(⚠️ ข้อควรระวังจาก Module 02: หลังติดตั้งเสร็จควรใส่ `#` ปิด Repo เสริมทันทีเพื่อป้องกันไลบรารีตีกันหรือ **FrankenDebian**)*
  - **Trust & Integrity (ห้ามเพิ่ม Repo แปลกปลอม):** Official Repo มี **GPG Key** กำกับแพ็กเกจเพื่อยืนยันว่าไฟล์มาจากผู้ดูแลจริง ไม่ถูกแอบดัดแปลงระหว่างทาง — **ข้อควรระวังระดับวิกฤต:** ให้เพิ่มเฉพาะ **Official / Main Repository ที่เชื่อถือได้** (เช่น Official Kali/Debian/Ubuntu) เท่านั้น **ห้ามเพิ่ม Repo จากแหล่งอื่นที่ไม่น่าเชื่อถือ** เพราะเวลาสั่ง `sudo apt install` ตัวสคริปต์ติดตั้งในแพ็กเกจ (`.deb`) จะรันด้วยสิทธิ์ **`root`** โดยตรง เสี่ยงต่อการถูกฝัง Backdoor หรือ Malware เต็มรูปแบบ
- **`apt` vs `dpkg`:**
  - **`dpkg`:** ตัวจัดการแพ็กเกจระดับล่าง ติดตั้งไฟล์ `.deb` ในเครื่องโดยตรง (`sudo dpkg -i <file>.deb`) — **ไม่ดึง Dependencies ให้อัตโนมัติ** (หากขาดไลบรารีจะ Error)
  - **`apt` (Advanced Package Tool):** ตัวจัดการระดับสูงที่เชื่อมต่อ Repository และแก้ **Dependency Tree** (ดาวน์โหลด/ติดตั้งไลบรารีที่โปรแกรมต้องใช้ทั้งหมด) ให้อัตโนมัติ
- **`update` vs `upgrade`, `search` และ `remove` vs `purge`:**
  - `sudo apt update` วิ่งไปดึง **ดัชนี/รายชื่อแพ็กเกจล่าสุด (Package Index)** จากทุก Repo ใน `/etc/apt/sources.list` มาเก็บใน Local Cache (`/var/lib/apt/lists/`) เพื่อเช็กว่ามีแพ็กเกจใดออกใหม่บ้าง (**ตัวโปรแกรมในเครื่องยังไม่ถูกเปลี่ยน** จนกว่าจะรัน `sudo apt upgrade`) — ควรรันก่อน `search` / `install` / `upgrade` เสมอ เพื่อป้องกัน Error `404 Not Found` จากการอ้างอิงเวอร์ชันเก่าบน Server
  - `sudo apt upgrade` (มักรันต่อกันเป็น `sudo apt update && sudo apt upgrade`) ทำหน้าที่ **ดาวน์โหลดและอัปเกรดตัวโปรแกรมจริง** ในเครื่องให้เป็นเวอร์ชันใหม่ตามดัชนีที่ได้มา (โดยไม่ลบแพ็กเกจเก่า — หากเป็น Kali Rolling ที่ต้องปรับเปลี่ยน Dependency/Kernel ด้วยจะใช้ `sudo apt full-upgrade`)
  - `apt search <name>` ค้นหาจาก **Local Cache ในเครื่อง** ที่ได้จากการรัน `apt update` (ไม่ต้องใส่ `sudo` ก็รันได้ แต่ถ้าใส่ก็ทำงานปกติ)
  - `apt remove` ถอดตัวโปรแกรมแต่ยังเก็บไฟล์ Config เดิมไว้ / `apt purge` ลบเกลี้ยงทั้งโปรแกรมและไฟล์ Config
- **ตัวอย่างเครื่องมือที่สาธิต (`BlueZ` & `Synaptic`):**
  - **BlueZ (`bluez`):** **Official Linux Bluetooth Protocol Stack** — ชุดไดรเวอร์/Daemon (`bluetoothd`) และเครื่องมือ CLI มาตรฐานของ Linux สำหรับจัดการ Bluetooth ทั้ง Classic และ BLE (`bluetoothctl`, `hcitool`, `l2ping`, `sdptool`) ซึ่งเป็นพื้นฐานสำคัญสำหรับงาน **Bluetooth / BLE Reconnaissance & IoT Exploitation**
  - **Synaptic (`synaptic`):** **GUI Front-end สำหรับ `apt` / `dpkg`** — หน้าต่างกราฟิกสำหรับค้นหา, ดูหมวดหมู่, เช็ก Dependencies, ติดตั้ง, ลบ, และล็อกเวอร์ชันแพ็กเกจ (Version Lock) แทนการพิมพ์คำสั่งใน Terminal เหมาะมากเวลาต้องการ **Browse หาเครื่องมือโดยยังไม่รู้ชื่อแพ็กเกจตรงๆ** (`sudo apt install synaptic` → เปิดด้วย `sudo synaptic`)
- **การติดตั้งเครื่องมือจาก GitHub (`git clone`):**
  - เมื่อเครื่องมือหรือ Exploit ไม่มีใน `apt` Repository จะใช้ **`git clone <url>`** ดึง Source Code ทั้งโปรเจกต์จาก GitHub ลงมา (เช่น `https://github.com/balle/bluediving.git` ซึ่งเป็น **Bluetooth Penetration Testing Suite** ใช้ทดสอบช่องโหว่ Bluetooth/RFCOMM)
  - **ตำแหน่งวางไฟล์ & `sudo`:** หาก Clone ลงโฟลเดอร์ระบบอย่าง **`/opt`** (พื้นที่มาตรฐานสำหรับ Third-party Tools) ต้องใช้ `sudo git clone ...` แต่ถ้า Clone ลง Home (`~/tools`) **ไม่ต้องใช้ `sudo`** — และหลัง Clone เสร็จให้ตรวจดูไฟล์ **`README.md`**, **`INSTALL`**, หรือ **`requirements.txt`** เสมอเพื่อดูวิธีรัน/ติดตั้ง Dependencies หรือ Compile ต่อ *(ข้อควรระวัง: โค้ด GitHub ไม่ได้ผ่าน Official Repo ควรอ่านตรวจสอบโค้ดคร่าวๆ ก่อนรันด้วยสิทธิ์ `root`)*

### การจัดการแพ็กเกจ Python ด้วย `pip` (`python3-pip`)

- **`pip` (Pip Installs Packages):** Package Manager ของภาษา Python สำหรับดึงไลบรารีและเครื่องมือจากคลัง **PyPI (Python Package Index)** — ติดตั้งตัวจัดการบน Debian/Kali ด้วย `sudo apt install python3-pip`
- **การใช้งานร่วมกับ GitHub Tools:** เครื่องมือ OffSec ที่เขียนด้วย Python มักแนบไฟล์ **`requirements.txt`** มาด้วย สามารถติดตั้งไลบรารีทั้งหมดในครั้งเดียวด้วย `pip install -r requirements.txt`
- **⚠️ กับดัก Kali ยุคใหม่ (PEP 668 — `externally-managed-environment`):** Kali/Debian รุ่นใหม่จะบล็อกการรัน `pip install` ลงระบบหลักโดยตรง เพื่อกันไม่ให้ไลบรารี Python ชนกับของ `apt` — **วิธีแก้ที่ถูกต้อง:** ใช้ **`python3 -m venv venv`** (สร้าง Virtual Environment แยก) หรือใช้ **`pipx`** สำหรับติดตั้ง CLI Tools แยกสัดส่วนอัตโนมัติ
- **ตัวอย่างเครื่องมือที่สาธิต (`shodan` & `port:502`):** **Shodan** คือ Search Engine สำหรับสแกนอุปกรณ์/Server/IoT ที่เปิดออกอินเทอร์เน็ต (**Passive Recon / OSINT** — ดึงข้อมูลจากฐานข้อมูลที่ Shodan สแกนไว้แล้วโดยไม่แตะต้องเป้าหมายโดยตรง)
  - สามารถติดตั้งแบบ Global ด้วย `sudo pip3 install shodan` เพื่อเรียกใช้ได้ทั้งระบบ *(แต่ใน Kali ยุคใหม่แนะนำ **`pipx install shodan`** หรือ **`venv`** แทน `sudo pip3` เพื่อเลี่ยง PEP 668 และลดความเสี่ยงการรันแพ็กเกจด้วยสิทธิ์ `root`)*
  - **การใช้งานกับ API (`shodan init` & `shodan search port:502`):** ใช้ `shodan init <API_KEY>` เพื่อผูก API Key (เก็บไว้ที่ `~/.shodan/api_key`) แล้วค้นหาด้วย `shodan search port:502` — โดย **Port 502 คือโปรโตคอล Modbus/TCP** สำหรับควบคุมระบบอุตสาหกรรม (**ICS / SCADA / PLC**) เช่น โรงงาน โรงไฟฟ้า หรือระบบสาธารณูปโภค ซึ่งโดยมาตรฐาน **ไม่มี Authentication และไม่เข้ารหัส** ทำให้การพบ Port 502 เปิดสู่อินเทอร์เน็ตเป็นช่องโหว่ระดับวิกฤตในสาย OT/ICS Security
- **การจัดการแพ็กเกจ Ruby ด้วย `gem` (RubyGems):**
  - **`gem`:** Package Manager ประจำภาษา **Ruby** (เทียบเท่า `pip` ของ Python — ดึงแพ็กเกจที่เรียกว่า *Gems* จาก `rubygems.org`) — สำคัญในสาย OffSec เพราะเครื่องมือใหญ่อย่าง Metasploit และ Utility เฉพาะทางหลายตัวเขียนด้วย Ruby
  - **ตัวอย่าง (`sudo gem install modbus-cli`):** ติดตั้ง **`modbus-cli`** เครื่องมือสำหรับสื่อสาร/อ่าน-เขียนค่า Coil และ Register บนอุปกรณ์ **Modbus/TCP (Port 502)** ในงานทดสอบระบบ ICS/SCADA (ต่อยอดจากผลค้นหา `shodan search port:502`)
- **OS Repository vs External Repositories (ข้อจำกัดของ `apt` สำหรับสาย OffSec):**
  - **OS Repo:** สาย Debian/Kali ใช้ **`apt`** (`/etc/apt/sources.list` และ `/etc/apt/sources.list.d/`) · สาย Red Hat ใช้ **`yum`/`dnf`** · สาย Arch ใช้ **`pacman`**
  - **คลังนอก OS:** เครื่องมือแฮกเกอร์หรือ Exploit ใหม่ๆ มักไม่มีใน OS Repo จึงต้องใช้ตัวจัดการเฉพาะทาง ได้แก่ **PyPI (Python)** ใช้ **`pip` / `pipx`**, **GitHub (Source Code)** ใช้ **`git clone`**, หรือ **คอมไพล์จาก Source Code** เอง
- **VMware vs VirtualBox (เปรียบเทียบ Lab Hypervisor):** **VMware** เสถียรและลื่นกว่าเล็กน้อย โดยเฉพาะเรื่อง **USB Passthrough** (Wi-Fi Adapter / Bluetooth / Hardware Hacking), I/O และ Virtual Networking (`VMnet`) — ในอดีต VMware Workstation Pro ต้องเสียเงิน (รุ่น Player ฟรีถูกตัด Snapshot) จึงมักใช้ **VirtualBox** ที่ฟรี Open Source ครบเครื่องแทน *(อัปเดตปัจจุบัน: VMware Workstation Pro เปิดให้ใช้ฟรีสำหรับ Personal Use แล้วตั้งแต่ปลายปี 2024)*

## 💻 Essential Commands

```bash
# จัดการแพ็กเกจด้วย APT & DPKG
sudo apt update                        # อัปเดตดัชนีรายชื่อแพ็กเกจล่าสุดจาก Repository
apt search <name>                      # ค้นหาแพ็กเกจจาก Local Cache ในเครื่อง (ไม่ต้องใช้ sudo ก็ได้, หรือใช้ apt-cache search)
sudo apt install <package>             # ติดตั้งแพ็กเกจพร้อม Dependencies อัตโนมัติ (ต้องใช้ sudo เพราะเขียนลง /usr/bin, /etc · เติม -y เพื่อข้ามการถาม Y/n)
sudo apt remove <name>                 # ถอดโปรแกรมออก เช่น sudo apt remove bluez (ยังเก็บไฟล์ Config ไว้ · หากต้องการลบเกลี้ยงให้ใช้ purge)
sudo apt purge <name>                  # ถอดโปรแกรมออกทั้งหมดพร้อมลบไฟล์ Config
sudo apt autoremove                    # ลบ Dependencies ที่ไม่ถูกใช้งานแล้วหลังถอดโปรแกรม (หรือใช้ purge --autoremove <name>)
sudo apt upgrade                       # อัปเกรดแพ็กเกจที่ติดตั้งไว้แล้ว (ไม่ลบแพ็กเกจเก่า)
sudo apt update && sudo apt upgrade    # รันต่อเนื่อง: อัปเดตดัชนีล่าสุดก่อน แล้วค่อยอัปเกรดโปรแกรมจริง
sudo apt full-upgrade                  # อัปเกรดใหญ่ระดับ Kernel/Dependency บน Kali Rolling (ยอมลบ/สลับแพ็กเกจที่ขัดแย้ง)
sudo dpkg -i <file>.deb                # ติดตั้งไฟล์ .deb เดี่ยวๆ (ไม่แก้ Dependency อัตโนมัติ)
sudo apt install synaptic && sudo synaptic  # ติดตั้งและเปิด Synaptic (GUI Package Manager สำหรับ apt)

# ดึงเครื่องมือและ Source Code จาก GitHub (Git)
sudo git clone https://github.com/balle/bluediving.git   # Clone เครื่องมือ Bluetooth Pentest (ใช้ sudo เมื่อวางใน /opt)
cd bluediving && ls -la && cat README                    # ตรวจดูไฟล์คู่มือ/วิธีติดตั้ง/Dependencies หลัง Clone เสมอ
git pull                                                 # ดึงอัปเดตโค้ดเวอร์ชันล่าสุดจาก Repo เดิม

# จัดการแพ็กเกจ Python ด้วย PIP
sudo apt install python3-pip                             # ติดตั้ง pip สำหรับ Python 3
sudo pip3 install shodan                                 # ติดตั้ง Shodan CLI แบบ Global (บน Kali รุ่นใหม่แนะนำ pipx install shodan)
shodan init <API_KEY>                                    # ผูก Shodan API Key เข้ากับ CLI (เก็บที่ ~/.shodan/api_key)
shodan search port:502                                   # ค้นหาอุปกรณ์ ICS/SCADA (Modbus/TCP Port 502) ที่เปิดออกเน็ตแบบ Passive Recon
shodan search port:502 country:fr                        # กรองผลลัพธ์เฉพาะประเทศฝรั่งเศส (ใช้ Filter อื่นได้ เช่น city:, org:, net:, os:)
pip install <package>                                    # ติดตั้งแพ็กเกจ Python จาก PyPI (หรือ pip3 install)
pip install -r requirements.txt                          # ติดตั้ง Dependencies ทั้งหมดของเครื่องมือจากไฟล์ requirements.txt
python3 -m venv venv && source venv/bin/activate         # สร้าง/เปิด Virtual Environment (แก้ปัญหา PEP 668 บน Kali รุ่นใหม่)

# จัดการแพ็กเกจ Ruby ด้วย GEM (RubyGems)
sudo gem install modbus-cli                              # ติดตั้งเครื่องมือสื่อสาร Modbus/TCP (Port 502) สำหรับงาน ICS/SCADA

# ขั้นตอนมาตรฐานในการคอมไพล์ซอฟต์แวร์
tar -xzvf exploit_tool.tar.gz
cd exploit_tool
./configure
make
sudo make install

# คอมไพล์ไฟล์ C ตัวเดียวด้วย GCC
gcc -Wall -O2 exploit.c -o exploit
```

## 📡 Bluetooth OffSec Primer (เชื่อมโยง `BlueZ` & `bluediving`)
1. **กลไกพื้นฐาน (RF & Addressing):**
   - **2.4 GHz + FHSS:** ทำงานบนย่าน 2.4 GHz (เดียวกับ Wi-Fi) แต่ใช้ **Frequency Hopping Spread Spectrum (FHSS)** กระโดดเปลี่ยนช่องสัญญาณ **~1,600 ครั้ง/วินาที** ทำให้ดักจับแพ็กเกจกลางอากาศยากกว่า Wi-Fi (ต้องใช้ฮาร์ดแวร์เฉพาะอย่าง *Ubertooth One* หรือ *nRF52840* ช่วย Sniff)
   - **`BD_ADDR` (Bluetooth MAC):** Address ขนาด 48-bit (`AA:BB:CC:DD:EE:FF`) — 3 ไบต์แรกบอกผู้ผลิต (**OUI**) ทำให้สแกนแล้วระบุยี่ห้ออุปกรณ์ได้ทันที (มือถือ, รถยนต์, Smart Lock)
2. **Classic Bluetooth vs BLE (Bluetooth Low Energy):**

| ประเภท | การใช้งานหลัก | โปรโตคอลสำคัญ | นัยสำคัญด้าน OffSec |
|---|---|---|---|
| **Classic (BR/EDR)** | หูฟัง, ลำโพง, ส่งไฟล์, ต่อมือถือ | **SDP** (หา Service), **L2CAP**, **RFCOMM** (จำลอง Serial Port), **OBEX** | เป้าหมายหลักของเครื่องมืออย่าง `bluediving` / `hcitool` / `l2ping` |
| **BLE (4.0+)** | Smartwatch, Smart Lock, IoT, Sensor | **GAP** (Advertising), **GATT** (Services & Characteristics) | ส่ง Advertising Packet ตลอดเวลา; มักเจอ Smart Lock/IoT ที่ลืมล็อกสิทธิ์ Read/Write บน GATT |

### Attack Surface ที่สาย OffSec ใช้โจมตีจริง

- **Discovery & Fingerprinting:** สแกนหาอุปกรณ์ใกล้เคียง (`bluetoothctl scan on` / `hcitool scan` / `lescan`) รวมถึง Brute-force หาอุปกรณ์ที่ซ่อนโหมด Discoverable ด้วย `l2ping`
- **Classic Attacks (ตระกูลใน `bluediving`):**
  - **Bluejacking:** ส่งไฟล์/ข้อความ (vCard) ยัดเข้าเครื่องเป้าหมายผ่าน OBEX
  - **Bluesnarfing:** แอบดูดข้อมูล (Contacts, ไฟล์) ผ่านช่องโหว่ OBEX/RFCOMM โดยไม่ต้อง Pair
  - **Bluebugging:** ยึด Serial Profile (RFCOMM) เพื่อส่ง **AT Commands** ควบคุมเครื่องเป้าหมาย
- **BLE / GATT Exploitation:** ใช้ `gatttool` หรือ `bluetoothctl` เชื่อมต่อเข้าไปอ่าน/เขียน **GATT Characteristics** ที่ไม่ตรวจ Authentication (เช่น สั่งเปิดประตู Smart Lock หรือ Replay Packet)
- **Stack-Level Exploits (เช่น BlueBorne):** โจมตีช่องโหว่ในตัว **Bluetooth Stack ของ OS** (รวมถึง BlueZ/Android/Windows รุ่นเก่า) เพื่อทำ **RCE (Remote Code Execution)** โดยเป้าหมายแค่เปิด Bluetooth ทิ้งไว้ ไม่ต้องกด Pair

---

## 🧠 Feynman Takeaway & Reflection

> [!TIP]
> **💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)**
> 1. **Tool Acquisition Hierarchy (ลำดับขั้นการหาเครื่องมือ):** เริ่มจาก **Official OS Repo** (`apt` / `yum` / `dnf` / `pacman`, หรือ Browse ผ่าน `synaptic`) ➔ **Language Package Managers** (`pip` / `pipx` สำหรับ Python, `gem` สำหรับ Ruby) ➔ **Source Repos** (`git clone` จาก GitHub) และ **Compile from Source** (`./configure && make && sudo make install` หรือ `gcc`) เมื่อไม่มี Binary สำเร็จรูปในคลัง
> 2. **Ecosystem Synergy (การต่อจิ๊กซอว์ในโลกจริง):** แต่ละเครื่องมือไม่ได้อยู่แยกกัน — เช่น ใน Ep 4 เราใช้ **`pip`** ลง **`shodan`** เพื่อทำ Passive Recon หาอุปกรณ์ **ICS/SCADA (`port:502` Modbus/TCP)** แล้วใช้ **`gem`** ลง **`modbus-cli`** เพื่อเข้าไปสื่อสารกับเป้าหมายนั้นต่อ หรือใช้ `apt` ลง **`bluez`** แล้ว `git clone` **`bluediving`** มาทดสอบ Bluetooth
> 3. **Update Before Act (`update` ➔ `upgrade` / `install`):** `apt update` แค่อัปเดต *ดัชนีรายชื่อแพ็กเกจ* ใน Local Cache ส่วน `apt upgrade` / `install` ถึงจะแตะ *ตัวโปรแกรมจริง* — จึงต้องอัปเดตดัชนีก่อนเสมอ

> [!WARNING]
> **⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)**
> 1. **Root Execution & Untrusted Repos:** คำสั่ง `sudo apt install`, `sudo pip3 install`, หรือการรันโค้ดจาก `git clone` ด้วย `sudo` ล้วนเปิดทางให้โค้ดภายนอกรันด้วยสิทธิ์ **`root`** ได้ทั้งสิ้น — **ห้ามเพิ่ม Repo แปลกปลอมลง `/etc/apt/sources.list`** และหลังเปิด Repo เสริมต่างค่ายต้องใส่ `#` ปิดทันที (กัน **FrankenDebian**)
> 2. **PEP 668 บน Kali รุ่นใหม่:** อย่าฝืนรัน `sudo pip3 install` ลงระบบหลักเพราะจะชนกับไลบรารีของ `apt` — ให้ใช้ **`python3 -m venv venv`** หรือ **`pipx`** แยก Environment แทน

---

[← Previous](03-network-interfaces-configuration.md) | [📚 Topic Hub](../linux-internals-and-security.md) | [Next →](05-kernel-modules-environment-tuning.md)
