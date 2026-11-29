# Pigeon Cam

A high chase-drone camera for Assetto Corsa, built as a Custom Shaders Patch Lua script. It hangs above and behind the car, aims down the road, and lags just enough to feel like a real drone instead of a rigid bumper cam.

## Install

1. Grab `pigeon-cam-<version>.zip` from [Releases](https://github.com/zeroGrip/pigeon-cam/releases/latest).
2. Drag the zip straight onto Content Manager (or use *Install from file*).

That's it. CM unpacks it to `extension/lua/chaser-camera/pigeon-cam/` for you.

## Turn it on

Content Manager → **Settings** → **Custom Shaders Patch** → **Chase** → tick **Active** → select **Pigeon Cam**.

Hop in the car, switch to the chase camera, and you're flying.

## Settings

The script is three independent layers: **where the drone sits**, **where the lens points**, and **how much it lags in motion**. Tune them in exactly that order — first on a paused replay, then while driving.

### Position & optics (where the camera hangs)

| Setting | What it does | How to use it |
| --- | --- | --- |
| `FOV` | Field of view / focal length | **30–40°** compresses perspective and makes the track flat and readable, like a helicopter telephoto. **50–65°** adds speed and width but distorts the edges. |
| `HEIGHT` | Height above the car (m) | Sets how much track you see. Higher = more corners in frame. |
| `DISTANCE` | Offset behind the car (m) | Sets the tilt. `0` is a straight top-down view; raising it turns that into a high chase cam. |
| `SIDE_OFFSET` | Lateral shift (m) | Look into a corner from the outside or inside without the car blocking the braking point. |

### Aiming (where the lens looks)

| Setting | What it does | How to use it |
| --- | --- | --- |
| `LOOK_AHEAD` | Aim point ahead of the car (m) | Pushes the car into the lower part of the frame and opens up the road. `0` keeps the car dead center. |
| `PITCH_OFFSET_DEG` | Manual tilt up/down (deg) | Fine-tune the composition after `LOOK_AHEAD`. Negative tilts down, positive tilts up toward the horizon. |

### Corners & inertia

| Setting | What it does | How to use it |
| --- | --- | --- |
| `USE_FIXED_YAW` | Locks screen rotation (`0` / `1`) | `0` — the camera rotates with the car. `1` — fixed compass view, like a minimap; the car turns underneath. |
| `FIXED_YAW_DEG` | Compass angle (0–360°) | Only used when `USE_FIXED_YAW = 1`. Rotates the track in frame, e.g. to make the main straight run bottom-to-top. |
| `YAW_SMOOTH` | How fast the camera follows heading | Only used when `USE_FIXED_YAW = 0`. **0.5–1.5** = lazy drone that shows slides and entry angle. **5+** = hard lock to the tail. |
| `POS_SMOOTH` | How fast the drone catches the car | **1.5–3.0** lets the car pull ahead under acceleration and close in under braking — heavy drone feel. **8+** = rigid. |
| `LOOK_SMOOTH` | How fast the lens tracks the target | Always keep it **higher** than `POS_SMOOTH`. Too low and the car slides out of frame in sharp turns. |

### Tuning order

1. **Pause the replay** in a corner you actually want to show.
2. **Set `FOV`** (35–45° is the sweet spot for onboard-style videos). Don't touch it afterwards, or you'll have to redo the geometry.
3. **Shape the geometry** with `HEIGHT`, `DISTANCE`, and `SIDE_OFFSET`. Fit the braking point, apex, and exit in frame. The `HEIGHT / DISTANCE` ratio controls how steep the view feels.
4. **Set `LOOK_AHEAD`** until the car sits in the lower third and the road ahead opens up. Nudge `PITCH_OFFSET_DEG` if you need a bit more or less sky.
5. **Play the replay** and pick the rotation mode:
   - Full-lap flyover → keep `USE_FIXED_YAW = 0` and drop `YAW_SMOOTH` to taste (usually 0.8–1.5).
   - One tricky chicane without screen rotation → set `USE_FIXED_YAW = 1` and dial in `FIXED_YAW_DEG`.
6. **Dial in inertia**: `POS_SMOOTH` first (how much the car wanders in frame under braking/acceleration), then `LOOK_SMOOTH` about 1.5–2 points higher so the lens keeps up.

### Quick fixes

- Camera feels twitchy in corners → lower `YAW_SMOOTH`.
- Car drifts out of frame on exits → raise `LOOK_SMOOTH`.
- Too floaty / disconnected → raise `POS_SMOOTH`.
- Everything looks flat and far away → lower `HEIGHT` or raise `FOV`.

All values live in `settings.ini` next to the script, so you can also edit them by hand or copy a known-good file between installs.
