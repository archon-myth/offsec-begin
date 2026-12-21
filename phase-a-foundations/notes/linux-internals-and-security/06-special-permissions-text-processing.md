[← Previous](05-kernel-modules-environment-tuning.md) | [📚 Topic Hub](../linux-internals-and-security.md) | [Next →](07-bootloader-partitioning-mechanics.md)

# Module 06: Special Permissions & Text Processing

> **Topic:** [Linux Internals & Security Engineering](../linux-internals-and-security.md) · **Phase:** [Phase A — Core Foundations](../../) · **Status:** ✅ Completed

> [!NOTE]
> **Core Concept:** Daemons & Process Control, พิชิต SUID (`4000`), SGID (`2000`), Sticky Bit (`1000`) และคำสั่งจัดการข้อความระดับเทพ (`awk`, `sed`, `grep`, `cut`, `sort`, `uniq`)

---

## 📝 Key Notes & Mindset

### Daemons (Background Processes)

- **นิยาม:** โปรแกรม/เซอร์วิสที่รันทำงานอยู่ **เบื้องหลัง (Background)** ตลอดเวลาโดยไม่ผูกกับหน้าจอ Terminal โดยตรง — ชื่อมักลงท้ายด้วยตัว **`d`** (เช่น `sshd`, `httpd`, `mysqld`, `bluetoothd`, `systemd`)
- **นัยสำคัญด้าน OffSec:**
  - **Attack Surface:** Network Service ที่เปิด Port รอรับการเชื่อมต่อ (Web, SSH, DB) ล้วนเป็น Daemon — ยิ่งเปิดทิ้งไว้มาก ช่องทางโจมตียิ่งเยอะ (เช็กด้วย `ss -tulpn` / `ps aux`)
  - **Privilege Escalation & Persistence:** Daemon จำนวนมากรันด้วยสิทธิ์ **`root`** หากมีช่องโหว่หรือตั้งค่าผิดพลาดจะใช้ไต่สิทธิ์ได้ทันที และมักถูกใช้เป็นจุดฝังตัวถาวร (Persistence) ผ่าน `systemd`

### การตรวจสอบ Process ด้วย `ps` (`Process Status`)

- **`ps` vs `ps aux` vs `ps -ef`:** พิมพ์ `ps` เฉยๆ จะเห็นเฉพาะ Process ใน Terminal ปัจจุบัน — ต้องใช้ **`ps aux`** (`a`=ทุก User, `u`=แสดงชื่อ User/%CPU/%MEM, `x`=รวม Background Daemons ที่ไม่มี TTY) หรือ **`ps -ef`** (แสดง `PPID` เพื่อไล่ดู Parent Process ที่สร้างมันขึ้นมา)
- **การถอดรหัสคอลัมน์ `STAT` ใน `ps aux` (`Ss`, `S`, `S+`, `I`, `R+`):**
  - *ตัวหลัก (State):* **`R`** = Running · **`S`** = Sleeping · **`I`** = **Idle Kernel Thread** (Kernel Thread ที่พักว่างอยู่) · **`D`** = รอ I/O · **`T`** = Stopped · **`Z`** = Zombie
  - *ตัวต่อท้าย (Modifier):* **`s`** (ตัวเล็ก) = **Session Leader** (ตัวแม่ของ Session/Daemon) · **`+`** = **Foreground** (รันอยู่หน้า Terminal ปัจจุบัน) · **`l`** = Multi-threaded · **`<`** / **`N`** = High / Low Priority
  - *ตัวอย่างที่พบบ่อย:* **`Ss`** (Daemon ตัวแม่รอรับงาน) · **`S`** (Worker ลูกที่รอ Request) · **`S+`** (โปรแกรมหน้า Terminal ที่รอ Input) · **`R+`** (ตัวคำสั่ง `ps aux` เองที่กำลังรันหน้าจอ)
- **จุดส่องสาย OffSec:** ดูคอลัมน์ **`USER`** (Daemon ตัวไหนรันเป็น `root`), **`PID`** (ใช้สั่ง `kill`), และ **`COMMAND`** (บางครั้งพบรหัสผ่าน/Token ที่ถูกส่งผ่าน Command-line Arguments)
- **Baseline Awareness & Real-Time Monitoring (`top`):**
  - **กฎทองของการดูแลและเจาะระบบ (*"รู้ปกติ ➔ เห็นผิดปกติทันที"*):** ถ้าเข้าใจว่าสภาพปกติของเครื่อง (Baseline) มี Process/Daemon ตัวไหนรันอยู่บ้างและกินทรัพยากรเท่าไหร่ ทันทีที่มี **Malware, Cryptominer, หรือ Rogue Daemon** แปลกปลอมโผล่ขึ้นมา เราจะจับสังเกตได้ทันที
  - **`ps` vs `top`:** `ps aux` เป็น **ภาพนิ่ง (Snapshot)** ณ วินาทีที่รัน ส่วน **`top`** แสดงสถานะ **Real-time** (เรียงตามการกิน CPU/RAM, ดู Load Average, และกด `k` เพื่อ Kill PID หรือ `q` เพื่อออกได้ทันที) — ใช้คู่กับ `sudo systemctl start/status <service>` เพื่อเปิด-ตรวจ Daemon แล้วเช็กซ้ำด้วย `ps aux | grep <service>`
  - **ความหมายครบทั้ง 12 คอลัมน์ใน `top`:**

| คอลัมน์ | ชื่อเต็ม | ความหมาย |
|---|---|---|
| **`PID`** | Process ID | รหัสประจำตัว Process (ใช้สั่ง `kill <PID>` หรือ `renice`) |
| **`USER`** | User Owner | ชื่อผู้ใช้งานที่ Process นี้กำลังรันอยู่ภายใต้สิทธิ์นั้น (เช่น `root`, `www-data`, `kali`) |
| **`PR`** | Priority | ลำดับความสำคัญที่ Kernel Scheduler ใช้จัดคิว CPU (ค่ายิ่งน้อยยิ่งได้คิวก่อน; `rt` = Real-time) |
| **`NI`** | Nice Value | ค่าความ "ใจดี" (`-20` ถึง `+19`): **ติดลบ** = แย่ง CPU เก่ง (ต้องใช้ `sudo`) · **บวก** = ยอมหลีกทางให้ Process อื่น |
| **`VIRT`** | Virtual Memory | พื้นที่หน่วยความจำเสมือนทั้งหมดที่ Process จองไว้ (รวม Shared Libs + Swap) |
| **`RES`** | Resident Memory | **RAM จริง (Physical RAM)** ที่ Process กำลังใช้จริงอยู่ตอนนี้ (ตัวเลขที่ควรดูเวลาวัดการกิน RAM) |
| **`SHR`** | Shared Memory | หน่วยความจำที่ Process สามารถแชร์ร่วมกับตัวอื่นได้ (เช่น `.so` libraries) |
| **`S`** | Status | สถานะ: **`R`** (Running), **`S`** (Sleeping — ขอพักรอ Event/I/O และ **ตื่นเองได้** ปกติของ Daemon), **`D`** (รอ Disk/I/O), **`T`** (Stopped — **โดน `SIGSTOP` `19` หรือ `Ctrl+Z` แช่แข็ง ตื่นเองไม่ได้** ต้องปลุกด้วย `kill -18` / `fg`/`bg`), **`Z`** (Zombie) |
| **`%CPU`** | CPU Usage | เปอร์เซ็นต์การใช้ CPU *(เครื่อง Multi-core สามารถเกิน 100% ได้ เช่น 4 Cores = สูงสุด 400%)* |
| **`%MEM`** | Memory Usage | เปอร์เซ็นต์การใช้ **RAM จริง (`RES`)** เทียบกับ RAM ทั้งเครื่อง |
| **`TIME+`** | CPU Time | เวลาสะสมทั้งหมดที่ Process นี้ใช้พลัง CPU ไปแล้ว (หน่วย `นาที:วินาที.เสี้ยววินาที` — ถ้า Process แปลกปลอมมี `TIME+` สูงผิดปกติมักเป็น Cryptominer/Scanner) |
| **`COMMAND`** | Command Name | ชื่อโปรแกรมหรือคำสั่งที่กำลังรันอยู่ (กด `c` ใน `top` เพื่อสลับดู Path และ Arguments เต็ม) |

- **การปรับลำดับความสำคัญ CPU (`nice` & `renice`):**
  - **ช่วงค่า Nice (`-20` ถึง `+19`, ค่าเริ่มต้น = `0`):** ยิ่งเลข **ติดลบมาก (`-20`)** ยิ่ง "ใจร้าย" แย่ง CPU มาก่อน · ยิ่งเลข **เป็นบวกมาก (`+19`)** ยิ่ง "ใจดี" ยอมหลีกทางให้ Process อื่นใช้ CPU ก่อน
  - **`nice` (ใช้ตอนเปิด Process ใหม่):** กำหนดค่า Nice ตั้งแต่ตอนสั่งรันคำสั่ง เช่น `nice -n 10 <command>` (รันงานหนักแบบเบาๆ ไม่ให้เครื่องค้าง)
  - **`renice` (ใช้ปรับ Process ที่กำลังรันอยู่แล้ว):** เปลี่ยนค่า Nice ด้วย **`PID`** เช่น `renice +10 <PID>` หรือ `sudo renice -10 <PID>` *(User ธรรมดาปรับได้เฉพาะค่าบวกเพื่อลดความสำคัญของตัวเอง; การตั้งค่าติดลบเพื่อเร่งความสำคัญต้องใช้ **`sudo`** เสมอ)*
- **การส่งสัญญาณหยุดและควบคุม Process (`kill` Signals):**
  - คำสั่ง `kill` ไม่ได้แปลว่า "ฆ่าอย่างเดียว" แต่คือการ **ส่งสัญญาณ (Signal)** ไปยัง `PID` (ดูทั้งหมด 64 สัญญาณด้วย `kill -l`) — สัญญาณหลักที่ต้องจำ 5 ตัว:

| เบอร์ | ชื่อ Signal | ผลลัพธ์การทำงาน | ใช้เมื่อไหร่ |
|:---:|---|---|---|
| **`1`** | **`SIGHUP`** (Hangup) | สั่งให้โปรแกรม **Reload Config ใหม่** โดยไม่ปิดตัว | แก้ Config Daemon (เช่น `sshd`, `nginx`) แล้วอยากให้โหลดค่าใหม่ทันที |
| **`2`** | **`SIGINT`** (Interrupt) | ขัดจังหวะให้หยุด (**เหมือนกด `Ctrl + C`**) | หยุดงานที่กำลังรันอยู่แบบทันที |
| **`3`** | **`SIGQUIT`** (Quit) | สั่งหยุดพร้อมสร้าง **Core Dump** (`Ctrl + \`) | ใช้ตอนต้องการเก็บข้อมูล Memory มา Debug |
| **`15`** | **`SIGTERM`** (Terminate) | **ค่าเริ่มต้นของ `kill <PID>`** — ขอให้ปิดตัวอย่างสุภาพ | ให้โปรแกรมเซฟข้อมูลและปิด Connection ให้เรียบร้อยก่อนดับ *(ใช้ตัวนี้ก่อนเสมอ)* |
| **`9`** | **`SIGKILL`** (Kill) | **Kernel บังคับดับทันที** (ห้ามจับ/ห้ามปฏิเสธ) | **ไม้ตายสุดท้าย** เมื่อโปรแกรมค้างจน `kill -15` เอาไม่อยู่ (เสี่ยงข้อมูลเสียหาย) |
| **`19`** | **`SIGSTOP`** (Stop) | **แช่แข็ง/หยุด Process ชั่วคราว** (Kernel บังคับ ปฏิเสธไม่ได้) | หยุด Process น่าสงสัยกลางอากาศไว้ตรวจ Memory/Forensics ก่อนค่อยตัดสินใจฆ่า |
| **`18`** | **`SIGCONT`** (Continue) | **ปลุก Process ให้รันต่อ** จากจุดที่ค้างไว้ | ใช้ปลุก Process ที่ถูกแช่ด้วย `SIGSTOP` (`19`) หรือ `Ctrl + Z` (`SIGTSTP` = `20`) |
| **`11`** | **`SIGSEGV`** (SegFault) | แจ้งเตือน **เข้าถึง Memory ผิดกฎหมาย** (Segmentation Fault) | พบประจำตอนทำ **Fuzzing / Buffer Overflow** (สัญญาณว่าเราทำ Memory ของโปรแกรมพังได้แล้ว) |

  - **⚠️ กับดัก Zombie Process (`Z` / `defunct`):** **`kill -9` ฆ่า Zombie Process ไม่ได้!** เพราะ Zombie คือ Process ที่ *ตายไปแล้ว* เหลือแค่ Exit Status รอให้ **Parent Process (`PPID`)** มาเก็บซาก — วิธีแก้คือหา `PPID` (`ps -ef | grep defunct`) แล้ว **`kill` ตัว Parent (`PPID`)** แทน (`systemd` PID 1 จะเข้ามาเก็บกวาดให้ทันที)
  - **`kill` vs `killall` vs `pkill`:** `kill` รับค่าเป็น **`PID`** (ฆ่าทีละตัว) · **`killall <name>`** รับค่าเป็น **ชื่อโปรแกรมตรงๆ** เพื่อส่ง Signal กวาดทุก Process ที่มีชื่อนั้นพร้อมกัน (เช่น `sudo killall apache2`) · **`pkill <pattern>`** คล้าย `killall` แต่รองรับ **Partial Match / Flag `-f`** จับคู่จาก Command-line เต็ม *(ระวัง: `sudo killall python3` จะฆ่าสคริปต์ Python ทุกตัวบนเครื่อง)*
- **Job Control — Foreground vs Background (`&`, `jobs`, `fg`, `bg`):**
  - **`mousepad` (Foreground ปกติ):** เปิดโปรแกรมแล้วยึด Terminal ไว้ ทำให้พิมพ์คำสั่งอื่นต่อไม่ได้จนกว่าจะปิดหน้าต่างโปรแกรม
  - **`mousepad &` / `sudo myhackingscript &` (Background):** เติม **`&`** ท้ายคำสั่งเพื่อโยนงานไปรันเบื้องหลัง และ **คืน Prompt Terminal ให้ใช้งานต่อได้ทันที** *(ข้อควรระวัง: หาก `sudo` ยังไม่เคยใส่รหัสผ่านใน Session นั้น การโยน `sudo ... &` ไปเบื้องหลังอาจค้างรอรับรหัสผ่าน — ให้รัน `sudo -v` ยืนยันรหัสก่อน)*
  - **ดึงกลับ/สลับงาน (`jobs`, `fg`, `bg`, `Ctrl+Z`):** ใช้ `jobs` ดูเลขงานที่รันเบื้องหลัง (`[1]`), ใช้ **`fg`** (เช่น `fg %1` หรือ `fg mousepad`) ดึงงานกลับมา Foreground, หรือกด `Ctrl + Z` แล้วพิมพ์ `bg` เพื่อโยนงานที่ค้างหน้าจอไปรันเบื้องหลังแทน
- **การเข้าถึงระยะไกลอย่างปลอดภัยด้วย SSH (`Secure Shell` · TCP Port `22`):**
  - **กลไก:** โปรโตคอลเข้ารหัส (Encrypted) สำหรับควบคุม Terminal ระยะไกลและโอนไฟล์ (`scp` / `sftp`) ใช้แทน **Telnet** (ซึ่งส่งข้อมูลและรหัสผ่านแบบ Plaintext จนโดน Sniff ด้วย Wireshark ได้ง่าย)
  - **Client (`ssh`) vs Daemon (`sshd`):** ฝั่งเครื่องเราใช้คำสั่ง `ssh <user>@<ip>` (Client) วิ่งไปหา Daemon **`sshd`** ที่เปิดรับการเชื่อมต่อบน **Port 22** ของเครื่องปลายทาง (ไฟล์ตั้งค่าหลักอยู่ที่ `/etc/ssh/sshd_config`)
  - **OffSec & Hardening:** ใช้เป็นช่องทาง Remote Access หลักเมื่อยึด Credential หรือ **SSH Private Key (`~/.ssh/id_rsa`)** ของเป้าหมายได้ — ฝั่งป้องกันควรปิด Root Login (`PermitRootLogin no`) และเปลี่ยนจากรหัสผ่านเป็น **SSH Key-based Authentication** เพื่อกัน Hydra/Brute-force

### การตั้งเวลาทำงานล่วงหน้า (`at` vs `cron`)

- **`at` (รันครั้งเดียวในเวลาที่กำหนด — One-shot):** ใช้ตั้งเวลาให้โปรแกรมหรือสคริปต์ทำงาน **ครั้งเดียว** ในอนาคต (ติดตั้งด้วย `sudo apt install at` และเปิด Daemon `atd`) — พิมพ์ `at 9:00pm` ➔ ใส่คำสั่ง ➔ กด **`Ctrl + D`** เพื่อบันทึก (`Ctrl + C` = ยกเลิกไม่บันทึก; ดูคิวด้วย `atq`, ลบด้วย `atrm <id>`)

| รูปแบบคำสั่ง (`Time format`) | ความหมาย (`Meaning`) |
|---|---|
| `at 7:20pm` | รันเวลา 19:20 น. ของวันนี้ |
| `at 7:20pm June 25` / `at 7:20pm 06/25/2019` | รันเวลา 19:20 น. ของวันที่ระบุ |
| `at noon` / `at midnight` | รันตอนเที่ยงวัน (12:00) / เที่ยงคืน (00:00) |
| `at noon June 25` | รันตอนเที่ยงวันของวันที่ระบุ |
| `at tomorrow` | รันวันพรุ่งนี้ (เวลาเดียวกับตอนนี้) |
| `at now + 20 minutes` / `at now + 10 hours` | รันในอีก 20 นาที / 10 ชั่วโมงข้างหน้า |
| `at now + 5 days` / `at now + 3 weeks` | รันในอีก 5 วัน / 3 สัปดาห์ข้างหน้า |

- **`cron` (`crontab -e` — รันซ้ำเป็นประจำ):** ใช้ตั้งงานที่ทำซ้ำตามรอบเวลาโดย Daemon `cron` / `crond` (แก้ของตัวเองด้วย `crontab -e`, ดูรายการด้วย `crontab -l`, ดูของระบบที่ `/etc/crontab`)
  - **วิธีเปิด–ปิดใช้งาน:** *ระดับรายบรรทัด:* เปิดไฟล์ด้วย `crontab -e` แล้วใส่ **`#`** หน้าบรรทัดเพื่อปิดชั่วคราว (ลบ `#` เพื่อเปิดใหม่) หรือลบทั้งหมดด้วย `crontab -r` · *ระดับ Service ทั้งระบบ:* เปิด/ปิด Daemon ด้วย `sudo systemctl start/stop cron` (ตั้งเปิดถาวรตอนบูต: `sudo systemctl enable --now cron`)
  - **โครงสร้าง 5 ช่องเวลา (`m h dom mon dow <command>`):** เรียงจาก **นาที (0–59) | ชั่วโมง (0–23) | วันที่ (1–31) | เดือน (1–12) | วันในสัปดาห์ (0–7)** — เช่น `*/5 * * * *` (ทุก 5 นาที), `0 2 * * *` (ทุกวันตี 2), หรือใช้ `@reboot` (ทุกครั้งที่บูตเครื่อง)
  - **นัยสำคัญด้าน OffSec:** ทั้ง `cron` และ `at` ใช้เป็นกลไก **Persistence** (เช่น `@reboot`) และเป็นจุดเช็ก **Privilege Escalation** ยอดนิยม (ส่อง `/etc/crontab` และ `/etc/cron.d/` หาก `root` ตั้งเวลาให้รันสคริปต์ที่ User ธรรมดาเขียนทับได้ ก็ยัด Reverse Shell รอรับสิทธิ์ `root` ทันที)
- **Metasploit Framework & PostgreSQL Daemon (`msfconsole`):**
  - **ความเชื่อมโยงกับ Daemons:** **Metasploit** (สุดยอด Exploitation Framework สาย OffSec) อาศัย **PostgreSQL Daemon (`postgresql`)** ทำงานเบื้องหลังเพื่อเก็บฐานข้อมูล Targets, Services, และ Credentials ทำให้ค้นหา Exploit และเชื่อมผลสแกน (เช่น Nmap) ได้รวดเร็วมาก
  - **ลำดับการเปิดใช้งาน:** เปิด Daemon `sudo systemctl start postgresql` ➔ (ครั้งแรก) `sudo msfdb init` ➔ รัน `msfconsole` แล้วเช็กสถานะ DB ด้วย `db_status`

### RF & Hardware Hacking (`SDR` vs `Flipper Zero`)

- **SDR (Software Defined Radio):** วิทยุที่ย้ายหน้าที่ประมวลผลคลื่น (Filter, Modulate/Demodulate) มาทำใน **ซอฟต์แวร์** ทำให้ฮาร์ดแวร์ตัวเดียวรับ-ส่งคลื่นได้กว้างมาก (เช่น **RTL-SDR** สำหรับดักฟัง/วิเคราะห์ หรือ **HackRF One** สำหรับทั้งรับและส่ง — ครอบคลุม 1 MHz–6 GHz เช่น รีโมท 433 MHz, ADS-B, GPS, GSM) ใช้คู่กับเครื่องมือบน Linux อย่าง `gqrx`, `GNU Radio`, `rtl_433`, `urh` *(มักรันบน Linux Bare-metal เพื่อลด Latency)*
  - *Satellite & RF Hacking:* ใช้ **SDR + Linux** (`SatDump` / `GNU Radio`) ดักรับ-ถอดรหัสสัญญาณ **ดาวเทียมพยากรณ์อากาศ (NOAA)**, **Iridium/Inmarsat (L-band)** หรือทดสอบ **GPS Spoofing (1575.42 MHz)** ในแล็บปิด/Faraday Cage *(Flipper Zero ทำไม่ได้เพราะจำกัดแค่ Sub-GHz ระยะใกล้)*
- **Flipper Zero:** อุปกรณ์พกพาสาย Physical/RF Pentesting (Sub-GHz, RFID/NFC, Infrared, BadUSB, GPIO) — **จุดเด่น:** พกง่าย Capture & Replay สัญญาณรีโมท/คีย์การ์ดได้ทันที · **ข้อจำกัดเทียบ SDR:** ช่วงความถี่แคบกว่า (เน้น Sub-GHz) และวิเคราะห์สัญญาณดิบ (I/Q Spectrum) ได้ไม่ลึกเท่า HackRF/GNU Radio บน Linux

## 📝 Special Permissions Matrix

| Bit | Name | Octal | Effect on Execution | Privilege Escalation Value |
| :---: | :--- | :---: | :--- | :--- |
| **SUID** | Set User ID | `4000` | รันโปรแกรมด้วยสิทธิ์ของเจ้าของไฟล์ (เช่น root) | ⭐⭐⭐⭐⭐ ล่าสุดยอดช่องโหว่ PrivEsc |
| **SGID** | Set Group ID | `2000` | รันโปรแกรมด้วยสิทธิ์ของกลุ่มเจ้าของไฟล์ | ⭐⭐⭐ ยึดสิทธิ์ระดับกลุ่ม |
| **Sticky**| Sticky Bit | `1000` | ลบไฟล์ได้เฉพาะเจ้าของเท่านั้น (เช่น `/tmp`) | ⭐ ป้องกันการแอบลบไฟล์คนอื่น |

## 💻 SUID Hunt & Text Manipulation Commands

```bash
# ตรวจสอบ Process & Daemons ที่กำลังรันอยู่ (Process Status)
ps                             # แสดงเฉพาะ Process ใน Terminal ปัจจุบัน
ps aux                         # แสดง Process ทั้งหมดในระบบรวม Daemons (สไตล์ BSD — ใช้บ่อยสุด)
ps -ef                         # แสดง Process ทั้งหมดพร้อม PPID (Parent PID)
ps aux | grep [s]shd           # กรองหาเฉพาะ Daemon ที่ต้องการโดยซ่อนบรรทัด grep เอง
sudo systemctl start apache2   # เปิด Service/Daemon apache2 แล้วเช็กซ้ำด้วย ps aux | grep apache2
sudo systemctl stop apache2    # ปิด Service/Daemon apache2 อย่างสุภาพผ่าน systemd
top                            # ดู Process และการใช้ CPU/RAM แบบ Real-time (กด q เพื่อออก, k เพื่อ Kill PID)
nice -n 10 <command>           # สั่งรันโปรแกรมใหม่พร้อมกำหนดค่า Nice (เช่น +10 ให้รันเบาๆ ไม่แย่ง CPU)
sudo renice -10 <PID>          # ปรับค่า Nice (NI) ของ Process ที่กำลังรันอยู่ (-20 ถึง +19 · ค่าติดลบต้องใช้ sudo)
kill -l                        # แสดงรายชื่อ Signals ทั้งหมดในระบบ
kill <PID>                     # ส่ง SIGTERM (15) ขอให้ปิดตัวอย่างสุภาพ (ค่าเริ่มต้น)
kill -1 <PID>                  # ส่ง SIGHUP (1) สั่ง Daemon Reload Config ใหม่โดยไม่ปิดตัว
kill -9 <PID>                  # ส่ง SIGKILL (9) บังคับดับทันทีเมื่อค้างสนิท (ใช้เป็นทางเลือกสุดท้าย)
sudo killall <process_name>    # ส่ง Signal (ค่าเริ่มต้น -15) ไปยังทุก Process ที่มีชื่อตรงกัน (เช่น sudo killall apache2)
pkill -f "<pattern>"           # ค้นหาและฆ่า Process จากข้อความใน Command-line เต็ม (ไม่ต้องตรงชื่อเป๊ะ)

# Job Control (รันโปรแกรม/สคริปต์เบื้องหลังด้วย &)
mousepad &                     # เปิด GUI Editor แบบรันเบื้องหลัง (คืน Terminal ให้พิมพ์ต่อได้ทันที)
sudo ./myhackingscript &       # รันสคริปต์ OffSec เบื้องหลัง (แนะนำรัน sudo -v ก่อนหากยังไม่เคยใส่รหัสผ่าน)
jobs                           # ดูรายการงานเบื้องหลังทั้งหมดใน Terminal นี้
fg %1                          # ดึงงานหมายเลข 1 (หรือ fg mousepad) กลับมาหน้า Terminal (Foreground)

# การเชื่อมต่อระยะไกลด้วย SSH (TCP Port 22)
sudo systemctl start ssh       # เปิด SSH Daemon (sshd) เพื่อรับการเชื่อมต่อจากระยะไกล
ssh <user>@<target_ip>         # รีโมทเข้า Shell ของเครื่องเป้าหมาย (เพิ่ม -p <port> หากไม่ได้ใช้พอร์ต 22)
ssh -i id_rsa <user>@<ip>      # ล็อกอินด้วย SSH Private Key (ต้องตั้งสิทธิ์ chmod 600 id_rsa ก่อนเสมอ)
scp file.txt <user>@<ip>:/tmp/ # โอนไฟล์ข้ามเครื่องผ่านช่องทางเข้ารหัสของ SSH

# ตั้งเวลาทำงานล่วงหน้าแบบครั้งเดียวด้วย at (และ atd)
sudo apt install at            # ติดตั้งแพ็กเกจ at (มาพร้อม Daemon atd)
at 9:00pm                      # เข้าสู่ prompt at> แล้วพิมพ์คำสั่ง เช่น /home/kali/<script.sh>
# -> กด Ctrl + D (EOF) เพื่อ "บันทึกคิว" · กด Ctrl + C เพื่อ "ยกเลิกไม่บันทึก"
at 7:20pm July 4               # ระบุเวลา + วันที่ (หรือใช้ตัวเลข: at 7:20pm 06/25/2019)
at noon July 4                 # ใช้คีย์เวิร์ดเวลาได้: noon (เที่ยงวัน), midnight (เที่ยงคืน), tomorrow (พรุ่งนี้)
at now + 3 hours               # ตั้งเวลาแบบนับจากปัจจุบัน (minutes / hours / days / weeks)
atq                            # ดูรายการคิวงาน at ที่รอทำงานอยู่
atrm <job_id>                  # ยกเลิกคิวงาน at ตามหมายเลข ID

# ตั้งเวลาทำงานซ้ำตามรอบด้วย crontab (m h dom mon dow command)
crontab -e                     # แก้ไขตาราง cron ของ User (ใส่ # หน้าบรรทัดเพื่อปิดชั่วคราว · เซฟ nano: Ctrl+O, Enter, Ctrl+X)
crontab -l                     # แสดงรายการ cron jobs ของ User ปัจจุบัน
crontab -ri                    # ลบ cron jobs ทั้งหมดของ User ปัจจุบัน (ใส่ -i เพื่อให้ถามยืนยันก่อนลบ)
sudo systemctl enable --now cron  # เปิด Daemon cron ทันทีและให้รันอัตโนมัติทุกครั้งที่บูต (ปิดด้วย stop / disable)
cat /etc/crontab               # ส่อง System-wide cron jobs (จุดตรวจหา PrivEsc ของ root)

# เปิด Database Daemon สำหรับ Metasploit Framework
sudo systemctl start postgresql # เปิด PostgreSQL Daemon ให้ Metasploit ใช้งานฐานข้อมูล
sudo msfdb init                 # สร้างฐานข้อมูล Metasploit (ทำครั้งแรกครั้งเดียว)
msfconsole                      # เข้าสู่ Metasploit Console (เช็กการเชื่อม DB ด้วย db_status)

# [คำสั่งระดับตำนาน] ค้นหา SUID Binaries ที่ Root เป็นเจ้าของทั้งหมดในเครื่อง
find / -perm -u=s -type f 2>/dev/null

# Text Parsing: กรองเฉพาะ Username และ Shell จาก /etc/passwd
cut -d: -f1,7 /etc/passwd | grep "/bin/bash"

# AWK: คัดเลือกเฉพาะคอลัมน์ IP และ Port จากผลลัพธ์
ss -ant | awk '{print $4, $5}'

# SED: ค้นหาและแทนที่ข้อความในไฟล์ทันที
sed -i 's/DEBUG=True/DEBUG=False/g' config.env
```

---

## 🧠 Feynman Takeaway & Reflection

> [!TIP]
> **💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)**
> 1. **Baseline Awareness & Process Inspection (`ps aux` + `top`):** *"รู้ปกติ ➔ เห็นผิดปกติทันที"* — ใช้ `ps aux` ดู Snapshot รวม Daemons (ถอดรหัส `STAT`: `Ss`, `S+`, `I`, `R+`) และใช้ `top` (12 คอลัมน์) เฝ้าดู Real-time โดยโฟกัสที่ **`RES`** (RAM จริง) และ **`TIME+`** (เวลา CPU สะสมเพื่อจับ Cryptominer/Scanner)
> 2. **Process Control (`nice`/`renice` · `kill` · `&` / `fg`):** คุมคิว CPU ด้วย `nice`/`renice` (`-20` ถึง `+19`), สื่อสารกับ Process ด้วย `kill` Signals (`1` Reload, `2` Ctrl+C, `15` Graceful, `9` Force, `19`/`18` Stop/Cont, `11` SegFault) และสลับงานหน้า-หลังด้วย `&`, `jobs`, `fg`, `bg`
> 3. **Remote Access, Scheduling, Daemons & RF (`ssh` · `at`/`cron` · `msfconsole` · `SDR`/`Flipper Zero`):** ใช้ `ssh` (Port 22) เข้าควบคุมเครื่องแบบเข้ารหัส, ตั้งเวลารันงานครั้งเดียวด้วย `at` (`Ctrl+D` เซฟ) หรือเป็นรอบด้วย `cron` (จุดตรวจ Persistence/PrivEsc), เปิด `postgresql` Daemon คู่กับ `msfconsole`, และเข้าใจความต่างระหว่าง **Flipper Zero** (พกพา Replay) vs **SDR** (วิเคราะห์ I/Q Spectrum ระดับลึกบน Linux)

> [!WARNING]
> **⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)**
> 1. **Zombie (`Z`) & `S` vs `T`:** `kill -9` ฆ่า Zombie ไม่ได้ ต้องไป `kill` ที่ **Parent (`PPID`)** แทน — และ `S` (Sleeping — ตื่นเองได้เมื่อมี I/O) ต่างจาก `T` (Stopped — โดน `SIGSTOP` `19` แช่แข็ง ตื่นเองไม่ได้ ต้องปลุกด้วย `18` `SIGCONT` หรือ `fg`/`bg`)
> 2. **`sudo ... &` ใน Background:** หากยังไม่เคยยืนยันรหัสผ่าน `sudo` ใน Session นั้น การโยน `sudo script &` ไปเบื้องหลังจะค้างรอรับรหัสผ่าน — ให้รัน `sudo -v` ก่อนเสมอ

---

[← Previous](05-kernel-modules-environment-tuning.md) | [📚 Topic Hub](../linux-internals-and-security.md) | [Next →](07-bootloader-partitioning-mechanics.md)
