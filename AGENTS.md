# AGENTS.md

กติกาสำหรับ Codex และคนที่ทำงานต่อในโปรเจกต์นี้

## ภาษา
- คุยกับเจ้าของโปรเจกต์เป็นภาษาไทยเป็นหลัก
- ชื่อไฟล์ path class function และ code ใช้ภาษาอังกฤษตามจริงได้

## วิธีทำงาน
- อ่าน `PROJECT_CONTEXT.md`, `WORK_LOG.md`, `TODO.md` ก่อนเริ่มแก้โค้ด
- ก่อนแก้ระบบใหญ่ ให้ตรวจไฟล์จริงด้วย `rg`, `sed`, `git status`
- ห้ามเดาว่าระบบมีอยู่แล้ว ถ้าไม่มีหลักฐานจากไฟล์
- แก้แบบเล็กและตรวจได้ก่อน ไม่รื้อทั้งโปรเจกต์โดยไม่จำเป็น
- ใช้ pattern เดิมของ Godot project นี้ก่อนสร้าง abstraction ใหม่
- ใช้ `apply_patch` สำหรับแก้ไฟล์ด้วยมือ
- ห้าม revert งานของผู้ใช้หรือไฟล์ dirty ที่ไม่เกี่ยวข้อง

## Godot
- โปรเจกต์นี้ใช้ Godot 4.7
- main scene ปัจจุบันคือ `world.tscn`
- `world.tscn` คือ main project scene ห้ามใช้เป็นสนามทดลอง content ใหม่ถ้าเจ้าของโปรเจกต์ยังไม่อนุญาต
- ใช้ `test_world.tscn` สำหรับทดลอง content ใหม่ของ AI agents ก่อน เช่น item, zombie, loot, combat, car tuning
- ตรวจโหลดโปรเจกต์ด้วย:

```bash
godot --headless --quit --path .
```

- warning เรื่อง UID ของ ammo resource มีอยู่เดิม ไม่ใช่ fatal
- ถ้าทำ mobile UI ให้ใช้ `CanvasLayer`
- ถ้าทำ gameplay object ให้แยกเป็น scene/script ของตัวเอง แล้วค่อย instance ใน `test_world.tscn` ก่อน
- เมื่อเจ้าของโปรเจกต์บอกว่าพร้อมแล้ว ค่อยย้ายสิ่งที่ผ่านการทดสอบจาก `test_world.tscn` ไป `world.tscn`

## โครงสร้างที่ควรรักษา
- `world.tscn` เป็น main composition scene ไม่ใช่ที่เก็บ logic ทั้งหมด
- `test_world.tscn` เป็น sandbox สำหรับ AI agents และ content testing
- ระบบใหม่ควรแยกเป็น scene/script เช่น:
  - `gui/mobile_controls.tscn`
  - `environment/objects/drivable_car.tscn`
  - `environment/objects/drivable_uaz.tscn`
  - zombie scene ในอนาคต
  - loot spawner ในอนาคต

## สิ่งที่ควรระวัง
- `InventoryUI` เดิมออกแบบมาสำหรับ mouse/drag มากกว่า mobile touch
- ปุ่ม mobile ต้องส่ง action เดิมของ Godot เช่น `move_left`, `attack`, `interact`
- `InteractionArea` ใช้ร่วมทั้ง item และ object อื่น เช่น รถ
- รถขับได้ที่ทำใหม่แยกจาก `environment/objects/vehicle.gd` เพราะไฟล์นั้นเป็นซากรถ/searchable static object
- punch direction บน mobile ยังควรปรับต่อ เพราะปุ่ม `ATK` อาจไม่ควรใช้ mouse/touch position
