# Signal Ash — design rationale

Signal Ash treats post-punk as restraint, repetition and emotional distance rather than a pile of distressed textures.

- **Graphite field:** windows and panels sit between `#0B0D11` and `#181D24`, so the interface stays legible without crushing every surface into pure black.
- **Steel signal:** Plasma uses the darker `#5E6F7C` for focus and selection; SDDM may use `#708493` at small sizes. Neither is allowed to become a large surface.
- **Cold information:** slate links and muted gray text echo winter dusk without becoming neon cyberpunk.
- **Warm life:** amber appears only inside the wallpaper’s distant windows; it never competes with functional UI colors.
- **Composition:** the character occupies the right third. The left and center remain quiet enough for icons, windows and notifications.
- **Texture hierarchy:** grain belongs to the wallpaper; controls stay crisp. This keeps the theme atmospheric but usable for long sessions.
- **Terminal hierarchy:** Konsole uses near-black graphite at 92% opacity, steel for structure and muted ANSI colors for meaning. Fastfetch stays compact and typographic instead of competing with the wallpaper through a large multicolor distro logo.
- **Application continuity:** KDE/Qt retains Breeze mechanics with the Signal Ash palette, while GTK 3/4 receives Breeze Dark and the same Tela Dark icon set.
- **Identity:** the account portrait repeats the winter beanie, graphite coat and muted burgundy accent, but keeps a quiet background and centered silhouette so it remains legible at avatar scale.
- **Continuous scene system:** desktop and SDDM share five winter compositions, a 2.1-second crossfade, the same cold gradient and two-depth snowfall (22 distant and 10 foreground flakes). The opening composition also keeps its 48-second living video, so login and desktop still meet without a cut.
- **Context-aware ambience:** An optional desktop soundtrack starts at 18% volume. KDE’s active-task model pauses the video decoder and snowfall whenever the user leaves the desktop and fades out any soundtrack, then resumes them when the scene is exposed again.

The theme keeps the proven Breeze widget and decoration engines underneath, then replaces the palette, Plasma surfaces, splash and wallpaper. The separate SDDM package repeats the same hierarchy with the shared five-scene rotation, a continuous 24 fps opening cinemagraph, sparse two-depth snow and the low-volume `Melancholic Ambient` loop. Focus and authentication motion use the steel accent only in narrow lines, a portrait reveal and short pulses. That gives Signal Ash an authored identity without sacrificing Plasma 6 stability or accessibility.
