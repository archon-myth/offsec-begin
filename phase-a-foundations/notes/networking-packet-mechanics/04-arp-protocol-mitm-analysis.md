[← Previous](03-tcp-3way-handshake.md) | [📚 Topic Hub](../networking-packet-mechanics.md) | [Next →](05-port-scanning-wire-signatures.md)

# Module 04: ARP Protocol & MITM Analysis

> **Topic:** [Networking & Packet Mechanics (TCP/IP & Wire Analysis)](../networking-packet-mechanics.md) · **Phase:** [Phase A — Core Foundations](../../) · **Status:** ✅ Complete

> [!NOTE]
> **Core Concept:** Layer 2 Attack: การส่ง Gratuitous ARP เพื่อปลอม MAC Address บน Switch, การเปิด IP Forwarding เพื่อทำ Full-Duplex MITM และดักอ่าน Credentials / ป้องกันด้วย DAI

---

## 🔍 กลไก ARP & ช่องโหว่ระดับโปรโตคอล (Why ARP Breaks)
- **หน้าที่ของ ARP (Address Resolution Protocol):** เป็น *"สมุดโทรศัพท์ประจำวง LAN"* ใช้แปลง **IP Address (Layer 3)** ให้เป็น **MAC Address (Layer 2)**
  - **ทำไมต้องแปลงในเมื่อมี IP อยู่แล้ว?** เพราะ **Switch (Layer 2) อ่าน IP ไม่เป็น** — Switch ส่งต่อ Frame ด้วย **MAC Address** เท่านั้น ดังนั้นก่อนส่งข้อมูลในวง LAN (หรือส่งออกไปหา Default Gateway) เครื่องส่งต้องรู้ MAC Address ของปลายทางก่อนเสมอ
- **วงจรการทำงานปกติ vs ช่องโหว่:**
  1. **เช็กสมุดจด (`ARP Cache` / `arp -a`):** ดูว่าเคยจำคู่ `IP ↔ MAC` นี้ไว้หรือยัง (ถ้ามีใช้เลย)
  2. **ตะโกนถามทั้งวง (`ARP Request` — Broadcast `FF:FF:FF:FF:FF:FF`):** *"ใครถือ IP `192.168.1.1` ขอ MAC หน่อย"*
  3. **เจ้าของตอบกลับ (`ARP Reply` — Unicast):** *"ฉันเอง MAC คือ `AA:BB:CC:...`"* $\rightarrow$ เครื่องผู้ถามจดลง ARP Cache
- **ช่องโหว่ Stateless Trust & Gratuitous ARP:**
  - ARP **ไม่มีระบบยืนยันตัวตน (No Authentication)** และ **ไม่เช็กประวัติการถาม (Stateless)**
  - เครื่องเหยื่อและ Router **ยอมรับ `ARP Reply` (หรือ Gratuitous ARP) แม้ไม่เคยส่ง `ARP Request` ถามออกไปก่อน** และยอมให้ **เขียนทับ (Overwrite)** ข้อมูลเดิมใน ARP Cache ได้ทันที
- **เจาะไส้ใน ARP Packet Header (สิ่งที่เห็นใน Wireshark):**
  - `Hardware type: Ethernet (1)` / `Hardware size: 6` $\rightarrow$ ใช้บน Ethernet โดย MAC ยาว **6 bytes (48 bits)**
  - `Protocol type: IPv4 (0x0800)` / `Protocol size: 4` $\rightarrow$ แปลง IPv4 โดย IP ยาว **4 bytes (32 bits)**
  - **`Opcode`:** **`1` = Request** (*"Who has `<IP>`? Tell `<My_IP>`"*) · **`2` = Reply** (*"`<IP>` is at `<MAC>`"*)
  - **`Sender MAC` + `Sender IP`:** ตัวตนผู้ตอบ — **🔥 จุดโจมตีหลัก:** `arpspoof` จะ **ปลอมช่อง `Sender MAC` ให้เป็น MAC ของ Kali** แล้วใส่ `Sender IP` เป็น Gateway (หรือเหยื่อ) เพื่อเขียนทับ ARP Cache
  - **`Target MAC` + `Target IP`:** ตัวตนผู้รับคำตอบ (`ARP Request` ช่อง `Target MAC` จะเป็น `00:00:00:00:00:00` เพราะยังไม่รู้, ส่วน `ARP Reply` จะระบุ MAC ผู้ถามครบ)

## 🔀 กลไก Full-Duplex MITM & IP Forwarding

```text
[ปกติ]      Victim (10.0.0.5) <========================> Gateway (10.0.0.1)

[MITM]      Victim (10.0.0.5) <===> Kali (Attacker) <===> Gateway (10.0.0.1)
             (จำว่า Gateway = MAC Kali)     (ip_forward=1)   (จำว่า Victim = MAC Kali)
```

- **ทำไมต้องยิง `arpspoof` 2 ฝั่งพร้อมกัน (Full-Duplex)?**
  - **ฝั่งที่ 1 (`-t <Target> <Gateway>`):** หลอกเหยื่อว่า *"MAC ของ Gateway คือ MAC ของ Kali"* (ดัก Traffic ขาออกจากเหยื่อ)
  - **ฝั่งที่ 2 (`-t <Gateway> <Target>`):** หลอก Gateway ว่า *"MAC ของเหยื่อ คือ MAC ของ Kali"* (ดัก Traffic ขากลับเข้าหาเหยื่อ)
  - หากยิงแค่ฝั่งเดียว จะเกิด **Half-Duplex (Asymmetric)** เห็น Traffic แค่ขาเดียวหรือไม่ครบสมบูรณ์
- **ทำไมต้องเปิด `net.ipv4.ip_forward = 1` ก่อนยิง?**
  - โดยค่าเริ่มต้น Linux Kernel จะ **Drop (ทิ้ง)** แพ็กเก็ตที่ไม่ได้จ่าหน้าถึง IP ของเครื่องตัวเอง
  - หากลืมเปิด `ip_forward = 1` เครื่อง Kali จะรับแพ็กเก็ตของเหยื่อมาแล้วทิ้งทั้งหมด $\rightarrow$ **เน็ตเหยื่อตัดทันที (กลายเป็น DoS)** ไม่ใช่ MITM

## 💻 Live Attack, Capture & Defense Lab

```bash
# 1. เปิด IP Forwarding บน Kali เพื่อให้เครื่องเราทำหน้าที่เป็น Router ส่งต่อแพ็กเก็ตเหยื่อ
sudo sysctl -w net.ipv4.ip_forward=1

# 2. ปลอมตัวเป็น Gateway บอกเหยื่อ (Target) ว่า "เราคือ Gateway" (Terminal 1)
sudo arpspoof -i eth0 -t <TARGET_IP> <GATEWAY_IP>

# 3. ปลอมตัวเป็นเหยื่อ บอก Gateway ว่า "เราคือเหยื่อ" (Terminal 2 - Full Duplex MITM)
sudo arpspoof -i eth0 -t <GATEWAY_IP> <TARGET_IP>

# 4. ตรวจสอบและล้าง ARP Cache บนเครื่องเหยื่อ (ดู MAC จริง vs MAC ปลอม / บังคับถาม ARP ใหม่)
arp -a
arp -d *                      # Windows: ล้าง ARP Cache ทั้งหมด (Linux: sudo ip neigh flush all)

# 5. ดักจับแพ็กเก็ตบน Terminal ด้วย Tshark คัดกรองรหัสผ่าน HTTP POST (Cleartext)
tshark -i eth0 -Y "http.request.method == POST" -T fields -e http.file_data

# 6. ทางเลือกแบบ All-in-One ด้วย Ettercap (CLI — สแกน + ยิง 2 ฝั่ง + ดักรหัสในตัวเดียว)
sudo ettercap -T -q -i eth0 -M arp:remote /<TARGET_IP>// /<GATEWAY_IP>//
```

- **ขั้นตอน Baseline & Ettercap GUI (`sudo ettercap -G`):**
  1. **เช็ก Baseline ก่อนยิง:** `ping` จาก Kali ไปหาเหยื่อ/Gateway เพื่อกระตุ้น ARP แล้วตรวจ **`show mac address-table` (CAM Table)** บน Switch เพื่อยืนยันตำแหน่งพอร์ตและ MAC จริงของแต่ละเครื่อง
  2. **เลือก Interface (`Primary interface: eth0`):** เปิด **Sniffing at startup** แล้วกด `✓` เพื่อกำหนดการ์ดแลนที่ใช้ดักฟังและส่งแพ็กเก็ต
  3. **`Scan for hosts` (`Hosts → Scan for hosts`):** Ettercap ยิง `ARP Request` กวาดทั้ง Subnet เพื่อเก็บรายชื่อ `IP ↔ MAC` ทั้งหมดมาแสดงใน **`Hosts list`**
  4. **ตั้งเป้า & ยิง (`ARP poisoning`):** ใส่ IP เหยื่อใน **`Add to Target 1`** + IP Gateway ใน **`Add to Target 2`** $\rightarrow$ เมนู MITM เลือก **`ARP poisoning...`** $\rightarrow$ ติ๊ก **`Sniff remote connections`** ✅ *(เพื่อดัก Traffic ที่วิ่งออกนอกวงผ่าน Gateway · **ห้ามติ๊ก** `Only poison one-way` เพื่อให้เป็น Full-Duplex)* $\rightarrow$ กด `OK` และ **`Start → Start sniffing`** (`▶`)
  5. **ตรวจสอบผล & คืนค่าเมื่อจบ (`Verify & Cleanup`):** ตรวจบน Router/Switch ด้วย **`show arp`** (หรือ `arp -a` บนเหยื่อ) จะเห็น **2 IP ใช้ MAC เดียวกัน** (MAC ของ Kali) และดูรหัสผ่านที่ดักได้ในหน้าต่างล่างของ Ettercap (`Passwords` / `Connections`) — **ตอนเลิกต้องกด `MITM → Stop MITM attack(s)`** *(ห้ามปิดโปรแกรมดื้อๆ)* เพื่อให้ Ettercap ส่งแพ็กเก็ต Re-ARP คืน MAC จริงให้เหยื่อกับ Gateway ไม่ให้เน็ตค้าง
- **สิ่งที่เกิดขึ้นใน Wireshark หลังรัน `arp -d`:**
  1. *ตอนกด `arp -d` ทันที:* ยังไม่มีแพ็กเก็ตวิ่งบนสาย (แค่ลบสมุดจดใน RAM ของเครื่อง)
  2. *ทันทีที่ส่ง Traffic (`ping` / เปิดเว็บ):* จะเห็น **`ARP Request` (Broadcast `ff:ff:ff:ff:ff:ff`)** ถามว่า `Who has <IP>? Tell <My_IP>` ตามด้วย **`ARP Reply` (Unicast)** ตอบ MAC ใหม่กลับมา (ใช้บังคับล้าง MAC ปลอมหลังจบแล็บ หรือจับจังหวะทำ ARP ใหม่ตั้งแต่ศูนย์ใน Wireshark)

### Wireshark Display Filters & การแกะรหัสผ่าน (`Follow TCP Stream`)

- **Npcap (Windows) vs `libpcap` (Linux):** **Npcap** คือไดรเวอร์ดักจับและส่ง Raw Packet ระดับ Kernel บน Windows (แทนที่ WinPcap) เพื่อให้ Wireshark ดัก Frame และให้ Nmap ยิง Raw Packet (`-sS`) ได้ *(ควรติ๊ก **`Support loopback traffic`** เพื่อจับ `127.0.0.1 / localhost` ด้วย — ส่วนบน Kali/Linux มี **`libpcap`** ในตัวอยู่แล้ว)*
- **Promiscuous Mode:** โหมดของการ์ดแลน (เปิดไว้เป็นค่าเริ่มต้นใน Capture Options) ที่สั่งให้การ์ดรับ **ทุก Ethernet Frame ที่วิ่งมาถึงพอร์ต** แทนที่จะรับเฉพาะ Frame ที่จ่าหน้าถึง MAC ของตัวเอง *(จำเป็นสำหรับงาน Sniffing / MITM)*
- **`Ctrl+F` (Find Packet → String / Packet bytes):** ค้นหาคำสำคัญอย่าง `pass`, `user`, `login`, `pwd` ข้ามแพ็กเก็ตทั้งหมดได้ทันทีเมื่อไฟล์ PCAP มีขนาดใหญ่
- `arp.duplicate-address-detected` — จับสัญญาณเมื่อมี 2 MAC อ้างว่าเป็น IP เดียวกัน
- `arp.opcode == 2` — ดูเฉพาะ `ARP Reply` ที่ถูกยิงรัวๆ เข้ามาเขียนทับ Cache
- **`FTP` (`ftp` / `tcp.port == 21`):** ส่งคำสั่งล็อกอิน **`USER <name>`** และ **`PASS <password>`** เป็น Plaintext ตรงๆ ใน Channel ควบคุม (Port 21) — กรอง `ftp.request.command == "USER" || ftp.request.command == "PASS"` ก็เห็นรหัสผ่านทันที *(ควรเปลี่ยนเป็น **SFTP / FTPS**)*
- **`Telnet` (`tcp.port == 23`) + `Follow → TCP Stream` (Cleartext Password & Config Capture):**
  - *การดักจับในโลกจริง vs Lab:* ใน Lab จำลองสามารถคลิกดักจับบนสายระหว่าง Switch ↔ Router ได้เลย แต่ในเครือข่ายจริงต้องใช้ **SPAN / Port Mirroring** บน Switch, ต่อ Hub, หรือเสียบ **Network TAP** *(นอกจากนี้แค่ดักฟังบนสายก็มักเห็นโปรโตคอลอย่าง STP, DTP, **CDP** ที่เปิดเผยชื่ออุปกรณ์และเวอร์ชัน OS ออกมาทันที)*
  - *กลไก Character-by-Character + Echo:* **Telnet (`Port 23`)** ส่งข้อมูลแบบ **Cleartext ทีละ 1 ตัวอักษร/แพ็กเก็ต** และฝั่ง Server/Router จะ **Echo ตัวอักษรกลับมา** เพื่อให้หน้าจอ Client แสดงผล *(นี่คือสาเหตุที่เวลาลิงก์ช้า พิมพ์ 1 ตัวแล้วกว่าจะขึ้นหน้าจอจะหน่วง — และในหน้าต่าง `Follow → TCP Stream` จึงเห็น 2 สีสลับกัน: สีหนึ่งคือฝั่ง Client พิมพ์, อีกสีคือฝั่ง Router ตอบ/Echo กลับ)*
  - *ท่าแกะทั้ง Session:* กรอง `telnet` (หรือ `tcp.port == 23`) แล้ว **คลิกขวาที่แพ็กเก็ตแรก $\rightarrow$ `Follow` $\rightarrow$ `TCP Stream`** เพื่อรวมทั้ง Session มาอ่านหน้าเดียว จะเห็นตั้งแต่ **Telnet Password**, คำสั่ง **`enable` + Enable Password**, ไปจนถึงผลลัพธ์ **`show run` (Running Configuration ตัวเต็ม)** ของ Router แบบ Plaintext ทั้งหมด *(ต่างจาก **SSH Port 22** ที่เข้ารหัสทั้ง Session)*
- **`HTTP` (`http.request.method == POST`) + `Follow → HTTP Stream`:** โปรโตคอล **HTTP (`Port 80`)** ส่งข้อมูลแบบ Cleartext เป็นก้อน Request/Response — เมื่อเหยื่อกด Login ฟิลเตอร์ **`http.request.method == POST`** แล้วกาง **`HTML Form URL Encoded`** (หรือ `Follow → HTTP Stream`) จะเห็น `username` และ `password` ทันที รวมทั้งดัก **`Cookie`** จาก `HTTP GET` ไปทำ **Session Hijacking** ได้
  - *จุดดักเพิ่มใน HTTP:* **`http.authbasic`** (ดึง `Authorization: Basic <Base64>` ไป Decode เป็น `user:pass` ได้ตรงๆ), **`File → Export Objects → HTTP...`** (เซฟรูป/PDF/ไฟล์ที่เหยื่อโหลดผ่าน HTTP ออกมาทั้งไฟล์) หรือคลิกส่วนไฟล์ใน Packet Details (เช่น `Portable Network Graphics`) $\rightarrow$ **`Export Packet Bytes...`** แล้วตั้งนามสกุลไฟล์ให้ตรง (`.png`) เพื่อเปิดดูรูปต้นฉบับได้ทันที, และ **`http.response.code` / `User-Agent`** (เช็ก Status 200/401/403 และระบุ OS/Browser/Scanner ที่วิ่งผ่าน) *(ต่างจาก **HTTPS Port 443** ที่เข้ารหัสด้วย TLS เห็นแค่ `TLS Application Data` กับชื่อโดเมนใน `DNS`/`SNI`)*
- **`TFTP` (`udp.port == 69`) + `File → Export Objects → TFTP...`:** โปรโตคอลรับ-ส่งไฟล์แบบเบา (**ไม่มี Authentication + Cleartext 100%**) ที่นิยมใช้ Backup ไฟล์ Config (`running-config`) ของ Router/Switch — เมื่อโดน MITM สามารถกรอง `tftp` แล้วกด **`File → Export Objects → TFTP...`** เพื่อดึงไฟล์ Config ตัวเต็ม (ที่มี Password Hash, SNMP String และผังเครือข่าย) ออกมาได้ทันที *(ควรเปลี่ยนไปใช้ **SCP / SFTP** แทน)*
- **Blue Team Defense (วิธีป้องกันระดับ Layer 2 บน Switch):**
  - **DHCP Snooping + Dynamic ARP Inspection (DAI):** Switch จะสร้างตาราง Trusted Binding (`IP ↔ MAC ↔ Switch Port`) จาก DHCP แล้วให้ **DAI ตรวจสอบทุก `ARP Reply`** หากพอร์ตไหนส่ง ARP Reply อ้าง IP/MAC ที่ไม่ตรงกับตาราง $\rightarrow$ **Switch Drop ทันที**

---

## 🧠 Feynman Takeaway & Reflection

> [!TIP]
> **💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)**
> - **ARP Spoofing คือการ "ปลอมป้ายบอกทาง" ในชั้น Layer 2:** ไม่ได้แฮ็กตัว Router หรือเครื่องเหยื่อโดยตรง แต่หลอก **สมุดจด (`ARP Cache`)** ของทั้งสองฝั่งให้วิ่งมาชนที่เครื่องเราตรงกลางก่อนส่งต่อ
> - **`ip_forward = 1` คือสะพานเชื่อม MITM:** ไม่มีสะพานนี้ = แพ็กเก็ตตกเหว (เน็ตเหยื่อหลุดทันที), มีสะพานนี้ = เหยื่อใช้งานได้ปกติโดยไม่รู้ตัวว่าข้อมูลทั้งหมดไหลผ่านการ์ดแลนของเรา

> [!WARNING]
> **⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)**
> 1. **ลืมปิด `ip_forward` หลังจบแล็บ หรือลืมเปิดก่อนยิง:** ถ้าลืมเปิดก่อนยิง เหยื่อจะรู้ตัวทันทีเพราะเน็ตหลุด (DoS) — และตอนเลิกโจมตีควรปิด `arpspoof` ให้เรียบร้อย (ปกติ `arpspoof` จะส่งแพ็กเก็ตคืนค่า MAC จริงให้อัตโนมัติตอนกด `Ctrl+C`)
> 2. **ARP Poisoning ต้องส่งย้ำเป็นระยะ:** เพราะ ARP Cache มี **Timeout** (และเหยื่ออาจได้รับ ARP Reply จริงจาก Gateway มาเขียนทับคืน) เครื่องมืออย่าง `arpspoof` จึงต้องส่ง `ARP Reply` ปลอมซ้ำทุกๆ ไม่กี่วินาที
> 3. **HTTP vs HTTPS ในยุคปัจจุบัน:** แม้ทำ MITM สำเร็จแล้ว ถ้าเหยื่อเข้าเว็บ **HTTPS (TLS)** จะไม่สามารถอ่านรหัสผ่านแบบ Plaintext ได้ตรงๆ (เห็นเป็น Traffic เข้ารหัส — ยกเว้นทำ SSL Stripping หรือหลอกใช้ Cert ปลอม) แต่ยังเห็น **DNS Queries / SNI** ว่าเหยื่อเข้าเว็บไหนบ้างครับ

---

[← Previous](03-tcp-3way-handshake.md) | [📚 Topic Hub](../networking-packet-mechanics.md) | [Next →](05-port-scanning-wire-signatures.md)
