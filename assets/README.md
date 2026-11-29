# README assets

`poster.webp` is original AI-generated project artwork, created with the built-in
ImageGen tool on October 19, 2026. It is a promotional voxel-world illustration,
not a gameplay screenshot or performance claim. The large stone lettering and
laptop portal form the README's main visual

`launcher.jpg` is an unaltered screenshot of the locally running native launcher,
captured on October 19, 2026. It contains no account information

The poster is 1672 × 941 pixels, encoded as WebP at quality 82 with metadata
removed — 356,088 bytes. Both images remain below the exporter's 2 MiB limit.
Keep images individually listed in the source allowlist and give each meaningful
alternative text

`dmg.svg` is hand-authored pixel art, not AI-generated artwork. It uses an original bright block landscape with a creeper face, bee, dragon silhouette and motion trail. `dmg.png` is the 785 × 452 release raster generated from that SVG. Finder disk-image backgrounds cannot animate, so the composition conveys motion without claiming animation.

## Native scenery

Version 0.9 uses original Minecraft models, textures and structure templates
read from the owner's installed game. It builds 40 area views, 65 resident types,
two hero actors and three passages in native SceneKit. Those Minecraft assets
are not bundled or committed. The approved poster supplies first-run fallback
Versions 0.4/0.5 used procedural stand-ins that were rejected for fidelity

The 0.9 composition pass used actual gameplay views as visual references:
[a village path](https://cdn-ak.f.st-hatena.com/images/fotolife/s/shiwaken/20230408/20230408192830.png),
[Mojang's plains village](https://www.minecraft.net/en-us/article/around-block--plains),
[a Nether fortress](https://livedoor.blogimg.jp/umidori50r/imgs/5/0/5006f1d1.png),
[a portal chamber](https://minecraft-seeds.com/wp-content/uploads/2021/03/4530634556500121041.png)
and [Mojang's End City](https://www.minecraft.net/en-us/article/end-city)
The reference images remain outside the repository and app; their pixels are not
used in the scenery. Sift views remain labelled as an artistic interpretation

The area list includes structure visits; it does not claim each stop is a
separate official biome. Sift area names, scenery and routes are interpretations
The README poster is unchanged, and `launcher.jpg` shows the earlier interface
The 0.8 launcher registers the bundled [Monocraft font](../vendor/README.md#monocraft)
for its own process; the font and full OFL notice are included in source exports

## Earlier illustrated launcher scenes

`overworld.jpg`, `nether.jpg`, `end.jpg` and `sift.jpg` are original project illustrations generated
with the built-in ImageGen tool on October 19, 2026, then encoded as JPEG at
quality 86 using macOS ImageIO through `sips`. Each is 1672 × 941 pixels; the
files are 667,489, 548,275, 390,036 and 599,049 bytes respectively. They contain no baked-in text
or game UI. The native launcher supplies camera drift, particles and scene fades
in code; these images are not video or gameplay captures. Original voxel actors
in `src/launcher/Adventure.swift` provide the moving creatures and portal

The mob revision uses the official [Happy Ghast](https://www.minecraft.net/en-us/article/happy-ghast),
[Ghast](https://www.minecraft.net/en-us/article/ghast) and
[Ender Dragon](https://www.minecraft.net/en-us/article/ender-dragon) articles and
[Mojang's Bedrock samples](https://github.com/Mojang/bedrock-samples) as visual
references for proportions, expressions, harness and wing anatomy
The launcher uses authored geometry and generated 16 × 16 pixel maps, not bundled
Mojang models or textures. The invented Sift creature and crude rider were removed

The README's original `poster.webp` is unchanged. These four images remain as
source artwork references, individually allowlisted for export. Version 0.4
replaces the launcher panoramas with a live native landscape and does not copy
these images into the app; its terrain, plants and resident groups are authored
in `src/launcher/Landscape.swift`

### Overworld prompt

Create one exquisite widescreen 16:9 cinematic voxel-world illustration for the animated background of a Minecraft Bedrock launcher on macOS. Original game-inspired artwork, not a screenshot, no interface or mockup. Landscape scene: luminous grass-topped block cliffs surrounding a turquoise waterfall and river, wind-shaped square pine trees, floating block cloud banks, distant mountain peaks in cool mist, small glowing vegetation. Eye-level wide camera, naturally layered foreground blocks / middle-distance waterfall / distant sky to support a very slow virtual camera drift. Premium contemporary game key art with precise cubic geometry and physically convincing soft sunlight, rich emerald and jade, cool cyan water and pale blue sky, morning light. Keep the left third and the bottom fifth visually quieter and darker so native white interface typography can be placed over it later, but do not render any lettering. The landscape must extend to every edge. No typography, no words, no numbers, no logos, no laptop, no borders, no characters, no buttons. It should feel like opening the door to a vast beautiful Minecraft world, spectacular yet not oversaturated. Output one finished high-quality landscape image

### Nether prompt

Create one exquisite 16:9 widescreen cinematic Minecraft-inspired voxel Nether landscape illustration for a premium native macOS game launcher backdrop. Original game-inspired artwork, not a screenshot. A vast cavern of crisp cubic black basalt pillars framing a distant glowing lava river, crimson block fungi and small amber lights near a richly dark foreground, monumental block cliffs fading into warm atmospheric depth. Colour palette graphite basalt, deep red, ember orange and warm golden light; luminous and beautiful rather than horror, balanced highlights, not oversaturated. Wide eye-level camera, layered foreground / middle ground / distant glowing cavern so a virtual camera can drift slowly over the artwork. Keep the left third and bottom fifth quiet and dark for native white typography placed later. World extends to every edge with no frame or border. Precise satisfying cube geometry and sophisticated physically believable lighting, premium contemporary game key art, enormous sense of place. No lettering, no text, no numbers, no logos, no characters, no laptop, no interface or buttons. One finished high-quality landscape image

### Sift prompt

One original panoramic 16:9 cinematic voxel-world landscape illustration inspired by The Sift realm announced in Minecraft Live September 2026: a vibrant spirit realm with large pink and lavender coral-like cubic plants, luminous cyan grasses, spectacular tall soft pink stone formations, floating sky islands above a turquoise mist valley, and a glowing cyan rectangular rift portal on a distant ledge. Make it a breathtaking original artistic interpretation rather than a screenshot or an exact copy of official art. Soft physically convincing light and highly detailed crisp cubic geometry, premium contemporary game key art. The atmosphere is full of wonder, colour and otherworldly depth, with tiny soul-like glows in the distance. Wide camera composition with the left third and bottom fifth quieter and darker for native white launcher typography to be drawn later. Detailed vistas and sky extend to every edge. No text, no lettering, no logos, no buttons, no interface, no borders, no laptop, no foreground characters because animated 3D creatures will be composited by the native app

### End prompt

One original cinematic widescreen 16:9 Minecraft-inspired End dimension panoramic landscape artwork for a native Mac game launcher. A vast void realm of floating cubic pale yellow end-stone islands, angular black obsidian pillars with a few subtle glowing purple crystals, mysterious tall purple chorus plants, delicate violet void mist and a tiny faraway rectangular portal. Leave the open upper-right void spacious for an animated 3D dragon supplied later by the app; do not draw any foreground creature. Beautiful richly detailed geometric block landscape, physically convincing luminous dusk illumination in muted amethyst, moonlit indigo and pale end-stone, premium contemporary game key art. The left third and bottom fifth remain calm and dark for real native white interface typography, world and atmosphere extend to every edge. This is original illustrated art rather than a game screenshot, no official logos, no text, no lettering, no numbers, no interface, no buttons, no laptop, no border

## Poster prompt

Create an ambitious, exceptionally polished original Minecraft-style promotional
poster for an unofficial open-source project named Minecraft Bedrock for Mac.
Landscape 16:9 poster composition, visually bold and memorable like premium voxel
game key art. EXACT readable typography only: large headline 'BEDROCK' and on the
next line 'ON YOUR MAC'; small footer 'UNOFFICIAL SOURCE PREVIEW'. Do not render
any other text. The headline is physical extruded block lettering made of pale
stone with crisp, confident geometric forms, perfectly readable at thumbnail
size. A spectacular lush voxel world fills the image: grass-topped cliffs,
blocky pine and oak forests, an aquamarine waterfall that falls into a blue
river, a distant angular mountain under a luminous early morning sky. In the
foreground, an elegant open silver laptop acts as a portal into the block world,
with the landscape spilling naturally from the screen and onto a few blocks
beside it. A single small original blocky explorer silhouette with a pickaxe
provides scale; no recognisable copyrighted character or official logos.
Integrated composition rather than separate cards, dashboard panels or a stock
laptop product photo. Natural emerald greens, glacier blues, warm sunlit stone
and silver metal. Cinematic depth, precise crafted voxel geometry, warm rim
lighting, rich but controlled atmosphere, sharp details and beautiful negative
space around the headline. Make the poster feel like an invitation to explore.
No Apple logo, Microsoft logo, official Minecraft logo, fake game interface,
download button, performance or FPS claim. It is clearly original project
artwork, not a gameplay screenshot. The output is one finished high-impact
poster that does most of the storytelling visually
