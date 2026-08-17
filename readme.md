Put lua scripts in
~/Library/Application Support/Plex/scripts                  (macOS, Plex)
~/Library/Application Support/Plex HTPC/scripts             (macOS, Plex HTPC)
%LOCALAPPDATA%\Plex\scripts                                 (Windows, Plex)
%LOCALAPPDATA%\Plex HTPC\scripts                            (Windows, Plex HTPC)

Put controller map in
~/Library/Application Support/Plex HTPC/inputmaps           (macOS)
%LOCALAPPDATA%\Plex HTPC\inputmaps                          (Windows)

NOT in the "default" subfolder inside it. That folder is rewritten from the
app's built-in maps on every launch, so edits there are lost. It is there to
be read: copy the map you want out of it, into the inputmaps folder itself,
and edit that copy.

%LOCALAPPDATA% is normally C:\Users\<username>\AppData\Local.

To override a built-in map, keep the "name" field the same as the built-in
one. Maps are matched by "name", so a file with a new name is loaded as an
additional map rather than replacing anything.

Inputs can be mapped to mpv commands or functions defined in the scripts folder e.g.
"KEY_BUTTON_10": "mpv:cycle stretch-image-subs-to-screen",
"KEY_BUTTON_10": "mpv:script-message subStretch",
