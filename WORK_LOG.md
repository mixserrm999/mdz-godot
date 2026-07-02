# WORK_LOG.md

ประวัติงานที่ทำไปแล้ว

## วิเคราะห์โปรเจกต์
- ตรวจว่าโปรเจกต์เป็น Godot 4.7
- พบว่า main scene เดิมไม่ใช่ `world.tscn`
- สรุปว่าโปรเจกต์ยังเป็น prototype ไม่ใช่เกม playable สมบูรณ์

## Main Scene
- ตั้ง `world.tscn` เป็น main scene
- เพิ่ม `Ground`
- เพิ่ม `Player`
- เปิด `Player/Camera2D`
- ปิด `Ground/DevCamera`
- เพิ่ม `CanvasLayer`
- เพิ่ม `StatusUI`
- เพิ่ม `InventoryUI`
- เพิ่ม `world.gd` เพื่อ setup UI

## Mobile
- ตั้ง viewport เป็น `1280x720`
- ตั้ง stretch เป็น `canvas_items` + `expand`
- เพิ่ม `gui/mobile_controls.tscn`
- เพิ่ม `gui/mobile_controls.gd`
- เพิ่ม joystick ซ้ายล่าง
- เพิ่มปุ่ม:
  - `ATK`
  - `USE`
  - `INV`
- แก้ mobile input ให้ใช้ action เดิมของเกม
- แก้ joystick ให้ไม่ชนกับปุ่ม

## Inventory
- ต่อ `InventoryUI.setup(player)` ใน `world.gd`
- แก้ bug `InventoryUI` เมื่อเจอ `InteractionArea` ที่ไม่ใช่ item
- ตอนนี้รถไม่ทำให้ `InventoryUI` crash แล้ว

## Punch Attack
- เพิ่ม punch prototype ใน `character/player/player.gd`
- เพิ่ม `perform_punch_attack()`
- ให้ `MeleeAttack` state เรียก punch hit
- ใช้ animation melee attack เดิมเป็น punch ชั่วคราว
- ยังไม่มี enemy ให้เห็นผล damage จริง

## Drivable Cars
- เพิ่ม `environment/objects/drivable_car.gd`
- เพิ่ม `environment/objects/drivable_car.tscn` เป็น Volga
- เพิ่ม `environment/objects/drivable_uaz.tscn` เป็น UAZ
- วางรถ 2 คันใน `world.tscn`
- เข้า/ออกด้วย `USE`
- ขับด้วย joystick/WASD
- camera ตามรถตอนขับ
- camera กลับตาม player ตอนลงรถ
- แก้ texture รถจากไฟล์สีล้วนไปใช้ animation sprite sheet:
  - `asset/images/car/car_volga_anims.png`
  - `asset/images/car/car_uaz_anims.png`

## Test World
- สร้าง `test_world.tscn` จาก `world.tscn`
- เปลี่ยน root node เป็น `TestWorld`
- ใช้เป็น sandbox สำหรับ AI agents และ content testing
- `world.tscn` ยังเป็น main project scene

## MCP / GoPeak
- เคยแก้ปัญหา stale GoPeak process
- เปิด Godot editor และ GoPeak bridge ได้
- manual MCP JSON-RPC เคยเชื่อม editor ได้
- built-in `mcp__godot` namespace ใน session นี้เคย transport closed หลัง restart process

## Verification
ใช้คำสั่งนี้ตรวจหลายครั้ง:

```bash
godot --headless --quit --path .
```

ผลล่าสุดโหลดผ่าน `exit code 0`

warning ที่ยังเห็น:
- invalid UID ของ ammo resources
- MCP Runtime log
- resource leak ตอน headless quit

warning เหล่านี้ยังไม่ใช่ fatal scene load error
