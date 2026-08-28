# SarapadTool (All-in-One Utility Web App)

เว็บแอปพลิเคชันรวมเครื่องมืออเนกประสงค์ พัฒนาด้วย PHP และ TailwindCSS

## 📌 ฟีเจอร์ที่รองรับ (Features)
- **สร้าง QR Code**: Text, URL, WiFi, Contact (vCard)
- **สร้าง Barcode**: Code 128, EAN-13, etc.
- **ย่อลิงก์ (URL Shortener)**: พร้อมระบบนับจำนวนคลิก
- **ย่อขนาดรูปภาพ (Resize Image)**: รองรับ JPG, PNG
- **บีบอัดไฟล์ (Zip)**: รวมไฟล์หลายไฟล์เป็น .zip
- **ระบบสมาชิก**: Guest / User (แยกสิทธิ์การใช้งาน)
- **บันทึกประวัติ (Logs)**: อัตโนมัติ

## 🛠️ การติดตั้ง (Installation)

1. **Database Setup**:
   - สร้างฐานข้อมูลชื่อ `sarapadtool_db`
   - นำเข้าไฟล์ `database.sql` ลงในฐานข้อมูล
   - หรือเปิดไฟล์ `setup.php` ในเบราว์เซอร์เพื่อติดตั้งอัตโนมัติ (http://localhost/sarapadtool/setup.php)

2. **Dependencies**:
   - รันคำสั่ง `composer install` เพื่อติดตั้งไลบรารีที่จำเป็น (QR Code, Barcode)

3. **Folder Permissions**:
   - ตรวจสอบว่าโฟลเดอร์ `uploads/` สามารถเขียนไฟล์ได้ (chmod 777)

## 👤 บัญชีผู้ใช้ทดสอบ (Test User)
สมัครสมาชิกใหม่ได้ที่หน้า `login.php` หรือใช้ระบบ Guest ได้ทันที

---
**Technical Stack:** PHP 7.4+, MySQL, TailwindCSS, SweetAlert2, Flatpickr