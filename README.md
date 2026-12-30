# Derestricted: faster e-bikes and scooter for GTA 6

The electric scooter and the e-bikes of GTA 6 are slow. This mod takes the limiter off. Get on and
ride: there is no menu, no key and nothing on the screen.

[![An Erode e-bike passes between two cars, then a Fan-E scooter flies down the highway](docs/demo.webp)](https://cdn.jsdelivr.net/gh/Dr1mS/Derestricted@main/docs/demo.mp4)

[Watch the clip](https://cdn.jsdelivr.net/gh/Dr1mS/Derestricted@main/docs/demo.mp4) (27 seconds, no sound): the Erode, then the Fan-E, filmed in the game at normal speed.

| Vehicle | Stock | With the mod |
| --- | --- | --- |
| Shift-E Fan-E (scooter) | about 59 km/h (the game's own estimate) | 98 km/h |
| Del Perro Erode (e-bike) | 61 km/h | 122 km/h |
| Walter LomBike (rental e-bike) | not measured | limited to 85 km/h: it is a city rental, after all |

Everything else on the road stays as it is. The top speeds with the mod and the Erode's stock speed
were measured in the game, except the LomBike's 85, which is the limit set in the file.

## Install

You need GTA 6 1.0.2.1 offline, with a launcher that runs
[VISE](https://github.com/letilav0/VISE) and its Luau scripts.

1. Copy `scripts/derestricted.luau` into the `scripts` folder of your launcher.
2. That's it. With `enable_luau_watch = true` in `vise.ini`, it loads without restarting the game.

To remove it, delete the file. The mod writes nothing to your save.

## Riding

- **Pedal** with the trigger. The bike keeps gaining speed on the flat.
- **Tap A** to speed up twice as fast.
- **Steer** and the push lets go, so you slow down a little in corners and the bike turns.
- **Brake, jump or crash** and the push lets go too.

## How it works

The scooter only needs two of the game's own settings: `MODIFY_VEHICLE_TOP_SPEED` at +100 % and a
torque bonus. The game accepts them on the e-bikes too, but the Erode still stops at 61 km/h. So the
bikes also get a gentle push along the way they are already going, frame by frame, up to their limit.

The limits are at the top of the file, in km/h: `erode = 122 / 3.6, lombike = 85 / 3.6`.

## Limits

- Tried on one PC only: Windows 11, Tequila 1.0.0, VISE 1.2.1, GTA 6 1.0.2.1, with a controller.
  The keyboard should work but has not been tried.
- Downhill, a bike can go past its limit: the mod stops pushing, it does not brake.
- Do not combine it with another top speed setting, such as Handling & Stance in the VISE menu: they
  change the same values.
- Story mode only.

Unofficial fan project, not affiliated with or endorsed by Rockstar Games or Take-Two.
Licence: Apache-2.0.
