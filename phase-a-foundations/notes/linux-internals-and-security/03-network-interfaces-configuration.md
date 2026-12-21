[← Previous](02-inodes-filesystem-structure.md) | [📚 Topic Hub](../linux-internals-and-security.md) | [Next →](04-source-compilation-toolchain.md)

# Module 03: Network Interfaces & Configuration

> **Topic:** [Linux Internals & Security Engineering](../linux-internals-and-security.md) · **Phase:** [Phase A — Core Foundations](../../) · **Status:** ✅ Completed

> [!NOTE]
> **Core Concept:** การสำรวจและตั้งค่า Network Interface, IPv4, Subnet Mask และ Routing บน Linux ผ่านทั้งคำสั่งคลาสสิก (`ifconfig`) และคำสั่งยุคใหม่ (`ip`, `ss`)

---

## 📝 Key Notes & Mindset
- **`ifconfig` vs `ip`:** `ifconfig` (จากชุด `net-tools`) เป็นคำสั่งคลาสสิกที่ยังพบบ่อยในตำรา/แล็บเก่า ส่วน Linux ยุคใหม่ใช้ `ip addr` (`iproute2`) ซึ่งเร็วกว่าและรองรับฟีเจอร์ครบกว่า
- **💡 หลักสำคัญ — IP ถูกกำหนดให้ "Interface" ไม่ใช่ "ตัวเครื่อง":** เครื่อง 1 เครื่องมีได้หลาย IP พร้อมกันตามจำนวน Interface (เช่น `lo`, `eth0`, `wlan0`, `tun0`) — *มุมมอง OffSec:* (1) เวลาตั้ง Reverse Shell ต้องใส่ IP ของ **ขาที่คุยกับเป้าหมายถึง** (เช่น `tun0` ในแล็บ VPN ไม่ใช่ `eth0`), และ (2) เครื่องที่มีหลายขาข้าม 2 วง (Dual-Homed Host) คือจุดสำคัญสำหรับทำ **Pivoting** เข้าวงใน

### Network Interfaces หลักที่ต้องรู้จัก

- **`eth0` (Ethernet 0):** การ์ดแลนแบบมีสายใบแรก (หรือชื่อใหม่เช่น `enp0s3`, `ens33`) ใช้เชื่อมต่อ Network หลัก/ออกอินเทอร์เน็ต
- **`lo` (Loopback):** Interface เสมือนที่ชี้กลับเข้า **เครื่องตัวเอง (`127.0.0.1` / `localhost`)** ใช้คุยกับ Service ภายในเครื่องโดยไม่ออกสู่สายแลน — *มุมมอง OffSec:* Service ที่ผูกกับ `127.0.0.1` จะกันคนนอกเข้าตรงๆ แต่เป็นเป้าหลักหลังได้ Shell เพื่อทำ Port Forwarding / Pivoting
- **`wlan0` (Wireless LAN):** การ์ด Wi-Fi (พบบ่อยในงาน Wireless Auditing เช่น สลับเป็น `wlan0mon` ด้วย `airmon-ng` / `airodump-ng`)
  - **⚠️ ทำไมต่อ Wi-Fi อยู่ แต่ใน VM พิมพ์ `iwconfig` แล้วไม่มี `wlan0` (`no wireless extensions`)?** เพราะ Hypervisor (VMware/VirtualBox) จะแปลงเน็ตจาก Wi-Fi ของเครื่องหลักให้กลายเป็น **สายแลนเสมือน (`eth0`)** ผ่าน NAT/Bridged แทน — ดังนั้นใน VM ถ้าไม่มี USB Wi-Fi แยก ก็จะเห็นแค่ `eth0` (ต่างจากเครื่องจริง/Bare Metal ที่เห็น `wlan0` โดยตรง)
  - **`eth0` vs `wlan0` ในงานแฮ็กไร้สาย:** `eth0` เป็นขา **สายแลน (Wired)** ไม่มีคลื่นวิทยุ (`no wireless extensions`) จึงใช้ทำ Wireless Hacking ไม่ได้ — หากจะฝึกแฮ็ก Wi-Fi (`Monitor Mode` + `Packet Injection`) ใน VM ต้องเสียบ **USB Wi-Fi Adapter ภายนอก** แล้วทำ **USB Passthrough** เข้า VM ให้ขึ้น **`wlan0`** ก่อน แล้วจึงระบุ `wlan0` ในคำสั่ง (หรือบูต Kali แบบ Live USB / Bare Metal)
- **`tun0` (Tunnel):** Interface เสมือนจาก **VPN** (เช่น OpenVPN ตอนต่อแล็บ Pentest — เวลาตั้ง Listener / Reverse Shell ต้องใช้ IP ของ `tun0` ไม่ใช่ `eth0`)

### องค์ประกอบสำคัญใน Output (`ifconfig` / `ip addr`)

- **`inet` (IPv4):** ที่อยู่ IP 32-bit แบบ 4 ชุด (เช่น `192.168.1.50`) — *ใช้ระบุตัวตนเครื่องใน Layer 3*
- **`netmask`:** Subnet Mask (เช่น `255.255.255.0` หรือ `/24`) — *ตัวแบ่งขอบเขตว่าส่วนไหนคือ Network ID และ Host ID*
- **`broadcast`:** ที่อยู่สำหรับส่ง Packet กระจายให้ทุกเครื่องใน Subnet เดียวกัน
- **`ether` / `HWaddr` (MAC Address):** ที่อยู่ระดับ Hardware / Layer 2 (48-bit เลขฐานสิบหก 6 คู่ เช่น `00:0c:29:xx:xx:xx` — 3 คู่แรกบอกยี่ห้อผู้ผลิต/OUI, 3 คู่หลังคือรหัสการ์ด; *หมายเหตุ:* ใน `ifconfig` รุ่นเก่าจะขึ้นว่า **`HWaddr` (Hardware Address)** ส่วนรุ่นใหม่ขึ้น **`ether`** และ `ip link` ขึ้น **`link/ether`**) ใช้ระบุตัวตนใน **วง LAN เดียวกัน** (ต่างจาก **IP Address** ที่เป็น Logical Address เปลี่ยนตามวงเน็ต/DHCP)
  - **MAC Filtering (Wi-Fi Access Control) & วิธี Bypass (Deauth + MAC Spoofing):** การตั้ง Whitelist บน Wi-Fi AP ให้เฉพาะ MAC ที่อนุญาตเชื่อมต่อได้ — *ขั้นตอนเจาะ (3 สเต็ป):* (1) ดักฟังในอากาศด้วย `airodump-ng` เพื่อหา **MAC Address** ของเครื่องที่ต่ออยู่ (ส่งแบบ Plaintext), (2) ยิง **Deauth Attack (`aireplay-ng`)** เตะ/ปิดการเชื่อมต่อของเครื่องเหยื่อชั่วคราวไม่ให้ MAC ชนกัน, และ (3) ใช้ **MAC Spoofing** (`ifconfig wlan0 hw ether <MAC_เหยื่อ>` หรือ `macchanger -m <MAC_เหยื่อ>`) สวมรอยเข้า Wi-Fi ทันที (ต้องปิดขา `down` ก่อนเปลี่ยน แล้วค่อย `up`)
- **`inet6` (IPv6):** ที่อยู่ IP ยุคใหม่ขนาด 128-bit (สร้างมาแก้ปัญหา IPv4 32-bit เต็ม)

### เจาะลึกโครงสร้าง IPv4 (4 ชุด / 4 Octets)

- **32-bit แบ่งเป็น 4 ชุด:** ชุดละ **8 bits (1 Octet)** คั่นด้วยจุด เช่น `192.168.1.50`
- **ช่วงค่าต่อ 1 ชุด = `0 – 255`:** มาจากเลขฐานสอง 8 หลัก ($2^8 = 256$ ค่า: `00000000` = `0` ถึง `11111111` = `255`) จึงไม่มีวันเห็น IP อย่าง `192.168.300.1`
- **Network ID vs Host ID:** ชุดเลขจะแบ่งเป็น **ชื่อวงเครือข่าย (Network)** + **หมายเลขเครื่อง (Host)** โดยมี **Subnet Mask** เป็นตัวตัดแบ่ง (เช่น `255.255.255.0` หรือ `/24` หมายถึง 3 ชุดแรก = ชื่อวง, ชุดที่ 4 = หมายเลขเครื่อง `1–254`)
- **IP พิเศษที่เจอทุกวันในสาย OffSec:**
  - `127.0.0.1` = Loopback (`lo` — เครื่องตัวเอง)
  - `10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16` = **Private IP** (วงภายในบ้าน/องค์กร/VM/VPN — ต้องผ่าน NAT เพื่อออกเน็ต)
  - `0.0.0.0` = ทุก Interface บนเครื่อง (Wildcard — เช่น `ss -tulpn` เห็น `0.0.0.0:80` แปลว่ารับทราฟฟิกจากทุกขาทั้ง `eth0`, `lo`, `tun0`; ต่างจาก `127.0.0.1:80` ที่รับเฉพาะในเครื่องตัวเองเท่านั้น)

### เจาะลึกโครงสร้าง IPv6 (8 กลุ่ม / 8 Hextets)

- **128-bit แบ่งเป็น 8 กลุ่ม:** กลุ่มละ **16 bits (1 Hextet)** คั่นด้วย `:` เช่น `2001:0db8:85a3:0000:0000:8a2e:0370:7334`
- **เลขฐานสิบหก (Hex) 4 ตัวต่อ 1 กลุ่ม:** ใช้ `0–9` และ `a–f` (ตัวละ 4 bits × 4 ตัว = 16 bits; ช่วงค่าต่อกลุ่ม `0000 – ffff`)
- **กฎย่อให้สั้น (2 ข้อ):** (1) ตัด `0` นำหน้าในแต่ละกลุ่มได้ (`0db8` → `db8`, `0000` → `0`) และ (2) ยุบกลุ่ม `0` ที่ติดกันเป็น `::` ได้ **1 ครั้งต่อ 1 IP** (เช่น `2001:db8:85a3::8a2e:370:7334`)
- **Network Prefix vs Interface ID (มาตรฐาน `/64`):** ครึ่งหน้า **64 bits (4 กลุ่มแรก)** = ชื่อวงเครือข่าย (Network Prefix), ครึ่งหลัง **64 bits (4 กลุ่มหลัง)** = หมายเลขเครื่อง (Interface ID)
- **IPv6 พิเศษ & มุมมอง OffSec:**
  - `::1` = Loopback (`lo` — เทียบเท่า `127.0.0.1`)
  - `fe80::/10` = **Link-Local** (IP อัตโนมัติสำหรับคุยเฉพาะในวง LAN เดียวกัน — เจอบน `eth0` แทบทุกเครื่อง)
  - `::` = ทุก Interface บนเครื่อง (Wildcard — เทียบเท่า `0.0.0.0`)
  - *Dual-Stack Blind Spot:* หลายระบบคุม Firewall แค่ IPv4 แต่เปิด IPv6 ทิ้งไว้ จึงใช้เทคนิคอย่าง MITM6 / DNSv6 Spoofing เจาะผ่านฝั่ง IPv6 ได้

### DHCP (Dynamic Host Configuration Protocol)

- **หน้าที่:** แจก **IP Address, Subnet Mask, Default Gateway และ DNS** ให้เครื่องในวงแบบ **อัตโนมัติ** พร้อมกำหนดอายุการเช่า (**Lease Time**) — ทำงานบน **UDP Port 67 (Server) / 68 (Client)**
- **ขั้นตอนการทำงาน (DORA):** **D**iscover (เครื่องลูก Broadcast หา Server) ➔ **O**ffer (Server เสนอ IP) ➔ **R**equest (ลูกขอยืนยันใช้ IP นั้น) ➔ **A**cknowledge (Server อนุมัติ + ให้ Lease Time)
- *มุมมอง OffSec (Dual-Perspective):*
  - **Offense:** ทำ **Rogue DHCP Server (DHCP Spoofing)** แจก Gateway/DNS ปลอมเพื่อดึงทราฟฟิกเข้าเครื่องตัวเอง (MITM) หรือทำ **DHCP Starvation** ยิงขอ IP ด้วย MAC ปลอมจน IP ในวงหมด (DoS)
  - **Defense:** เปิด **DHCP Snooping** บน Switch เพื่ออนุญาตให้แจก IP ได้เฉพาะพอร์ตที่เชื่อถือได้ (Trusted Port) เท่านั้น
- **Static IP vs Dynamic IP:**
  - **Dynamic IP (รับจาก DHCP):** เปลี่ยนแปลงได้ตาม Lease Time — สะดวก ไม่ต้องตั้งเอง เหมาะกับ **เครื่อง Client / Laptop / VM ทั่วไป**
  - **Static IP (ตั้งค่าคงที่):** IP เดิมตลอดไม่เปลี่ยน (แอดมินต้องกำหนด IP, Netmask, Gateway, DNS เอง) — จำเป็นสำหรับ **Server, Router, DNS และเครื่องในแล็บ** ที่ต้องให้คนอื่นต่อเข้ามาหาที่ IP เดิมตลอด
  - **การตั้งค่าบน Linux:** ตั้งชั่วคราวด้วย `ip addr add` / `ifconfig` (รีบูตแล้วหาย) หรือตั้งถาวรผ่าน `/etc/network/interfaces` / `nmcli` (NetworkManager)

### DNS (Domain Name System) & Host Resolution

- **หน้าที่:** แปลชื่อโดเมน (`google.com`, `app.internal`) เป็น **IP Address** (ทำงานบน **Port 53** ทั้ง **UDP** และ **TCP**)
- **UDP 53 vs TCP 53 ต่างกันยังไง?**
  - **UDP Port 53 (ปกติ):** ใช้ถาม-ตอบ DNS Query ทั่วไปที่ขนาดสั้น (< 512 bytes) เพราะเร็ว ไม่ต้องเสียเวลา Handshake
  - **TCP Port 53 (ข้อมูลใหญ่/Zone Transfer):** ใช้เมื่อ (1) ทำ **DNS Zone Transfer (`AXFR`)** ซิงก์รายชื่อทั้งโดเมน และ (2) คำตอบใหญ่เกิน 512 bytes (เช่น DNSSEC / TXT record ยาวๆ) — *มุมมอง OffSec:* ถ้าสแกนเจอ **TCP Port 53** เปิดอยู่ ให้ลอง `dig axfr` ทันที และระวังเทคนิค **DNS Tunneling** ที่ลักลอบส่งข้อมูล C2 ผ่าน Port 53 เพื่อทะลุ Firewall!

### TCP/IP Model (4 ชั้น — แผนที่เชื่อมทุกคำสั่งใน Module 03)

| ชั้น (Layer) | หน้าที่หลัก | สิ่งที่เจอใน Module 03 |
|---|---|---|
| **4. Application** | โปรแกรม/บริการปลายทาง | HTTP (80), HTTPS (443), SSH (22), DNS (53), DHCP (67/68) |
| **3. Transport** | กำหนด **Port (0–65,535)** & วิธีส่ง | **TCP** (3-Way Handshake), **UDP**, `ss -tulpn`, `nmap -sS/-sU -p` |
| **2. Internet** | กำหนด **IP Address** & เส้นทางข้ามวง | **IPv4 / IPv6**, **ICMP (`ping`)**, `ip route` |
| **1. Link / Network Access** | ส่งข้อมูลในวง LAN ผ่าน Hardware | `eth0`, `wlan0`, **MAC Address**, **ARP (`ip neigh`)** |

- **💡 ทำไมต้องเข้าใจ TCP/IP?** พอแยก 4 ชั้นออก เราจะรู้ทันทีว่าต้องกำหนด Port (`-p`) และโปรโตคอล (`TCP` vs `UDP`) ยังไงใน Nmap, อ่าน Packet ใน Wireshark รู้เรื่อง, และไล่แก้ปัญหาหรือหาช่องโหว่ได้ตรงชั้น!
- **โครงสร้าง IP Header & TCP Header (หัวใจของ Nmap & Wireshark):**
  - **IP Header:** เก็บ `Source Address` / `Destination Address` (IP), `Protocol = 6` (บอกว่าเป็น TCP; ถ้า `17`=UDP, `1`=ICMP), และ **`Time to Live (TTL)`** *(Nmap/Ping ใช้ค่า TTL ช่วยเดา OS เช่น Linux ~64, Windows ~128)*
  - **TCP Header:** เก็บ `Source Port` / `Destination Port`, `Sequence Number` / `Acknowledgment Number`, `Window` (ขนาด Buffer — ที่ `-sW` ใช้เช็ก), และ **6 ธงควบคุม (`URG · ACK · PSH · RST · SYN · FIN`)** ➔ เทคนิคสแกน Nmap ทั้งหมด (`-sS`, `-sA`, `-sM`, `-sX`) คือการสลับเปิด-ปิดธง 6 ตัวนี้ ก่อนจบเป็นสถานะ **`ESTABLISHED`**!

### TCP vs UDP (Transport Layer — Layer 3 ใน TCP/IP / Layer 4 ใน OSI)

- **TCP (เน้นชัวร์ / ครบถ้วน):** แบบ **Connection-oriented** ต้องจับมือก่อนส่ง (**3-Way Handshake:** `SYN ➔ SYN-ACK ➔ ACK`) มีตัวเช็กและส่งซ้ำหาก Packet หาย (เช่น HTTP/S, SSH, FTP, DNS Zone Transfer) — *OffSec:*
  - **กลไก 3-Way Handshake:** (1) Client ส่ง `SYN` ("ขอคุยด้วย") ➔ (2) Server ตอบ `SYN-ACK` ("พร้อมแล้ว") ➔ (3) Client ส่ง `ACK` ("เริ่มส่งข้อมูล")
  - **`ping` (ICMP) vs `SYN` (TCP):** `ping` ใช้โปรโตคอล **ICMP** เช็กแค่ว่าเครื่องเปิดอยู่ไหม (ไม่เกี่ยวกับพอร์ต); แต่ตอน Nmap ทำ Host Discovery (`-sn`) มันจะส่งทั้ง **ICMP Ping + TCP `SYN` (พอร์ต 443) + TCP `ACK` (พอร์ต 80)** เผื่อเครื่องเป้าหมายบล็อก ICMP ไว้ — ส่วน `-sS` (SYN Scan) จะส่ง `SYN` แล้วพอได้ `SYN-ACK` ก็ส่ง `RST` ตัดบทไม่จบ Handshake!
- **UDP (เน้นเร็ว / เบา):** แบบ **Connectionless (Fire & Forget)** ยิงส่งทันทีไม่มี Handshake และไม่เช็กว่าถึงปลายทางไหม (เช่น DNS Query 53, DHCP 67/68, SNMP 161, Streaming) — *OffSec:* สแกนช้า (`nmap -sU` จึงมักถูกมองข้ามทั้งที่มีช่องโหว่บ่อยอย่าง SNMP) และปลอม Source IP ทำ **UDP Amplification DDoS** ได้ง่าย
- **Nmap vs Shodan (Active vs Passive Recon):**
  - **Nmap ใช้ทำอะไร & ทำไมต้องใช้?** เป็นเครื่องมือ **Active Scanning** สำหรับทำแผนที่เครือข่าย (หา Live Hosts, Open Ports, Service/Version, OS) — *ทำไมต้องใช้:* เพราะก่อนโจมตีหรืออุดช่องโหว่ เราต้องเห็น **Attack Surface** จริง ณ เวลานั้นก่อน และใน **วง LAN ภายใน / แล็บ VPN** ไม่มี Search Engine ไหนสแกนให้ เราต้องใช้ Nmap ยิงสำรวจเอง
  - **Shodan (`shodan.io`) คืออะไร?** Search Engine สำหรับอุปกรณ์ที่ต่ออินเทอร์เน็ตทั่วโลก (Server, Router, Webcam, IoT) โดย Shodan **สแกนเก็บ Banner ไว้ล่วงหน้าแล้ว** ➔ เราค้นหาได้ทันทีแบบ **Passive (ไม่ทิ้ง Log/Packet บนเครื่องเป้าหมาย)** แต่ข้อมูลอาจไม่ Real-time 100% และ **มองไม่เห็นเครื่องหลัง Firewall/Internal LAN** (ต้องใช้ Nmap สแกนต่อ)
- **การย้าย Service ไป Non-Default Port (Security by Obscurity — Dual-Perspective):**
  - **Defense (ทำไมควรทำ):** การย้ายพอร์ต (เช่น SSH `22 ➔ 2222`) ช่วยหลบการสแกน 1,000 พอร์ตเริ่มต้นของ Nmap และลด Noise/Bot ยิง Brute-force อัตโนมัติ ทำให้ Log สะอาดขึ้น
  - **Offense (ข้อจำกัด):** **ไม่ใช่ความปลอดภัยที่แท้จริง** — หากผู้โจมตีรัน `nmap -p- -sV` (สแกนครบ 65,535 พอร์ต + เช็ก Banner/Version) ก็จะเจออยู่ดี จึงต้องใช้คู่กับ Key-based Auth / Firewall เสมอ!
- **Apache Web Server & Web Ports (`80` / `443` vs `:8080`):**
  - เมื่อรัน `nmap -sT -A` ใส่เครื่องเป้าหมายที่เปิดเว็บ: Nmap จะดึง **เวอร์ชัน Apache, OS, และชื่อหน้าเว็บเริ่มต้น (`"It works!"`)** ออกมาให้เห็นทันที
  - **พอร์ตใน Browser:** หากเว็บเปิดบนพอร์ตมาตรฐาน **`80` (HTTP)** หรือ **`443` (HTTPS)** พิมพ์แค่ IP ได้เลยไม่ต้องระบุพอร์ต — แต่ถ้าอยู่พอร์ตอื่นต้องต่อท้ายด้วย `:port` เสมอ (เช่น `http://192.168.1.50:8080`)
  - *มุมมอง OffSec:* Apache เป็น Web Server ที่ใช้แพร่หลายที่สุดคู่กับ Nginx / IIS / LiteSpeed; ฝั่ง Attacker สามารถเปิด `apache2` บน Kali เพื่อโฮสต์ Payload หรือหน้าเว็บจำลองโจมตีในแล็บได้ทันที

### Wireshark & การพิสูจน์ทฤษฎีระดับ Packet (Top Security Tool)

- **หน้าที่:** โปรแกรมดักจับและวิเคราะห์ Packet แบบ Real-time (เปิดผ่าน CLI ด้วย `wireshark` แล้วเลือก Interface เช่น `eth0`) — หน้าจอแบ่งเป็น 3 ส่วน: **Packet List** (รายการสด), **Packet Details** (เจาะลึก IP/TCP/UDP Header), และ **Packet Bytes** (เลข **Hex** คู่กับ **ASCII**)
  - **ASCII (Human-readable text):** รหัสมาตรฐานแปลง Byte/Hex (`0x00–0x7F`) เป็นตัวอักษรที่คนอ่านออก (เช่น `0x47 0x45 0x54` = `GET`) — *OffSec:* ถ้าดักจับโปรโตคอลที่ไม่เข้ารหัส (เช่น HTTP, FTP, Telnet) ฝั่ง ASCII ใน Wireshark จะโชว์ **Username/Password หรือ Payload** ออกมาให้อ่านตรงๆ เลย!
- **ทราฟฟิกจริงที่เห็นเมื่อดักจับ:**
  - **`ping` (ICMP Echo Request / Reply):** บน Linux/Unix จะยิงต่อเนื่องจนกว่าจะกด `Ctrl+C` (ต่างจาก Windows ที่ยิง 4 ครั้งแล้วหยุด)
  - **`ARP`:** เห็นการถาม-ตอบจับคู่ `IP <-> MAC Address` ในวง LAN
  - **`DHCP`:** เห็นทราฟฟิก **UDP** (`Src Port 68 ➔ Dst Port 67`)
  - **`Nmap` TCP Scan:** เห็นธง `SYN`, `SYN-ACK`, `ACK`, `FIN-ACK` วิ่งไล่สแกนพอร์ตจริง
- **⚡ ความจริงเรื่อง `-sS` (Stealth Scan Myth) ที่พิสูจน์ด้วย Wireshark:** ตำรามักเรียก `-sS` ว่า *Stealth Scan* เพราะไม่จบ 3-Way Handshake (ทำให้ Web Server อาจไม่ลง App Log) **แต่เมื่อเปิด Wireshark / IDS / Firewall ดู จะเห็น IP Address ของผู้สแกนติดอยู่ใน IP Header ของทุก Packet ชัดเจนเท่ากับ `-sT` ทุกประการ!** (`-sS` จึงไม่ได้ซ่อน IP/ตัวตนจริง)
- **ลำดับการค้นหาบน Linux (เช็ก 2 ด่านเรียงตามลำดับ):**
  1. **`/etc/hosts` (เช็กก่อนเสมอ!):** ไฟล์จับคู่ `IP <-> ชื่อโดเมน` แบบ Local ในเครื่อง — *มุมมอง OffSec:* ใช้ประจำตอนทำแล็บ HTB/THM เพื่อผูก IP เป้าหมายกับ Virtual Host (`10.10.10.5 target.htb`) และเป็นจุดที่ผู้โจมตีใช้ Redirect ทราฟฟิกถ้าแก้ไฟล์นี้ได้
  2. **`/etc/resolv.conf` (ถาม DNS Server):** ระบุ `nameserver <IP>` ที่เครื่องใช้ถามเมื่อไม่เจอใน `/etc/hosts` (เช่น `8.8.8.8` หรือ IP ของ AD Domain Controller — บนระบบที่ใช้ `systemd-resolved` อาจชี้ไป `127.0.0.53` และถูก DHCP เขียนทับได้)
- *มุมมอง OffSec (DNS Recon & Attack):* ใช้ `dig` / `nslookup` สืบหา IP, Subdomain, Mail Server (`MX`), หรือลองขอ **Zone Transfer (`axfr`)** เพื่อดูรายชื่อเครื่องทั้งหมดในองค์กร รวมถึงระวัง **DNS Spoofing / Cache Poisoning**
- **Text Editor ที่ใช้แก้ไฟล์เครือข่าย (`/etc/`):**
  - **`mousepad`:** Text Editor แบบหน้าต่าง (GUI) ที่ติดมากับ Kali Linux (XFCE) — ใช้งานง่ายเหมือน Notepad บน Windows (เช่น `sudo mousepad /etc/resolv.conf`)
  - **`nano` / `vim`:** Text Editor บน Terminal ล้วน — จำเป็นมากเมื่อ SSH เข้าเครื่องเป้าหมายที่ไม่มีหน้าต่าง GUI
  - **ทำไมต้องใส่ `sudo`?** เพราะไฟล์ใน `/etc/` เป็นของ `root` — และระวังว่าหากรับ IP แบบ **DHCP** ระบบอาจเขียนทับ `/etc/resolv.conf` กลับเป็นค่า Router ทุกครั้งที่ต่อเน็ตใหม่ (หากต้องการล็อกถาวรให้ตั้งผ่าน NetworkManager หรือ `chattr +i`)

## 💻 Essential Commands

```bash
# ดู Interface ทั้งหมดและ IPv4/MAC แบบคลาสสิก
ifconfig

# ดูเฉพาะ Wireless Interface (SSID, คลื่นความถี่, Mode: Managed/Monitor)
iwconfig
iw dev                        # คำสั่งยุคใหม่แทน iwconfig

# ดู IP Address และ MAC Address ของทุก Interface (แบบยุคใหม่ พร้อมสี)
ip -c addr
ip -c -br addr                # แบบย่อ อ่านง่าย บรรทัดเดียวต่อ 1 Interface

# ดูเฉพาะ Interface ที่ระบุ (เช่น eth0 หรือ lo)
ip addr show eth0

# เปิด / ปิด Interface (Layer 2)
sudo ip link set eth0 down
sudo ip link set eth0 up

# เพิ่ม / ลบ / ตั้ง IP ชั่วคราวบน Interface (หายเมื่อรีบูต)
sudo ifconfig eth0 192.168.1.99
sudo ifconfig eth0 192.168.1.99 netmask 255.255.255.0 up
sudo ip addr add 192.168.1.99/24 dev eth0
sudo ip addr del 192.168.1.99/24 dev eth0

# เปลี่ยน MAC Address ชั่วคราว (MAC Spoofing — ต้องปิดขา down ก่อนเปลี่ยนแล้วค่อย up)
sudo ifconfig eth0 down && sudo ifconfig eth0 hw ether 00:11:22:33:44:55 && sudo ifconfig eth0 up
sudo ip link set dev eth0 down && sudo ip link set dev eth0 address 00:11:22:33:44:55 && sudo ip link set dev eth0 up
sudo macchanger -r eth0        # สุ่ม MAC ใหม่แบบอัตโนมัติ (Random)
sudo macchanger -p eth0        # คืนค่า MAC จริงของโรงงาน (Permanent)

# คืนและขอ IP ใหม่จาก DHCP Server
sudo dhclient -r eth0
sudo dhclient eth0

# ดู Routing Table (Gateway หลัก — ใช้แทน route -n)
ip route show

# ดูตาราง ARP / Neighbor Cache (เครื่องข้างเคียงในวง LAN — ใช้แทน arp -a)
ip neigh show

# ตรวจสอบ Sockets ที่เปิดรับการเชื่อมต่อ (Listening Ports) พร้อม Process ID
ss -tulpn

# สำรวจเครือข่ายและสแกนพอร์ตด้วย Nmap (เชื่อมโยง TCP/UDP)
nmap -h                        # ดูคู่มือ/Flags ทั้งหมดของ Nmap แบ่งตามหมวด
nmap -sn 192.168.1.0/24        # Ping Sweep หาเครื่องที่เปิดอยู่ทั้งวง (ไม่สแกนพอร์ต)
sudo nmap -sS -p 22,53,80 <ip> # TCP SYN Scan (Half-open เร็ว/เนียน)
sudo nmap -sU -p 53,161 <ip>   # UDP Scan (สแกนพอร์ต UDP เช่น DNS/SNMP)
nmap -p- <ip>                  # สแกนครบทุก 65,535 พอร์ต (ไม่พลาดพอร์ตแปลกนอก 1,000 พอร์ตแรก)
nmap -sV <ip>                  # ตรวจ Service & Version บนพอร์ตที่เปิด
nmap -sT -A <ip>               # TCP Connect Scan + Aggressive (-O, -sV, -sC, traceroute) เจาะลึกเป้าหมาย
nmap -v -A scanme.nmap.org     # Aggressive Scan (-O, -sV, -sC, traceroute) บนเซิร์ฟเวอร์ฝึกของ Nmap

# ทดลองเปิดพอร์ตจำลองด้วย Netcat เพื่อทดสอบ Nmap
sudo nc -l -p 53               # เปิด Listen พอร์ต 53 (ต้องใช้ sudo เพราะพอร์ต < 1024)

# ทดสอบการเชื่อมต่อและวิเคราะห์ Packet สดด้วย Wireshark
ping <ip>                      # ส่ง ICMP Echo Request ต่อเนื่อง (กด Ctrl+C เพื่อหยุด)
wireshark &                    # เปิด Wireshark จาก Terminal เพื่อดักจับทราฟฟิกบน eth0/tun0

# ตรวจสอบและแก้ไข DNS Resolver / Local Hosts (ใช้ mousepad ใน GUI หรือ nano ใน Terminal)
cat /etc/hosts
cat /etc/resolv.conf
sudo mousepad /etc/resolv.conf   # แก้ไข nameserver (เช่น 8.8.8.8 / 1.1.1.1)
sudo mousepad /etc/hosts         # ผูก IP <-> ชื่อโดเมนแบบ Local
resolvectl status
dig example.com               # สืบค้น DNS Record (ค่าเริ่มต้น = A record / IPv4)
dig example.com ns            # หา Authoritative Name Server (NS) ของโดเมน
dig example.com mx            # หา Mail Server (MX) ของโดเมน
dig axfr @<ns-ip> target.com  # ทดสอบ DNS Zone Transfer จาก NS ของเป้าหมาย
nslookup example.com          # สืบค้น IP ของโดเมน (ใช้ได้ทั้ง Windows & Linux)
nslookup -type=ns example.com # หา Name Server (NS) ของโดเมน
nslookup -type=mx example.com # หา Mail Server (MX) ของโดเมน
nslookup -type=txt example.com # หา TXT record (SPF, DMARC, Verification tokens)
nslookup <target-ip>          # Reverse DNS Lookup (หาชื่อโดเมน/PTR จาก IP)
nslookup example.com 8.8.8.8  # ระบุ DNS Server ปลายทางที่ต้องการถามเอง
```

- **`ifconfig`:** แสดงค่า `inet` (IPv4), `netmask`, `broadcast`, `inet6` (IPv6), และ `ether` (MAC) ของทุก Interface ที่เปิดใช้งานอยู่ (เพิ่ม `-a` เพื่อดูตัวที่ปิดอยู่ด้วย) และใช้ `sudo ifconfig eth0 <ip>` เพื่อเปลี่ยน/ตั้งค่า IP ชั่วคราว (รีบูตแล้วหาย — ถ้าเน็ตหลุดให้ใช้ `sudo dhclient eth0` ดึงค่า DHCP กลับมา)
- **`iwconfig` / `iw dev`:** ใช้กับ Wireless Interface โดยเฉพาะ (ดูชื่อ Wi-Fi/ESSID, คลื่นความถี่, และโหมด **`Managed`** สำหรับต่อเน็ตทั่วไป vs **`Monitor`** สำหรับดักจับ Handshake/PMKID ในงาน Wi-Fi Auditing)
- **`ip -c addr` (`ip a`):** คำสั่งยุคใหม่จากชุด `iproute2` แทน `ifconfig` (`-c` = ใส่สี, `-br` = brief แสดงสรุปบรรทัดเดียว)
- **`ip link` (`ip l`):** จัดการระดับ Layer 2 (เปิด/ปิด Interface `up`/`down` หรือเปลี่ยน MAC Address สำหรับ MAC Spoofing)
- **`macchanger`:** เครื่องมือช่วยเปลี่ยน MAC Address อัตโนมัติ (`-r` สุ่ม MAC ใหม่, `-p` คืนค่าโรงงาน, `-s` ดู MAC ปัจจุบัน)
- **`ip route` (`ip r`):** ดูเส้นทางวิ่งของ Packet และ Default Gateway (สำคัญมากตอน **Pivoting** เพื่อดูว่าเครื่องเชื่อมต่อไป Subnet ไหนได้อีก)
- **`ip neigh` (`ip n`):** ดูตาราง ARP Cache เพื่อเช็ก IP + MAC ของเครื่องอื่นในวง LAN ที่เคยคุยกัน (หาเป้าหมายแบบเงียบๆ ไม่ต้อง Scan)
- **`dhclient`:** สั่งคืน IP (`-r` = Release) หรือขอ IP ใหม่ (`sudo dhclient eth0`) จาก DHCP Server ทันที (เช็กประวัติการเช่าได้ที่ `/var/lib/dhcp/`)
- **`/etc/hosts` & `/etc/resolv.conf` & `dig`:** `/etc/hosts` คือด่านแรกที่ Linux เช็กก่อนถาม DNS Server จริงใน `/etc/resolv.conf` (`nameserver 8.8.8.8`); ใช้ `sudo mousepad` (GUI Editor บน Kali) หรือ `sudo nano` แก้ไขไฟล์ระบบได้ (ระวัง DHCP อาจเขียนทับ `/etc/resolv.conf` เมื่อต่อเน็ตใหม่); ใช้ `dig` สืบค้น DNS Record (`A`, `AAAA`, `NS`, `MX`, `TXT`) หรือทดสอบ Zone Transfer (`axfr`)
- **`ss -tulpn`:** เช็ก Port ที่เปิดฟังอยู่ (`t`=TCP, `u`=UDP, `l`=Listening, `p`=Process, `n`=Numeric port) เพื่อดูว่า Service ไหนเปิดรับจาก `0.0.0.0` (ทุกขา) หรือ `127.0.0.1` (`lo` อย่างเดียว)
- **`nmap` (Network Mapper):** เครื่องมือสำรวจเครือข่ายและสแกนพอร์ต (ใช้ `nmap -h` เพื่อดูโครงสร้างคำสั่ง `nmap [Scan Type] [Options] {target}`)
  - **Scan Techniques:** `-sn` (Ping Sweep), `-sS` (TCP SYN/Half-open ต้องใช้ `sudo`), `-sT` (TCP Connect ครบ 3-Way Handshake), `-sU` (UDP Scan เช่น DNS 53 / SNMP 161), `-sA` (ACK Scan เช็กกฎ Firewall Filtered/Unfiltered), `-sW` (Window Scan ดู TCP Window Size), `-sM` (Maimon Scan เปิด `FIN+ACK`), `-sX` (Xmas Scan เปิดธง `FIN+PSH+URG` สว่างเหมือนต้นคริสต์มาส ใช้หลบ Firewall Stateless รุ่นเก่า — พอร์ตปิดตอบ `RST`, เปิด/กรองจะเงียบ `open|filtered` · ใช้ไม่ได้กับ Windows)
  - **Discovery & Output Flags:** `-v` (Verbose แสดงผล Real-time), `-p-` (สแกนครบ 65,535 พอร์ต — *หากไม่ระบุ `-p` Nmap จะสแกนแค่ 1,000 พอร์ตยอดนิยม*), `-sV` (ส่ง Probe เช็ก Service & Version จริง — *สำคัญมาก เพราะปกติ Nmap แค่เดาชื่อ Service จากตาราง `/etc/services` เช่น เห็นพอร์ต 53 ก็เดาว่า `domain` ทั้งที่อาจเป็น `nc -l -p 53`!*), `-A` (Aggressive = `-O` OS + `-sV` Version + `-sC` Default Scripts + `--traceroute`; เช่น `nmap -v -A scanme.nmap.org`)
  - **`nmap -sT -A <ip>`:** รวม `-sT` (TCP Connect Scan ครบ 3-Way Handshake — ไม่ต้องใช้ `sudo` และผ่าน Proxy ได้ชัวร์) + `-A` (ตรวจ OS `-O`, Version `-sV`, Default Scripts `-sC`, `--traceroute`) — *⚠️ ข้อควรระวัง:* เสียงดังและติด Log ชัดเจน ใช้ตอนล็อกเป้าแล้วอยากขุดลึกเท่านั้น
- **`nc -l -p 53` (Netcat Listener):** เปิดรับการเชื่อมต่อบนพอร์ต 53 เพื่อทดสอบการสแกน (พอร์ต `0–1023` เป็น Privileged Ports ต้องใช้ `sudo` เสมอ)

---

## 🧠 Feynman Takeaway & Reflection

> [!TIP]
> - **IP ผูกกับ "ขา" (Interface) ไม่ใช่ "ตัวเครื่อง":** เครื่องเดียวมีได้หลาย IP พร้อมกันตามขา (`lo`, `eth0`, `wlan0`, `tun0`) — เวลาตั้ง Reverse Shell ต้องเลือก IP ของขาที่วิ่งถึงเหยื่อ และเครื่องที่มีหลายขาข้ามวงคือจุดทองของ **Pivoting**
> - **ทุกคำสั่ง Networking ทำงานคนละชั้นใน TCP/IP:** ล่างสุด (`MAC` / `ARP` / `ip link` / `macchanger`) คุยกันในวง LAN; ชั้นกลาง (`IPv4/6` / `DHCP` / `ip route`) ส่งข้ามวง; ชั้นขนส่ง (`TCP 3-Way Handshake` vs `UDP` / `Port` / `nmap` / `ss`) เลือกประตู; ชั้นบน (`DNS` `/etc/hosts ➔ /etc/resolv.conf` / `Apache`) คือตัวโปรแกรมจริง
> - **อย่าเชื่อทฤษฎีในหนังสือจนกว่าจะเปิด Wireshark ดูเอง:** `-sS` ที่เรียกกันว่า *Stealth Scan* แค่ไม่จบ Handshake กับ Web App แต่ใน **IP Header** ยังติด IP ต้นทางของเราชัด 100% เท่ากับ `-sT` — และ **MAC Filtering** ก็กันแฮ็กเกอร์ไม่ได้จริงเพราะ MAC ส่งแบบ Plaintext จนโดน `airodump-ng` + Deauth + MAC Spoofing ทะลุได้ทันที!

---

[← Previous](02-inodes-filesystem-structure.md) | [📚 Topic Hub](../linux-internals-and-security.md) | [Next →](04-source-compilation-toolchain.md)
