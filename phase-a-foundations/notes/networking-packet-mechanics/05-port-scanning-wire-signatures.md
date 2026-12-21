[← Previous](04-arp-protocol-mitm-analysis.md) | [📚 Topic Hub](../networking-packet-mechanics.md)

# Module 05: Port Scanning Wire Signatures

> **Topic:** [Networking & Packet Mechanics (TCP/IP & Wire Analysis)](../networking-packet-mechanics.md) · **Phase:** [Phase A — Core Foundations](../../) · **Status:** ✅ Complete

> [!NOTE]
> **Core Concept:** แกะรอยลายเซ็นบนสายของ Nmap: ความแตกต่างระหว่าง Stealth SYN Scan (`-sS` — Tool สร้าง Packet เอง) กับ Full Connect Scan (`-sT` — OS Kernel สร้าง), การตรวจจับด้วย Header Signature และ `tcp.completeness` Bitmask, รวมถึงเทคนิคจับแพ็กเก็ตระดับ Production ด้วย `dumpcap` Ring Buffer

---

## 📝 Scan Comparison Matrix

| Scan Type | Nmap Flag | ผู้สร้าง Packet | Wire Interaction | ลายเซ็นบนสาย & Log Visibility |
| :--- | :---: | :---: | :--- | :--- |
| **SYN Stealth Scan** | `-sS` | **Nmap เอง** *(ต้องใช้ `sudo`)* | **เปิด:** `SYN` $\rightarrow$ `SYN-ACK` $\rightarrow$ `RST` *(Half-Open)*<br>**ปิด:** `SYN` $\rightarrow$ `RST-ACK` | เร็วกว่า · Window `1024` · Header `24 bytes` · Option แค่ `MSS` · **`tcp.completeness == 35`** *(ไม่ค่อยทิ้ง App Log แต่ IDS/Wireshark จับง่ายมาก!)* |
| **TCP Connect Scan** | `-sT` | **OS Kernel** (`connect()` · *ไม่ต้องใช้ `sudo`*) | **เปิด:** `SYN` $\rightarrow$ `SYN-ACK` $\rightarrow$ `ACK` $\rightarrow$ `RST` *(~18 µs, ไม่มี Data)* | Window `65535` + Options ครบ (`SACK`, `TS`, `WS`) · จับด้วย **`tcp.completeness == 39`** · ทิ้ง Log บน App ชัดเจน |
| **UDP Scan** | `-sU` | **Nmap / OS** | ส่ง UDP Packet ว่าง $\rightarrow$ ถ้า Port ปิด จะได้ `ICMP Port Unreachable` | ทำงานช้า ต้องรอ Timeout |
| **TCP FIN Scan** | `-sF` | **Nmap เอง** *(ต้องใช้ `sudo`)* | ส่งเฉพาะ Flag `FIN` (`0x001`) $\rightarrow$ ปิด: `RST-ACK` · เปิด/กั้น: เงียบ (`open\|filtered`) | ใช้แยกพอร์ตเปิดบน Linux/Unix ได้ แต่ Windows มักตอบ `RST` ทุกพอร์ต |

## 🔍 เจาะลึก Nmap Switches & Wire Signatures (Lab & Forensics)

### พื้นฐาน Nmap ที่ต้องรู้

- **`nmap` (*Network Mapper*):** เครื่องมือ **Open-Source (ฟรี)** มาตรฐานสำหรับค้นหาเครื่องในเครือข่าย (Host Discovery), สแกนพอร์ต, ตรวจจับ Service/Version และ OS Enumeration *(TCP มีทั้งหมด **65,535** พอร์ต)*
- **รัน `nmap` เฉยๆ (ไม่ใส่ Target/Option):** จะแสดงหน้าคู่มือคำสั่ง (`Help Menu` เช่นเดียวกับ `nmap -h`) แยกหมวดหมู่ให้ดูครบทั้ง Host Discovery, Scan Techniques, Port Specification, OS/Service Detection
- **การจำ Flag:** `-s` (ตัวเล็ก) = Scan technique ตามด้วยตัวใหญ่: `-sS` (SYN/Stealth), `-sT` (TCP Connect), `-sU` (UDP), `-sF` (FIN)
- **ขอบเขตพอร์ต & Host Discovery:** ค่าเริ่มต้นสแกน **Top 1,000 common ports** · `-F` (*Fast scan*) = **Top 100 ports** · `-p 22,80,443` / `-p 1-1000` / `-p-` (ครบทั้ง 65,535 พอร์ต) = ระบุพอร์ตเอง *(ห้ามใช้ `-p` คู่กับ `-F` เพราะขัดแย้งกัน)* · **`-Pn`** = ข้ามขั้นตอน Ping/Host Discovery (ใช้เมื่อเป้าหมายบล็อก Ping)
- **สิทธิ์การใช้งาน:** `-sS` ต้องรันด้วย **`sudo`** (Linux/macOS) หรือ **Run as Administrator** (Windows) เพราะต้องสร้าง Raw Packet เองโดยไม่ผ่าน OS Stack *(ถ้าลืมสิทธิ์ Nmap จะถอยไปใช้ `-sT` แทนอัตโนมัติ)*
- **ตัวอย่างคำสั่งแต่ละแบบ:**

```bash
# --- Scan Techniques ---
sudo nmap -sS 192.168.1.10                # TCP SYN / Stealth Scan
nmap -sT 192.168.1.10                     # TCP Connect Scan (ไม่ต้องใช้ sudo)
sudo nmap -sU 192.168.1.10                # UDP Scan
sudo nmap -sF 192.168.1.10                # TCP FIN Scan (คนละตัวกับ -F Fast Mode)

# --- Host Discovery & Port Scope ---
nmap -sn 192.168.1.0/24                   # Ping Sweep (หาเครื่องที่ออนไลน์ ไม่สแกนพอร์ต)
sudo nmap -sS -Pn 192.168.1.10 -F         # ข้าม Ping + สแกน Top 100 ports
sudo nmap -sS -p 22,80,443 192.168.1.10   # ระบุพอร์ตเอง (ห้ามใส่ -F คู่กับ -p)
sudo nmap -sS -p- 192.168.1.10            # สแกนครบทั้ง 65,535 พอร์ต

# --- Service / OS Enumeration & Output ---
sudo nmap -sS -sV -sC 192.168.1.10        # ตรวจ Service Version + Default NSE Scripts
sudo nmap -sS -O 192.168.1.10             # ตรวจ OS Fingerprinting (ต้องใช้ sudo)
sudo nmap -A -T4 192.168.1.10             # Aggressive (-sV -sC -O + Traceroute) ความเร็ว T4
sudo nmap -sS -T1 192.168.1.10            # Sneaky (ย่องช้า ~15 วิ/พอร์ต หลบ Rate-based IDS)
sudo nmap -sS -p- -T4 -oA scan_out 192.168.1.10  # เซฟผลครบทุกฟอร์แมต (.nmap/.xml/.gnmap)
```

- **Timing Templates (`-T0` ถึง `-T5`):** ปรับความเร็วแลกกับการหลบ IDS — **`-T0` Paranoid** (~5 นาที/Packet) · **`-T1` Sneaky** (~15 วิ/Packet หลบ Rate-based IDS) · **`-T2` Polite** (~0.4 วิ/Packet) · **`-T3` Normal** (ค่าเริ่มต้น) · **`-T4` Aggressive** (แนะนำสำหรับ Lab/CTF) · **`-T5` Insane** (เร็วสุดแต่เสี่ยง Packet ตกหล่น)

**เจาะลึก `sudo nmap -sS <IP> -F` (สิ่งที่เกิดขึ้น & หน้าตาใน Wireshark):**

1. **Host Discovery:** ถ้าไม่ใส่ `-Pn` Nmap จะเช็กก่อนว่าเครื่องปลายทางออนไลน์ไหม (ใน LAN ยิง `ARP Request`, ข้ามวงยิง ICMP/TCP 80, 443)
2. **ยิง SYN เฉพาะ Top 100 Ports (`-F`):** เร็วกว่าค่าเริ่มต้น (~10 เท่า) โดยส่ง `SYN` ที่มี **`Win=1024, HdrLen=24, MSS only`** (`tcp.flags == 0x002`)
3. **สิ่งที่เห็นใน Wireshark:**
   - **พอร์ตเปิด (`open`):** เราส่ง `SYN` $\rightarrow$ เป้าตอบ `SYN-ACK` $\rightarrow$ เราสวน `RST` ทันที (`tcp.completeness == 35` = `SYN(1) + SYN-ACK(2) + RST(32)`)
   - **พอร์ตปิด (`closed`):** เราส่ง `SYN` $\rightarrow$ เป้าตอบ `RST-ACK` (`tcp.completeness == 33` = `SYN(1) + RST(32)`) — จะเห็นแถบสีแดง/ดำของ `RST` เต็มหน้าจอ
   - **ติด Firewall (`filtered`):** ไม่มีการตอบกลับ (Timeout)

### 1. ทำไม Stealth Scan (`-sS`) ถึงไม่ได้ "ล่องหน" อย่างที่ชื่อบอก

- สมัยก่อนเรียก Half-Open / Stealth เพราะส่ง `SYN` $\rightarrow$ รับ `SYN-ACK` $\rightarrow$ สวน `RST` ทันทีโดยไม่ส่ง `ACK` จบ Handshake (หวังให้ App ปลายทางไม่บันทึก Log)
- **ความจริงบนสาย (Blue Team จับได้ทันที):** เพราะ Nmap เป็นคนปั้น Packet เอง จึงมีค่า Header แปลกผิดธรรมชาติ 3 จุด:
  1. **`Window Size = 1024`:** ประกาศ Buffer แค่ `1,024 bytes` (เล็กมากผิดปกติ เทียบกับ OS ปกติที่เปิด `65,535`)
  2. **`TCP Options` มีแค่อย่างเดียวคือ `MSS`:** ไม่มี `Timestamps`, `Window Scale`, หรือ `SACK` เหมือน Traffic จริงของ OS
  3. **`TCP Header Length = 24 bytes`:** TCP Header เปล่า = 20 bytes + MSS Option 4 bytes = `24 bytes` *(Traffic ปกติมักยาว ~40 bytes)*
- **Wireshark Filter ล่า `-sS`:**

```text
tcp.window_size_value == 1024 and tcp.hdr_len == 24 and tcp.flags == 0x002
```

- **ทริคสำคัญ:** ใช้ `tcp.flags == 0x002` (Hex `0x02` = บิต `SYN` ตัวเดียว) แทน `tcp.flags.syn == 1` เพื่อไม่ให้ติด `SYN-ACK` เข้ามาด้วย *(แต่พึงระวังว่าผู้โจมตีที่ปรับแต่ง Flag/Options เองสามารถเปลี่ยนขนาด Header เพื่อหลบ Filter ตายตัวนี้ได้)*
  - **ทริคสร้าง Filter เร็วใน Wireshark (ไม่ต้องจำชื่อ Field เอง):** หา Packet ตัวอย่างที่น่าสงสัย 1 ตัว $\rightarrow$ **คลิกขวาที่ Field** (เช่น `Window: 1024`) $\rightarrow$ **`Prepare as Filter` $\rightarrow$ `Selected`** (หรือ **Drag & Drop** ลาก Field จาก Packet Details ขึ้นไปวางบนแถบ Display Filter ด้านบนโดยตรง — ดูชื่อ Field จริงได้ที่มุมซ้ายล่าง)

### 2. Full Connect Scan (`-sT`) กับ `TCP Conversation Completeness` (`tcp.completeness`)

- `-sT` เรียก `connect()` ให้ **OS Kernel** สร้าง Handshake เอง $\rightarrow$ Header จึงดูสมจริง 100% (Window `65,535`, Options ครบ `SACK`, `Timestamps`, `Window Scale ×64`)
- **วิธีจับ `-sT` และ `-sS` ในกองแพ็กเก็ต:** ใช้ฟีเจอร์ **`tcp.completeness`** ของ Wireshark ที่ให้ค่า **Bitmask (เลขฐานสอง)** ตามขั้นตอนที่เกิดขึ้นใน Session *(ไม่ใช่หมายเลขพอร์ตอย่าง `tcp.port` — ใช้ได้กับทุกพอร์ต)*:
  - `SYN` = **`1`** · `SYN-ACK` = **`2`** · `ACK` = **`4`** · `Data` = **`8`** · `FIN` = **`16`** · `RST` = **`32`**
- **สูตรจับ Port Scan (เทียบกับ Traffic ปกติ):**
  - **`tcp.completeness == 31`** (`1 + 2 + 4 + 8 + 16 = 31`): **Traffic ใช้งานปกติ** — Handshake ครบ (`1+2+4`) + มี **`Data` (`8`)** วิ่งจริง + ปิดสายสุภาพด้วย **`FIN` (`16`)**
  - **`tcp.completeness == 39`** (`1 + 2 + 4 + 32 = 39`): เกิด 3-Way Handshake ครบ (`1+2+4=7`) แล้วส่ง **`RST` (`32`) ทันทีโดยไม่มี Data (`8`)** $\rightarrow$ เห็นซ้ำหลายพอร์ต = **`-sT` Port Scan (พอร์ตเปิด)** ชัดเจน!
  - **`tcp.completeness == 35`** (`1 + 2 + 32 = 35`): ส่ง `SYN` (`1`) $\rightarrow$ ได้ `SYN-ACK` (`2`) $\rightarrow$ สวน **`RST` (`32`) โดยไม่ส่ง `ACK`** $\rightarrow$ **`-sS` Port Scan (พอร์ตเปิด)**
  - **`tcp.completeness == 33`** (`1 + 32 = 33`): ส่ง `SYN` (`1`) แล้วโดน **`RST` (`32`)** สวนกลับทันที (**พอร์ตปิด**)

### 3. การดักจับและวิเคราะห์ไฟล์ขนาดใหญ่ระดับ Production (Capture Smarter)

- **ขีดจำกัดของ Laptop (Zero Missing Data / "Dirty Data"):** Wireshark บนแล็ปท็อปทั่วไปมักดักแพ็กเก็ตโดยไม่ตกหล่นได้ไม่เกิน **~100 Mbps** (ถ้าเกินจะเกิด *Previous packet not captured* หรืออาการหลอกตาอย่าง *False Retransmission* — เรียกว่า "Dirty Data" ทำให้ Trace ทั้งไฟล์เชื่อถือไม่ได้ ระดับ 10G+ จึงต้องใช้ Hardware TAP/Appliance)
- **ชุดเครื่องมือ CLI จัดการไฟล์ `.pcap` ขนาดใหญ่ (แถมมากับ Wireshark + ฝั่ง Server):**
  1. **`tshark`** — Wireshark เวอร์ชัน Command Line ใช้กรอง/วิเคราะห์/ดึงฟิลด์จากไฟล์ใหญ่ๆ บน Terminal โดยไม่ต้องโหลด GUI
  2. **`editcap`** — ใช้ **ตัดแบ่ง (Split)** ไฟล์ `.pcap` ก้อนมหึมาให้เป็นไฟล์เล็กๆ (ตามขนาด, จำนวนแพ็กเก็ต, หรือตัดเฉพาะช่วงเวลาที่เกิดเหตุ)
  3. **`mergecap`** — ใช้ **รวม (Merge)** ไฟล์ `.pcap` ย่อยๆ หลายไฟล์กลับเข้าเป็นไฟล์เดียว
  4. **`dumpcap`** — Engine ตัวจริงเบื้องหลัง Wireshark ที่เบาและเร็วสุด ใช้ดักจับ Traffic ตั้งแต่ต้นทางแบบ **Ring Buffer (`-b filesize:... -b files:...`)** เพื่อไม่ให้ได้ไฟล์ก้อนยักษ์ 1 TB ตั้งแต่แรก
  5. **`tcpdump`** — เครื่องมือ CLI มาตรฐานฝั่ง Linux/Server สำหรับดักจับแพ็กเก็ตเมื่ออยู่บนเครื่องที่ไม่ได้ลงชุด Wireshark
  - *หลักการเลือกใช้:* ถ้าได้ไฟล์ก้อนยักษ์มาแล้วให้ใช้ **`editcap` / `tshark`** หั่นและกรอง — แต่ถ้าเป็นคนดักเองตั้งแต่แรกให้ใช้ **`dumpcap` (หรือ `tcpdump`) + Ring Buffer**
- **ใช้ `dumpcap` + Ring Buffer แทนเปิด GUI ค้างยาว:**

```bash
# ดูรายชื่อ Network Interfaces
dumpcap -D

# ดักจับแบบ Ring Buffer: ไฟล์ละ ~100 MB จำนวน 10 ไฟล์ (วนเขียนทับไฟล์แรกเมื่อครบ)
dumpcap -i 1 -b filesize:102400 -b files:10 -w capture.pcapng
```

- **ความหมาย Flag:** `-i 1` (Interface ลำดับ 1) · `-b filesize:102400` (ตัดไฟล์ใหม่ทุก ~100 MB = 102,400 KB) · `-b files:10` (เก็บวน 10 ไฟล์ พอครบจะลบไฟล์เก่าสุดกันดิสก์เต็ม) · `-w capture.pcapng` (ชื่อตั้งต้น โดยโปรแกรมจะเติมลำดับ + วันเวลาต่อท้ายให้อัตโนมัติ)
  - **`.pcapng` vs `.pcap`:** `.pcapng` (*Next Generation*) เก็บ Metadata ได้ครบกว่า (ชื่อ Interface/Comment/ความละเอียดเวลา) ส่วน `.pcap` เป็นฟอร์แมตดั้งเดิมที่เข้ากับเครื่องมือเก่าได้กว้างกว่า *(หมายเหตุ: `dumpcap` เขียนไส้ในเป็น `.pcapng` เสมอแม้ตั้งชื่อลงท้าย `.pcap` — Wireshark เปิดได้จาก Magic Bytes แต่ถ้าต้องใช้กับเครื่องมือเก่าที่รับเฉพาะ Legacy `.pcap` แท้ๆ ต้องใส่ `-P -w capture.pcap`)*
- **ทริคปักหมุดเวลาหน้างาน ("It Happened" Bookmark):** ใช้แก้ปัญหาสุ่มที่เกิดนานๆ ทีหรือเวลาเครื่องไม่ตรงกัน (Time Sync คลาดเคลื่อน) โดยสร้าง Shortcut บน Desktop เครื่องผู้ใช้ตั้งชื่อว่า `It Happened` ชี้ไปที่โดเมนส่วนตัวที่ไม่น่ามีใครเข้าปกติ เมื่อเกิดปัญหาให้ผู้ใช้ดับเบิลคลิก $\rightarrow$ เปิดไฟล์ใน Wireshark แล้วกรอง **`frame contains "<domain>"`** พร้อมเปิด **`View → Time Display Format → Time of Day`** แล้วไล่ดู Traffic ก่อน–หลังหมุดนั้น 5–10 นาทีได้แม่นยำทันที

### 4. Wireshark Display Filters & Cross-Subnet Forensics (คัดกรอง Traffic & แกะรอยข้าม Router)

- **ความต่างระหว่าง `ip.src` vs `ip.dst` vs `ip.addr` (กับดักขาเดียว):**
  - ถ้ากรองแค่ `ip.src == 10.1.1.1` จะเห็น**เฉพาะขาออก** (เช่น เห็นแค่ `ICMP Echo Request` แต่**ไม่เห็น** `Echo Reply` ที่วิ่งกลับมา!)
  - ถ้าอยากเห็นทั้งไป–กลับ ต้องใช้ `ip.addr == 10.1.1.1` หรือระบุคู่ไป–กลับชัดเจน:

```text
# ดูทั้ง SMTP (Port 25) หรือ ICMP
tcp.port == 25 || icmp

# ดูเฉพาะ Traffic ภายในวง LAN ส่วนตัว (RFC 1918 — ไม่รวม Internet)
ip.src == 10.1.1.0/24 && ip.dst == 10.1.2.0/24

# ดู Request + Reply ระหว่างเครื่อง 2 ฝั่งข้าม Subnet
(ip.src == 10.1.1.1 && ip.dst == 10.1.2.1) || (ip.src == 10.1.2.1 && ip.dst == 10.1.1.1)

# ดู Traffic จาก PC1 ที่ยิงไปหา Default Gateway / DNS Server (เช่น DNS Query)
ip.src == 10.1.1.1 && ip.dst == 10.1.1.254
```

- **แถบสีตรวจ Syntax:** ช่อง Filter ของ Wireshark จะเปลี่ยนเป็น **สีเขียว** เมื่อ Syntax ถูกต้อง และ **สีแดง** เมื่อพิมพ์ผิด (เช่น ใส่ `=` ตัวเดียวแทน `==`)
- **แกะรอย Layer 2 MAC vs Layer 3 IP ข้าม Router (`PC1 10.1.1.1` $\leftrightarrow$ `Router` $\leftrightarrow$ `PC2 10.1.2.1`):**
  - **IP คงที่ แต่ MAC เปลี่ยนทุก Hop:** ตลอดเส้นทาง `Source/Dest IP` จะเป็น `10.1.1.1 ↔ 10.1.2.1` เสมอ แต่ฝั่งต้นทาง (`Switch1 ↔ Router`) **Destination MAC ของ `Echo Request` ไม่ใช่ MAC ของ `PC2` แต่เป็น MAC ของขา Router (`Default Gateway`)** — และตอน `Echo Reply` วิ่งกลับมาจาก Router ก็ใช้ **MAC ของ Router** เป็น Source MAC เช่นกัน *(ยืนยันได้ด้วย `ipconfig /all` บน PC และ `show interface g0/1` บน Router)*
  - **พิสูจน์ด้วย Filter `arp`:** ก่อนที่ `PC1` จะ Ping ข้ามวงไป `PC2` ได้ จะเห็น `PC1` ยิง **`ARP Request: Who has 10.1.1.254? Tell 10.1.1.1`** เพื่อถามหา **MAC ของ Default Gateway** ก่อนเสมอ (ไม่ได้ ARP หา `10.1.2.1` เพราะอยู่คนละ Subnet)
- **แกะ Traffic บริการพื้นฐาน (`dns` / `arp`):** กรอง `dns` เพื่อดู Domain ที่เครื่องลูกกำลัง Query (เช่น `time.windows.com`) และเช็กว่าเครื่องลูกชี้ DNS Server ไปที่ Router หรือภายนอก
- **แหล่งอ้างอิงอย่างเป็นทางการ (Wireshark Wiki):** [DisplayFilters](https://wiki.wireshark.org/DisplayFilters) และ [DisplayFilters#Gotchas](https://wiki.wireshark.org/DisplayFilters#Gotchas) *(รวมตัวอย่าง Filter, ความต่าง Display Filter vs Capture Filter, และกับดัก Syntax)*

---

## 🧠 Feynman Takeaway & Reflection

> [!TIP]
> **💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)**
> - **`-sS` vs `-sT` ไม่ใช่แค่ "ครึ่งทาง vs เต็มทาง" แต่คือ "Tool ปั้นเอง vs OS ปั้นให้":** นี่คือเหตุผลที่ `-sS` ทิ้งลายนิ้วมือ `Win=1024, HdrLen=24, MSS only` ไว้ชัดเจนจนบางครั้ง **ถูกจับได้ง่ายกว่า `-sT`** ด้วยซ้ำ หากไม่มีการปรับแต่ง Packet
> - **`tcp.completeness` คือเรดาร์พฤติกรรม:** แทนที่จะเขียน Filter ยาวเหยียดเพื่อเช็ก `SYN → SYN-ACK → ACK → RST (no data)` แค่ใช้ Bitmask `tcp.completeness == 39` ก็คัดกรอง Full Connect Scan ออกจาก Traffic ปกติได้ในบรรทัดเดียว
> - **Capture Smarter, Not Larger:** อย่าดักไฟล์ก้อนเดียว 1 TB จนวิเคราะห์ไม่ได้ — ใช้ **`dumpcap` Ring Buffer** ตัดแบ่งไฟล์ตามขนาด/เวลา และดึงมาวิเคราะห์เฉพาะช่วงที่เกิดเหตุ

> [!WARNING]
> **⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)**
> 1. **ลืม `sudo` เมื่อรัน `-sS`:** Nmap ต้องสร้าง Raw Packet เอง ถ้าไม่มีสิทธิ์ Root/Admin จะรัน `-sS` ไม่ได้ (หรือ Nmap จะตกไปใช้ `-sT` แทนโดยอัตโนมัติ)
> 2. **`tcp.flags.syn == 1` vs `tcp.flags == 0x002`:** ถ้าใช้ `tcp.flags.syn == 1` จะติดทั้ง `SYN` และ `SYN-ACK` (เพราะ `SYN-ACK` ก็เปิดบิต SYN = 1) — ถ้าอยากดูเฉพาะ `SYN` ล้วน ต้องใช้ `tcp.flags == 0x002`
> 3. **Packet Loss บนแล็ปท็อป:** ถ้า Traffic เกิน ~100 Mbps ให้หลีกเลี่ยงการเปิด Wireshark GUI ดักตรงๆ แล้วเปลี่ยนมาใช้ `dumpcap` CLI + Ring Buffer แทนครับ

---

[← Previous](04-arp-protocol-mitm-analysis.md) | [📚 Topic Hub](../networking-packet-mechanics.md)
