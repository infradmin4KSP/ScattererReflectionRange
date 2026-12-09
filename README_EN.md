# Scatterer Reflection Range

[Русский](README.md)

![ScattererReflectionRange](https://raw.githubusercontent.com/infradmin4KSP/ScattererReflectionRange/HEAD/img/screenshot.png)

A mod for Kerbal Space Program 1.12.5: the Sun, the coronas from star mods, and distant bodies show up in the reflections on vessel parts. Especially useful in game installs with visual mods that change or add stars, planets and effects in interplanetary space.

Depends on Scatterer — any copy will do, whether the standalone one or the one from the Volumetric Clouds package.

Vanilla KSP renders the reflection probe with one camera in one pass: water, local objects and scaled space together. It renders from the vessel's position, with one near and one far plane, on a black background (in space) or a sky-colored one (in an atmosphere). This pass does not render the galaxy. Scaled space is the same Unity scene, only at its own scale and with its own offset. Rendering it from the vessel's position in one pass with local objects means mixing two scales in one depth buffer. Presumably that is why Scatterer made its own `ReflectionProbeFixer`. But it inherited the far plane of the vanilla probe.

Scatterer draws reflections into the KSP probe with a separate scaled-space camera, `ScattererReflectionProbeScaledSpaceCamera`, and copies the settings of the probe camera into it — including the far plane of `110000` m that KSP sets for the probe in local space. In scaled space (1:6000) that is 660,000 km, about 2.5 solar radii: everything farther is cut from the reflections. What looks like a reflection of the star is only a highlight: the part's own shader computes it from the Sun's directional light, and the highlight shows none of the star's detail.

Before every render of Scatterer's camera, this mod raises that camera's far plane to the far plane of KSP's main scaled-space camera. All of scaled space ends up in the probe: the entire Sun, star coronas, distant planets. The mod has no settings of its own. It works with the vanilla Sun and, in theory, with any star mods.

## Requirements

- KSP **1.12.5**
- Scatterer — a required dependency (tested with version 0.0878 from CKAN and with the version from Volumetric Clouds)

## Manual installation

Copy the `GameData/ScattererReflectionRange` folder from the archive into KSP's `GameData/`.

## Reflection settings

Reflections on vessel parts come from KSP's reflection probe; it works only in flight. Scatterer draws scaled space into it, and if the probe does not update, Scatterer's camera does not render at all — so the mod has nothing to do. The probe's behavior is set by two sliders on the Graphics tab:

- "Reflection Refresh Mode:" — Off, Low, Medium, Every Frame (in `settings.cfg` — `REFLECTION_PROBE_REFRESH_MODE`, 0…3). Low and Medium spread one probe update over several frames (Low renders the faces one by one, Medium all at once), while Every Frame updates the whole probe every frame.
- "Reflection Texture Resolution:" — 128, 256, 512, 1024, 2048 (`REFLECTION_PROBE_TEXTURE_RESOLUTION`, 0…4). If the video card does not support cube maps that large, KSP lowers the chosen value.

A higher mode makes reflections follow the scene faster, and a larger texture makes them sharper; both cost frame time. KSP's defaults are Off and 256: the probe is off, and the mod changes nothing until the player turns reflections on.

The Deferred mod changes these settings on every scene load. It always replaces Off with Low, so with Deferred, reflections are always on after a scene load. In addition, its `Deferred.cfg` (in the `zzz_Deferred` folder in `GameData`) has the keys `capReflectionProbeRefreshRate` and `capReflectionProbeResolution`: when they are `True`, Deferred lowers a mode above Low to Low, and a resolution above 256 to 256. The settings window then shows the lowered values, and it looks as if the settings are not saved. To remove this cap, set both keys to `False`.

The KSP reflection probe renders without HDR, so in reflections the brightness of a very bright star disc is clipped.

## What the mod does not do

- Without Scatterer the mod does nothing.
- Scatterer's ocean does not read the reflection probe at all, so the mod changes nothing there.

## Messages in KSP.log

All the mod's lines start with `[SRR]`. In a Release build the mod logs only a warning when there is nowhere to raise the far plane to, and an error if its handler failed. Silence in the log is normal, but it does not by itself prove the mod is working: without Scatterer, with reflections off in the KSP settings, or with Scatterer's camera named differently, the mod is silent too.

In a Debug build the mod writes one more line the first time it raises the far plane: it reports that Scatterer's camera was found and gives the camera's far plane before and after.

## Other

License: MIT — [LICENSE](LICENSE).

Version history — [CHANGELOG_EN.md](CHANGELOG_EN.md).
