-------------------------------------
-- TURBO FIESTA
-------------------------------------

https://github.com/StrangeQwarq/turbo-fiesta

This is a silly little Bizhawk script to allow games to get faster over 
time. It's designed for Final Fantasy 5 but can work, to a limited degree
with any game.

This was made for my Turbo Fiesta stream where the game would increase
in speed at a certain interval, but could also be affected by viewers through
twitch channel point redeems. In addition, the speed would decrease slightly
whenever a battle started.

Two scripts are included here: turbo_fiesta.lua and turbo_fiesta_ff5.lua
The only difference is that the ff5 script includes the logic to decrease
speed when entering a battle. If you're not playing ff5 or don't want to
use that mechanic, use the non-ff5 script.

Twitch integration is handled through a separate file, called chat_adjustment.txt.
This file contains a single integer telling the script how to increase or decrease
the game speed. e.g. if the file contains the number "50", the game will add 50%
to its speed. The script doesn't connect directly to twitch - this needs to be
setup separately using something like streamer.bot, SAMMI, Kruiz Control, etc
to intercept the redeem and modify the file. NOTE: In some cases, such as when
resetting the current speed, the script may modify the file, so it's recommended
to read the contents and adjust relative to its current value.

When loading the script, a UI appears to control various aspects. It's mostly
self explanatory. The amonut of speed increase and the time interval for applying
it can be adjusted, just remember to press the "Set" button to apply the changes.

The "Set Manual Speed %" button will overwrite the current adjustments and set
the emulator speed to the value specified. 

The "Toggle Pause" button toggles whether the automatic speed changes are active.
When paused, neither periodic speed increases nor new changes from chat_adjustment.txt
will take effect.

The "Set Overlay Position" changes where on the screen the current speed percentage
is disaplyed, based on the X and Y coordinate inputs. To remove the overlay
entirely, enter a position that falls off screen, such as x: -100, y: -100.

Bizhawk version 2.8 and newer is supported. Older versions may work, but have not
been tested. If using the FF5 script, the gameboy advance version is needed.

To load the script, open the Tools menu and select Lua Console.
From the Lua Console window, open the Script menu and choose Open Script...
Navigate to the turbo_fiesta scripts and select the desired one.