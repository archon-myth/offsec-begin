[← Previous](01-ipv4-addressing-subnetting.md) | [📚 Topic Hub](../networking-packet-mechanics.md) | [Next →](03-tcp-3way-handshake.md)

# Module 02: Layer 2 vs Layer 3 Mechanics

> **Topic:** [Networking & Packet Mechanics (TCP/IP & Wire Analysis)](../networking-packet-mechanics.md) · **Phase:** [Phase A — Core Foundations](../../) · **Status:** ✅ Complete

> [!NOTE]
> **Core Concept:** Layer 2 (Data Link) ส่งต่อด้วย MAC Address บน Switch vs Layer 3 (Network) ส่งต่อด้วย IP Address ข้าม Router

---

## 📝 Key Mechanics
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

### Switch, MAC Address & CAM Table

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

### ทำไมไม่ต่อ Switch ชน Switch ไปเรื่อยๆ ต้องมี Router คั่นกลางทำไม?

1. **กัน Broadcast Storm (พายุ Broadcast):** Switch ส่งต่อ Broadcast (`ARP Request`) ออก **ทุกพอร์ต** — ถ้าต่อ Switch พ่วงกันทั้งโลกโดยไม่มี Router คั่น ทุกเครื่องบนโลกจะอยู่ใน **วง LAN เดียวกันหมด** แค่เปิดเครื่องส่ง ARP ก็ท่วมทั้งโลกจนเน็ตล่ม
2. **คุยข้าม Subnet / คนละวงไม่ได้:** Switch อ่าน IP ไม่เป็น — ถ้า PC อยู่คนละวง (เช่น `192.168.1.x` กับ `10.0.0.x`) ต่อให้เสียบ Switch เดียวกันตรงๆ ก็คุยกันไม่ได้ ต้องมี **Router** มาคั่นกลางเพื่อเปิดอ่าน **IP Address** และส่งต่อข้ามวง
3. **ความปลอดภัย & การแบ่งเขต (Segmentation):** Switch ชน Switch เท่ากับเปิดโอกาสให้ทำ ARP Spoofing / Sniffing ข้ามหากันได้ทั้งก้อน — การมี Router คั่นช่วยให้ตั้ง **Firewall / ACL** คุมได้ว่าวงไหนห้ามคุยกับวงไหน
- *สรุป 2 บทบาทในตัวเดียว (ภาพจำ "ด่านชายแดนระหว่าง 2 ประเทศ"):*
  - **แยกวง (L2):** กั้น Broadcast ไม่ให้เสียงประกาศในวง A ทะลุไปกวนวง B
  - **เชื่อมวง (L3):** แต่ถ้าวง A อยากส่งข้อมูลข้ามไปวง B Router จะอ่าน IP แล้วส่งผ่านด่านข้ามวงให้ *(หรือตั้ง Firewall บล็อกถ้าไม่อยากให้คุยกัน)*

### Default Gateway (ประตูทางออกของวง LAN — ภาพจำ: "ป้อมยามหน้าทางออกหมู่บ้าน")

- **คืออะไร:** IP Address ขาในของ Router ที่ต่ออยู่ในวง LAN เดียวกับเรา (เช่น `192.168.1.1`) · เช็กด้วย `ipconfig` (Windows) หรือ `ip route` (Linux $\rightarrow$ ดูบรรทัด `default via ...`)
- **กฎ 2 ทางแยก:** เมื่อ PC ต้นทาง (เช่น `192.168.1.10/24`) จะส่งข้อมูลไปหาปลายทาง:
  1. **เช็ก Subnet Mask ก่อน:** *"ปลายทางอยู่ Subnet เดียวกันไหม?"*
  2. **ทางที่ 1 — อยู่วงเดียวกัน** (เช่น `192.168.1.20`): ยิง ARP หา MAC ของ `.20` แล้วส่งผ่าน Switch ตรงๆ **ไม่ต้องผ่าน Gateway** *(เดินไปบ้านเพื่อนในหมู่บ้านเดียวกัน)*
  3. **ทางที่ 2 — อยู่คนละวง / นอก Subnet** (เช่น `8.8.8.8`): PC ส่งตรงเองไม่ได้ จึงต้อง **โยน Packet ไปให้ Default Gateway (`192.168.1.1`)** โดยแปะ **Destination IP = `8.8.8.8`** แต่แปะ **Destination MAC = MAC ของ Router** (ไม่ใช่ MAC ของ `8.8.8.8`!) *(ต้องผ่านป้อมยามก่อนออกนอกหมู่บ้าน)*
- *จุด Troubleshooting คลาสสิก:* **ถ้าตั้ง Default Gateway ผิดหรือไม่มี Gateway** $\rightarrow$ เครื่องยัง `ping` คุยกับเครื่องอื่นในวง LAN เดียวกันได้ปกติ แต่จะ **ออกอินเทอร์เน็ตหรือคุยข้ามวงไม่ได้เลย**

### Routing Table & Path Selection (Router เลือกเส้นทางยังไง?)

- เมื่อ Packet วิ่งมาถึง Router จะเปิดดู **Destination IP** เทียบกับ **Routing Table** (`ip route` / `route -n` / `show ip route`) เพื่อหาว่า:
  - *"เครือข่ายปลายทางนี้อยู่ติดกับขาไหนของฉัน (Directly Connected)?"*
  - *"หรือต้องส่งต่อให้ Router ตัวถัดไป (Next Hop) ตัวไหน?"*
  - ถ้าไม่รู้จักปลายทางเลย จะส่งไปตาม **Default Route (`0.0.0.0/0`)** ออกสู่อินเทอร์เน็ต

### กลไก Hop-by-Hop: Layer 2 เปลี่ยนทุกก้าว, Layer 3 คงเดิม (+ TTL ลด 1)

- เมื่อ Packet วิ่งผ่าน Router 1 ตัว (1 Hop):
  - **Layer 2 (MAC Header) ถูกถอดทิ้งแล้วห่อใหม่ทุก Hop:** `Source MAC` เปลี่ยนเป็น MAC ขาออกของ Router และ `Destination MAC` เปลี่ยนเป็น MAC ของ Router ตัวถัดไป (หรือปลายทาง)
  - **Layer 3 (IP Header) คงเดิม:** `Source IP` และ `Destination IP` ยังเป็นต้นทางและปลายทางจริงเสมอ *(ยกเว้นกรณีทำ NAT เปลี่ยน Private $\leftrightarrow$ Public IP)*
  - **TTL (Time To Live) ลดลง 1 เสมอ:** ป้องกัน Packet วนลูปไม่รู้จบในเครือข่าย (หาก TTL เหลือ `0` Router จะทิ้ง Packet และส่ง `ICMP Time Exceeded` กลับ — เป็นกลไกเบื้องหลังคำสั่ง `traceroute`)

### ICMP (Internet Control Message Protocol — โปรโตคอลแจ้งข่าว/เช็กสภาพถนนระดับ Layer 3)

- **คืออะไร:** โปรโตคอล Layer 3 สำหรับ **ส่งข้อความแจ้งเตือนและตรวจเช็กเครือข่าย** (ไม่มี Port Number แบบ TCP/UDP — เปรียบเหมือน *"ข้อความเช็กสภาพถนน"* ไม่ใช่รถขนส่งข้อมูล)
- **2 เครื่องมือหลักที่ใช้ ICMP:**
  1. **`ping`:** ส่ง **ICMP Echo Request** (*"อยู่ไหม?"*) $\rightarrow$ ปลายทางตอบ **ICMP Echo Reply** (*"อยู่! ตอบใน ... ms"*)
  2. **`traceroute` / `tracert`:** ไล่ส่ง Packet โดยเพิ่ม `TTL = 1, 2, 3...` ทีละก้าว เพื่อให้ Router แต่ละตัวที่ทำ TTL หมดอายุส่ง **ICMP Time Exceeded** กลับมาบอกพิกัดทีละ Hop
- **Error ยอดฮิต:** `Destination Unreachable` (ไปไม่ถึง/ไม่มี Route หรือ `Port Unreachable` ตอนสแกน UDP แล้วพอร์ตปิด) · `Request Timed Out` (เงียบหาย — อาจโดน Firewall บล็อก ICMP)
- *มุมมอง OffSec:* แอดมินมักบล็อก ICMP (`ping` ไม่ติด) เพื่อซ่อนเครื่อง ทำให้เวลาสแกน Nmap ต้องใช้แฟล็ก **`-Pn`** (*ข้ามการส่ง ICMP/Host Discovery แล้วสแกนพอร์ตตรงๆ เลย*)

### DNS Server (Domain Name System — "สมุดรายชื่อผู้ติดต่อของอินเทอร์เน็ต")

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

## 🔄 End-to-End Packet Flow (ตัวอย่าง Lab: ข้ามวง LAN $\rightarrow$ WAN $\rightarrow$ Web Server)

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

---

## 🧠 Feynman Takeaway & Reflection

> [!TIP]
> **💡 แก่นความคิดและกลไกสำคัญ (Core Mental Models)**
> - **Switch = ถนนในหมู่บ้าน (Layer 2) · Router = ด่านชายแดน (Layer 3):** Switch อ่านเฉพาะ `MAC` (`CAM Table`) และส่งต่อ Broadcast ทั้งวง — Router ทำ **2 บทบาทในตัวเดียว** คือ **"แยกวง"** (กั้น Broadcast ไม่ให้ท่วมข้ามเครือข่าย) และ **"เชื่อมวง"** (อ่าน `IP` + `Routing Table` เพื่อส่งต่อข้าม Subnet)
> - **Default Gateway = ป้อมยามทางออกหมู่บ้าน:** เครื่องลูกข่ายเช็ก `Subnet Mask` ก่อนเสมอ — ถ้าปลายทางอยู่คนละวง จะ **ไม่ยิง ARP หาปลายทาง** แต่ยิง ARP ถามหา **MAC ของ Default Gateway** เพื่อฝาก Router พาออกนอกวง
> - **Hop-by-Hop Header Swapping:** ระหว่างวิ่งข้าม Router, **Layer 3 (`IP`) คงเดิม** *(ยกเว้น NAT)* แต่ **Layer 2 (`MAC`) ถูกถอดทิ้งและห่อใหม่ทุก Hop** พร้อมลดค่า **TTL ลง 1** เสมอ
> - **DNS vs ARP (อย่าจำสลับ):** **DNS** แปลง `ชื่อเว็บ → IP` (`UDP 53`) · **ARP** แปลง `IP → MAC` (ในวง LAN) · และทั้งคู่มี Cache เพื่อไม่ต้องถามซ้ำทุกแพ็กเก็ต

> [!WARNING]
> **⚠️ กับดักทางเทคนิคและข้อควรระวัง (Gotchas & Pitfalls)**
> 1. **ตั้ง Gateway ผิด = คุยใน LAN ได้ แต่ออกเน็ตไม่ได้:** เพราะการคุยใน Subnet เดียวกันวิ่งตรงผ่าน Switch ไม่ต้องพึ่ง Gateway แต่ถ้าออกนอกวงเมื่อไร Packet จะหาทางออกไม่เจอทันที
> 2. **ARP เชื่อคนง่าย + เขียนทับ Cache ได้ทันที:** ไม่มีระบบยืนยันตัวตน จึงเป็นจุดตั้งต้นของการโจมตี **ARP Poisoning / MITM** (หลอกเครื่องเหยื่อให้ส่ง Traffic ผ่านเครื่อง Attacker ก่อนออก Router)
> 3. **ICMP โดนบล็อกบ่อย (`ping` ไม่ติดไม่ได้แปลว่าเครื่องดับ):** แอดมินมักปิด ICMP Echo เพื่อซ่อนเครื่อง — ใน Nmap ต้องใช้ **`-Pn`** เพื่อข้าม Host Discovery แล้วสแกนพอร์ตตรงๆ

---

[← Previous](01-ipv4-addressing-subnetting.md) | [📚 Topic Hub](../networking-packet-mechanics.md) | [Next →](03-tcp-3way-handshake.md)
