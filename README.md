# Galaxy Runner

Jump between small planets, bring gold back to your city, then take a ship out to discover thirteen landmarks.

![Home city](docs/evidence/city.png)

[View the camera and shop comparisons](docs/GDD.md#v1-playtest-revisions)

## Play

Open project.godot in Xogot 4.8, wait for the first import, then press Play. The entry scene is scenes/main.tscn. To build for a browser, use the Web preset and keep all index files together on an HTTP server with WebAssembly support. Use a WebGL 2 browser in landscape. Browser progress uses local site storage. Editor playtests start fresh.

| Where | Controls |
| --- | --- |
| Run | Steer with A and D. Press Space at the cyan arrow. P or Esc pauses. |
| City | Walk with WASD or click the ground. Open Map to pick a destination for automatic travel. Run follows the bridges through Iris to Luna. E enters a nearby shop or boards the ship. U changes hull at the dock. |
| Shops | Walk up to a display or click it. E confirms the preview. Esc leaves without buying. |
| Polar | Press B from the city. Pick a building and an open site, then confirm. Moving a building is free. |
| Flight | Mouse steers, W and S move forward and back, A and D strafe. Space skips a discovery flyby. E returns home. Esc releases the pointer. Click to capture it again. |
| Settings | M toggles sound. F1 opens live lighting controls on the title screen, in the city and on runs. Debug playtests also offer gold and restart controls. |

On mobile, use the on-screen controls, tap to travel and drag to steer the ship.

![Build on Polar](docs/evidence/builder.png)

## Design and source

The [supplied design document](docs/Galaxy%20Runner%20%E2%80%94%20Game%20Design%20Document.pdf) and asset manifest provided the starting point. The [v1 design notes](docs/GDD.md) record how the original brief and playtest feedback shaped the controls, routes, city, economy, flight and presentation. The PDF preserves the original direction.

The scenes folder holds editable worlds, the pilot, the harbor, vehicles and interface. The scripts folder implements the game loop and progression. Find shaders and graphics in art, music and cues in audio and licensed models and type in assets. See [asset restoration](docs/ASSET_RESTORE.md) and [build notes](docs/BUILD_NOTES.md).

The setup-finished tag marks the initial project. The v1 branch and tag mark the first playable release.

Code is [MIT licensed](LICENSE). Models by Quaternius and Lilita One have [separate terms](THIRD_PARTY_NOTICES.md).
