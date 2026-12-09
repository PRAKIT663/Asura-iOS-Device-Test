# Asura iOS device test

ต้นแบบสำหรับ iPhone A16 ก่อนเริ่มเชื่อมเกม Asura’s Wrath รุ่น PS3 Europe (BLES01227)

รอบทดสอบนี้ใช้คำสั่ง PowerPC ที่เขียนขึ้นเอง 4 คำสั่ง ส่งผ่าน PPU lifter ของ ps3recomp แล้วคอมไพล์เป็น ARM64 ล่วงหน้า แอปรันผลลัพธ์กับอินพุต 3 ชุดและส่งเฟรมสีฟ้าอมเขียวให้ Metal หนึ่งเฟรม การทดสอบนี้ยังไม่เรียกโค้ดเกม, SPU, กราฟิก RSX หรือเสียง

1. เปิด Actions → Asura iPhone device test แล้วเลือกรอบบน main หรือกด Run workflow
2. เมื่อผ่าน ดาวน์โหลด artifact ชื่อ AsuraProbe-unsigned และแตก ZIP เพื่อรับ IPA
3. เซ็นและติดตั้ง IPA บน iPhone ตามวิธีที่ใช้กับแอปทดสอบของคุณ
4. เปิด Asura Device Test แล้วตรวจว่าขึ้น PPU arithmetic: 3/3 และ Metal frame: OK พร้อมแถบสีฟ้าอมเขียว

ใช้เฉพาะ source ใน repository นี้และ ps3recomp ตาม commit ใน workflow ไม่ต้องตั้งค่า secrets หรือแนบ ISO ในขั้นนี้ ต้องมี macOS กับ iPhone SDK สำหรับสร้าง IPA

ทดสอบเฉพาะฝั่ง CPU บนคอมด้วย Bash, Python 3 และ C++17 โดยรัน `bash tools/build.sh /path/to/ps3recomp --host-only`
