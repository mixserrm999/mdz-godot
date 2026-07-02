# TODO.md

งานต่อไป

## สำคัญที่สุด
1. แก้ punch direction บน mobile
   - ตอนกดปุ่ม `ATK` ไม่ควรใช้ตำแหน่ง mouse/touch ของปุ่ม
   - ควรโจมตีตาม `last_direction` หรือทิศ joystick ล่าสุด

2. เพิ่ม item test ใน `test_world.tscn`
   - food
   - drink
   - knife
   - backpack
   - melee weapon
   - ทดสอบ loop: เดินใกล้ item -> กด `USE` -> ของเข้า inventory -> กด `INV` ดูของ

3. ทำ zombie dummy
   - scene ง่าย ๆ
   - มี HP
   - มี `take_damage(damage, attacker)`
   - โดน punch แล้วเลือดลด
   - ตายแล้วหายไป

4. ทำ combat loop ขั้นแรก
   - player punch zombie ได้
   - zombie ไล่ player ได้
   - zombie ตี player ได้
   - `PlayerStatus.health` ลดได้

## รถ
5. ปรับ physics รถให้รู้สึกดีขึ้น
   - แยก forward/reverse
   - turn ตามความเร็ว
   - friction ดีขึ้น
   - จำกัดการหมุนตอนหยุด

6. เพิ่ม car UI เฉพาะตอนขับ
   - ปุ่มออกจากรถ
   - ปุ่ม forward/backward ถ้าต้องการแยกจาก joystick
   - ซ่อนปุ่ม player combat ขณะขับ

7. เพิ่ม fuel
   - fuel value
   - refuel action
   - ใช้ `asset/media/action/action_refuel_0.ogg`
   - ใช้ item `Car Toolbox` ภายหลังถ้าต้องซ่อมรถ

8. เพิ่ม damage รถ
   - ชนแล้วลด durability
   - smoke effect
   - car explosion ภายหลัง

## Inventory / Mobile
9. ปรับ inventory ให้เหมาะกับ touch
   - แตะ item เพื่อเลือก
   - เมนู `Use / Equip / Drop`
   - ลดการพึ่ง drag/drop
   - ปุ่มใหญ่ขึ้น

10. เพิ่ม pickup feedback
   - ข้อความหรือ icon เมื่อเก็บของ
   - เสียง pickup

## Loot / World
11. ทำ LootSpawner ใน `test_world.tscn` ก่อน
   - spawn item ตามจุดใกล้ player ก่อน
   - ภายหลังผูกกับเมือง/บ้าน/รถ/searchable object

12. ทำ container/search vehicle loot
   - ใช้รถ static เดิม `environment/objects/vehicle.gd`
   - เปิดท้ายรถแล้ว spawn loot

## Survival
13. ต่อ hunger/thirst loop
   - hunger ลด
   - thirst ลด
   - food เพิ่ม hunger
   - drink เพิ่ม thirst
   - health ลดถ้า hunger/thirst ต่ำ

## Save / Load
14. ทำ save/load หลัง gameplay loop ใช้ได้
   - player position
   - inventory
   - status
   - car position/state
   - world seed
   - loot/zombie state

## Technical cleanup
15. ตรวจไฟล์ dirty ที่ไม่ได้มาจากงานนี้ก่อน commit
   - มีไฟล์ `dev_res/data/*.translation` dirty อยู่เดิม
   - มี `test/tilemap_test.gd` dirty อยู่เดิม
   - ห้าม revert โดยไม่ได้รับอนุญาต
