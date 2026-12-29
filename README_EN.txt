THAW Story Co-op
================

Tony Hawk's American Wasteland Story Mode for two over the network, with or without reTHAWed: the host plays their own
story (their own save), the friend joins the host's game and skates alongside in the same world.

INSTALL (both players)
----------------------
The game folder is the one with THAW.exe (and reTHAWed.exe, if you have it).
You need the game, version 1.01. Both players need the same setup: either both with reTHAWed or both without it.
The mod was tested with reTHAWed 5.0.5.2; it is not guaranteed to work with later versions.
  1. Copy dinput8.dll and coop.ini from the archive into the game folder. Start the game as usual.
  2. In coop.ini set name= (both) and host_address= (the friend only), see SETTINGS below.
  3. Network: the host needs UDP 5150 (the game) and TCP 5151 (story sync) reachable.
     Easiest: Radmin VPN / ZeroTier on both PCs, host_address = the host's IP in that network.
     Or Porthole (Steam, free): the host shares ports UDP 5150 and TCP 5151 in its lobby, the friend accepts
     them and sets host_address=127.0.0.1.
     Windows may ask about the firewall for the game - allow it.
  4. Updating the mod? Update it on both PCs.

SETTINGS (coop.ini)
-------------------
  host_address=     the host's IP. Only the friend fills it in; over Porthole 127.0.0.1.
  port=5150         the game's port (the story sync's TCP port is the next one, 5151). The same on both PCs.
  name=             your name, as your friend sees it (15 letters at most); empty: the game's.
  player_collision= 1: the skaters knock each other down; 0: they ride through; -1: the game's own network option.
                    Set it the same on both PCs.
  [keys] host=F10 / join=F11 / teleport=F12 / leave=F9 / spectate=F7 / chat=T
                    F1-F24 or a letter A-Z; none: no key.
  [game] skip_intro=0
                    1: no company and intro movies when the game starts.
  [game] run_in_background=1
                    borderless or in a window: the game keeps running while it is minimised or behind other windows.
  [display]         plain THAW only (reTHAWed has its own screen settings).
         mode=borderless    a window over the whole screen, Alt+Tab works. fullscreen: the game's own full screen.
                            windowed: a window with a frame. launcher: as set in the game's launcher.
         resolution=desktop your monitor's, or 1920x1080, 2560x1440, 1280x720... launcher: the launcher's.
         widescreen=1       a wide picture shows more at the sides. 0: the 4:3 view stretched.
  [gamepad] enabled=1
                    plain THAW only: XInput gamepads (Xbox; PlayStation and others through Steam Input or
                    DS4Windows): A ollie, X flip, B grab, Y grind, LB / RB spin, LT nollie, RT switch / revert.
                    0: the game's own gamepad support only.
  [debug]           for debugging, leave it alone.

HOW TO PLAY
-----------
  From the main menu: the host presses F10 (co-op is open), the friend presses F11, then the host starts a new story
  or continues theirs. In a new story both watch the intro and each picks their own skater.
  From a running story: the host presses F10 in the level, the friend presses F11 in the main menu.
  During a story scene, co-op starts when the scene ends.
  F12 - teleport to your friend (not during a goal).
  F7 - watch your friend. F7 again: your own camera back.
  T - chat.
  F9 twice - leave co-op.

WHAT IS SHARED
--------------
  - The host's story: won goals and world flags. The friend gets it on joining.
  - Goals: a goal one player takes starts for both and is won once both have done it.
  - Scenes play for both; a skip by either player skips them for both.
  - Both change level together; the friend starts each level where the host is.
  - With reTHAWed: its Tony Hawk's Underground 2 story works in co-op too, with the same chapter, goals and cutscenes
    for both.
  - BMX: either player can ride, and the other one sees it.
  - Saving in co-op: the host saves as usual, the friend's save keeps the friend's own story. The friend's own story
    and skater come back after co-op.

LIMITS
------
  - Two players at most.
  - World objects and traffic are each player's own: a thing one player breaks stays whole for the other.
  - A goal done by one player and still waiting for the friend is dropped when the level changes: do it again there.
  - Goals picked at random (cash, graffiti) may differ between the two players.
  - Leave co-op before you load a story.
  - THUG2 story: both skate as their own Classic skater (reTHAWed does that), and each player watches or skips the big
    cutscenes on their own. Only a few chapters were tested, not the whole story.

IF IT DOESN'T WORK
------------------
  - "no answer from the host": check host_address and that the host's UDP 5150 and TCP 5151 are reachable
    (in Porthole: both ports shared and accepted).
  - "only one of you has reTHAWed": both need it, or neither.
  - A story scene hangs on a line: skip it as usual.
  - The game doesn't start: before unpacking, the zip's Properties -> "Unblock". Check that Defender didn't remove
    dinput8.dll. Check that the game starts without dinput8.dll - if not, it isn't the mod.

TURN THE MOD OFF
----------------
  Delete dinput8.dll from the game folder.

Debug log: coop.log in the game folder. If something breaks, attach it to an issue:
https://github.com/LeftGamer1/thaw-coop/issues
