# PROJECT_CONTEXT.md

ความจำโปรเจกต์ MiniDayZ Godot

## ภาพรวม
- โปรเจกต์นี้เป็นเกมแนว Mini DAYZ / survival top-down ใน Godot
- Godot version จาก `project.godot`: `4.7`
- main scene ปัจจุบัน: `world.tscn`
- `project.godot` ตั้ง `run/main_scene="uid://b3rbvu3iaughq"`
- `test_world.tscn` เป็นสำเนาสำหรับทดลอง content ใหม่
- ห้ามถือว่า content ใน `test_world.tscn` พร้อม production จนกว่าจะย้ายเข้า `world.tscn`

## Main World ปัจจุบัน
`world.tscn` ตอนนี้ประกอบด้วย:

```text
World
├── Ground
├── Player
│   └── Camera2D
├── DrivableVolga
├── DrivableUaz
└── CanvasLayer
    ├── StatusUI
    ├── InventoryUI
    └── MobileControls
```

## Test World
`test_world.tscn` ถูกคัดลอกจาก `world.tscn` เพื่อใช้เป็นสนามทดลองของ AI agents

ใช้สำหรับ:
- item pickup test
- zombie dummy
- combat loop
- loot spawner
- car tuning
- mobile UI experiment

หลักการ:
- ทดลองใน `test_world.tscn` ก่อน
- ถ้าผ่านและเจ้าของโปรเจกต์อนุญาต ค่อยย้ายเข้า `world.tscn`
- อย่าเพิ่ม content ทดลองลง `world.tscn` โดยตรง

## Player
- scene: `character/player/player.tscn`
- script: `character/player/player.gd`
- movement ใช้ `Input.get_vector("move_left", "move_right", "move_up", "move_down")`
- camera อยู่ใต้ player และเปิดใช้งานใน `world.tscn`
- มี state machine:
  - `Idle`
  - `Run`
  - `MeleeAttack`
  - `Aim`
- มี melee attack animation:
  - `melee_attack_down`
  - `melee_attack_left`
  - `melee_attack_right`
  - `melee_attack_up`

## UI
- `StatusUI`: `gui/status/status_ui.tscn`
- `InventoryUI`: `gui/inventory_ui.tscn`
- `MobileControls`: `gui/mobile_controls.tscn`
- inventory เปิด/ปิดด้วย action `toggle_inventory`
- keyboard เดิม: `Tab`
- mobile button: `INV`

## Mobile Controls
ไฟล์:
- `gui/mobile_controls.gd`
- `gui/mobile_controls.tscn`

ปุ่ม:
- joystick ซ้ายล่าง = movement
- `ATK` = action `attack`
- `USE` = action `interact`
- `INV` = action `toggle_inventory`

หน้าจอตั้งไว้:

```text
viewport_width = 1280
viewport_height = 720
stretch/mode = canvas_items
stretch/aspect = expand
```

## Inventory
- `InventoryUI.setup(player)` ถูกเรียกใน `world.gd`
- `InventoryUI` ถูกซ่อนตอนเริ่มเกม
- มีการแก้ `InventoryUI` ให้ไม่ crash เมื่อ `DetectionArea` เจอ `InteractionArea` ที่ไม่ใช่ item เช่น รถ

## Punch Attack
เพิ่มใน `character/player/player.gd`:

```gdscript
punch_damage = 8.0
punch_range = 18.0
punch_radius = 12.0
```

ระบบ punch:
- `MeleeAttack` state เรียก `owner.perform_punch_attack()`
- hit object ที่มี method:
  - `take_damage(damage, attacker)`
  - `apply_damage(damage, attacker)`
  - `damage(damage)`
  - `hit(damage, attacker)`

ยังไม่มี zombie/enemy จริงให้ทดสอบ damage แบบครบ loop

## Cars
มีรถ 2 แบบใน world:
- Volga: `environment/objects/drivable_car.tscn`
- UAZ: `environment/objects/drivable_uaz.tscn`

ใช้ script เดียว:
- `environment/objects/drivable_car.gd`

วิธีใช้:
- เดินเข้าใกล้รถ
- กด `USE` / `interact` เพื่อเข้ารถ
- joystick หรือ WASD เพื่อขับ
- กด `USE` อีกครั้งเพื่อลงรถ

ตอนเข้ารถ:
- ซ่อน player
- ปิด physics/input ของ player
- camera เปลี่ยนไปตามรถ
- เล่นเสียงเครื่อง idle

ตอนลงรถ:
- player กลับมา
- camera กลับไปตาม player
- player ถูกวางข้างรถ

## รถเดิมในโปรเจกต์
- `environment/objects/vehicle.gd` เป็น `StaticBody2D`
- ใช้กับซากรถ/searchable vehicle
- ไม่ใช่ระบบรถขับได้

## MCP
- มี GoPeak/Godot MCP plugin ใน `addons/`
- `project.godot` มี autoload:

```text
MCPRuntime="*res://addons/godot_mcp_runtime/mcp_runtime_autoload.gd"
```

เคยเชื่อม MCP manual ได้ผ่าน GoPeak bridge แต่ built-in MCP namespace ใน session อาจไม่ stable
