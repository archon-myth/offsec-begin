# Phase A — Bash Utility Scripts

> **Authorized Lab Use Only:** สคริปต์ในโฟลเดอร์นี้สร้างขึ้นเพื่อฝึกพื้นฐาน Bash Scripting และ Text Processing บน Lab ส่วนตัวเท่านั้น

| Script | Purpose | Related Notes |
| :--- | :--- | :--- |
| [`ping-sweep.sh`](ping-sweep.sh) | เช็ก Host ที่ตอบสนอง ICMP จาก `/24` prefix หรือไฟล์รายชื่อ (`targets.txt`) พร้อมบันทึกผลลงไฟล์ | [bash-scripting-mastery.md](../notes/bash-scripting-mastery.md) |
| [`nmap-parse.sh`](nmap-parse.sh) | แปลงไฟล์ผลลัพธ์ Nmap แบบออฟไลน์ (`-oN` หรือ `-oG`) ให้เป็นตารางอ่านง่ายหรือ CSV (ไม่ยิง Network) | [linux-internals-and-security.md](../notes/linux-internals-and-security.md) |

---

## Usage

ให้สิทธิ์รันก่อนใช้งานใน Linux / Kali:

```bash
chmod +x ping-sweep.sh nmap-parse.sh
```

### 1. `ping-sweep.sh`

```bash
# เช็กช่วง /24 ใน VirtualBox Host-Only Lab
./ping-sweep.sh -p 192.168.56

# เช็กจากไฟล์เป้าหมาย (ข้ามบรรทัดว่างและ comment ที่ขึ้นต้นด้วย #) และบันทึกผล
./ping-sweep.sh -f targets.txt -c 2 -W 1 -o live_hosts.txt
```

ตัวอย่าง Output:

```text
[*] Checking 192.168.56.1-254 (count=1, timeout=1s)...
[+] 192.168.56.1 is UP
[+] 192.168.56.101 is UP
[*] Done: 2/254 host(s) responded.
```

### 2. `nmap-parse.sh`

```bash
# แสดงผลเป็นตารางจากไฟล์ -oN หรือ -oG
./nmap-parse.sh scan.nmap
./nmap-parse.sh scan.gnmap

# ส่งออกเป็น CSV สำหรับนำไปใช้งานต่อ
./nmap-parse.sh -f csv scan.gnmap > open_ports.csv
```

ตัวอย่าง Output:

```text
HOST               PORT     PROTO  STATE    SERVICE
----               ----     -----  -----    -------
192.168.56.101     22       tcp    open     ssh
192.168.56.101     80       tcp    open     http
```
