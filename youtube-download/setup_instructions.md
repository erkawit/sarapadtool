# คำแนะนำการติดตั้ง (Setup Instructions)

เพื่อให้ระบบทำงานได้สมบูรณ์ จำเป็นต้องติดตั้งเครื่องมือ 2 อย่างนี้บนเครื่องเซิร์ฟเวอร์ (หรือเครื่องคอมพิวเตอร์ของคุณที่รัน XAMPP):

## 1. ติดตั้ง yt-dlp (จำเป็นต้องมี)

โปรแกรมหลักสำหรับดาวน์โหลดวิดีโอ

1. ดาวน์โหลดไฟล์ `yt-dlp.exe` จาก: https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp.exe
2. นำไฟล์ `yt-dlp.exe` ไปวางไว้ในโฟลเดอร์ `c:\windows` หรือ `c:\windows\system32` (เพื่อให้เรียกใช้งานได้จากทุกที่)
   - หรือวางไว้ในโฟลเดอร์โปรเจกต์ `c:\xampp\htdocs\youtube-download\` และแก้ไขไฟล์ `api/download.php` บรรทัด `define('YTDLP_PATH', 'yt-dlp');` เป็น `define('YTDLP_PATH', __DIR__ . '/../yt-dlp.exe');`

## 2. ติดตั้ง FFmpeg (จำเป็นสำหรับการแปลงไฟล์เสียง MP3 และรวมวิดีโอความละเอียดสูง)

หากไม่มี FFmpeg ระบบจะไม่สามารถแปลงเป็น MP3 ได้ และวิดีโอ 1080p ขึ้นไปอาจจะไม่มีเสียง

1. ดาวน์โหลด FFmpeg (Windows Build) จาก: https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip
2. แตกไฟล์ zip ออกมา
3. เข้าไปในโฟลเดอร์ `bin` จะเจอไฟล์ `ffmpeg.exe`
4. นำไฟล์ `ffmpeg.exe` ไปวางไว้ที่เดียวกับ `yt-dlp.exe` (เช่น `c:\windows` หรือโฟลเดอร์โปรเจกต์)

## การตรวจสอบ

เปิด Command Prompt (cmd) แล้วพิมพ์คำสั่งต่อไปนี้เพื่อเช็คว่าติดตั้งเรียบร้อยหรือไม่:

```cmd
yt-dlp --version
ffmpeg -version
```

ถ้าขึ้นเลขเวอร์ชั่นแสดงว่าติดตั้งเรียบร้อยแล้ว ใช้งานระบบได้ทันที!
