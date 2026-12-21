# 🌐 Networking & Packet Mechanics (TCP/IP & Wire Analysis)

> **Phase:** `Phase A — Core Foundations` | **Tags:** `#networking` `#tcpip` `#wireshark` `#subnetting` `#packet-analysis`  
> **Status:** ✅ Complete | **Focus:** IP Addressing, Packet Header Analysis, 3-Way Handshake, ARP Poisoning & Port Scanning

---

## 📑 Core Modules Overview

- [x] [Module 01: Subnetting Masterclass & Binary Addressing](#module-01-ipv4-addressing--subnetting)
- [x] [Module 02: Switches, Routers & Default Gateway](#module-02-layer-2-vs-layer-3-mechanics)
- [x] [Module 03: Wire Analysis (SYN, ACK, FIN, Window Size)](#module-03-tcp-3-way-handshake-deep-dive)
- [x] [Module 04: ARP Poisoning & Cleartext Traffic Sniffing](#module-04-arp-protocol--mitm-analysis)
- [x] [Module 05: Nmap Scan Signatures on Wireshark (SYN vs Connect)](#module-05-port-scanning-wire-signatures)

---

## Module 01: IPv4 Addressing & Subnetting
- **Status:** ✅ Complete
- **Core Concept:** โครงสร้าง IPv4 (32 bits แบ่งเป็น 4 Octets), Subnet Mask, และเทคนิคคิด Subnetting ในใจด้วย Magic Number

### 📝 Subnetting Cheat Sheet

| CIDR | Subnet Mask | Usable Hosts | Magic Number (Block Size) |
| :---: | :--- | :---: | :---: |
| `/24` | `255.255.255.0` | 254 | 1 |
| `/25` | `255.255.255.128` | 126 | 128 |
| `/26` | `255.255.255.192` | 62 | 64 |
| `/27` | `255.255.255.224` | 30 | 32 |
| `/28` | `255.255.255.240` | 14 | 16 |
| `/29` | `255.255.255.248` | 6 | 8 |
| `/30` | `255.255.255.252` | 2 (Point-to-Point) | 4 |

### 📝 Core Mechanics: What is an IP Address?
- **IP = Internet Protocol (Phone Number Analogy):** ทำหน้าที่เหมือน **"เบอร์โทรศัพท์ของอุปกรณ์"** บนเครือข่าย (เช่น `192.168.42.98` คุยกับ `192.168.42.201`) โดยส่วนหน้า (`192.168.42.`) เปรียบเหมือน **รหัสพื้นที่ / Area Code (Network/Subnet)** และส่วนท้าย (`.98` กับ `.201`) คือ **เลขเบอร์เฉพาะเครื่อง (Host ID)**
- **Hierarchical Addressing:** IPv4 (32 bits / 4 Octets) ไม่ใช่แค่เลขประจำตัวเครื่องแบบแบนๆ แต่รวมทั้ง **"ชื่อซอย/เครือข่าย" (Network ID)** และ **"บ้านเลขที่" (Host ID)** ไว้ในเลขชุดเดียว ทำให้ Router ทั่วโลกส่ง Packet ข้ามเครือข่ายได้โดยไม่ต้องรู้จักทุกเครื่องบนโลก
- **หัวใจอยู่ที่ Subnet เสมอ (IP + Subnet Mask แยกกันไม่ได้):** IP Address ตัวเดียวลอยๆ บอกไม่ได้ว่าอยู่เครือข่ายไหน จนกว่าจะมี **Subnet Mask** เป็นเส้นแบ่งเขต (บิต `1` = Network/Subnet, บิต `0` = Host) — ทุกครั้งที่ส่งข้อมูล เครื่องจะเช็กก่อนว่า *"ปลายทางอยู่ Subnet เดียวกันไหม?"* (ถ้าใช่ $\rightarrow$ ARP ส่งตรงใน LAN, ถ้าไม่ใช่ $\rightarrow$ โยนให้ Default Gateway / Router)
- **รากฐานข้ามสายงาน (Networking · Ethical Hacking · Security · Cloud):** เป็นแกนกลางร่วมกันทั้งการวางโครงข่าย, การกำหนด Scope สแกน/Pivot ใน Ethical Hacking, การวาง Firewall Segmentation, และการออกแบบ VPC/Subnet บน Cloud
- **ตั๋วผ่านทางสู่อินเทอร์เน็ต (Source/Dest & Private vs Public IP):** ถ้าไม่มี IP Address อุปกรณ์จะส่ง/รับข้อมูลบน Internet ไม่ได้ เพราะทุก Packet ต้องระบุทั้ง **Source IP** (ใครส่ง) และ **Destination IP** (ส่งให้ใคร) โดยแบ่งเป็น 2 ชั้น:
  - **Private IP** (เช่น `192.168.x.x`): ใช้คุยกันภายในวง LAN
  - **Public IP** (จาก ISP): ใช้ระบุตัวตนบน Internet จริง โดยมี Router ทำ **NAT** แปลงให้เวลาออกข้างนอก
- **องค์ประกอบหลัก 3 อย่างจากการตั้งค่าเครือข่าย (`ipconfig` / `ip a`):**
  1. **IPv4 Address** (เช่น `192.168.1.204`): ตัวเลข 4 ชุด (Octets) คั่นด้วย 3 จุด = เบอร์ประจำเครื่อง
  2. **Subnet Mask / Netmask** (เช่น `255.255.255.0` หรือ `/24`): ตัวกำหนดขอบเขต Network vs Host
  3. **Default Gateway / Default Router** (เช่น `192.168.1.1`): ประตูทางออกของวง LAN สำหรับส่ง Traffic ไปนอก Subnet
- **IP มาจากไหน? — DHCP (Dynamic Host Configuration Protocol):** เมื่อต่อ Wi-Fi หรือสาย LAN ใหม่ Router จะทำหน้าที่เป็น **DHCP Server** แจกชุดตั้งค่าให้แบบเช่าชั่วคราว (Lease Time) ทั้ง **IPv4 + Subnet Mask + Default Gateway + DNS** ผ่าน 4 ขั้นตอน **DORA** (**D**iscover $\rightarrow$ **O**ffer $\rightarrow$ **R**equest $\rightarrow$ **A**ck)
  - *มุมมอง OffSec:* หากวง LAN ไม่มี DHCP Snooping ผู้โจมตีสามารถตั้ง **Rogue DHCP Server** แจก Gateway/DNS ปลอมเพื่อทำ MITM ได้
- **โครงสร้าง IPv4 (32 bits / 4 Octets) & ทำไมต้อง `0–255`:**
  - **Octet (อ็อกเท็ต):** คำว่า `Oct-` แปลว่า **8** (เหมือน Octopus) — 1 Octet คือเลขฐานสองขนาด **8 bits** (1 Byte) และ IPv4 มีทั้งหมด **4 Octets** ($4 \times 8 = 32\text{ bits}$) คั่นด้วยจุด (`.`)
  - **ค่าประจำหลัก 8 บิต (จากซ้ายไปขวา):** `128 | 64 | 32 | 16 | 8 | 4 | 2 | 1`
  - **ขอบเขตค่า `0–255`:** ปิดทุกบิต (`00000000`) = `0` · เปิดทุกบิต (`11111111`) = `128+64+32+16+8+4+2+1` = **`255`** (ดังนั้นเลขเกิน `255` เช่น `192.168.1.256` ไม่มีอยู่จริง)
- **ความสัมพันธ์ IPv4 กับ Subnet Mask (Network Portion vs Host Portion):**
  ```text
  IPv4 Address :  192  .  168  .   1   .  204
  Subnet Mask  :  255  .  255  .  255  .   0
  ส่วนแบ่ง     : [──── Network Portion ────] [Host]
  ```
  - **Network Portion (ตำแหน่ง `255` / บิต `1`):** คือ **"ชื่อถนน / รหัสวง"** — ทุกเครื่องในวง LAN เดียวกันต้องเหมือนกันเป๊ะ
  - **Host Portion (ตำแหน่ง `0` / บิต `0`):** คือ **"บ้านเลขที่ / ตัวตนเครื่อง"** — ต้องต่างกันและห้ามซ้ำกันในวงเดียว (หากขยับ Mask เป็น `255.255.0.0` ส่วน Network จะเหลือ `192.168.` และ Host ขยายเป็น `.1.204`)
- **จำนวน IP ที่ใช้ได้จริงในวง `/24` (`256` $\rightarrow$ `254` $\rightarrow$ `253`):** แม้ Octet สุดท้าย (`0–255`) มี 256 ค่า แต่ทุก Subnet ต้องสงวนไว้ **2 IP เสมอ** คือ:
  1. **IP แรกสุด (`.0`) = Network Address:** ชื่อวง / ป้ายปากซอย (ห้ามแจกให้เครื่อง)
  2. **IP สุดท้าย (`.255`) = Broadcast Address:** ใช้กระจายข้อความถึงทุกเครื่องในวงพร้อมกัน (ห้ามแจกให้เครื่อง)
  - จึงเหลือ **Usable Hosts = `256 - 2 = 254` IPs** และเมื่อหัก **Default Gateway (Router)** ออก 1 ตัว (เช่น `.1`) จะเหลือแจกให้เครื่องลูกจริง **253 IPs**
  - **ตัวอย่างวงจริง (`192.168.1.0/24` · Gateway `.1`):**
    - `192.168.1.0` = Network Address (ชื่อวง)
    - `192.168.1.1` = Default Gateway / Router *(บางองค์กรอาจตั้ง Gateway ที่ `.254` แล้วให้เครื่องใช้ `.1–.253`)*
    - `192.168.1.2 – 192.168.1.254` = **253 IPs** สำหรับแจกอุปกรณ์ในวงเดียวกัน
    - `192.168.1.255` = Broadcast Address (ส่งถึงทุกเครื่องในวง)
- **ทำไมและอย่างไรจึงแบ่งวงย่อย (Subnetting Concept: `/8` $\rightarrow$ `/16` $\rightarrow$ `/24`):**
  - **เหตุผล:** หากรวมทุกเครื่องไว้ในวงใหญ่เดียว (เช่น `10.0.0.0/8` ที่มี 16.7 ล้านเบอร์) จะเกิด **Broadcast Storm** (ทุกเครื่องต้องรับฟังเสียงตะโกนในวงเดียวกัน) และ **ขาดการแยกสิทธิ์ความปลอดภัย (Segmentation)**
  - **หลักการซอยวง (ยืมบิตจาก Host มาเพิ่มให้ Network):**
    ```text
    /8  (255.0.0.0)     : [ 10 ] . [─────────── Host (16.7 ล้าน) ───────────]
    /16 (255.255.0.0)   : [ 10 ] . [รหัสวงย่อย 0-255] . [──── Host (65,534) ────]
    /24 (255.255.255.0) : [ 10 ] . [รหัสวงย่อย] . [วงย่อยชั้น 2] . [Host (254)]
    ```
  - **ตัวอย่าง:** จาก `10.0.0.0/8` เมื่อขยับ Mask เป็น `/16` จะได้วงย่อย 256 วง (เช่น `10.0.0.0/16` สำหรับ Wi-Fi, `10.1.0.0/16` สำหรับอาคารเรียน, `10.2.0.0/16` สำหรับ Server) — แต่ละวงกั้น Broadcast แยกจากกันและใช้ Router/Firewall คุมสิทธิ์การวิ่งข้ามวงได้ (เช่น ห้ามวง Wi-Fi สแกนเข้าวง Server)
  - **เจาะลึกคณิตศาสตร์ (`/8` $\rightarrow$ `/16` เหมือนแบ่งคอนโด 256 ชั้น):**
    - **ทั้งตึก (`10.0.0.0/8`):** ล็อกแค่ช่องแรก (`10.`) เหลือ 3 ช่องหลัง ($24\text{ bits}$) = $256 \times 256 \times 256 = 2^{24} = \mathbf{16,777,216}$ เบอร์
    - **แบ่งเป็น 256 ชั้น (`/16`):** ใช้ Octet ที่ 2 เป็น **"เลขชั้น"** (`0–255`) โดยแต่ละชั้นมี 2 ช่องหลัง ($16\text{ bits}$) = $256 \times 256 = \mathbf{65,536}$ เบอร์ (หัก Network/Broadcast เหลือ **65,534** Usable Hosts และหัก Gateway 1 ตัวเหลือ **65,533** เครื่อง)
      - ชั้น 0: `10.0.0.0/16` (`10.0.0.0 – 10.0.255.255`)
      - ชั้น 1: `10.1.0.0/16` (`10.1.0.0 – 10.1.255.255`)
      - ... ถึงชั้น 255: `10.255.0.0/16` (`10.255.0.0 – 10.255.255.255`)
    - **รวมทุกชั้น:** $256 \times 65,536 = 16,777,216$ เบอร์พอดี
  - **ซอยย่อยต่อลงไปได้เรื่อยๆ (`/24` $\rightarrow$ `/25` .. `/30` .. `/32`):**
    - **ซอยชั้นเป็นห้อง (`/24`):** เช่น `10.0.0.0/16` ซอยเป็น `10.0.0.0/24 – 10.0.255.0/24` *(เริ่มที่ `.0.0/24`)* ได้ **256 วง** (วงละ 256 เบอร์ · ใช้งาน 254)
    - **ผ่าครึ่งลึกลงกว่า `/24` (ระดับบิตใน Octet สุดท้าย: `128 | 64 | 32 | 16 | 8 | 4 | 2 | 1`):**
      - **`/25` (`255.255.255.128`):** ยืมบิตซ้ายสุด (ค่า **`128`** = Magic Number) มาเป็น Network bit แบ่งเป็น 2 วง:
        - บิตแรก `0` (`0xxxxxxx`): `10.0.0.0/25` (ช่วง `0–127` · Network `.0` · Usable `.1–.126` [126] · Broadcast `.127`)
        - บิตแรก `1` (`1xxxxxxx`): `10.0.0.128/25` (ช่วง `128–255` · Network `.128` · Usable `.129–.254` [126] · Broadcast `.255`)
      - **`/26` (`255.255.255.192`):** ยืม 2 บิต (`128` กับ `64`) $\rightarrow$ บิตสุดท้ายที่ยืมคือ **`64`** (หรือ $256 - 192 = 64$ = Magic Number) จึงนับก้าวทีละ 64 ได้ **4 วง** (เหลือ 6 บิต Host = $2^6 = 64$ เบอร์, หักหัว-ท้ายเหลือ **62 Usable Hosts/วง**):
        
        | วง | ช่วงทั้งหมด | Network | Usable Hosts (62) | Broadcast |
        | :---: | :---: | :---: | :---: | :---: |
        | 1 | `0–63` | `.0` | **`.1 – .62`** | `.63` |
        | 2 | `64–127` | `.64` | **`.65 – .126`** | `.127` |
        | 3 | `128–191` | `.128` | **`.129 – .190`** | `.191` |
        | 4 | `192–255` | `.192` | **`.193 – .254`** | `.255` |
      - **`/30` (`255.255.255.252`):** เหลือฝั่ง Host แค่ 2 บิต ($2^2 = 4$ เบอร์) $\rightarrow$ หัก Network/Broadcast เหลือใช้จริง **2 เครื่อง** สำหรับลิงก์ Router–Router (Point-to-Point)
      - **`/32` (`255.255.255.255`):** ล็อกครบทั้ง 32 บิต = ระบุ **IP เดี่ยว 1 เครื่องเป๊ะๆ** (เช่น ใช้ใน Firewall Rule `10.0.0.1/32`)
    - **กฎผ่าครึ่ง (Rule of Two — เหมือนผ่าพิซซ่า 1 ถาด 256 เบอร์):**
      - ขยับ Mask เพิ่ม **`+1`** (ยืมเพิ่ม 1 บิต) = จำนวนวง **`×2`** และขนาดต่อวง **`÷2`** (เช่น `/24` [1 วง×256] $\rightarrow$ `/25` [2 วง×128] $\rightarrow$ `/26` [4 วง×64] $\rightarrow$ `/27` [8 วง×32])
      - ขยับ Mask เพิ่ม **`+8`** (ผ่าครึ่ง 8 รอบติดกัน = $2^8$) = จำนวนวง **`×256`** และขนาดต่อวง **`÷256`** (เช่น `/8` $\rightarrow$ `/16` $\rightarrow$ `/24`)
- **Broadcast Address — กลไก & การใช้งานจริง (Networking vs OffSec):**
  - **ขอบเขต:** Broadcast Address คือ **IP สุดท้ายของ Subnet นั้นๆ** (ไม่ได้ลงท้าย `.255` เสมอไป เช่น `/24` = `x.x.x.255`, `/16` = `x.x.255.255`, `/25` วงแรก = `x.x.x.127`) และ **Router จะไม่ส่ง Broadcast ข้ามวง**
  - **การใช้งานปกติ (Legitimate Uses):**
    - **DHCP (`255.255.255.255`):** เครื่องที่เพิ่งต่อ Wi-Fi/LAN ยังไม่มี IP จึงส่ง Broadcast ไปที่ `255.255.255.255` เพื่อตะโกนหา DHCP Server ในวง
    - **ARP (Address Resolution Protocol):** ตะโกนถามหา **MAC Address** จาก IP (เช่น *"ใครคือ `10.0.0.1` ขอ MAC หน่อย"*) เพื่อส่ง Frame ในระดับ Layer 2
    - **Service Discovery (`mDNS`):** ค้นหาอุปกรณ์ในวงอัตโนมัติ (เช่น Printer, Chromecast, AirDrop, ชื่อ `.local`) โดยไม่ต้องพึ่ง DNS Server กลาง
    - **Wake-on-LAN (`WoL`):** ส่ง **Magic Packet** (บรรจุ MAC เป้าหมายซ้ำ 16 รอบ) ไปยัง Broadcast เพื่อสั่งเปิดเครื่องที่ Sleep/Shutdown อยู่จากระยะไกล
  - **มุมมอง OffSec (Offensive Uses):**
    - **Passive Recon (Zero-Noise):** แทนที่จะยิง Nmap ให้เกิดเสียงดังบน Firewall/IDS การเปิด Wireshark นั่งดักฟัง Broadcast (`ARP`, `mDNS`, `LLMNR`, `NBNS`) ที่เครื่องอื่นตะโกนออกมาเอง ช่วยให้เก็บ **IP, MAC, Hostname และ OS** ได้ฟรีๆ โดยไม่ส่ง Packet ออกไปเลย
    - **LLMNR / NBT-NS Poisoning (`Responder`):** เมื่อเครื่อง Windows หาชื่อเครื่องแชร์ไฟล์ไม่เจอใน DNS มันจะตะโกน Broadcast ถามทั้งวงผ่าน LLMNR/NBT-NS — ผู้โจมตีที่รัน `Responder` จะ **ชิงตอบกลับแทน** เพื่อหลอกเอา **Net-NTLMv2 Hash** ไป Crack ด้วย Hashcat หรือทำ SMB Relay ยึดเครื่องต่อ
    - **Smurf Attack (DDoS):** ปลอม **Source IP** เป็น IP เหยื่อแล้วยิง ICMP Ping ไปที่ Broadcast Address ของวง ทำให้ทุกเครื่องในวง **รุมส่ง Ping Reply กลับไปถล่มเหยื่อพร้อมกัน** (ส่ง 1 ขยายเป็นร้อยเท่า — OS สมัยใหม่จึงปิดการตอบกลับ Broadcast Ping เป็นค่าเริ่มต้น)

### 🧠 Feynman Takeaway & Reflection
#### 💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)
1. **IP + Subnet Mask เป็นคู่แฝดแยกไม่ได้:** IPv4 (32 bits / 4 Octets) รวมทั้ง Network (ชื่อซอย) และ Host (บ้านเลขที่) ไว้ในชุดเดียว โดยมี Subnet Mask เป็นเส้นแบ่งว่าเป้าหมายอยู่ในวง LAN เดียวกัน (ARP ส่งตรง) หรืออยู่คนละวง (ส่งผ่าน Default Gateway)
2. **สูตรคิด Subnet ในใจด้วย Magic Number:** หาขนาดบล็อกจาก `256 - ค่า Mask สุดท้าย` แล้วนับก้าวจาก `0` (เช่น `/26` = `256 - 192 = 64` $\rightarrow$ `0, 64, 128, 192`)
3. **กฎหัว–ท้ายของทุก Subnet:** เบอร์แรกสุด = **Network Address**, เบอร์สุดท้าย = **Broadcast Address** (ห้ามแจกทั้งคู่) $\rightarrow$ เหลือ **Usable Hosts = ขนาดบล็อก − 2** (และมักหักอีก 1 ให้ Gateway)

#### ⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)
1. **กับดักวงใหญ่ `255.255.0.0` (`/16`) — ไม่ได้ห้าม `.0` และ `.255` กลางทาง:**
   - ตัดออก **เฉพาะ IP แรกสุดและท้ายสุดของทั้งวง** เท่านั้น ไม่ได้ตัด `.0` / `.255` ในทุก Octet
   - ตัวอย่างวง `10.0.0.0/16` (มี 2 Octets สำหรับ Host = $256 \times 256 = 65,536$ เบอร์):
     - **Network Address:** `10.0.0.0` (ห้ามใช้) · **Broadcast Address:** `10.0.255.255` (ห้ามใช้)
     - **Usable Hosts:** **`10.0.0.1 – 10.0.255.254`** (รวม 65,534 เบอร์; หาก Gateway เป็น `10.0.0.1` เครื่องลูกใช้ได้ `10.0.0.2 – 10.0.255.254`)
     - ดังนั้น IP อย่าง `10.0.0.50`, `10.0.1.0`, `10.0.1.255`, `10.0.255.10` ล้วน **ใช้งานได้จริงทั้งหมด**
2. **ดูจุดตั้งต้นของ Subnet ให้ตรงกับโจทย์/Scope:**
   - อย่าจำสลับวงย่อยใน Prefix เดียวกัน (เช่น `192.168.10.0/26` คือวงแรก `.1–.62` / Broadcast `.63` ไม่ใช่วงสุดท้าย `.193–.254` / `.255`)
   - **สูตรกันพลาด 1 วินาที:** **Broadcast = `(Network วงถัดไป) - 1`** และ **Usable ตัวสุดท้าย = `(Network วงถัดไป) - 2`** (เช่น `10.0.0.0/26` วงถัดไปคือ `.64` $\rightarrow$ Broadcast `.63` $\rightarrow$ Usable จบที่ **`.62`** · `10.0.0.128/26` วงถัดไปคือ `.192` $\rightarrow$ Broadcast `.191` $\rightarrow$ Usable จบที่ **`.190`**)
   - **กรณีได้ IP กลางวง:** นับก้าว Magic Number จาก `0` แล้วดูว่า IP ตกอยู่ในบล็อกไหน (เช่น `10.0.0.140/26` ก้าวทีละ `64` $\rightarrow$ `0, 64, 128, 192` ตกใน `128–191` = วง `10.0.0.128/26`)

---

## Module 02: Layer 2 vs Layer 3 Mechanics
- **Status:** ✅ Complete
- **Core Concept:** Layer 2 (Data Link) ส่งต่อด้วย MAC Address บน Switch vs Layer 3 (Network) ส่งต่อด้วย IP Address ข้าม Router

### 📝 Key Mechanics
- **Switch คืออะไร & ใช้ทำอะไร:** อุปกรณ์ศูนย์กลางสำหรับเชื่อมต่อคอมพิวเตอร์และอุปกรณ์หลายเครื่องใน **วง LAN เดียวกัน** (ผ่านสาย Ethernet มีหลายขนาดเช่น 8-port หรือ 48-port) เพื่อให้อุปกรณ์ในเครือข่ายเดียวกันสื่อสารและส่งข้อมูลถึงกันได้โดยตรงและปลอดภัย
- **OSI Layers ที่เกี่ยวข้องกับ Switch (L1–L3):**
  - **Layer 1 (Physical):** สาย Ethernet (ลวดทองแดง), พอร์ต, ส่งข้อมูลเป็น **สัญญาณไฟฟ้า (Electrical Signals)** แทน `0`/`1` — ยังไม่รู้จักทั้ง IP และ MAC
  - **Layer 2 (Data Link):** **Switch** ทำงานที่ชั้นนี้ — **มองไม่เห็น IP Address**, ใช้ **MAC Address**, หน่วยข้อมูลเรียกว่า **Frame**
  - **Layer 3 (Network):** ใช้ **IP Address** (เช่นตอน `ping` ระบุปลายทาง), หน่วยข้อมูลเรียกว่า **Packet**
  - *ภาพจำเวลา `ping` ใน LAN:* **PC ต้นทาง & ปลายทาง** สนใจ **Layer 3 (IP)** แต่ **Switch ตรงกลาง** อ่านเฉพาะหน้าซอง **Layer 2 (MAC)** โดยไม่เปิดดู IP ข้างใน
- **Hub vs Switch (ทำไม Switch ถึงเหนือกว่า):**
  - **Hub (Layer 1 — Dumb Repeater):** หน้าตาภายนอกเหมือน Switch แต่ไม่มีสมอง/ไม่มีตารางจำตำแหน่ง รับสัญญาณไฟฟ้ามาแล้ว **ก๊อปปี้ส่งออกทุกพอร์ต (Flood)** — เครื่องปกติจะทิ้ง Frame ที่ไม่ใช่ของตน แต่ **ผู้โจมตีที่เปิด Wireshark/Promiscuous Mode** สามารถดัก Sniff Traffic ของทุกคนในวงได้ทันที (+ เกิด Collision สูง)
  - **Switch (Layer 2 — Smart):** จำตำแหน่ง MAC ของแต่ละพอร์ตได้ จึงส่ง Frame **ตรงไปเฉพาะพอร์ตปลายทาง** (เครื่องอื่นไม่เห็น Traffic)
  
  | จุดเทียบ | **Hub** (Layer 1 — Dumb) | **Switch** (Layer 2 — Smart) |
  |---|---|---|
  | **สมอง / ตารางจำ** | ไม่มี (จำใครไม่ได้) | มี **CAM Table** จำคู่ `MAC ↔ Port` |
  | **วิธีส่งข้อมูล** | ก๊อปปี้ส่งออก **ทุกพอร์ต (Flood)** | ส่งตรง **เฉพาะพอร์ตปลายทาง** |
  | **เปรียบเทียบ** | ส่งแชทหา 1 คน แต่เด้งเข้า **แชทกลุ่มทุกคน** | ส่งข้อความส่วนตัว **ถึงมือผู้รับคนเดียว** |
  | **ความปลอดภัย** | ใครเสียบสายในวงก็ **Sniff ได้หมด** | ปลอดภัยกว่า *(เว้นแต่โดน ARP Spoofing / MAC Flooding)* |
- **Switch, MAC Address & CAM Table:**
  - **MAC Address (Burned-in Address):** ที่อยู่ถาวรประจำการ์ดเน็ตเวิร์ก (Layer 2 Address) ใช้ระบุตัวตนอุปกรณ์ในวง LAN
  - **CAM Table (MAC Address Table):** สมองของ Switch ที่เก็บตารางจับคู่ `MAC Address ↔ Switch Port` (ดูด้วยคำสั่ง Cisco CLI: `enable` $\rightarrow$ `show mac address-table`)
  - **กฎทอง 2 ข้อของ Switch (`Source MAC` vs `Destination MAC`):**
    1. **เรียนรู้ลง CAM Table $\rightarrow$ ดู `Source MAC Address` (`From`):** เพราะ Frame เพิ่งวิ่งเข้ามาทางพอร์ตนี้ แปลว่าเครื่องผู้ส่งเสียบอยู่ที่พอร์ตนี้แน่นอน *(ห้ามจำ `Destination MAC` ลงพอร์ตขาเข้า)*
    2. **ตัดสินใจส่งต่อ (Forwarding) $\rightarrow$ ดู `Destination MAC Address` (`To`):** เปิด CAM Table หาว่าผู้รับอยู่พอร์ตไหนแล้วส่งออกไปพอร์ตนั้น *(Switch ไม่ใช้ IP Address ในทั้ง 2 ขั้นตอนนี้)*
- **ARP (Address Resolution Protocol) — ตัวช่วยถามหา MAC จาก IP (ภาพจำ: ตะโกนถามในห้องประชุม):**
  - *ความหมาย:* โปรโตคอลที่ทำหน้าที่แปลง **"IP Address $\rightarrow$ MAC Address"** ในวง LAN เดียวกัน (เมื่อเครื่องรู้ IP ปลายทางแล้ว แต่ Switch อ่าน IP ไม่เป็น จึงต้องถามหา MAC เพื่อจ่าหน้าซอง Layer 2)
  1. **เช็กสมุดจดตัวเอง (`ARP Table` / `arp -a`):** ดูว่าเคยจำคู่ `IP ↔ MAC` ของปลายทางไว้หรือยัง
  2. **ยิง `ARP Request` (Broadcast):** หากยังไม่รู้ PC จะส่ง Frame ไปที่ MAC `FF:FF:FF:FF:FF:FF` ถามทั้งวงว่า *"ใครคือ IP นี้ ขอ MAC หน่อย"* (Switch ส่งต่อทุกพอร์ต)
  3. **เจ้าของ IP ตอบ `ARP Reply` (Unicast):** เครื่องปลายทางตอบ MAC ของตนกลับมา $\rightarrow$ PC บันทึกลง **ARP Table** และ Switch บันทึก Source MAC ลง **CAM Table**
  4. **ส่งข้อมูลจริง:** PC แปะ Destination MAC ลงบน Frame แล้วส่งให้ Switch เปิด CAM Table ส่งตรงไปพอร์ตปลายทาง
  
  | ตาราง | อยู่ที่ไหน | เก็บคู่ข้อมูล | คำสั่งเช็ก |
  |---|---|---|---|
  | **ARP Table** | เครื่อง **PC / Router** | **`IP ↔ MAC`** | `arp -a` |
  | **CAM Table** | ตัว **Switch** | **`MAC ↔ Port`** | `show mac address-table` |
  - *มุมมอง OffSec (ARP Poisoning / MITM):* โปรโตคอล ARP ไม่มีระบบยืนยันตัวตน (Stateless Trust) หากผู้โจมตีส่ง ARP Reply ปลอมไปหลอก **ARP Table** ของเครื่องเหยื่อว่า *"IP ของ Router (Default Gateway) ใช้ MAC ของผู้โจมตี"* Switch จะส่ง Frame ทั้งหมดของเหยื่อมาหาผู้โจมตีก่อนออก Router ทันที
- **Wireless Access Point (AP) — เหมือน Switch แต่ทำงานคล้าย Hub:** แม้ AP จะต่อสายเข้า Switch เพื่อขยายวง LAN แต่เพราะ Wi-Fi ใช้ **"อากาศ/คลื่นวิทยุร่วมกัน" (Shared Medium / Half-Duplex)** ต่างจากสาย LAN ที่แยกเส้นใครเส้นมัน **คลื่นที่ AP ส่งจึงกระจายให้ทุกเครื่องในรัศมีได้ยินหมดเหมือน Hub** (เกิด Collision แย่งกันส่ง + เสี่ยง Sniffing ทางอากาศ) จึงควรใช้สาย Ethernet เสมอเมื่อต้องการความเสถียรและความปลอดภัย *(Wi-Fi 6+ ช่วยจัดคิวได้ดีขึ้น แต่ยังไม่เท่าสายแยกเส้น)*
- **Router คืออะไร & ทำไม Switch อย่างเดียวไม่พอ? (Layer 3 — Network):**
  - **Switch เชื่อมเครื่องในวงเดียวกัน (LAN):** คุยกันด้วย MAC Address ใน Subnet เดียวกันเท่านั้น *(เปรียบเหมือนถนนในหมู่บ้านเดียวกัน)*
  - **Router เชื่อม "ต่างวง / ต่างเครือข่าย" เข้าด้วยกัน (WAN / Internet / VLAN):** ทำงานที่ **Layer 3 (Network)** อ่าน **IP Address** (Packet) เพื่อตัดสินใจส่งข้อมูลข้ามจาก Subnet หนึ่งไปยังอีก Subnet หนึ่ง *(เปรียบเหมือนจุดตรวจคนเข้าเมือง/ทางแยกใหญ่เชื่อมระหว่างเมือง)*
  - **1 Interface = 1 Network:** พอร์ตของ Router แต่ละขาต้องมี **IP Address คนละ Subnet กัน** (เช่น ขาใน `eth0` = `192.168.1.1/24`, ขานอก `eth1` = `203.0.113.5/30`) เพื่อทำหน้าที่เป็นสะพานเชื่อมสองเครือข่าย
  
  | จุดเทียบ | **Switch** (Layer 2) | **Router** (Layer 3) |
  |---|---|---|
  | **หน้าที่หลัก** | เชื่อมอุปกรณ์ใน **วง LAN เดียวกัน** | เชื่อม **ต่างเครือข่าย / ต่าง Subnet** เข้าด้วยกัน |
  | **ใช้ที่อยู่ระดับไหน** | **MAC Address** (Frame) | **IP Address** (Packet) |
  | **สมอง / ตารางจำ** | **CAM Table** (`MAC ↔ Port`) | **Routing Table** (`Destination Network ↔ Next Hop / Interface`) |
  | **Broadcast Domain** | ส่งต่อ Broadcast (`FF:FF:...`) ทั้งวง | **กั้น Broadcast** (ไม่ส่ง Broadcast ข้ามขา Router) |
- **ทำไมไม่ต่อ Switch ชน Switch ไปเรื่อยๆ ต้องมี Router คั่นกลางทำไม?**
  1. **กัน Broadcast Storm (พายุ Broadcast):** Switch ส่งต่อ Broadcast (`ARP Request`) ออก **ทุกพอร์ต** — ถ้าต่อ Switch พ่วงกันทั้งโลกโดยไม่มี Router คั่น ทุกเครื่องบนโลกจะอยู่ใน **วง LAN เดียวกันหมด** แค่เปิดเครื่องส่ง ARP ก็ท่วมทั้งโลกจนเน็ตล่ม
  2. **คุยข้าม Subnet / คนละวงไม่ได้:** Switch อ่าน IP ไม่เป็น — ถ้า PC อยู่คนละวง (เช่น `192.168.1.x` กับ `10.0.0.x`) ต่อให้เสียบ Switch เดียวกันตรงๆ ก็คุยกันไม่ได้ ต้องมี **Router** มาคั่นกลางเพื่อเปิดอ่าน **IP Address** และส่งต่อข้ามวง
  3. **ความปลอดภัย & การแบ่งเขต (Segmentation):** Switch ชน Switch เท่ากับเปิดโอกาสให้ทำ ARP Spoofing / Sniffing ข้ามหากันได้ทั้งก้อน — การมี Router คั่นช่วยให้ตั้ง **Firewall / ACL** คุมได้ว่าวงไหนห้ามคุยกับวงไหน
  - *สรุป 2 บทบาทในตัวเดียว (ภาพจำ "ด่านชายแดนระหว่าง 2 ประเทศ"):*
    - **แยกวง (L2):** กั้น Broadcast ไม่ให้เสียงประกาศในวง A ทะลุไปกวนวง B
    - **เชื่อมวง (L3):** แต่ถ้าวง A อยากส่งข้อมูลข้ามไปวง B Router จะอ่าน IP แล้วส่งผ่านด่านข้ามวงให้ *(หรือตั้ง Firewall บล็อกถ้าไม่อยากให้คุยกัน)*

- **Default Gateway (ประตูทางออกของวง LAN — ภาพจำ: "ป้อมยามหน้าทางออกหมู่บ้าน"):**
  - **คืออะไร:** IP Address ขาในของ Router ที่ต่ออยู่ในวง LAN เดียวกับเรา (เช่น `192.168.1.1`) · เช็กด้วย `ipconfig` (Windows) หรือ `ip route` (Linux $\rightarrow$ ดูบรรทัด `default via ...`)
  - **กฎ 2 ทางแยก:** เมื่อ PC ต้นทาง (เช่น `192.168.1.10/24`) จะส่งข้อมูลไปหาปลายทาง:
    1. **เช็ก Subnet Mask ก่อน:** *"ปลายทางอยู่ Subnet เดียวกันไหม?"*
    2. **ทางที่ 1 — อยู่วงเดียวกัน** (เช่น `192.168.1.20`): ยิง ARP หา MAC ของ `.20` แล้วส่งผ่าน Switch ตรงๆ **ไม่ต้องผ่าน Gateway** *(เดินไปบ้านเพื่อนในหมู่บ้านเดียวกัน)*
    3. **ทางที่ 2 — อยู่คนละวง / นอก Subnet** (เช่น `8.8.8.8`): PC ส่งตรงเองไม่ได้ จึงต้อง **โยน Packet ไปให้ Default Gateway (`192.168.1.1`)** โดยแปะ **Destination IP = `8.8.8.8`** แต่แปะ **Destination MAC = MAC ของ Router** (ไม่ใช่ MAC ของ `8.8.8.8`!) *(ต้องผ่านป้อมยามก่อนออกนอกหมู่บ้าน)*
  - *จุด Troubleshooting คลาสสิก:* **ถ้าตั้ง Default Gateway ผิดหรือไม่มี Gateway** $\rightarrow$ เครื่องยัง `ping` คุยกับเครื่องอื่นในวง LAN เดียวกันได้ปกติ แต่จะ **ออกอินเทอร์เน็ตหรือคุยข้ามวงไม่ได้เลย**
- **Routing Table & Path Selection (Router เลือกเส้นทางยังไง?):**
  - เมื่อ Packet วิ่งมาถึง Router จะเปิดดู **Destination IP** เทียบกับ **Routing Table** (`ip route` / `route -n` / `show ip route`) เพื่อหาว่า:
    - *"เครือข่ายปลายทางนี้อยู่ติดกับขาไหนของฉัน (Directly Connected)?"*
    - *"หรือต้องส่งต่อให้ Router ตัวถัดไป (Next Hop) ตัวไหน?"*
    - ถ้าไม่รู้จักปลายทางเลย จะส่งไปตาม **Default Route (`0.0.0.0/0`)** ออกสู่อินเทอร์เน็ต
- **กลไก Hop-by-Hop: Layer 2 เปลี่ยนทุกก้าว, Layer 3 คงเดิม (+ TTL ลด 1):**
  - เมื่อ Packet วิ่งผ่าน Router 1 ตัว (1 Hop):
    - **Layer 2 (MAC Header) ถูกถอดทิ้งแล้วห่อใหม่ทุก Hop:** `Source MAC` เปลี่ยนเป็น MAC ขาออกของ Router และ `Destination MAC` เปลี่ยนเป็น MAC ของ Router ตัวถัดไป (หรือปลายทาง)
    - **Layer 3 (IP Header) คงเดิม:** `Source IP` และ `Destination IP` ยังเป็นต้นทางและปลายทางจริงเสมอ *(ยกเว้นกรณีทำ NAT เปลี่ยน Private $\leftrightarrow$ Public IP)*
    - **TTL (Time To Live) ลดลง 1 เสมอ:** ป้องกัน Packet วนลูปไม่รู้จบในเครือข่าย (หาก TTL เหลือ `0` Router จะทิ้ง Packet และส่ง `ICMP Time Exceeded` กลับ — เป็นกลไกเบื้องหลังคำสั่ง `traceroute`)
- **ICMP (Internet Control Message Protocol — โปรโตคอลแจ้งข่าว/เช็กสภาพถนนระดับ Layer 3):**
  - **คืออะไร:** โปรโตคอล Layer 3 สำหรับ **ส่งข้อความแจ้งเตือนและตรวจเช็กเครือข่าย** (ไม่มี Port Number แบบ TCP/UDP — เปรียบเหมือน *"ข้อความเช็กสภาพถนน"* ไม่ใช่รถขนส่งข้อมูล)
  - **2 เครื่องมือหลักที่ใช้ ICMP:**
    1. **`ping`:** ส่ง **ICMP Echo Request** (*"อยู่ไหม?"*) $\rightarrow$ ปลายทางตอบ **ICMP Echo Reply** (*"อยู่! ตอบใน ... ms"*)
    2. **`traceroute` / `tracert`:** ไล่ส่ง Packet โดยเพิ่ม `TTL = 1, 2, 3...` ทีละก้าว เพื่อให้ Router แต่ละตัวที่ทำ TTL หมดอายุส่ง **ICMP Time Exceeded** กลับมาบอกพิกัดทีละ Hop
  - **Error ยอดฮิต:** `Destination Unreachable` (ไปไม่ถึง/ไม่มี Route หรือ `Port Unreachable` ตอนสแกน UDP แล้วพอร์ตปิด) · `Request Timed Out` (เงียบหาย — อาจโดน Firewall บล็อก ICMP)
  - *มุมมอง OffSec:* แอดมินมักบล็อก ICMP (`ping` ไม่ติด) เพื่อซ่อนเครื่อง ทำให้เวลาสแกน Nmap ต้องใช้แฟล็ก **`-Pn`** (*ข้ามการส่ง ICMP/Host Discovery แล้วสแกนพอร์ตตรงๆ เลย*)
- **DNS Server (Domain Name System — "สมุดรายชื่อผู้ติดต่อของอินเทอร์เน็ต"):**
  - **คืออะไร:** ระบบที่ทำหน้าที่แปลง **"ชื่อโดเมนที่คนจำง่าย"** (เช่น `google.com`) $\rightarrow$ **"IP Address ที่เครื่องคอมพิวเตอร์ใช้คุยกัน"** (เช่น `142.250.190.78`) ผ่านพอร์ต **`UDP 53`** (และ TCP 53 สำหรับ Zone Transfer)
  - *จำคู่กันไม่ให้สับสน:* **DNS** แปลง **ชื่อเว็บ $\rightarrow$ IP** · ส่วน **ARP** แปลง **IP $\rightarrow$ MAC** (ในวง LAN)
  - **ลำดับการทำงานเมื่อพิมพ์ `google.com`:**
    1. เครื่องเช็ก **DNS Cache** และไฟล์ `hosts` ในเครื่องตัวเองก่อน
    2. ถ้าไม่เจอ $\rightarrow$ ส่งคำถามไปหา **DNS Server** (ที่ได้มาจาก DHCP ตอนต่อเน็ต หรือตั้งเอง เช่น `8.8.8.8` / `1.1.1.1`)
    3. ได้ **IP ปลายทาง** กลับมาแล้ว เครื่องจึงเช็ก Subnet Mask $\rightarrow$ โยน Packet ออกไปทาง **Default Gateway (Router)**
  - *มุมมอง OffSec (DNS Recon & Spoofing):*
    - **Recon (`nslookup` / `dig`):** ใช้หา IP จริง, Subdomains ที่ซ่อนอยู่ (`dev.`, `vpn.`), หรือ Mail Server (`MX`) ของเป้าหมาย
    - **DNS Spoofing / Poisoning:** หากหลอกคำตอบ DNS ได้ เหยื่อพิมพ์ชื่อเว็บถูกแต่ถูกพาไป IP ปลอมของ Attacker แทน
- **Home Router vs Enterprise Router:**
  - **Home Router (กล่อง Wi-Fi ที่บ้าน):** แท้จริงคือ **อุปกรณ์ 4-in-1 มัดรวมกัน** ได้แก่ (1) **Router** (เชื่อม LAN บ้านออก ISP + ทำ NAT/DHCP), (2) **Switch** (พอร์ต LAN 4 ช่องด้านหลัง), (3) **Wireless Access Point (AP)** (ปล่อย Wi-Fi), และ (4) **Basic Firewall**
  - **Enterprise / Core Router:** แยกหน้าที่ชัดเจน (Router ตัวใหญ่ทำ Routing/BGP ล้วนๆ แล้วต่อสายแยกไป Switch และ AP เกรดองค์กร)
- **เส้นทางออกสู่ Internet เต็มสาย (`PC → Switch → Router → Firewall → Modem → ISP Fiber → Internet → Server`):**
  1. **PC (Client):** สร้างข้อมูล (Packet/Frame) และส่งคำขอออกจากเครื่อง
  2. **Switch (Layer 2):** ศูนย์รวมสายภายในวง LAN เชื่อม PC/Printer/AP เข้าด้วยกัน (คุยกันด้วย MAC Address)
  3. **Router (Layer 3):** ประตูทางออก (Default Gateway) เชื่อมวง LAN ภายในเข้ากับเครือข่ายภายนอก + แปลง Private IP $\leftrightarrow$ Public IP (**NAT**)
  4. **Firewall:** ด่านตรวจความปลอดภัย (Security Guard) คัดกรอง Traffic ขาเข้า-ขาออก ตามกฎ (Ports/IP/State) บล็อกทราฟฟิกอันตรายก่อนออกหรือเข้าสู่วงใน
  5. **Modem / ONT (Optical Network Terminal):** **"ล่ามแปลงสัญญาณ"** แปลงสัญญาณดิจิทัลจากสาย LAN (Ethernet) ให้เป็นสัญญาณแสง/คลื่นที่วิ่งบนสายของ ISP ได้ (Modem = *Modulator-Demodulator* สำหรับสายทองแดง/Coax · **ONT** สำหรับสาย Fiber Optic)
  6. **ISP (เช่น AT&T Fiber / AIS / True):** ผู้ให้บริการอินเทอร์เน็ตที่ลากสาย Fiber จากบ้านเราไปเชื่อมเข้าโครงข่ายแกนหลักของโลก (**Internet Backbone**)
  7. **Internet:** เครือข่ายของเครือข่ายทั่วโลก (Router นับล้านตัวเชื่อมต่อกันด้วยโปรโตคอล BGP เพื่อพาข้อมูลไปยังเครือข่ายปลายทาง)
  8. **Server (ปลายทาง):** เครื่องแม่ข่ายที่รับคำขอ (ผ่าน Firewall/Router/Switch ของฝั่ง Data Center หรือ Cloud) แล้วประมวลผลส่งข้อมูล (เช่น หน้าเว็บ/ไฟล์) ย้อนกลับมายัง PC ต้นทาง (หรือส่งต่อไปยังเครื่องผู้เล่น/ผู้รับอีกคน)
  - **LAN vs WAN:** ช่วง `PC → Switch → Router` ในบ้าน/ออฟฟิศเรียกว่า **LAN (Local Area Network)** · ส่วนช่วงที่ออกนอก Router ไปยัง ISP และโลกภายนอกเรียกว่า **WAN (Wide Area Network)**
  *(หมายเหตุ: ในบ้านทั่วไป กล่องที่ ISP ให้มามักมัดรวม Switch + Router + Firewall + ONT/Modem ไว้ในกล่องเดียว แต่ในระดับองค์กรจะแยกเป็นตัวๆ ชัดเจน)*
- *มุมมอง OffSec (Routing, Pivoting & NAT):*
  - หากยึดเครื่องเหยื่อในวง Internal ได้ การเช็ก `ip route` / `route -n` ช่วยให้เห็น **Subnet อื่นที่ซ่อนอยู่หลัง Router** เพื่อทำ **Pivoting / Port Forwarding** เจาะต่อเข้าวงใน
  - **NAT (Network Address Translation)** บน Router ทำให้เครื่องใน LAN ใช้ Private IP ออกเน็ตได้โดยซ่อนหลัง Public IP เดียว — เป็นเหตุผลว่าทำไมเวลาทำ **Reverse Shell** ฝั่ง Attacker จึงต้อง Port Forward บน Router ให้เหยื่อวิ่งกลับมาหา Public IP ของเราได้ถูกเครื่อง

### 🔄 End-to-End Packet Flow (ตัวอย่าง Lab: ข้ามวง LAN $\rightarrow$ WAN $\rightarrow$ Web Server)

> **ตัวละครสมมติ:** **เครื่อง A** (`10.1.1.x` / วงใน) · **DNS Server** (`10.1.1.50` / วงใน) · **Router Gateway** (ขาซ้าย `10.1.1.1` / ขาขวา `23.227.38.x`) · **Web Server B** (`23.227.38.65` / วงนอก · `example.com`)

#### ขั้นที่ 1: เคสข้ามวงด้วย IP (`ping 23.227.38.65`)
1. **เช็ก Subnet Mask:** เครื่อง A รู้ว่า `23.227.38.65` **อยู่นอกวง** (`10.1.1.0/24`) จึง **ไม่เสียเวลาส่ง ARP ถามหา Server B** (เพราะ ARP ข้ามวงไม่ได้)
2. **หันไปหา Default Gateway (`10.1.1.1`):** เครื่อง A ส่ง **ARP Broadcast** ถามทั้งวง LAN ซ้ายว่า *"ใครคือ `10.1.1.1` ขอ MAC หน่อย!"* $\rightarrow$ Router ตอบ MAC ขาซ้ายกลับมา *(ถ้าไม่เสียบ Router ขั้นตอนนี้จะค้างและล่ม)*
3. **เครื่อง A ส่งซองออก (ขาไป — ช่วงที่ 1):**
   - **L3 (IP Header):** `Src IP = เครื่อง A` $\rightarrow$ `Dest IP = 23.227.38.65` *(ปลายทางจริง)*
   - **L2 (MAC Header):** `Src MAC = เครื่อง A` $\rightarrow$ `Dest MAC = Router` *(บอก Switch ซ้ายให้ส่งไป Router)*
4. **Router รับซอง & ARP ฝั่งขาออก:**
   - Router เปิดดู L3 รู้จาก Routing Table ว่า `23.227.38.65` ต้องออกทางขาขวา (`Gigabit0/1`)
   - แต่ Router ยังไม่รู้ **MAC ของ Server B** $\rightarrow$ Router ส่ง **ARP Broadcast** ออกทางฝั่งขวาถามหา `23.227.38.65` $\rightarrow$ Server B ตอบ MAC กลับมา
5. **Router ห่อ L2 ใหม่แล้วส่งต่อ (ขาไป — ช่วงที่ 2):**
   - **L3 (IP Header):** **คงเดิมเป๊ะ!** (`Src = เครื่อง A` $\rightarrow$ `Dest = 23.227.38.65`)
   - **L2 (MAC Header):** **ถอดทิ้งแล้วสร้างใหม่!** (`Src MAC = Router` $\rightarrow$ `Dest MAC = Server B`)
6. **ตอบกลับ (ขากลับ):** Server B ได้รับ Ping แล้วตอบกลับย้อนเส้นทางเดิม (Server B $\rightarrow$ Switch ขวา $\rightarrow$ Router $\rightarrow$ Switch ซ้าย $\rightarrow$ เครื่อง A)

#### ขั้นที่ 2: เคสเปิดเว็บด้วยชื่อโดเมน (`http://example.com`)
1. **ต้องแปลงชื่อเป็น IP ก่อน:** ทั้ง Switch (L2) และ Router (L3) ไม่รู้จักชื่อเว็บ — เครื่อง A ต้องตั้งค่า **DNS Server (`10.1.1.50`)** ใต้ช่อง Default Gateway
2. **ARP หา DNS Server:** เพราะ `10.1.1.50` อยู่ในวงเดียวกัน แต่เครื่อง A ยังไม่รู้ MAC ของมัน $\rightarrow$ ส่ง **ARP Broadcast** ถามหา `10.1.1.50` $\rightarrow$ DNS Server ตอบ MAC กลับมา
3. **DNS Query $\rightarrow$ DNS Answer:** เครื่อง A ส่งคำถามไปหา `10.1.1.50` ว่า `example.com` คือ IP อะไร $\rightarrow$ DNS ตอบกลับมาว่า **`23.227.38.65`**
4. **ส่ง HTTP GET (ไม่ต้อง ARP ใหม่แล้ว!):** เครื่อง A ส่ง HTTP GET ออกไปหา Router $\rightarrow$ Server B แล้วโหลดหน้าเว็บสำเร็จทันที เพราะ **ทั้งเครื่อง A และ Router จำ MAC ไว้ใน ARP Cache แล้ว**
   - *ทำไมรอบ HTTP GET ถึงไม่ต้องยิง ARP ใหม่?* เพราะตอนทำ `ping` ในขั้นที่ 1 **เครื่อง A** ได้จด `10.1.1.1 ↔ MAC Router` ลงใน ARP Cache (`arp -a`) ไว้แล้ว และ **Router** ก็จด `23.227.38.65 ↔ MAC Server B` ลงใน ARP Cache ของตัวเองไว้แล้วเช่นกัน — รอบเปิดเว็บจึงเปิดสมุดจำแล้วแปะ MAC ส่งต่อได้เลย ไม่ต้องตะโกน Broadcast ถามทั้งวงซ้ำ
   - *ทำไม ARP Cache ต้องมีวันหมดอายุ (ARP Timeout)?* ป้องกันกรณีอุปกรณ์ปลายทางเปลี่ยนการ์ด LAN (MAC เปลี่ยน) หรือเปลี่ยนเจ้าของ IP จึงตั้งเวลาลบรายการเก่าเมื่อไม่ได้ใช้งาน (ราว 2–20 นาที) แล้วค่อยยิง ARP ถามใหม่ · *(ช่องโหว่ OffSec: ARP Cache ยอมให้ ARP Reply ปลอมเขียนทับของเดิมได้ทันที $\rightarrow$ เกิด **ARP Poisoning / MITM**)*

#### ขั้นที่ 3: ส่องแผนที่ในสมอง Router (Cisco CLI)
- **`enable` $\rightarrow$ `show ip route`:** เปิดดู **Routing Table** เห็นว่า `10.1.1.0/24` ต่อตรงที่ `Gigabit0/0` และ `23.227.38.0/24` ต่อตรงที่ `Gigabit0/1`
- **`show bgp ipv4 unicast`:** ตัวอย่าง Router จริงบนอินเทอร์เน็ตที่ใช้โปรโตคอล **BGP** เก็บเส้นทางไปยังเครือข่ายทั่วโลกเป็นแสนๆ เส้นทาง
- **OSPF (Open Shortest Path First — Dynamic Routing ภายในองค์กร):**
  - **หน้าที่:** โปรโตคอลหาเส้นทางอัตโนมัติระหว่าง Router ภายในเครือข่าย/องค์กรเดียวกัน (**IGP / Link-State**) แทนการพิมพ์ Static Route ทีละเส้น
  - **กลไก:** Router ทุกตัวแลกเปลี่ยนใบแจ้งสถานะสาย (**LSA**) กันจนสร้าง **แผนที่เครือข่ายทั้งระบบ** เหมือนกัน แล้วใช้อัลกอริทึม **Dijkstra (SPF)** คำนวณหา **"เส้นทางที่เร็วที่สุด"** โดยวัดจาก **Cost (Bandwidth ของสาย)** *(ไม่ใช่นับจำนวน Hop แบบ RIP)*
  - **มุมมอง OffSec (`ip.proto == 89` · Multicast `224.0.0.5` / `224.0.0.6`):** หากแอดมิน **ไม่เปิด OSPF Authentication (MD5/SHA)** ผู้โจมตีที่เข้าถึงวง LAN ได้สามารถปลอมตัวเป็น Router เพื่อ **ฉีด Route ปลอม (OSPF Route Injection)** ดูด Traffic ทั้งองค์กรวิ่งผ่านเครื่องตัวเองได้ (MITM ระดับ Layer 3)

### 🧠 Feynman Takeaway & Reflection
#### 💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)
- **Switch = ถนนในหมู่บ้าน (Layer 2) · Router = ด่านชายแดน (Layer 3):** Switch อ่านเฉพาะ `MAC` (`CAM Table`) และส่งต่อ Broadcast ทั้งวง — Router ทำ **2 บทบาทในตัวเดียว** คือ **"แยกวง"** (กั้น Broadcast ไม่ให้ท่วมข้ามเครือข่าย) และ **"เชื่อมวง"** (อ่าน `IP` + `Routing Table` เพื่อส่งต่อข้าม Subnet)
- **Default Gateway = ป้อมยามทางออกหมู่บ้าน:** เครื่องลูกข่ายเช็ก `Subnet Mask` ก่อนเสมอ — ถ้าปลายทางอยู่คนละวง จะ **ไม่ยิง ARP หาปลายทาง** แต่ยิง ARP ถามหา **MAC ของ Default Gateway** เพื่อฝาก Router พาออกนอกวง
- **Hop-by-Hop Header Swapping:** ระหว่างวิ่งข้าม Router, **Layer 3 (`IP`) คงเดิม** *(ยกเว้น NAT)* แต่ **Layer 2 (`MAC`) ถูกถอดทิ้งและห่อใหม่ทุก Hop** พร้อมลดค่า **TTL ลง 1** เสมอ
- **DNS vs ARP (อย่าจำสลับ):** **DNS** แปลง `ชื่อเว็บ → IP` (`UDP 53`) · **ARP** แปลง `IP → MAC` (ในวง LAN) · และทั้งคู่มี Cache เพื่อไม่ต้องถามซ้ำทุกแพ็กเก็ต

#### ⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)
1. **ตั้ง Gateway ผิด = คุยใน LAN ได้ แต่ออกเน็ตไม่ได้:** เพราะการคุยใน Subnet เดียวกันวิ่งตรงผ่าน Switch ไม่ต้องพึ่ง Gateway แต่ถ้าออกนอกวงเมื่อไร Packet จะหาทางออกไม่เจอทันที
2. **ARP เชื่อคนง่าย + เขียนทับ Cache ได้ทันที:** ไม่มีระบบยืนยันตัวตน จึงเป็นจุดตั้งต้นของการโจมตี **ARP Poisoning / MITM** (หลอกเครื่องเหยื่อให้ส่ง Traffic ผ่านเครื่อง Attacker ก่อนออก Router)
3. **ICMP โดนบล็อกบ่อย (`ping` ไม่ติดไม่ได้แปลว่าเครื่องดับ):** แอดมินมักปิด ICMP Echo เพื่อซ่อนเครื่อง — ใน Nmap ต้องใช้ **`-Pn`** เพื่อข้าม Host Discovery แล้วสแกนพอร์ตตรงๆ

---

## Module 03: TCP 3-Way Handshake Deep Dive
- **Status:** ✅ Complete
- **Core Concept:** กลไกการเชื่อมต่อระดับ Transport Layer (Layer 4): `SYN` $\rightarrow$ `SYN-ACK` $\rightarrow$ `ACK`, การนับ Sequence/ACK แบบ 1 Byte = 1 Number, การต่อรอง TCP Options (`Window Scale`, `MSS`, `SACK`), และการใช้ Wireshark วิเคราะห์คอขวด/ปัญหาเครือข่าย

### 🧭 ทำไมต้องเริ่มวิเคราะห์ปัญหาที่ Layer 4 (TCP)?
- **แบ่งครึ่ง OSI Model เพื่อแยกจำเลย:**
  - ถ้า **TCP สุขภาพดี** (ไม่มี Retransmission, Out-of-Order, Zero Window, หรือ Delay ผิดปกติ) $\rightarrow$ ปัญหามักอยู่ที่ **Application Layer** (L5–L7)
  - ถ้า **TCP มีปัญหา** (มี Retransmission / Packet Loss / Window เต็ม) $\rightarrow$ ให้ไล่ลงไปดู **Network Layer** (L3/L2: Router, Switch, Firewall, สายสัญญาณ)

### 📝 The Three-Way Handshake & Data Flow (Frame 1–12)
> **กฎ 2 ข้อให้อ่านง่ายสุด:** **`Seq`** = เลขไมล์ของ **"คนส่ง"** · **`Ack`** = เลขไมล์ล่าสุดของ **"ฝั่งตรงข้าม"** (ตรงกันเป๊ะ 100% เสมอ)

```text
  Client (C)                                                Server (S)
  [ไมล์ C = 0]                                               [ไมล์ S = 0]
      │                                                           │
   (1)│── [SYN] (ส่ง 0 bytes, ไบต์ผี +1) ───────────────────────────►│
      │   • Seq_C = 0  (ใช้ไมล์ C)                                  │
      │   • Ack   = 0  (ยังไม่รู้ไมล์ S)                               │
      │   ➔ จบข้อนี้ ไมล์ C ขยับเป็น 1                                 │
      │                                                           │
   (2)│◄─ [SYN, ACK] (ส่ง 0 bytes, ไบต์ผี +1) ───────────────────────│
      │                      • Seq_S = 0 (ใช้ไมล์ S)                │
      │                        • Ack = 1 (ตรงกับไมล์ C ที่บวกแล้วใน 1) │
      │                          ◄─ จบข้อนี้ ไมล์ S ขยับเป็น 1          │
      │                                                           │
   (3)│── [ACK เปล่า] (ส่ง 0 bytes, ไม่บวก) ────────────────────────►│
      │   • Seq_C = 1  (ใช้ไมล์ C ที่บวกแล้วใน 1)                      │
      │   • Ack   = 1  (ตรงกับไมล์ S ที่บวกแล้วใน 2)                   │
      │   ➔ Empty ACK ไมล์ C ยังเป็น 1 เหมือนเดิม                      │
      │                                                           │
  ────┴═══ เริ่มส่งข้อมูลจริง (HTTP) ═══════════════════════════════════┴────
      │                                                           │
   (4)│── [HTTP GET /online] (ส่ง 501 bytes) ─────────────────────►│
      │   • Seq_C = 1  (ใช้ไมล์ C)                                  │
      │   • Ack   = 1  (ไมล์ S ยังอยู่ที่ 1)                            │
      │   ➔ ส่ง 501 bytes ไมล์ C ขยับเป็น 1 + 501 = 502              │
      │                                                           │
   (5)│◄─ [ACK เปล่า] (ส่ง 0 bytes, ไม่บวก) ─────────────────────────│
      │                      • Seq_S = 1 (ใช้ไมล์ S)                │
      │                      • Ack = 502 (ตรงกับไมล์ C ที่บวกแล้วใน 4) │
      │                      ◄─ Empty ACK ไมล์ S ยังเป็น 1           │
      │                                                           │
   (6)│◄─ [HTTP 200 OK] (ส่ง 534 bytes) ───────────────────────────│
      │                      • Seq_S = 1 (ใช้ไมล์ S)                │
      │                      • Ack = 502 (ย้ำไมล์ C ตัวเดิม)          │
      │                      ◄─ ส่ง 534 bytes ไมล์ S ขยับเป็น 535     │
      │                                                           │
   (7)│── [ACK เปล่า] (ส่ง 0 bytes, ไม่บวก) ────────────────────────►│
      │   • Seq_C = 502 (ใช้ไมล์ C ที่บวกแล้วใน 4)                     │
      │   • Ack   = 535 (ตรงกับไมล์ S ที่บวกแล้วใน 6)                  │
      │                                                           │
   (8)│◄─ [HTTP Continuation] (ส่ง 1186 bytes) ────────────────────│
      │                      • Seq_S = 535 (ใช้ไมล์ S)              │
      │                      ◄─ ไมล์ S ขยับเป็น 535 + 1186 = 1721    │
      │                                                           │
   (9)│◄─ [HTTP Continuation] (ส่ง 5 bytes) ───────────────────────│
      │                      • Seq_S = 1721 (ใช้ไมล์ S)             │
      │                      ◄─ ไมล์ S ขยับเป็น 1721 + 5 = 1726      │
      │                                                           │
  (10)│── [ACK เปล่า] (ส่ง 0 bytes, ไม่บวก) ────────────────────────►│
      │   • Seq_C = 502 · Ack = 1726 (ตรงกับไมล์ S ใน 9)            │
      │                                                           │
  (11)│── [GET /favicon.ico] (ส่ง 439 bytes) ─────────────────────►│
      │   • Seq_C = 502 (ใช้ไมล์ C) · Ack = 1726                    │
      │   ➔ ส่ง 439 bytes ไมล์ C ขยับเป็น 502 + 439 = 941            │
      │                                                           │
  (12)│◄─ [ACK เปล่า] (ส่ง 0 bytes, ไม่บวก) ─────────────────────────│
      │                     • Seq_S = 1726 (ใช้ไมล์ S)              │
      │                     • Ack = 941 (ตรงกับไมล์ C ที่บวกแล้วใน 11)│
```
- **สรุปการเดินเลขไมล์:** ฝั่ง **C** เดิน `0 → 1 → 502 → 941` · ฝั่ง **S** เดิน `0 → 1 → 535 → 1721 → 1726` (ส่วน `Ack` แค่เอาเลขไมล์ล่าสุดของอีกฝั่งมาทวนให้ฟัง)
- **ทำไมขั้นที่ 3 ถึงเป็น `Seq=1, Ack=1` ทั้งคู่? (อย่าสับสนเลข Relative `0`):**
  - กฎตายตัวคือ **`Seq` = เลขฝั่งตัวเอง · `Ack` = เลขของอีกฝั่ง `+1`**
  - ที่เห็น `1` เหมือนกันในขั้นที่ 3 เพราะ Wireshark แปลงเลขเริ่มต้นของทั้ง 2 ฝั่งให้เป็น `0` เหมือนกัน:
    1. **`Seq = 1`** ของ Client มาจาก `Seq` ของ **Client เอง** (`0` ในขั้นที่ 1) + ไบต์ผี `1`
    2. **`Ack = 1`** ที่ Client ส่งกลับ มาจาก `Seq` ของ **Server** (`0` ในขั้นที่ 2) + ไบต์ผี `1` *(เพื่อยืนยันว่า Client ได้รับ `SYN` ของ Server แล้ว)*
  - *ดูเลข Raw จริงจะเห็นชัดว่าคนละชุด:* Client ส่ง `Seq=1779687414` (จาก `...7413 + 1`) และ `Ack=2058055107` (จาก `...5106 + 1` ของ Server)
- **4-Tuple & Stream Index:** Wireshark แยกแต่ละ TCP Conversation ด้วย **4-Tuple** (`Src IP`, `Src Port`, `Dst IP`, `Dst Port`) และกำหนดเลข `tcp.stream` (เริ่มที่ `0`)
  - **Ephemeral Port:** ฝั่ง Client สุ่มใช้ Port เลขสูง (เช่น `54846`) เพื่อแยก Session ส่วนฝั่ง Server รอรับที่ Well-known Port (เช่น `80`)
- **ทำไมต้องเรียกว่า `SYN` (Synchronize)?**
  - ทั้ง 2 ฝั่งต่างสุ่ม **ISN (Initial Sequence Number)** ของตัวเองขึ้นมา (เป็นตัวเลขขนาดใหญ่) เพื่อแจ้งอีกฝั่งว่า *"ทิศทางของฉันจะเริ่มนับ Byte จากเลขนี้"*
  - Wireshark ช่วยแปลงเป็น **Relative Sequence Number (เริ่มที่ `0`)** ให้อ่านง่าย (ค่า `[...]` ในวงเล็บเหลี่ยมคือข้อมูลที่ Wireshark คำนวณช่วย ไม่ได้อยู่ใน Header จริง)
  - **Ghost Byte (+1) vs ไบต์จริง (`Len`) & จังหวะการบวกขาส่ง–ขารับ:**
    - **แยก 3 ค่า Length ใน Wireshark (อย่าจำสลับ):**
      1. `Frame ... bytes on wire` (`78` ใน `SYN` / `74` ใน `SYN-ACK`) = ขนาดรวมทั้งแพ็กเก็ต (`Ethernet 14 + IP 20 + TCP Header + Payload`)
      2. `Header Length` (`44 bytes` = `1011` คือ `11×4` ใน `SYN` / `40 bytes` = `1010` คือ `10×4` ใน `SYN-ACK`) = ขนาดเฉพาะ **หัวซอง TCP** *(ไม่เอาไปบวก `Seq`)*
      3. `Len` / `[TCP Segment Len]` = ขนาด **ข้อมูลจริง (Payload)** ข้างใน *(ตัวนี้แหละที่เอาไปบวก `Seq`)*
    - **ไบต์จริง (`Len > 0`):** ส่ง Payload `501` bytes จาก `Seq=1` $\rightarrow$ **ขาส่ง** บวกตัวนับรอไว้เลย `1 + 501 = 502` · **ขารับ** เมื่อได้รับครบก็บวก `1 + 501 = 502` ส่งกลับในช่อง `Ack=502` (*"ได้ครบ 501 bytes แล้ว ส่ง 502 มาได้เลย"*)
    - **ไบต์ผี (`Ghost Byte +1`):** เฉพาะ **`SYN`** และ **`FIN`** ที่มี `Len = 0` (ไม่มีข้อมูลจริง) ระบบจะแกล้งบวก `+1` ทั้งขาส่ง (`[Next Sequence Number: 1]`) และขารับ (`Ack = 1`) เพื่อพิสูจน์ว่าอีกฝั่งได้ยินคำสั่งเปิด/ปิดท่อแล้ว
    - **ตัวอย่างจริงเทียบครบ 3 ขา (`SYN` Frame 1 $\rightarrow$ `SYN-ACK` Frame 2 $\rightarrow$ `ACK` Frame 3):**
      
      | รายการ | Frame 1: `SYN` (C $\rightarrow$ S) | Frame 2: `SYN-ACK` (S $\rightarrow$ C) | Frame 3: `ACK` (C $\rightarrow$ S) |
      |---|---|---|---|
      | **Port** | `54846` $\rightarrow$ `80` | `80` $\rightarrow$ `54846` | `54846` $\rightarrow$ `80` |
      | **Seq (raw / rel)** | `1779687413` (`0`) | `2058055106` (`0`) | **`1779687414` (`1`)** *(+1 จาก `SYN`)* |
      | **Ack (raw / rel)** | `0` (`0`) | **`1779687414` (`1`)** *(C `+1`)* | **`2058055107` (`1`)** *(S `+1`)* |
      | **Next Seq (rel)** | `1` *(+1 ไบต์ผี `SYN`)* | `1` *(+1 ไบต์ผี `SYN`)* | **`1` *(เท่าเดิม! Empty ACK ไม่มีไบต์ผี)*** |
      | **Flags** | `0x002 (SYN)` | `0x012 (SYN, ACK)` | `0x010 (ACK)` |
      | **Header Len / Win** | `44 B` / `Win 65535` | `40 B` / `Win 65535` | `32 B` *(เหลือแค่ `Timestamps`)* / `2052 × 64 = 131,328` |
    - **ตัวอย่าง Data Flow จริงหลัง Handshake (Frame 4–12):**
      
      | Frame | ทิศทาง | ชนิด / Flags | `Seq` (rel) | `Len` | `Next Seq` | `Ack` (rel) | คำอธิบาย |
      |---|---|---|---|---|---|---|---|
      | **4** | C $\rightarrow$ S | `HTTP GET /online` (`0x018 PSH, ACK`) | `1` | `501` | `502` | `1` | เริ่มส่งข้อมูลจริงที่ `Seq=1` (`PSH` บอกให้รีบส่งขึ้น App ทันที) |
      | **5** | S $\rightarrow$ C | `Empty ACK` (`0x010 ACK`) | `1` | `0` | **`1`** | **`502`** | Server ยืนยันรับครบ `501 bytes` (`Empty ACK` ไม่บวก `Seq` ตัวเอง) |
      | **6** | S $\rightarrow$ C | `HTTP 200 OK` (`PSH, ACK`) | **`1`** | `534` | `535` | **`502`** | Server ส่งหน้าเว็บเริ่มที่ `Seq=1` · `Ack=502` ซ้ำเดิมเพราะ Client ยังไม่ได้ส่งเพิ่ม *(ไม่ใช่ Duplicate ACK)* |
      | **7** | C $\rightarrow$ S | `Empty ACK` (`0x010 ACK`) | `502` | `0` | `502` | **`535`** | Client ยืนยันรับ `534 bytes` ครบแล้ว (`1 + 534 = 535`) |
      | **8** | S $\rightarrow$ C | `HTTP Continuation` | `535` | `1186` | `1721` | `502` | Server ส่งข้อมูลหน้าเว็บก้อนที่ 2 ต่อ (`535 + 1186 = 1721`) |
      | **9** | S $\rightarrow$ C | `HTTP Continuation` | `1721` | `5` | `1726` | `502` | Server ส่งข้อมูลปิดท้ายอีก `5 bytes` (`1721 + 5 = 1726`) |
      | **10** | C $\rightarrow$ S | `Empty ACK` (`0x010 ACK`) | `502` | `0` | `502` | **`1726`** | Client ยืนยันรับครบถึง `1726` (`Empty ACK` ไมล์ C ยังอยู่ที่ `502`) |
      | **11** | C $\rightarrow$ S | `GET /favicon.ico` (`0x018 PSH, ACK`) | `502` | `439` | **`941`** | `1726` | Browser ขอไอคอนเว็บเพิ่มหลังคิดอยู่ ~`215 ms` (`502 + 439 = 941`) |
      | **12** | S $\rightarrow$ C | `Empty ACK` (`0x010 ACK`) | `1726` | `0` | `1726` | **`941`** | Server ยืนยันรับ Frame 11 แล้ว *(ใน Wireshark จะขึ้น `→` ที่ 11 และ `✓` ที่ 12)* |
    - **ทำไม `Empty ACK` ห้ามบวก `+1`?** เพราะ `Empty ACK` เป็นเพียงคำยืนยันว่า *"ได้รับแล้ว"* ไม่ได้ส่งข้อมูลจริง (`Len = 0`) — หากบวก `+1` ทุกรอบที่ตอบรับ เลข `Seq` ของข้อมูลจริงจะกระโดดข้ามเลขไปเรื่อยๆ จนฝั่งรับนึกว่า Packet หาย (เช่น Frame 3 ไม่บวก `1` จึงส่ง Frame 4 เริ่มที่ `Seq=1` ได้พอดี และ Frame 5 ไม่บวก Frame 6 จึงส่งเริ่มที่ `Seq=1` ได้พอดี)
    - **Send Buffer & Retransmission:**
      - ฝั่งส่งจะเก็บสำเนาข้อมูลที่ส่งออกไปแล้วไว้ใน **Send Buffer** เสมอ (เพราะ App ชั้นบนโยนข้อมูลลงมาแล้วไม่ได้เก็บต้นฉบับไว้) จนกว่าจะได้ `ACK` กลับมาจึงลบทิ้งได้ (เช่น Frame 12 ตอบ `Ack=941` $\rightarrow$ Client ลบ `439 bytes` ของ Frame 11 ออกจาก Send Buffer)
      - **กรณีส่งไม่ถึง / ไม่ได้ `ACK` กลับ:** เมื่อ **Retransmission Timer** หมดเวลา TCP จะหยิบสำเนาจาก Send Buffer ส่งซ้ำ (**ใน Wireshark จะขึ้นแถบสีดำ/แดงว่า `[TCP Retransmission]`**) — และหากหายติดๆ กันหลายครั้ง Send Buffer จะค้างเต็ม จนส่งผลให้หน้าเว็บหมุนติ้วๆ / เน็ตหน่วง / ดาวน์โหลดค้าง
    - **Empty ACK:** แพ็กเก็ตที่มี `TCP Segment Length = 0` และเปิดแค่ธง `ACK` มีหน้าที่ยืนยันการรับข้อมูลเท่านั้น (ไม่ได้ส่ง Payload ใหม่ และ **ไม่มีไบต์ผี `+1`**)
    - **Multi-Packet Flight + Cumulative ACK:** หากข้อมูลก้อนใหญ่กว่า `MSS` (เช่น TLS Client Hello `1,793 bytes`) จะถูกหั่นส่งรวดเดียวหลายแพ็กเก็ตติดกัน (`1,448` + `345` bytes) แล้วฝั่งรับสามารถส่ง **`Ack` เดียว (`Ack = 1794`)** ยืนยันรวบทีเดียวได้ (ไม่ต้องส่ง `ACK` แยกทุกซอง)
    - **กฎเหล็กของเลข `Ack`:** `Ack` **มีแต่เดินหน้า ห้ามถอยหลัง** — หากเห็นเลข `Ack` ถอยกลับไปเลขที่เคยรับแล้ว แปลว่ามี Out-of-Order หรือความผิดปกติในท่อต้องไล่ตรวจทันที
    - **แยก Stream 2 ทิศทาง:** เลข `Seq` ของ Client→Server กับ Server→Client **เป็นอิสระต่อกันโดยสิ้นเชิง** ห้ามนำมาบวกลบข้ามฝั่งกัน
- **วิชามาร Raw Sequence Number (Multi-Point Capture):** ถ้าต้องจับ Packet ข้ามอุปกรณ์ที่ทำ **NAT/PAT** (IP และ Port เปลี่ยนกลางทาง) ให้กรองด้วย **Raw Sequence Number** แทน เพราะเลขนี้มักรอดผ่าน NAT ไปได้เหมือนเดิม

### 🚩 TCP Flags & Header Length
- **Header Length (4-bit field):** TCP Header พื้นฐานยาว `20 bytes` แต่ใน `SYN` / `SYN-ACK` ต้องแนบ **TCP Options** (เช่น `24 bytes` ใน Frame 1 $\rightarrow$ รวมเป็น `44 bytes`)
  - *เพดานของ TCP:* ช่อง `Header Length` มีขนาดแค่ **4 bits** (เลขสูงสุดคือ `15 × 4 = 60 bytes` $\rightarrow$ ใส่ Options ได้มากสุด **`40 bytes`** เท่านั้น) ทำให้เพิ่มฟีเจอร์ใหม่ๆ ใน TCP แทบไม่ได้แล้ว และเป็นเหตุผลหนึ่งที่โลกเว็บเริ่มขยับไปใช้ **`QUIC` (HTTP/3)** แทน
- **TCP Flags ทั้งหมด 10 ช่อง (รวม 12 บิต เรียงตาม Wireshark จากบนลงล่าง):**
  *(5 ช่องบนเจอน้อยในงานทั่วไป · **5 ช่องล่างใช้จริงตลอดเวลา** ทั้ง Pentest / Blue Team / Network / Dev)*
  
  | ลำดับ / ชื่อ Flag | ตำแหน่งบิต (12-bit) | Hex (เฉพาะตัว) | หน้าที่หลัก | มุมมองการใช้งาน & OffSec |
  |---|---|---|---|---|
  | 1. `Reserved` *(3 bits)* | `000. .... ....` | — | สำรองไว้ในมาตรฐาน | ปกติเป็น `000` เสมอ *(ไม่ค่อยเจอ)* |
  | 2. `Nonce (NS)` | `...0 .... ....` | `0x100` | ป้องกันการซ่อน ECN | เจอน้อยมากในงานทั่วไป |
  | 3. `CWR` *(Congestion Window Reduced)* | `.... 0... ....` | `0x080` | แจ้งว่าลด Congestion Window แล้ว | เจอน้อยมากในงานทั่วไป |
  | 4. `ECN-Echo (ECE)` | `.... .0.. ....` | `0x040` | แจ้งเตือนสายแออัดโดยไม่ทิ้ง Packet | เจอน้อยมากในงานทั่วไป |
  | 5. `Urgent (URG)` | `.... ..0. ....` | `0x020` | ชี้ข้อมูลด่วนร่วมกับ Urgent Pointer | เจอน้อยมากในงานทั่วไป |
  | **6. `ACK`** *(Acknowledgment)* | `.... ...0 ....` | **`0x010`** | ยืนยันการรับข้อมูล (`Ack` มีผล) | เปิดค้างแทบทุกแพ็กเก็ตยกเว้น `SYN` ตัวแรกสุด |
  | **7. `PSH`** *(Push)* | `.... .... 0...` | **`0x008`** | รีบดันข้อมูลขึ้น App ทันที (ไม่ต้องรอเต็ม Buffer) | เจอทุกครั้งที่มีการส่ง Payload จริง (เช่น `HTTP GET` / `200 OK` = `0x018`) |
  | **8. `RST`** *(Reset)* | `.... .... .0..` | **`0x004`** | ตัดการเชื่อมต่อฉับพลัน (ไม่รอปิดดีๆ) | Port ปิด, Firewall บล็อก, หรือ Nmap ยิงตัดจบใน `-sS` |
  | **9. `SYN`** *(Synchronize)* | `.... .... ..1.` | **`0x002`** | ขอเริ่มเชื่อมต่อ & ซิงก์ `ISN` | ใช้ใน 3-Way Handshake และ **Nmap SYN Scan (`-sS`)** |
  | **10. `FIN`** *(Finish)* | `.... .... ...0` | **`0x001`** | ขอปิดการเชื่อมต่ออย่างสุภาพ | มี **ไบต์ผี `+1`** เหมือน `SYN` · ใช้ใน **Nmap FIN Scan (`-sF`)** |
  - **วิธีบวกเลข Hex เอง:** เอาค่าบิตที่เปิดมาบวกกัน เช่น `SYN + ACK` = `0x002 + 0x010` = **`0x012`** · `PSH + ACK` = `0x008 + 0x010` = **`0x018`** *(Wireshark ย่อให้ดูในบรรทัด `[TCP Flags: ··········S·]`)*
- **กฎของ `ACK` Flag:** แพ็กเก็ตแรกสุด (`SYN`) เท่านั้นที่ไม่เปิด `ACK` (`Ack=0`) — หลังจากนั้น **แทบทุกแพ็กเก็ตตลอดอายุ Connection จะเปิด `ACK` Bit เสมอ** (ยกเว้นบางเคสเช่น `RST` เปล่า)
- **ทริคสร้าง Filter ใน Wireshark (Built-in Cheat Sheet):** กาง TCP Header แล้วคลิกเลือกฟิลด์/บิต Flag ตัวที่ต้องการ $\rightarrow$ **ดูมุมล่างซ้ายของหน้าต่าง Wireshark** จะบอกชื่อฟิลด์ให้ทันที (เช่น `tcp.flags.syn`, `tcp.seq_raw`) เพื่อนำไปพิมพ์ `tcp.flags.syn == 1` ด้านบน *(กรองได้ทั้ง `SYN` และ `SYN-ACK`)*

### ⚙️ TCP Options — "Big 3" (ประกาศเฉพาะใน `SYN` / `SYN-ACK` เท่านั้น!)
> **⚠️ กฎทอง:** **"Big 3"** (`MSS`, `Window Scale`, `SACK Permitted`) เป็นการ **ประกาศ (Advertise)** สิ่งที่ตัวเองรองรับเฉพาะใน **`SYN` / `SYN-ACK`** เท่านั้น *(ไม่ได้เรียกว่าต่อรอง/Negotiate เพราะแต่ละฝั่งแค่ประกาศของตัวเอง แล้วทั้งคู่ต้องรองรับจึงจะเปิดใช้ `Window Scale` / `SACK` ได้ — พอเข้า Frame 3–4 เหลือแค่ `Timestamps` 12 bytes)* · ดังนั้นถ้าจับ PCAP **ไม่ติด 3-Way Handshake** จะวิเคราะห์ผิดพลาดได้ง่าย!

1. **Window Size & Window Scaling ("ขนาดถังรับน้ำ" — ตัวกำหนดความเร็วสูงสุด):**
   - **Receive Window (`Win`):** เปรียบเหมือน **"ขนาดถังรับน้ำ"** ที่ฝั่งรับบอกฝั่งส่งว่า *"ส่งน้ำรัวๆ มาค้างในท่อได้มากสุดเท่านี้ก่อนนะ แล้วรอฉันเทน้ำลงสระ (Application) และส่ง ACK กลับไปก่อน"*
   - **ข้อจำกัดยุค 80 (RFC 793):** ช่อง Window Size ใน Header มีขนาดแค่ **2 Bytes** (สูงสุด `65,535 bytes` ~64 KB) — ถ้าอยู่ข้ามทวีปที่มี Latency สูง ต้องรอ Round-Trip ทุกๆ 64 KB ทำให้เน็ตช้ามาก
   - **Window Scale (`Shift Count`):** แทนที่จะส่งตัวคูณตรงๆ (ซึ่ง 1 byte ใส่ได้แค่ `255`) TCP เก็บเป็น **เลขชี้กำลัง (Bit Shift)** $2^{\text{Shift Count}}$ (`0–14` = คูณได้สูงสุด $2^{14} = 16,384$ เท่า $\rightarrow$ ขยายถังได้ถึง **~1 GB**!)
     - *ตัวอย่างจริง:* Client ส่ง `Shift=6` ($2^6 = \times 64$), Server ส่ง `Shift=9` ($2^9 = \times 512$ เพราะ Server มี RAM เยอะกว่า) — **ทั้ง 2 ฝั่งไม่จำเป็นต้องใช้ Shift เท่ากัน**
   - **ทำไมใน Frame 1 (`SYN`) และ Frame 2 (`SYN-ACK`) ยังเห็น `[Calculated window size: 65535]` (ยังไม่คูณ)?**
     - กฎของ TCP กำหนดว่าค่า `Window` ใน **`SYN` และ `SYN-ACK` ห้ามคูณ** (เป็นแค่รอบเสนอ/ตอบรับว่าใช้ได้ไหม) — จะเริ่มคูณจริงตั้งแต่ **Frame 3 (`ACK`) เป็นต้นไป** (`2052 × 64 = 131,328 bytes`)
     - *IoT / Legacy Device:* หากปลายทาง (เช่น IoT/เครื่องพิมพ์เก่า) ไม่ส่ง `Window Scale` กลับมาใน `SYN-ACK` ทั้ง 2 ฝั่งจะ **ปิดการใช้ Window Scale ทันที**
   - **กับดัก Wireshark:** ถ้าเห็น `Win=131` อย่าเพิ่งตกใจว่าบัฟเฟอร์เล็ก! ถ้ามี `Shift=9` ค่าจริง (`Calculated Window Size`) คือ $131 \times 512 \approx 67\text{ KB}$ — ให้คลิกขวาเพิ่มคอลัมน์ **`Calculated window size`** เสมอ
   - **ทำไมค่า `Win` ขยับขึ้น–ลงตลอดเวลา? (ห้องพักสินค้า vs คนหยิบของ):**
     - **TCP Buffer = ห้องพักสินค้าชั่วคราว (`131,328 bytes`)** · **Browser/App = คนมาหยิบของไปแสดงผล**
     - จังหวะที่ Server ส่งของเข้าห้อง TCP ต้องรีบส่ง `ACK` กลับทันที (กัน Server นึกว่าหาย) — แต่ถ้าตอนส่ง `ACK` นั้น **Browser ยังมาหยิบของออกไปไม่หมด** (เหลือค้างในห้องนิดหน่อย เช่น `512 bytes`) TCP จะรายงานที่ว่างที่เหลือจริง (`130,816`) แล้วพอ Browser หยิบออกไปหมดในเสี้ยววินาทีถัดมา เลข `Win` ก็จะ **เด้งกลับไปเต็ม `131,328` เหมือนเดิม** *(ปกติ 100% และ OS ยังขยายเพดานเองได้ถึงหลัก MB–GB หากโหลดไฟล์ใหญ่ต่อเนื่อง)*
   - **Zero Window (`Win=0`):** สัญญาณอันตราย! แปลว่า **Browser/App ค้างไม่ยอมมาหยิบของ** จนห้องพักสินค้าเต็ม 100% (ที่ว่างเหลือ `0`) ฝั่งส่งต้องหยุดส่งทันที $\rightarrow$ เกิดอาการดาวน์โหลดค้าง/แอปอืด
2. **MSS (Maximum Segment Size — "ขนาดแก้วน้ำต่อ 1 แพ็กเก็ต"):**
   - การประกาศขนาด Payload สูงสุดต่อ 1 Segment ที่รับได้ (เช่น Client `1460 bytes` เพื่อไม่ให้เกิน `1500 MTU`, Server `1440 bytes`) — **เป็นการประกาศฝ่ายเดียว (Advertisement)** ไม่จำเป็นต้องเท่ากันทั้งสองฝั่ง
   - *จำเทียบคู่กัน:* ส่งน้ำได้ทีละหลายแก้วรวมกันไม่เกิน **ถัง (`Window Size`)** โดยแต่ละแก้วห้ามใหญ่เกิน **`MSS`**
3. **SACK (Selective Acknowledgment) & NOP (Padding):**
   - **SACK ("ขอซ่อมเฉพาะก้อนที่หาย"):** ปกติถ้าส่งมา 5 ก้อน (`#1–#5`) แล้ว **`#2` หาย** แบบเก่าจะบอกไม่ได้ว่า `#3–#5` ถึงแล้ว อาจต้องส่งซ้ำยกแผง — แต่ถ้าเปิด `SACK` เครื่องรับจะบอกได้ว่า *"ยังรอ `#2` แต่ `#3–#5` ได้ครบแล้ว"* เพื่อส่งซ่อมแค่ `#2` ก้อนเดียว (**ต้องรองรับทั้ง 2 ฝั่ง** ใน `SYN` และ `SYN-ACK` คู่กันจึงจะใช้งานได้)
   - **No-Operation (`NOP`):** ตัวคั่นว่างขนาด 1 byte ใช้จัดความยาวของ Options ให้หารด้วย `4` ลงตัว — *ทำไมต้องหาร 4 ลงตัว?* เพราะช่อง `Header Length` นับเป็นหน่วยละ `4 bytes` แต่ `Window Scale` ยาวแค่ **`3 bytes`** (`Length: 3`) จึงต้องใส่ `NOP` 1 byte (`1 + 3 = 4 bytes`) เพื่อปัดเศษให้ลงตัวครับ

### 💻 Wireshark Pro Tips & Display Filters
- **ตั้งค่า Wireshark Profile & คอลัมน์แนะนำ (วิธีทำเร็ว: ลากฟิลด์จากหน้าต่างล่างขึ้นไปวางบนแถบคอลัมน์ด้านบนได้เลย):**
  1. **`Time Display Format`:** ตั้งเป็น **`Seconds Since First Captured Packet`** *(ให้ Packet แรกเริ่มที่ `0.000000`)*
  2. **`Delta time displayed`:** ดู **Initial RTT (`IRTT`)** จาก `SYN` $\rightarrow$ `SYN-ACK` (เช่น `20 ms` = Server อยู่ไม่ไกล, และ `ACK` ตามมาใน `59 µs` = รู้เลยว่าจับ PCAP จากฝั่ง **Client**)
  3. **`TCP Segment Length`:** ลากจาก `TCP Segment Len` ขึ้นไปวาง — ดูขนาด Payload จริงไม่รวม Header (แยก `Empty ACK` ได้ทันที และลบคอลัมน์ `Length` เดิมออกได้)
  4. **`IP TTL`:** ลากจาก `Time to Live` ใน IP Header ขึ้นไปวาง — เช็กจำนวน Hop และ OS ของฝั่งส่งได้ทันที
  5. **`Calculated window size`:** ดูขนาด Receive Window จริงหลังคูณ Shift Count
  6. *จัดระเบียบหน้าจอ:* คลิกขวาซ่อน/ลบคอลัมน์ที่ไม่เกี่ยวกับงานปัจจุบันออก (เช่น `VLAN ID`) เพื่อไม่ให้รกตา
- **เช็กลิสต์ 3 วินาทีในการสแกน Handshake & แยกจำเลย (`IRTT` vs `App Response Time`):**
  1. **กวาดตามอง `Big 3 Options`:** เช็กว่าเปิด `MSS`, `Window Scale`, `SACK Permitted` ครบไหม *(ถ้าไม่ประกาศ `MSS` จะร่วงไปใช้ค่าเริ่มต้น `536 bytes` แทนที่จะเป็น `1,460 bytes` ทำให้ต้องซอยซองส่งถี่ขึ้นเกือบ 3 เท่า เปลือง Header และส่งข้อมูลช้าลง · ขาด `Window Scale` ความเร็วตันที่ `64 KB` · ขาด `SACK` เวลา Packet หายจะซ่อมช้า)*
  2. **เช็ก `IRTT` (Initial RTT):** ดู `Delta time` ของ `SYN` $\rightarrow$ `SYN-ACK` หรือค่า `[IRTT]` ใน `[SEQ/ACK analysis]` *(ผลรวมเวลา 3 ขาของ Handshake)* = **ความหน่วงของเครือข่าย (Network Latency)** เช่น `130 ms` ข้ามมหาสมุทร = ปกติ, แต่ถ้าอยู่ตึกเดียวกัน = **เน็ตมีปัญหา**
  3. **เช็ก `App Response Time`:** เวลาหลังฝั่งส่งยิงคำขอจบจนถึงแพ็กเก็ตตอบกลับแรกจาก Server (เช่น `27 ms`) = **เวลาประมวลผลของ App/Server** *(ถ้า `IRTT` ปกติ แต่ตัวนี้พุ่งเป็นหลายวินาที แปลว่า **Server/Database ช้า ไม่ใช่เน็ตช้า!**)*
  4. **เช็ก `Ingress IPTTL` (ขาเข้า) ใน `SYN-ACK`:** เช่นเห็น `TTL = 54` (เริ่มจาก `64`) = ผ่าน Router / Layer 3 Switch มา `64 - 54 = 10 hops` *(ดูได้เฉพาะขาเข้าหาเครื่องเรา)*
- **ลำดับก่อนจับมือ (`DNS` $\rightarrow$ `SYN`) & ฟิลเตอร์ดึงค่าข้ามแพ็กเก็ต (`${field}`):**
  - ก่อนส่ง `SYN` เปิด TCP Connection เครื่องต้องยิง **DNS Query** (`UDP 53`) ไปถามหา IP ก่อนเสมอ (`A record` = ขอ IPv4, `HTTPS record` = ข้อมูลเสริมสำหรับ HTTPS/HTTP3)
  - คลิกที่แพ็กเก็ต DNS Answer แล้วพิมพ์ **`ip.addr == ${dns.a}`** ในช่อง Display Filter $\rightarrow$ Wireshark จะดูดเอา IP จากแพ็กเก็ต DNS นั้นมาสร้างฟิลเตอร์กรองดู **TCP Conversation ทั้งหมด** ของเว็บปลายทางให้ทันที *(กดปุ่ม `+` ขวาบนเซฟเป็นปุ่มลัดชื่อ **`extract_IP_DNS`** ไว้ใช้ซ้ำได้ตลอด)*
- **กราฟเช็กอาการ Window ตก:** เมนู **`Statistics` $\rightarrow$ `TCP Stream Graphs` $\rightarrow$ `Window Scaling`** ใช้พล็อตดูกราฟว่าช่วงไหนที่ Window Size ร่วงลงหรือแตะ `Zero Window (0)`
- **IP TTL (Time to Live) คืออะไร & ใช้ทำอะไรได้บ้าง:**
  - **กลไกกันแพ็กเก็ตวิ่งวนลูป (Anti-Loop):** TTL คือ **"อายุขัย"** ใน IP Header (Layer 3) — ทุกครั้งที่แพ็กเก็ตวิ่งผ่าน Router 1 ตัว (1 Hop) ค่า TTL จะ **ลดลง 1 (`-1`) เสมอ** (ไม่มีวันเพิ่มขึ้น) หากลดเหลือ `0` Router จะทิ้งแพ็กเก็ตทันทีและส่ง `ICMP Time Exceeded` กลับ (นี่คือหลักการที่ `traceroute` ใช้)
  - **ค่าเริ่มต้นมาตรฐานของแต่ละระบบปฏิบัติการ (OS Fingerprinting):**
    - **`64`** = Linux / macOS / Unix (เช่นใน `SYN` ของเครื่อง Client)
    - **`128`** = Windows
    - **`255`** = อุปกรณ์เครือข่าย (Cisco / Router) หรือ Server บางรุ่น
  - **วิธีอ่านใน Wireshark (`TTL: 238` $\rightarrow$ `255 - 238 = 17 hops`):**
    - เพราะค่า TTL มีแต่ลดลง ไม่มีวันเพิ่ม — เมื่อเห็น `238` (สูงกว่า `64` และ `128`) ค่าเริ่มต้นเดียวที่เป็นไปได้คือ **`255`** แปลว่าขากลับวิ่งผ่าน **Router 17 ตัว (`255 - 238 = 17 hops`)**
    - *Switch ระดับ Layer 2 ไม่นับเป็น Hop* เพราะไม่อ่าน/แก้ IP Header *(ยกเว้น **Layer 3 Switch** ที่ทำ Routing จะลด TTL `-1` เหมือน Router)*
    - ค่า TTL ของขาไป (`SYN` เช่น `64`) กับขากลับ (`SYN-ACK` เช่น `255`) แยกจากกัน และในอินเทอร์เน็ตจริงจำนวน Hop ขาไป–ขากลับอาจไม่เท่ากัน (**Asymmetric Routing**)
    - **⚠️ กับดักจุดจับ PCAP:** ถ้าจับบนเครื่อง Client เอง ในขาออก (`SYN`) จะเห็น **`TTL: 64` เต็มๆ ยังไม่ลด** (เพราะเพิ่งออกจากเครื่อง ยังไม่ผ่าน Router ตัวแรก — ฝั่ง Server ต่างหากที่จะเห็นเลขลดลง) เราจะนับจำนวน Hop ได้จาก **แพ็กเก็ตขาเข้า** (`SYN-ACK` ที่เหลือ `238`) เท่านั้น
- **Wireshark Display Filter Syntax (ตัวเชื่อม, การเปรียบเทียบ & กับดักสำคัญ):**
  - **Logical Operators:** `and` / `&&` (จริงทั้งคู่) · `or` / `||` (จริงอย่างใดอย่างหนึ่ง) · `not` / `!` (ตัดออก)
  - **วงเล็บ `(...)` สำคัญมาก:** เวลาผสม `and` กับ `or` ต้องใส่วงเล็บคุมกลุ่มเสมอ — เช่น `ip.addr == 10.1.1.5 and (http or telnet)` *(ถ้าไม่ใส่วงเล็บ `and` จะจับคู่ก่อน ทำให้ได้ Telnet ของทุกเครื่องในวงติดมาด้วย)*
  - **Comparison & Search:** `==`, `!=`, `>`, `<`, `>=`, `<=` · **`in { ... }`** เช็กหลายค่าในคำสั่งเดียว (`tcp.port in {21 22 23 80 443}`) · **`contains`** หาข้อความตรงตัว (`frame contains "password"`) · **`matches`** ค้นหาด้วย Regex (`http.request.uri matches "(?i)login|admin"`)
  - **กรอง IP (`ip.addr` vs `ip.src`/`ip.dst`) & กับดัก `!=`:**
    - `ip.addr == 10.1.1.5` (ทั้งไปและกลับ) · `ip.src == ...` (ต้นทาง) · `ip.dst == ...` (ปลายทาง) · รองรับ CIDR (`ip.addr == 10.1.1.0/24`)
    - **⚠️ ห้ามเขียน `ip.addr != 10.1.1.5`!** เพราะมันเช็กแยกฝั่ง (`src != .5` หรือ `dst != .5` ก็ผ่านแล้ว ทำให้ `.5` ยังโผล่อยู่ดี) — ต้องใช้ **`!(ip.addr == 10.1.1.5)`** เสมอ!
```text
# ดักดูเฉพาะแพ็กเก็ตที่เป็นจุดเริ่มต้นของ TCP Connection (SYN Packet)
tcp.flags.syn == 1 && tcp.flags.ack == 0

# ดักดูทั้ง SYN และ SYN-ACK
tcp.flags.syn == 1

# ดักดูแพ็กเก็ตที่ถูก Reset ตัดการเชื่อมต่อ
tcp.flags.reset == 1

# ดูเฉพาะเครื่องเป้าหมายที่คุย HTTP, Telnet หรือ FTP (ใช้ () และ in {})
ip.addr == 10.1.1.100 and tcp.port in {21 23 80 443}

# ตัดเสียงรบกวนพื้นฐานในวง LAN ออกทั้งหมด
!(arp or dns or icmp or mdns or ssdp)

# หาการส่งรหัสผ่านหรือ Login ผ่าน HTTP POST
http.request.method == "POST" and (frame contains "user" or frame contains "pass")
```

### 🧠 Feynman Takeaway & Reflection
#### 💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)
- **3 เสาหลักที่ต้องเชี่ยวชาญในการวิเคราะห์ TCP:** **(1) การจับมือ (`Handshake` + Big 3 Options + `IRTT`/`TTL`) · (2) หมายเลขลำดับ (`Sequence Numbers`) · (3) หมายเลขการรับทราบ (`Acknowledgment Numbers`)** — แม่น 3 อย่างนี้ก็วิเคราะห์ปัญหา TCP ได้แทบทั้งหมดแล้ว
- **TCP คือจุดแบ่งครึ่ง OSI Model ในการไล่แก้ปัญหา:** ถ้า Transport Layer (TCP) สะอาด ไม่มี Retransmission หรือ Delay ให้ขยับขึ้นไปดู **Application (L5–L7)** — ถ้า TCP พัง ให้ลงไปไล่ **Network (L3–L2)**
  > **💡 หลักเตือนใจ:** *"อย่าใช้ระบบอัตโนมัติกับสิ่งที่คุณไม่เข้าใจ — หากยังไม่เข้าใจวิธีการทำงานของสิ่งนั้นอย่างถ่องแท้ จงระวังอย่าให้ AI ทำงานแทนคุณโดยตรง เพราะเมื่อระบบพังหรือเกิดปัญหา คุณต้องลงมาแกะจาก Wire เอง"*
- **Handshake 3 ครั้ง = แลก ISN + ยืนยัน (+1 Ghost Byte) + ตกลง Options:** ทั้งสองฝั่งต่างสุ่มเลขเริ่มนับ (**ISN**) ของตัวเองแยกทิศทางกัน โดยบวก `+1` ใน `SYN` และ `SYN-ACK` เพื่อยืนยันการได้ยิน ก่อนจะเปิดใช้งาน Options อย่าง `Window Scale`, `MSS`, และ `SACK`
- **1 Byte = 1 Sequence Number (แยกขาด 2 ทิศทาง):** ส่งกี่ Byte เลข `Seq` ฝั่งส่งจะบวกเพิ่มเท่านั้น และฝั่งรับจะตอบ `Ack` เป็น **เลขถัดไปที่รอรับ (`Seq + Len`, หรือ `+1` จากไบต์สุดท้าย)** เสมอ — เช่น ส่ง `Seq = 1` จำนวน `1,000 bytes` ฝั่งรับจะตอบ **`Ack = 1001`** (*ไม่ใช่ `1000`*) เพื่อบอกว่า *"ได้ครบถึง `1,000` แล้ว ส่ง `1,001` มาได้เลย"* · และเลข `Seq` ของ Client→Server กับ Server→Client ไม่เกี่ยวข้องกันเลย
- **Receive Window + Window Scaling = ตัวคุมเพดานความเร็ว:** ช่อง `Win` เดิมใน Header มีแค่ `2 Bytes` (ตันที่ `64 KB`) จึงต้องอาศัย `Window Scale` ($2^{\text{Shift Count}}$) คูณขยายถังรับน้ำ เพื่อไม่ให้ Latency ข้ามประเทศมาฉุดความเร็ว

#### ⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)
1. **จับ PCAP ไม่ติด 3-Way Handshake = อ่านค่าเพี้ยน:** ถ้าพลาดแพ็กเก็ต `SYN`/`SYN-ACK` จะไม่รู้ค่า `Window Scale Multiplier` (เช่น เห็น `Win=131` แล้วนึกว่าบัฟเฟอร์เล็ก ทั้งที่จริงคูณ $\times 512$ เป็น `67 KB`) และไม่รู้ว่าเปิด `SACK` หรือไม่
2. **อย่าอ่านช่อง `Window` ดิบใน Wireshark โดยไม่เปิด `Calculated window size`:** ค่าใน Header เป็นค่าก่อนคูณ Shift Count เสมอ — และหากเห็น **`Zero Window` (`0`)** แปลว่าบัฟเฟอร์ฝั่งรับเต็มค้าง (Application ดึงข้อมูลไม่ทัน)
3. **อย่าสับสนระหว่าง `Empty ACK` กับข้อมูลใหม่ และอย่าข้ามฝั่ง `Seq`/`Ack`:** แพ็กเก็ตที่ `TCP Segment Length = 0` คือ Empty ACK เพื่อยืนยันเฉยๆ — ส่วนการตามรอย Packet ข้ามอุปกรณ์ที่ทำ **NAT/PAT** ให้ฟิลเตอร์ด้วย **Raw Sequence Number** แทน IP/Port

---

## Module 04: ARP Protocol & MITM Analysis
- **Status:** ✅ Complete
- **Core Concept:** Layer 2 Attack: การส่ง Gratuitous ARP เพื่อปลอม MAC Address บน Switch, การเปิด IP Forwarding เพื่อทำ Full-Duplex MITM และดักอ่าน Credentials / ป้องกันด้วย DAI

### 🔍 กลไก ARP & ช่องโหว่ระดับโปรโตคอล (Why ARP Breaks)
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

### 🔀 กลไก Full-Duplex MITM & IP Forwarding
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

### 💻 Live Attack, Capture & Defense Lab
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
- **Wireshark Display Filters & การแกะรหัสผ่าน (`Follow TCP Stream`):**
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

### 🧠 Feynman Takeaway & Reflection
#### 💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)
- **ARP Spoofing คือการ "ปลอมป้ายบอกทาง" ในชั้น Layer 2:** ไม่ได้แฮ็กตัว Router หรือเครื่องเหยื่อโดยตรง แต่หลอก **สมุดจด (`ARP Cache`)** ของทั้งสองฝั่งให้วิ่งมาชนที่เครื่องเราตรงกลางก่อนส่งต่อ
- **`ip_forward = 1` คือสะพานเชื่อม MITM:** ไม่มีสะพานนี้ = แพ็กเก็ตตกเหว (เน็ตเหยื่อหลุดทันที), มีสะพานนี้ = เหยื่อใช้งานได้ปกติโดยไม่รู้ตัวว่าข้อมูลทั้งหมดไหลผ่านการ์ดแลนของเรา

#### ⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)
1. **ลืมปิด `ip_forward` หลังจบแล็บ หรือลืมเปิดก่อนยิง:** ถ้าลืมเปิดก่อนยิง เหยื่อจะรู้ตัวทันทีเพราะเน็ตหลุด (DoS) — และตอนเลิกโจมตีควรปิด `arpspoof` ให้เรียบร้อย (ปกติ `arpspoof` จะส่งแพ็กเก็ตคืนค่า MAC จริงให้อัตโนมัติตอนกด `Ctrl+C`)
2. **ARP Poisoning ต้องส่งย้ำเป็นระยะ:** เพราะ ARP Cache มี **Timeout** (และเหยื่ออาจได้รับ ARP Reply จริงจาก Gateway มาเขียนทับคืน) เครื่องมืออย่าง `arpspoof` จึงต้องส่ง `ARP Reply` ปลอมซ้ำทุกๆ ไม่กี่วินาที
3. **HTTP vs HTTPS ในยุคปัจจุบัน:** แม้ทำ MITM สำเร็จแล้ว ถ้าเหยื่อเข้าเว็บ **HTTPS (TLS)** จะไม่สามารถอ่านรหัสผ่านแบบ Plaintext ได้ตรงๆ (เห็นเป็น Traffic เข้ารหัส — ยกเว้นทำ SSL Stripping หรือหลอกใช้ Cert ปลอม) แต่ยังเห็น **DNS Queries / SNI** ว่าเหยื่อเข้าเว็บไหนบ้างครับ

---

## Module 05: Port Scanning Wire Signatures
- **Status:** ✅ Complete
- **Core Concept:** แกะรอยลายเซ็นบนสายของ Nmap: ความแตกต่างระหว่าง Stealth SYN Scan (`-sS` — Tool สร้าง Packet เอง) กับ Full Connect Scan (`-sT` — OS Kernel สร้าง), การตรวจจับด้วย Header Signature และ `tcp.completeness` Bitmask, รวมถึงเทคนิคจับแพ็กเก็ตระดับ Production ด้วย `dumpcap` Ring Buffer

### 📝 Scan Comparison Matrix

| Scan Type | Nmap Flag | ผู้สร้าง Packet | Wire Interaction | ลายเซ็นบนสาย & Log Visibility |
| :--- | :---: | :---: | :--- | :--- |
| **SYN Stealth Scan** | `-sS` | **Nmap เอง** *(ต้องใช้ `sudo`)* | **เปิด:** `SYN` $\rightarrow$ `SYN-ACK` $\rightarrow$ `RST` *(Half-Open)*<br>**ปิด:** `SYN` $\rightarrow$ `RST-ACK` | เร็วกว่า · Window `1024` · Header `24 bytes` · Option แค่ `MSS` · **`tcp.completeness == 35`** *(ไม่ค่อยทิ้ง App Log แต่ IDS/Wireshark จับง่ายมาก!)* |
| **TCP Connect Scan** | `-sT` | **OS Kernel** (`connect()` · *ไม่ต้องใช้ `sudo`*) | **เปิด:** `SYN` $\rightarrow$ `SYN-ACK` $\rightarrow$ `ACK` $\rightarrow$ `RST` *(~18 µs, ไม่มี Data)* | Window `65535` + Options ครบ (`SACK`, `TS`, `WS`) · จับด้วย **`tcp.completeness == 39`** · ทิ้ง Log บน App ชัดเจน |
| **UDP Scan** | `-sU` | **Nmap / OS** | ส่ง UDP Packet ว่าง $\rightarrow$ ถ้า Port ปิด จะได้ `ICMP Port Unreachable` | ทำงานช้า ต้องรอ Timeout |
| **TCP FIN Scan** | `-sF` | **Nmap เอง** *(ต้องใช้ `sudo`)* | ส่งเฉพาะ Flag `FIN` (`0x001`) $\rightarrow$ ปิด: `RST-ACK` · เปิด/กั้น: เงียบ (`open\|filtered`) | ใช้แยกพอร์ตเปิดบน Linux/Unix ได้ แต่ Windows มักตอบ `RST` ทุกพอร์ต |

### 🔍 เจาะลึก Nmap Switches & Wire Signatures (Lab & Forensics)
- **พื้นฐาน Nmap ที่ต้องรู้:**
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
  - **เจาะลึก `sudo nmap -sS <IP> -F` (สิ่งที่เกิดขึ้น & หน้าตาใน Wireshark):**
    1. **Host Discovery:** ถ้าไม่ใส่ `-Pn` Nmap จะเช็กก่อนว่าเครื่องปลายทางออนไลน์ไหม (ใน LAN ยิง `ARP Request`, ข้ามวงยิง ICMP/TCP 80, 443)
    2. **ยิง SYN เฉพาะ Top 100 Ports (`-F`):** เร็วกว่าค่าเริ่มต้น (~10 เท่า) โดยส่ง `SYN` ที่มี **`Win=1024, HdrLen=24, MSS only`** (`tcp.flags == 0x002`)
    3. **สิ่งที่เห็นใน Wireshark:**
       - **พอร์ตเปิด (`open`):** เราส่ง `SYN` $\rightarrow$ เป้าตอบ `SYN-ACK` $\rightarrow$ เราสวน `RST` ทันที (`tcp.completeness == 35` = `SYN(1) + SYN-ACK(2) + RST(32)`)
       - **พอร์ตปิด (`closed`):** เราส่ง `SYN` $\rightarrow$ เป้าตอบ `RST-ACK` (`tcp.completeness == 33` = `SYN(1) + RST(32)`) — จะเห็นแถบสีแดง/ดำของ `RST` เต็มหน้าจอ
       - **ติด Firewall (`filtered`):** ไม่มีการตอบกลับ (Timeout)

- **1. ทำไม Stealth Scan (`-sS`) ถึงไม่ได้ "ล่องหน" อย่างที่ชื่อบอก:**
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

- **2. Full Connect Scan (`-sT`) กับ `TCP Conversation Completeness` (`tcp.completeness`):**
  - `-sT` เรียก `connect()` ให้ **OS Kernel** สร้าง Handshake เอง $\rightarrow$ Header จึงดูสมจริง 100% (Window `65,535`, Options ครบ `SACK`, `Timestamps`, `Window Scale ×64`)
  - **วิธีจับ `-sT` และ `-sS` ในกองแพ็กเก็ต:** ใช้ฟีเจอร์ **`tcp.completeness`** ของ Wireshark ที่ให้ค่า **Bitmask (เลขฐานสอง)** ตามขั้นตอนที่เกิดขึ้นใน Session *(ไม่ใช่หมายเลขพอร์ตอย่าง `tcp.port` — ใช้ได้กับทุกพอร์ต)*:
    - `SYN` = **`1`** · `SYN-ACK` = **`2`** · `ACK` = **`4`** · `Data` = **`8`** · `FIN` = **`16`** · `RST` = **`32`**
  - **สูตรจับ Port Scan (เทียบกับ Traffic ปกติ):**
    - **`tcp.completeness == 31`** (`1 + 2 + 4 + 8 + 16 = 31`): **Traffic ใช้งานปกติ** — Handshake ครบ (`1+2+4`) + มี **`Data` (`8`)** วิ่งจริง + ปิดสายสุภาพด้วย **`FIN` (`16`)**
    - **`tcp.completeness == 39`** (`1 + 2 + 4 + 32 = 39`): เกิด 3-Way Handshake ครบ (`1+2+4=7`) แล้วส่ง **`RST` (`32`) ทันทีโดยไม่มี Data (`8`)** $\rightarrow$ เห็นซ้ำหลายพอร์ต = **`-sT` Port Scan (พอร์ตเปิด)** ชัดเจน!
    - **`tcp.completeness == 35`** (`1 + 2 + 32 = 35`): ส่ง `SYN` (`1`) $\rightarrow$ ได้ `SYN-ACK` (`2`) $\rightarrow$ สวน **`RST` (`32`) โดยไม่ส่ง `ACK`** $\rightarrow$ **`-sS` Port Scan (พอร์ตเปิด)**
    - **`tcp.completeness == 33`** (`1 + 32 = 33`): ส่ง `SYN` (`1`) แล้วโดน **`RST` (`32`)** สวนกลับทันที (**พอร์ตปิด**)

- **3. การดักจับและวิเคราะห์ไฟล์ขนาดใหญ่ระดับ Production (Capture Smarter):**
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

- **4. Wireshark Display Filters & Cross-Subnet Forensics (คัดกรอง Traffic & แกะรอยข้าม Router):**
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

### 🧠 Feynman Takeaway & Reflection
#### 💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)
- **`-sS` vs `-sT` ไม่ใช่แค่ "ครึ่งทาง vs เต็มทาง" แต่คือ "Tool ปั้นเอง vs OS ปั้นให้":** นี่คือเหตุผลที่ `-sS` ทิ้งลายนิ้วมือ `Win=1024, HdrLen=24, MSS only` ไว้ชัดเจนจนบางครั้ง **ถูกจับได้ง่ายกว่า `-sT`** ด้วยซ้ำ หากไม่มีการปรับแต่ง Packet
- **`tcp.completeness` คือเรดาร์พฤติกรรม:** แทนที่จะเขียน Filter ยาวเหยียดเพื่อเช็ก `SYN → SYN-ACK → ACK → RST (no data)` แค่ใช้ Bitmask `tcp.completeness == 39` ก็คัดกรอง Full Connect Scan ออกจาก Traffic ปกติได้ในบรรทัดเดียว
- **Capture Smarter, Not Larger:** อย่าดักไฟล์ก้อนเดียว 1 TB จนวิเคราะห์ไม่ได้ — ใช้ **`dumpcap` Ring Buffer** ตัดแบ่งไฟล์ตามขนาด/เวลา และดึงมาวิเคราะห์เฉพาะช่วงที่เกิดเหตุ

#### ⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)
1. **ลืม `sudo` เมื่อรัน `-sS`:** Nmap ต้องสร้าง Raw Packet เอง ถ้าไม่มีสิทธิ์ Root/Admin จะรัน `-sS` ไม่ได้ (หรือ Nmap จะตกไปใช้ `-sT` แทนโดยอัตโนมัติ)
2. **`tcp.flags.syn == 1` vs `tcp.flags == 0x002`:** ถ้าใช้ `tcp.flags.syn == 1` จะติดทั้ง `SYN` และ `SYN-ACK` (เพราะ `SYN-ACK` ก็เปิดบิต SYN = 1) — ถ้าอยากดูเฉพาะ `SYN` ล้วน ต้องใช้ `tcp.flags == 0x002`
3. **Packet Loss บนแล็ปท็อป:** ถ้า Traffic เกิน ~100 Mbps ให้หลีกเลี่ยงการเปิด Wireshark GUI ดักตรงๆ แล้วเปลี่ยนมาใช้ `dumpcap` CLI + Ring Buffer แทนครับ
