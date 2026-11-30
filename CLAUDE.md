# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

ESPHome configurations that turn Xiaozhi AI devices (ESP32-S3 based) into Home Assistant voice assistants, with on-device wake word (`micro_wake_word`) and per-state character graphics on the display.

This is a **fork** of `RealDeco/xiaozhi-esphome` (`origin` = `jeroenpeeters/xiaozhi-esphome`; no `upstream` remote is configured). Most of the content is RealDeco's; contributions here have mainly been character images (Gaby, Girl1).

There is no build system, no tests and no application code — only ESPHome YAML, PNG/GIF assets and Markdown.

## Layout

- `devices/<Device>/*.yaml` — one standalone ESPHome config per device. Each file is self-contained (~850–1050 lines); there are no shared packages/includes.
  - `Spotpear Balls/Ball v1.yaml`, `Ball v2.yaml` — stable configs.
  - `Spotpear Muma/Muma.yaml` — Muma Box / Horse.
  - `Breadboard/breadbord.yaml` (sic) — DIY build; pinout is documented in `devices/Breadboard/README.md`.
  - `Spotgear Puck/` — README only; the Puck uses the Ball v2 config.
  - `Under_Development/v1.yaml` (Ball v1 + DIY) and `v2.yaml` (Ball v2, Puck, Muma) — beta configs where new features land first. The per-device configs are meant to stay stable.
- `images/<Character>/{240x240,240x320,fullsize}/<state>.png` — display graphics. Required states: `loading`, `idle`, `listening`, `thinking`, `replying`, `error`, `timer_finished`. 240x240 is for round GC9A01 displays, 240x320 for the 2.4" ILI9341. Extra files (e.g. Gaby's `blink.png` and GIMP source `gaby.xcf`) are fine; only the state names are referenced. Some characters (Casita, Gaby) only have 240x240.
- `images/Mute/{240x240,240x320}/mute.png` — shared mute overlay, not a character.
- `Prompts/*.txt` — persona prompts to paste into the Home Assistant conversation agent "Instructions" field.

## How the configs work

- The `substitutions:` block at the top is the user-facing knob set: `name` (must stay the device's original ESPHome name when adopting), `friendly_name`, `imagemodel` (character folder name), illustration URLs, background colours, font settings.
- Images are fetched **at compile time from GitHub URLs**, e.g. `https://github.com/RealDeco/xiaozhi-esphome/raw/main/images/${imagemodel}/240x240/idle.png`. Consequences:
  - A new character only works once it is pushed to the repo the URL points at. URLs currently point at **RealDeco's** repo, not this fork — change the base URL if testing images that exist only here.
  - Folder names are case-sensitive and must match `imagemodel` exactly.
  - When adding a character, also add it to the `imagemodel` options comment in each device YAML. (That comment is currently stale: it omits Cybergirl, Max and Gaby.)
- Resolution selection differs per config: the stable Ball v1/v2 and Muma configs hardcode `240x240` in the URLs, while `breadbord.yaml` and both `Under_Development` configs use `${imagewidth}x${imageheight}` substitutions and also load the `Mute` image (`mute_illustration_file`). Choosing a character that lacks the selected resolution folder fails at compile time.
- Display rendering is in the `display:` lambda, switching on `voice_assistant_phase` (ids defined in substitutions: idle=1, listening=2, thinking=3, replying=4, not_ready=10, error=11, muted=12, timer_finished=20).
- Target: `esp32-s3-devkitc-1`, 16MB flash, octal PSRAM, `esp-idf` framework, `min_version: 2025.5.0`.

## Working on it

- No local toolchain is installed (`esphome` CLI is not on PATH). To validate a config: `pip install esphome` then `esphome config "devices/Spotpear Balls/Ball v2.yaml"`; full compile with `esphome compile ...`. Normally configs are installed via the ESPHome dashboard in Home Assistant (see README).
- Paths contain spaces — always quote them.
- When changing shared behaviour, the same change usually has to be applied to every device YAML by hand, since they are copies rather than shared packages.
- New images: provide all seven states in each resolution folder you support; keep transparent/simple backgrounds that match the `*_background_color` substitutions.
- `.idea/` is untracked JetBrains config; don't commit it.
