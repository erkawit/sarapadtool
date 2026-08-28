# YouTube Video & Audio Downloader Web App

โปรเจกต์เว็บแอปพลิเคชันสำหรับดาวน์โหลดวิดีโอจาก YouTube และแพลตฟอร์มอื่นๆ พร้อมฟังก์ชันแปลงเป็นไฟล์เสียง (MP3) โดยมีระบบหลังบ้านที่เรียกใช้งาน `yt-dlp` ผ่าน Command Line และหน้าบ้านที่ออกแบบให้ใช้งานง่ายและสวยงาม

## 🛠 เทคโนโลยีที่ใช้ (Tech Stack)

### Front-end

- **HTML5 / Vanilla JavaScript:** โครงสร้างหลักและจัดการลอจิกฝั่งไคลเอนต์ (Fetch API)
- **Tailwind CSS (CDN):** จัดการ UI ให้มีความสวยงาม ทันสมัย และ Responsive
- **SweetAlert2 (CDN):** จัดการ Popup Alerts และ Loading UI แจ้งเตือนสถานะการทำงานให้ผู้ใช้ทราบ
- **FontAwesome (CDN):** (ทางเลือก) สำหรับไอคอนตกแต่งปุ่มและอินเทอร์เฟซ

### Back-end

- **PHP:** รับ Request จากหน้าบ้าน ตรวจสอบ URL และสร้าง Command execution
- **yt-dlp:** ไลบรารีหลักในการดึงข้อมูลและดาวน์โหลดสื่อ
- **FFmpeg:** เครื่องมือจำเป็นที่ต้องติดตั้งบนเซิร์ฟเวอร์เพื่อให้ `yt-dlp` สามารถแปลงไฟล์วิดีโอเป็นเสียง (Extract Audio) และรวมภาพกับเสียงความละเอียดสูงได้

---

## 📂 โครงสร้างไฟล์ (File Structure)

```text
/youtube-downloader
│
├── index.html           # หน้า UI หลัก (Tailwind + SweetAlert2)
├── assets/
│   ├── js/
│   │   └── app.js       # จัดการเหตุการณ์เมื่อกดดาวน์โหลด
│   └── css/
│       └── style.css    # (ถ้ามี Custom CSS เพิ่มเติม)
│
├── api/
│   └── download.php     # API รับข้อมูลและสั่งรัน yt-dlp ผ่าน shell_exec()
│
├── downloads/           # โฟลเดอร์เก็บไฟล์ที่ดาวน์โหลดเสร็จ (ต้องตั้งสิทธิ์ 777 หรือเขียนได้)
│
└── README.md            # คู่มือโปรเจกต์
```
