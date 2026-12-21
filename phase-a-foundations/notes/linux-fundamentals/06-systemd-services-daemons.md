[← Previous](05-package-management.md) | [📚 Topic Hub](../linux-fundamentals.md) | [Next →](07-process-monitoring-signals.md)

# Module 06: Systemd Services & Daemon Management

> **Topic:** [Linux Fundamentals for Hackers](../linux-fundamentals.md) · **Phase:** [Phase A — Core Foundations](../../) · **Status:** ✅ Completed

> [!NOTE]
> **Core Concept:** การควบคุม Background Services (Daemons) บน Linux: การเปิด Web server, SSH, Database และการทำให้ Service รันอัตโนมัติเมื่อ Boot

---

## 📝 Key Notes & Mindset
- **Boot Chain:** `Boot ➔ Kernel ➔ Systemd (PID 1)` — เมื่อเคอร์เนลบูตเสร็จ จะเรียก Systemd มารับช่วงต่อเพื่อ Mount File System และสั่งรัน Services ทั้งหมดผ่านกลไก **Forking**
- `systemd` ทำหน้าที่เป็น Service Manager ("Master Daemon / Boss of the Daemons") โดยมองทุกทรัพยากรในระบบเป็น **"Units"** (โดย Daemons จะอยู่ในประเภท `.service`)
- การควบคุม Units ทำผ่านรีโมตคำสั่ง **`systemctl`** (ตรวจ `status` / `is-active` / `is-enabled`, สั่ง `start`/`stop`/`restart`, `reload-or-restart`, และตั้ง `enable`/`disable`)
- การตรวจสถานะ (`sudo systemctl status <service>`): ควรใส่ `sudo` เพื่อปลดล็อกให้อ่าน Log เหตุการณ์ล่าสุดท้ายคำสั่งได้อย่างครบถ้วน ไม่ถูกตัดทอนตามสิทธิ์ความปลอดภัย

## 💻 Essential Commands

```bash
# ตรวจสอบสถานะของ Service (ใส่ sudo เพื่อแสดงข้อความ Log ล่าสุดแบบเต็ม ไม่ถูกซ่อน)
sudo systemctl status ssh        # ตรวจสอบสถานะ SSH (บน Debian/Kali สั่ง ssh หรือ sshd ก็ได้ผลลัพธ์เดียวกัน)

# ตรวจสอบสถานะแบบกระชับ (Clean Output สำหรับงาน Bash Scripting / Automation - ไม่ต้องใช้ sudo)
systemctl is-active ssh          # ถามว่า "กำลังรันอยู่ไหม?" (คืนค่า active หรือ inactive / exit code 0 เมื่อรันอยู่)
systemctl is-enabled ssh         # ถามว่า "เปิดอัตโนมัติตอนบูตไหม?" (คืนค่า enabled หรือ disabled / exit code 0 เมื่อเปิด)

# เริ่มต้น / หยุด / รีสตาร์ท / โหลดคอนฟิกใหม่แบบยืดหยุ่น (Graceful reload fallback)
sudo systemctl start ssh
sudo systemctl stop ssh
sudo systemctl restart ssh
sudo systemctl reload-or-restart sshd # โหลดคอนฟิกใหม่โดยไม่ตัดการเชื่อมต่อ (ถ้า service รองรับ reload) หรือ restart ให้อัตโนมัติหากไม่รองรับ

# สั่งให้ Service รันอัตโนมัติทุกครั้งที่เปิดเครื่อง (Enable) / ปิดการรันอัตโนมัติ (Disable)
sudo systemctl enable ssh
sudo systemctl disable ssh
sudo systemctl enable --now ssh   # คำสั่งคอมโบระดับ Pro: สั่ง enable ให้เริ่มตอนบูต พร้อมกับ start ทันที ณ วินาทีนั้น

# คำสั่งยุคดั้งเดิม (SysVinit Wrapper - ปัจจุบันส่งต่อไปหา systemctl เบื้องหลังให้อัตโนมัติ)
sudo service ssh start            # เทียบเท่า sudo systemctl start ssh (พบบ่อยในบทความและสคริปต์รุ่นเก่า)
sudo service ssh status           # เทียบเท่า sudo systemctl status ssh

# ส่องดู Units ทั้งหมดในระบบ (Unfiltered View: รวม Service, Socket, Mount, Device ฯลฯ)
systemctl list-units

# ส่องดูเฉพาะ Background Daemons ด้วยชอร์ตแฟล็ก -t (เทียบเท่า --type=service)
systemctl list-units -t service                         # ดู Services ทั้งหมดที่โหลดอยู่ใน RAM
systemctl list-units -t service --state=running         # กรองดูเฉพาะ Daemons ที่กำลังรันอยู่จริง
systemctl list-units -t service --state=failed          # ท่าสเกาต์หา Service ที่แครช/พัง เพื่อแก้ปัญหาทันที

# ส่องไฟล์ Unit ติดตั้งบนดิสก์ (/lib/systemd/system/ และ /etc/systemd/system/) เพื่อตรวจสถานะการบูต
systemctl list-unit-files -t service                    # ดูสถานะการบูต (enabled/disabled/masked) ของทุก Service
systemctl list-unit-files | grep ssh                    # ค้นหา Service เป้าหมายว่าติดตั้งอยู่ไหม และบูตอัตโนมัติหรือไม่
systemctl list-unit-files "ssh*"                        # ค้นหาด้วย Pattern Matching ในตัวโดยไม่ต้องต่อท่อ grep

# ตรวจสอบและวิเคราะห์ Log ของ Service เมื่อเกิดปัญหา (Troubleshooting)
sudo journalctl -u ssh -f                         # ดู Live Log แบบเกาะติดเรียลไทม์ (-f = follow)
sudo journalctl -xe                              # ส่องข้อผิดพลาดระบบท้ายสุด (-e) พร้อมแคตตาล็อกอธิบายสาเหตุเชิงลึก (-x)
sudo journalctl -xeu nginx                       # กรองดูเฉพาะข้อผิดพลาดของ Service เป้าหมาย (เช่น nginx)

# แก้ปัญหาเมื่อ Logging Daemon ค้าง / Log ไม่ยอมบันทึก
sudo systemctl restart systemd-journald          # รีสตาร์ทตัวบริการจัดเก็บ Log ของ Systemd เมื่อ journalctl ค้างหรือว่างเปล่า

# ตรวจสอบ Process ที่รันอยู่เบื้องหลังในตาราง Kernel Process Table
ps aux | grep <process_name>    # ค้นหา Process ตามชื่อทั่วไป
ps aux | grep [s]shd            # ค้นหา SSH Daemon โดยไม่ติดบรรทัด grep ตัวเอง (ใช้ [ ] ครอบตัวอักษรแรก)
ps aux | grep [s]ubl            # ค้นหา Sublime Text (หรือ ps aux | grep [n]ano)
pgrep -a sshd                   # ทางเลือกระดับ Pro: ใช้ pgrep หา PID และชื่อคำสั่งโดยตรง ไม่ต้องต่อท่อ grep

# ส่องแผนผังต้นไม้ลำดับชั้น Process Tree (มองเห็น Systemd เป็นรากเหง้า PID 1 แตกกิ่งก้านสู่ Daemons)
pstree                          # แสดงโครงสร้างต้นไม้ความสัมพันธ์ของทุก Process (Parent-Child)
pstree -p                       # แสดงแผนผังต้นไม้พร้อมกำกับเลข PID (พิสูจน์เชิงประจักษ์ว่า systemd คือ PID 1)
```

- **Daemons & Systemd Architecture:**
  - **Daemons:** โปรแกรมที่รันเบื้องหลังอย่างต่อเนื่อง (ไม่มี TTY ควบคุมหน้าจอ) เพื่อดักฟัง/ประมวลผลงาน เช่น `apache2`, `sshd`, `snapd` — มักลงท้ายด้วย **`d`** (`systemd`, `sshd`, `crond`)
  - **`systemd` & `systemctl`:** หลัง Kernel บูตเสร็จจะเรียก `systemd` (`PID 1`, "Boss of the Daemons") มา Mount Filesystem และ Fork ปลุก Services ทั้งหมด ส่วน `systemctl` คือ CLI รีโมตคอนโทรลสำหรับสั่งงาน `systemd` (พิสูจน์โครงสร้างต้นไม้ได้ด้วย `pstree -p`)
- **Systemd Units & สถานะ (`status`, `is-active`, `is-enabled`, `list-units` vs `list-unit-files`):**
  - **ประเภท Unit:** `.service` (Daemons), `.socket` (IPC/Network Socket ปลุก Service เช่น `snapd.socket`), `.target` (จัดกลุ่มสถานะระบบ เช่น `multi-user.target`, `graphical.target`), `.timer` (งานตามเวลาแทน Cron), `.mount` (จุดเชื่อมต่อ Filesystem) — ใช้ `-t service` เพื่อกรองดูเฉพาะ Daemons
  - **`status` vs `is-active` vs `is-enabled`:** `status` แสดงข้อมูลละเอียดสำหรับคนอ่าน (ใส่ `sudo` เพื่อดู Log ครบ) · `is-active` เช็กสถานะรันปัจจุบัน (`active`/`inactive` + Exit Code `0`) · `is-enabled` เช็กการเปิดอัตโนมัติตอนบูต (`enabled`/`disabled`) *(Service อาจ `enabled` ตอนบูต แต่ `inactive` ในตอนนี้ได้)*
  - **`list-units` (RAM) vs `list-unit-files` (Disk):** `list-units` ดูเฉพาะ Unit ที่โหลดอยู่ใน RAM (เพิ่ม `--state=failed` เพื่อหาตัวพัง) ส่วน `list-unit-files` ส่องไฟล์ทั้งหมดบนดิสก์ (`/lib/systemd/system/`, `/etc/systemd/system/`) โดยมีสถานะสำคัญ: `enabled` (มี Symlink ใน Boot Target), `disabled`, `static` (ไม่มี `[Install]` ถูกตัวอื่นเรียกใช้), **`masked`** (Symlink ไปที่ `/dev/null` ล็อกตายห้าม `start`/`enable` เด็ดขาด), `alias` (เช่น `sshd.service ➔ ssh.service`)
- **การรีโหลด, Wrapper และ Distro Naming (`reload-or-restart`, `service`, `ssh` vs `sshd`):**
  - **`reload-or-restart`:** `restart` จะ Kill แล้วเปิดใหม่ (ตัด Session ทันที) · `reload` ส่ง SIGHUP โหลด Config ใหม่แบบ Zero-downtime (ใช้ได้เฉพาะ Service ที่รองรับ) · `reload-or-restart` ปลอดภัยสุด: ลอง `reload` ก่อน ถ้าไม่รองรับหรือยังไม่รันจึงค่อย `restart`
  - **`service` (SysVinit Compatibility Wrapper):** `sudo service ssh start` บน Linux ยุคใหม่จะถูกแปลงส่งต่อไปยัง `systemctl start ssh.service` อัตโนมัติ *(ต่างที่ตำแหน่ง: `service <name> <action>` vs `systemctl <action> <name>`)*
  - **`ssh` (Client) vs `sshd` (Daemon) & Distro Naming:** `ssh` (`/usr/bin/ssh`) คือตัวโทรออก ส่วน `sshd` (`/usr/sbin/sshd`) คือ Daemon รับสายบนพอร์ต 22 — Debian/Ubuntu/Kali ตั้งชื่อไฟล์ Unit ว่า `ssh.service` (และมี alias `sshd.service`) ส่วน RedHat/CentOS/Fedora/Arch ตั้งชื่อ `sshd.service` แต่ใน RAM (Process Table) จะเป็น `sshd` เสมอ
- **Process Table & Filter (`ps aux` vs `ps -aux`, `grep [n]ano` & `pgrep`):**
  - **`ps aux` (BSD Style ไม่มีขีด):** `a` ทุกโปรเซสที่มี tty, `u` แสดง User/CPU/RAM, `x` โปรเซสเบื้องหลังไร้ tty — ห้ามพิมพ์ `ps -aux` (มีขีด) เพราะเป็นไวยากรณ์ System V (`-u` จะนึกว่าหา User ชื่อ `x` จนขึ้น Warning)
  - **กลไก `grep [n]ano`:** `ps aux | grep nano` จะติดบรรทัดของตัวคำสั่ง `grep nano` เองมาด้วย — การใส่ก้ามปู `[n]ano` (Regex Character Class) ยังแมตช์คำว่า `nano` ได้เหมือนเดิม แต่สตริงที่ `grep` รันอยู่คือ `[n]ano` จึงไม่แมตช์ตัวเอง (ใช้ได้กับทุก Process เช่น `[s]shd`, `[s]ubl`, `[a]pache2`, `[p]ython`) หรือใช้ `pgrep -a <name>` เพื่อค้นหาจาก Kernel โดยตรง
- **กรณีศึกษา Nginx, `journalctl -xe` & Host-to-VM SSH:**
  - **Nginx & Port 80 Conflict:** Nginx (Engine-X) เป็น Web Server/Reverse Proxy แบบ Event-Driven (สาย OffSec นิยมใช้เป็น C2 Redirector/Phishing Host) — หาก `sudo systemctl start nginx` พัง มักเพราะ Port 80 ชนกับ `apache2` (`Address already in use`)
  - **`journalctl -xe` & `systemd-journald`:** `-x` ดึงคำอธิบายแคตตาล็อก, `-e` กระโดดไปบรรทัดท้ายสุด — หากขึ้นว่างเปล่า (*No entries*) แสดงว่า Daemon เก็บ Log ค้าง ให้กู้ด้วย `sudo systemctl restart systemd-journald` แล้วสั่ง `start nginx` และเช็ก `journalctl -xe` ใหม่
  - **SSH Host (Windows) ➔ Guest VM (Kali):** ฝั่ง Kali รัน `sudo systemctl enable --now ssh` แล้วดู IP ด้วย `ip a` → ฝั่ง Windows พิมพ์ `ssh kali@<IP>`

---

## 🧠 Feynman Takeaway & Reflection

> [!TIP]
> **💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)**
> 1. **Systemd Boot Chain & Hierarchy (`Boot ➔ Kernel ➔ systemd [PID 1]`):** `systemd` คือรากแก้วของ Userspace ที่รับช่วงต่อจาก Kernel เพื่อ Mount Filesystem และ Fork แตกหน่อ Daemons ทั้งระบบ โดยมี `systemctl` เป็นรีโมตสั่งการ
> 2. **Observability Triangle (3 เลนส์ส่องระบบ):** ดูภาพการจัดการผ่าน `systemctl status` ➔ ยืนยันตัวตนจริงใน RAM ผ่าน `ps aux | grep [n]ame` (หรือ `pgrep -a`) ➔ ไล่สืบสาเหตุพังผ่าน `journalctl -xe`
> 3. **ความต่างระหว่าง Unit Name กับ Kernel Process:** ชื่อ Service/Unit (`ssh.service` vs `sshd.service`) ขึ้นอยู่กับค่าย Distro แต่ชื่อ Binary ที่รันใน Process Table (`sshd`) จะเหมือนกันเสมอ

> [!WARNING]
> **⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)**
> 1. **`ps aux` (ไม่มีขีด) vs `ps -aux` (มีขีด):** ไวยากรณ์ BSD (`ps aux`) ห้ามเติม `-` นำหน้า มิฉะนั้นระบบจะตีความเป็น System V `-u` และแจ้ง Warning
> 2. **`grep` Self-Match & `reload-or-restart`:** ใช้ Regex Bracket `[n]ame` หรือ `pgrep -a` เพื่อไม่ให้ `grep` จับตัวเอง และเลือก `reload-or-restart` แทน `restart` เพื่อเลี่ยงการตัด SSH Session กลางอากาศ
> 3. **เมื่อ `journalctl -xe` ว่างเปล่า:** ตัวเก็บ Log อย่าง `systemd-journald` ก็เป็น Daemon เช่นกัน — ถ้าระบบเงียบผิดปกติ ให้ `sudo systemctl restart systemd-journald` ก่อนสืบสวนต่อ

---

[← Previous](05-package-management.md) | [📚 Topic Hub](../linux-fundamentals.md) | [Next →](07-process-monitoring-signals.md)
