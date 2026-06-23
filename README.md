<div align="center">

![NXx Hub](https://capsule-render.vercel.app/api?type=waving&color=0:5865F2,100:7289DA&height=220&section=header&text=NXx%20HUB&fontSize=80&fontColor=ffffff&fontAlignY=38&animation=fadeIn&desc=Roblox%20Script%20Hub&descSize=22&descAlignY=60&descColor=dfe3ff)

<br>

**A modular, multi-feature Roblox script hub built on [Rayfield](https://github.com/SiriusSoftwareLtd/Rayfield).**
**55 independent modules. One clean UI.**

<br>

[![Version](https://img.shields.io/badge/version-3.0.0-5865F2?style=for-the-badge&labelColor=23272A)](https://github.com/Vokthos/NXx-Hub)
&nbsp;
[![Status](https://img.shields.io/badge/status-active-43B581?style=for-the-badge&labelColor=23272A)](https://github.com/Vokthos/NXx-Hub)
&nbsp;
[![Lines](https://img.shields.io/badge/~4900_lines-Luau-8A63D2?style=for-the-badge&labelColor=23272A)](source/NXx-Hub.lua)
&nbsp;
[![License](https://img.shields.io/badge/license-MIT-555?style=for-the-badge&labelColor=23272A)](LICENSE)

</div>

---

## Quick Start

Paste into your executor's script console:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/ValkorX/Nxx-Hub/refs/heads/main/Vokthos-Hub.lua"))()
```

> **Toggle UI:** `Insert` key &nbsp;|&nbsp; Works on PC and Mobile (on-screen button)

**Tested executors:** Synapse X · KRNL · Delta · Fluxus · Solara

---

## Features

<table>
<tr>
<td valign="top" width="20%">

### 🏃 Movement
- Speed Hack
- Noclip
- Fly (BodyVelocity)
- CFrame Fly
- TFly (Toggle + key)
- WalkFling
- Reach Extender

</td>
<td valign="top" width="20%">

### ⚔️ Combat
- God Mode
- Aimbot
- Hitbox Expander
- Kill Aura (players)
- NPC Aura
- NPC Speed
- Fling

</td>
<td valign="top" width="20%">

### 🌀 Teleport
- TP Tool (click-to-tp)
- Goto Player
- Bring Player
- Waypoints
- Orbit Player

</td>
<td valign="top" width="20%">

### 👁️ Visuals
- ESP (name / HP / dist / team)
- NPC ESP (name / HP / dist)
- X-Ray (transparent world)
- FullBright
- Chams
- ToolView (icons above heads)
- ToolView2 (live server panel)

</td>
<td valign="top" width="20%">

### 🛡️ Protection
- Anti-Kick
- Anti-Fling
- Anti-Knockback
- Anti-Void
- Adonis Bypass
- Fake Lag

</td>
</tr>
<tr>
<td valign="top" width="20%">

### 🛠️ Tools
- BTools (delete / copy)
- Inspect (surface GUI)
- GrabTools (range / loop)
- CopyTools (from player)
- SaveTools / LoadTools
- VoidNPCs
- Turtle Spy
- Dex Explorer

</td>
<td valign="top" width="20%">

### 🎮 Extras
- Infinite Jump
- Anti-AFK
- Spin
- FlyCar
- SpeedCar v2
- JumpPower Spoof
- Anti-Lag
- NoSit
- Scare
- Invisible (respawn-safe)

</td>
<td valign="top" width="20%">

### 📡 Server
- Server Hop
- Respawn
- Reset
- View Players

</td>
<td valign="top" width="20%">

### 📊 Info
- Ping Display
- FPS Display

</td>
<td valign="top" width="20%">

### 🔍 Scripts
- SimpleSpy
- Cobalt
- Server Spy

</td>
</tr>
</table>

---

## Honest Notes

> These are client-side features. They only affect your local game session unless the server explicitly trusts client input.

| Feature | Reality |
|---|---|
| **God Mode** | Sets `MaxHealth` and `Health` locally — games with server-authoritative health will undo it |
| **Invisible** | Swaps your character with a semi-transparent clone — invisible to other players server-side; reverts on death |
| **Anti-Kick** | Hooks `__namecall` on the game metatable to intercept `:Kick()` calls — works against basic kicks, not server-forced disconnects |
| **ESP / Chams** | `BillboardGui` client-side — not visible to other players, not detectable server-side |
| **X-Ray** | Sets `LocalTransparencyModifier = 1` on non-character parts — client only |
| **Adonis Bypass** | Depends on the admin version in-game — may fail on updated servers |
| **GrabTools** | Uses `hum:EquipTool()` — requires server to allow tool ownership transfer |
| **SpeedCar v2** | Targets `VehicleSeat.Occupant` — standard vehicle seats only |
| **Aimbot** | Rotates your camera toward nearest target — requires you to fire manually |

---

## Architecture

```
NXx-Hub.lua
├── State          — shared flags (isMobile, toggles, etc.)
├── Modules        — 55 self-contained feature tables
│   ├── Speed, Noclip, Fly, CFrameFly, TFly, WalkFling
│   ├── God, Aimbot, Hitbox, Aura, NPCAura, NPCSpeed, Fling
│   ├── TPTool, Goto, Bring, Waypoints, Orbit
│   ├── ESP, NPCESP, XRay, FullBright, Chams
│   ├── ToolView, ToolView2
│   ├── BTools, Inspect, GrabTools, CopyTools, ToolStorage, VoidNPCs
│   ├── AntiKick, AntiFling, AntiKnockback, AntiVoid, AdonisBypass, FakeLag
│   ├── InfiniteJump, AntiAFK, Spin, FlyCar, SpeedCar, JumpPowerSpoof
│   ├── Invisible, NoSit, Scare, Reach
│   ├── AntiLag, Ping, FPS
│   ├── Server, Respawn, Reset, View
│   └── Dex
└── UI             — Rayfield tabs wired to each module
```

Each module exposes a consistent interface (`Toggle`, `Set`, `Execute`, or `Run`) so they can be called independently from the UI or console via `getgenv().NXxHub`.

---

## Credits

| | |
|---|---|
| **Author** | [Vokthos](https://github.com/Vokthos) |
| **UI Framework** | [Rayfield](https://github.com/SiriusSoftwareLtd/Rayfield) by Sirius Software |
| **Inspiration** | [Infinite Yield](https://github.com/EdgeIY/infiniteyield) · [Nameless Admin](https://github.com/ltseverydayyou/Nameless-Admin) |
| **Tool spy scripts** | SimpleSpy · Cobalt · Server Spy · Turtle Spy |
| **Last updated** | 2026-06-17 |

---

## License

Released under the [MIT License](LICENSE). Use at your own risk.

<div align="center">

<br>

*Client-side scripts can get your account flagged or banned on games that actively detect them. You are responsible for how you use this.*

<br>

![Footer](https://capsule-render.vercel.app/api?type=waving&color=0:7289DA,100:5865F2&height=120&section=footer)

</div>
