# Optional soundtrack

Signal Ash starts in silence. To add music after installing the theme, download a track from its original page or pick an MP3 you already have permission to use.

- Desktop · [Melancholic Winter Background by Universfield](https://pixabay.com/music/ambient-melancholic-winter-background-276671/)
- SDDM · [Melancholic Ambient by Universfield](https://pixabay.com/music/ambient-melancholic-ambient-397346/)

Both original tracks are available under the [Pixabay Content License](https://pixabay.com/service/terms/). The public repository and its downloads contain no soundtrack files.

Open a terminal in the folder containing the MP3. Replace `your-track.mp3` below with the name of the file you downloaded.

**Desktop**

```bash
install -m 0644 "your-track.mp3" \
  "$HOME/.local/share/plasma/wallpapers/com.signalash.snow/contents/media/music.mp3"
```

Use **SND/OFF** and the volume bars on the desktop widget. The wallpaper pauses music when an application window takes focus.

**SDDM**

```bash
sudo install -m 0644 "your-track.mp3" /usr/share/sddm/themes/SignalAsh/music.mp3
```

The login screen shows sound and volume controls the next time it starts.
