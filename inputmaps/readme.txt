PLEX HTPC INPUT MAPS - NOTES

Documentation for dualsense.json in this folder, and for Plex HTPC input
maps generally. Everything here was either taken from the docs shipped
inside the app bundle or measured against this build by binding a form and
reading the log; where the two disagree, the file says so.

============================================================================
SUPPORTED COMMANDS
----------------------------------------------------------------------------
Verbatim from /Applications/Plex HTPC.app/Contents/Resources/inputmaps.md
(the local copy of the Plex HTPC input map docs, shipped with the build).
Keyboard literals such as `A` are also accepted. The set of commands is:

  back, cycle_aspect_ratio, cycle_audio, cycle_audio_back, cycle_subtitles,
  cycle_subtitles_back, debug, decrease_audio_delay, decrease_subtitles_delay,
  decrease_volume, down, enter, exit, home, increase_audio_delay,
  increase_subtitles_delay, increase_volume, info, left, menu, next_pivot_tab,
  page_down, page_up, pause, play, play_pause, poweroff, previous_pivot_tab,
  reboot, right, search, seek_backward, seek_forward, skip_next,
  skip_previous, step_backward, step_forward, stop, suspend,
  toggle_fullscreen, toggle_subtitles, toggle_watched, up

Two of them take an argument:
  jump+{letter}   jump to that letter or number in an alphabetical list
  mpv:{command}   raw mpv command, e.g. "mpv:set sub-scale 2"

The ones whose meaning isn't obvious from the name:
  debug                          display the debug information overlay
  seek_backward / seek_forward   10s
  step_backward / step_forward   previous/next chapter, or 10min if the
                                 file has no chapters
  skip_previous                  previous item in the play queue, or the
                                 start of the current one if >10s into it
  skip_next                      next item in the play queue

============================================================================
BINDING A BUTTON TO A LUA SCRIPT
----------------------------------------------------------------------------
mpv:{command} accepts any raw mpv command, and that includes script-message,
which is how a button reaches a Lua script:

    "KEY_BUTTON_11": "mpv:script-message subReset"

Scripts live in ~/Library/Application Support/Plex HTPC/scripts on macOS,
%LOCALAPPDATA%\Plex HTPC\scripts on Windows, and are loaded at startup.

The word after script-message is the registered MESSAGE name, which is not
necessarily the Lua function name. A script picks one up either way:

    mp.register_script_message("subReset", subReset)      explicit
    mp.add_forced_key_binding("r", "subReset", subReset)  2nd arg is the name

The second form works because mpv's add_key_binding/add_forced_key_binding
call register_script_message with that name internally (see add_binding in
mpv's player/lua/defaults.lua). So a script written only for keyboard
bindings is already reachable from an inputmap, under its binding names.

These fire into the player, so they only do anything while mpv is actually
playing something. For Plex's own handlers use script-message-to main
instead - plex-toggle-fullscreen, plex-ui-action, plex-ui-show; see
Resources/scripts/scripting.md.

MAKING ONE REPEAT WHILE HELD
----------------------------
Nothing in the Lua controls this. A script-message handler runs exactly
once per message it receives, so repetition has to come from the inputmap
layer: bind it as a PLAIN STRING and Plex's autorepeat re-sends the whole
"mpv:script-message name" once per repeat tick, calling the handler again
each time. The object form { "short": ..., "long": ... } never repeats.

    "KEY_AXIS_2_DOWN": "mpv:script-message subBig"     repeats while held
    "KEY_BUTTON_11":   "mpv:script-message subReset"   also repeats, but
                                                       a reset is
                                                       idempotent so it
                                                       does not matter

Write the handler as one small step, not as a "hold to keep going" loop -
the repeat is external. So `add sub-scale 0.1` per call, never a while
loop or a timer inside the function.

Pick the step size with the repeat RATE in mind: the first repeat lands
650ms after the press, then one every 60ms, i.e. about 16 calls a second.
A 0.1 step therefore moves sub-scale by roughly 1.6 per second of hold,
which is fast. Halve the step if a control overshoots.

Actions that should fire once per press regardless - a toggle such as
subStretch, or anything modal - are the awkward case, because a plain
string is the only form that reliably works here and it always repeats.
Either keep the press brief, or guard inside the handler, e.g. ignore a
call arriving less than N ms after the previous one via mp.get_time().

The {repeatable=true} flag on mp.add_key_binding is unrelated: it governs
mpv's own key-hold repeat for a KEYBOARD binding, and has no effect on
messages arriving from an inputmap.

============================================================================
VALUE FORMS
----------------------------------------------------------------------------
  "KEY_X": "A"                         single command
  "KEY_X": ["A", "B"]                  multiple commands - the app applies
                                       whichever fits the current context
                                       (e.g. player action vs browse action)
  "KEY_X": ""                          explicitly bound to nothing
  "KEY_X": { "short": A, "long": B}    see below
  "KEY_X": "Backspace"                 any name that is NOT a known command
                                       is delivered to the web UI as a raw
                                       DOM KeyboardEvent with that .key, so
                                       DOM key names (Backspace, Delete,
                                       Escape, Tab, ArrowLeft, or a bare
                                       letter for text entry) all work

============================================================================
BINDING ONE BUTTON TO SEVERAL ACTIONS
----------------------------------------------------------------------------
Give the key an array instead of a string. Triangle in this map:

    "KEY_BUTTON_3": ["cycle_audio", "search"]

This is NOT a fallback chain and not a sequence of two things happening one
after the other. Every action in the array is emitted together, in one
batch, on the single press. The log shows the whole array going out at once:

    Emit input action: ["cycle_audio","search"]
    [InputConnector] Sending actions to UI: ["cycle_audio","search"]

The UI then turns each name into an event and dispatches them all. What
makes this useful is that most actions are only meaningful in one context,
so in practice exactly one of them does anything: pressing Triangle while
browsing opened the search screen and did not touch audio tracks, and the
same button during playback cycles the audio track instead.

The convention the built-in maps follow, and this map keeps, is PLAYBACK
action first, BROWSE action second:

    "KEY_BUTTON_3": ["cycle_audio", "search"]                 Triangle
    "KEY_BUTTON_4": ["seek_backward", "previous_pivot_tab"]   L1
    "KEY_BUTTON_5": ["seek_forward", "next_pivot_tab"]        R1
    "KEY_BUTTON_6": ["page_up", "step_backward"]              L2

There is no evidence that the order changes which one wins - it only
reflects that convention - and there is no "try A, else B" mechanism,
because nothing reports back whether an action was consumed.

The catch: nothing stops two actions from both being live in the current
context, in which case both run. So pair one playback action with one
browse action, and be wary of pairing two that could be meaningful at the
same moment. ["info", "debug"] on Create/Share is the questionable one in
this map: debug definitely fires (the log shows the debugOverlayEnabled
call) while info depends on something being focused or playing, so the
two may well act together rather than one winning.

An array is a plain-form binding, so it fires on press and autorepeats like
any plain string. Arrays cannot be combined with the short/long object form
(the built-in maps only ever put single strings in "short" and "long", and
an array there is untested).

============================================================================
WHEN ACTIONS FIRE: PRESS vs RELEASE, SHORT AND LONG
----------------------------------------------------------------------------
Not covered by inputmaps.md. The table below is measured behaviour of this
build, established by binding each form in turn and reading the log. It
does NOT match the open-source plex-media-player code quoted further down,
which this app descends from - see the note after the table.

  Binding form                        Fires on   Autorepeats while held
  ----------------------------------  ---------  ----------------------
  "enter"  or  ["a", "b"]             press      yes
  { "short": X, "long": Y }           release    no
  { "short": X }  with no "long"      NEVER - silently does nothing
  { "short": X, "long": "" }          NEVER - silently does nothing
  { "short": X, "long": X }           release, but fires TWICE per press

The last three rows are measured behaviour of this build, not guesses.
For the two "NEVER" rows the key is still matched (the log prints no
"No match for:" line) yet no action is emitted, on press or release.

So the object form is only reliable as the built-in maps use it: two
DIFFERENT, non-empty commands, e.g. { "short": "enter", "long": "menu" }.
There is no known way to get a single-fire, non-autorepeating key out of
it - use a plain string and accept autorepeat instead.

This all contradicts the plex-media-player source quoted below, where a
short-only object takes the immediate path. HTPC differs - trust the log
over that source here.

Autorepeat, where it applies, is a first repeat after 650ms and then one
every 60ms (INITAL_AUTOREPEAT_MSEC, AUTOREPEAT_MSEC).

The release case is the only one that costs latency: the app cannot know
the hold duration until you let go, so it defers. LONG_HOLD_MSEC is 500 -
held under 500ms runs "short", 500ms or more runs "long".

So: to get an action to fire on press, use a plain string. Deleting the
"long" from an object does NOT fall back to press - it stops the binding
working at all, per the table above.

For reference, the code this build was expected to follow, from
plex-media-player's InputComponent::remapInput:

    if (map.contains("long"))
    {
      m_longHoldTimer.start();            // defer to the key-up event
      m_currentLongPressAction = map;
    }
    else if (map.contains("short"))
    {
      queuedActions.append(map.value("short").toString());   // fires now
    }

By that code a "short" with no "long" would take the immediate path and
give a press-triggered, repeat-free key - ideal for enter/back. On this
build it does nothing instead, so that trick is not available. The shipped
binary evidently differs from this source; the log is the authority.

In the log, press-triggered bindings print "Emit input action:" on the
":0" (press) event, while deferred ones print "Emit input action
(short):" or "(long):" on the ":1" (release) event.
