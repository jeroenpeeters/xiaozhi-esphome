# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

ESPHome configurations that turn Xiaozhi AI devices (ESP32-S3 based) into Home Assistant voice assistants, with on-device wake word (`micro_wake_word`) and per-state character graphics on the display.

This is a **fork** of `RealDeco/xiaozhi-esphome` (`origin` = `jeroenpeeters/xiaozhi-esphome`, `upstream` = `RealDeco/xiaozhi-esphome`). Most of the content is RealDeco's. This fork is used for one device only: a Spotpear Ball (round GC9A01A 240x240) running `devices/Spotpear Balls/Ball_v2.yaml`, turned into "Gaby", a child-safe assistant for a 7-year-old.

There is no build system, no tests and no application code — only ESPHome YAML, PNG/GIF/FLAC assets, Markdown and a small `flash.sh`.

## What this fork adds on top of upstream

All fork changes to `Ball_v2.yaml` are marked with "this fork" comments; keep that when syncing with upstream so they are easy to re-apply.

- **Gaby character** (`images/Gaby/240x240`, user-made images; only resize/wire them, don't draw them). Uses the shared `images/Mute` image as its mute screen.
- **Idle animation**: `interval` + `idle_variation` script + `idle_variant`/`blinks_left` globals. Each idle moment: 60% a blink series (2–4 blinks, random pauses), 20% `idle_1`, 20% `idle_2`; the plain idle image is only shown between blinks. Tunables are the `blink_*` / `idle_variant_ms` substitutions.
- **Image control from Home Assistant**: `Gaby afbeelding` select (`image_override`) and the API action `toon_afbeelding(afbeelding, seconden)`. The `idle_page` lambda maps options **by index**, so keep `override_images[]` in sync with the option order.
- **"Hey Gaby" wake word**: `wake_words/hey_gaby/` (trained locally with the TaterTotterson microWakeWord trainer). ESPHome's manifest schema rejects unknown keys, so trainer manifests must be trimmed; `tensor_arena_size` must be large enough (older ESPHome trusts it, newer probes).
- **Child-safe prompt**: `Prompts/Mara.txt`.
- **Compatibility with the older ESPHome in the Home Assistant add-on** (2025.10) as well as current releases (2026.x): use `active_index()` instead of `current_option()` (0 = In Home Assistant, 1 = On device), a generic `as_timer` lambda for `get_timers()` (map in old, vector in new), and `const_cast` where newer ESPHome returns `const audio::AudioFile *`.

## Layout

- `devices/<Device>/*.yaml` — standalone ESPHome configs, one per device (e.g. `Spotpear Balls/Ball_v1.yaml`, `Ball_v2.yaml`).
- `devices/Under_Development/Modular/` — upstream's newer package-based configs (`core.yaml`, `display_pages.yaml`, `HW/<device>_hw.yaml`, Sendspin variants, Ball v3). Not used by this fork.
- `images/<Character>/{240x240,240x320,...,fullsize}/<state>.png` — display graphics; `images/Mute` is a shared mute image.
- `sounds/` — startup/wake sounds referenced by URL.
- `wake_words/` — custom microWakeWord models (this fork).
- `Prompts/*.txt` — persona prompts for the Home Assistant conversation agent.

## How the configs work

- The `substitutions:` block is the user-facing knob set: `name` (must stay the device's ESPHome name, here `esphome-web-0bac48`), `imagemodel`, image/sound URLs, colours, fonts, pins.
- Images, sounds and wake word models are fetched **at compile time from GitHub URLs**. Fork-only assets (Gaby, `wake_words/`) are referenced from `jeroenpeeters/xiaozhi-esphome` `main`, so they only work once pushed there.
- Display rendering is in the `display:` pages; `draw_display` picks a page from `voice_assistant_phase` (idle=1, listening=2, thinking=3, replying=4, not_ready=10, error=11, muted=12, timer_finished=20). The display has `update_interval: never`; redraw with `component.update: s3_box_lcd` or `draw_display`.
- Home Assistant installs whatever YAML is in its own ESPHome Device Builder, not this repo — changes here must be copied there (or flashed with `flash.sh`).

## Working on it

- Local toolchain: `.venv/bin/esphome` (current ESPHome). Validate with `esphome config`, build with `esphome compile`; a `secrets.yaml` with `wifi_ssid`/`wifi_password` next to the YAML is needed (gitignored). Compile against both the add-on's ESPHome version and the current one before committing.
- `./flash.sh <ip> [--clean] [--logs]` builds `Ball_v2.yaml` locally and flashes it over OTA.
- Paths contain spaces — always quote them.
- `.idea/` is untracked JetBrains config; don't commit it.
