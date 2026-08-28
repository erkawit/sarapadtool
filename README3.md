# 📄 ระบบสแกนเอกสาร (Document Scanner Module)
**URL ของระบบ:** `http://localhost/sarapadtool/scanner`
**อ้างอิงฟังก์ชันการทำงาน:** NAPS2 (Not Another PDF Scanner 2)

---

## 📌 1. ภาพรวมของระบบ (System Overview)
โมดูลนี้ถูกออกแบบมาเพื่อใช้สแกนเอกสารจากเครื่องสแกนเนอร์ที่เชื่อมต่อผ่าน USB โดยตรงเข้าสู่ระบบ `sarapadtool` ผ่านหน้าเว็บเพจ ผู้ใช้สามารถจัดการเอกสาร (เพิ่ม, ลบ, หมุน, จัดเรียง) และบันทึกเป็น PDF หรือรูปภาพได้ทันที

**สถาปัตยกรรมระบบ (Architecture):**
* **Frontend:** HTML5, CSS3, JavaScript (จัดการ UI, WebUSB Check, การเรียงหน้าเอกสาร)
* **Backend / Local Bridge:** เนื่องจาก Browser ไม่สามารถเรียกใช้ Driver TWAIN/WIA ได้โดยตรง ระบบนี้จะสื่อสารกับ **Sarapad Local Agent** (รันที่ `http://localhost:8081`) เพื่อสั่งการเครื่องสแกนเนอร์ฮาร์ดแวร์

---

## ⚙️ 2. ฟังก์ชันการทำงานหลัก (Core Features)
ระบบยึดประสบการณ์การใช้งานแบบ NAPS2 โดยมีฟังก์ชันดังนี้:

1.  **Profile Management (การจัดการโปรไฟล์เครื่องสแกน):**
    * สามารถเพิ่มอุปกรณ์สแกนเนอร์ได้หลายเครื่อง
    * ตั้งค่าความละเอียด (DPI), โหมดสี (Color, Grayscale, B&W), ขนาดกระดาษ (A4, Letter) ล่วงหน้าได้
2.  **USB Device Detection:**
    * ตรวจสอบการเชื่อมต่อ USB ของเครื่องสแกนเนอร์ผ่าน Browser
3.  **Page Management (การจัดการหน้ากระดาษ):**
    * **เพิ่มหน้า:** สแกนต่อยอดจากไฟล์เดิม หรืออัปโหลดรูปภาพเข้ามาแทรก
    * **ลบหน้า:** ลบหน้าที่ไม่ต้องการออก
    * **แก้ไข/จัดเรียง:** รองรับ Drag & Drop เพื่อสลับหน้ากระดาษ, หมุนภาพซ้าย/ขวา (Rotate)
4.  **Export & Save:**
    * รวมไฟล์ทั้งหมดแล้วอัปโหลดเข้าระบบ `sarapadtool` เป็น PDF หรือ TIFF/JPEG

---

## 🖥️ 3. การออกแบบหน้าจอ (UI/UX Layout)
ระบบเน้นความสะดวกและใช้งานง่าย (User-friendly):

* **Top Toolbar:** ปุ่มคำสั่งขนาดใหญ่ เช่น `[สแกน]`, `[โปรไฟล์]`, `[บันทึกเป็น PDF]`, `[อัปโหลดเข้าระบบ]`
* **Sidebar (ซ้าย):** แสดงสถานะการเชื่อมต่อ USB และเลือกโปรไฟล์เครื่องสแกน
* **Main Canvas (ขวา):** พื้นที่แสดงผลหน้ากระดาษแบบ Grid รองรับการคลิกเลือก (Selection) และลากวาง (Drag & Drop) เพื่อจัดเรียง
* **Context Menu (คลิกขวาที่ภาพ):** มีเมนู หมุนภาพ, ลบ, ดูภาพขยาย

---

## 💻 4. ชุดคำสั่ง JavaScript เบื้องต้น (Implementation Code)

### 4.1. การตรวจสอบการเชื่อมต่อ USB เครื่องสแกนเนอร์ (WebUSB API)
ใช้เพื่อเช็คว่ามีอุปกรณ์เชื่อมต่ออยู่หรือไม่ (ผู้ใช้ต้องกดยืนยันผ่าน Browser)

```javascript
// ฟังก์ชันสำหรับตรวจสอบและขอสิทธิ์เชื่อมต่อ USB Scanner เบื้องต้น
async function checkUSBScanner() {
    try {
        // ขอสิทธิ์เข้าถึงอุปกรณ์ USB (สามารถระบุ vendorId ของเครื่องสแกนได้)
        const device = await navigator.usb.requestDevice({ filters: [] });
        console.log(`เชื่อมต่อแล้ว: ${device.productName} (ผู้ผลิต: ${device.manufacturerName})`);
        
        // อัปเดต UI เพื่อแสดงสถานะ
        document.getElementById('scanner-status').innerText = `พร้อมใช้งาน: ${device.productName}`;
        document.getElementById('scanner-status').className = "status-ready";
        
    } catch (error) {
        console.error("ไม่สามารถเชื่อมต่อ USB ได้:", error);
        document.getElementById('scanner-status').innerText = "ไม่พบอุปกรณ์สแกนเนอร์";
        document.getElementById('scanner-status').className = "status-error";
    }
}

// ผูกฟังก์ชันกับปุ่ม "ตรวจสอบเครื่องสแกน"
document.getElementById('btn-check-usb').addEventListener('click', checkUSBScanner);