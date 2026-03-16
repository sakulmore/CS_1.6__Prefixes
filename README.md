# CS 1.6 - Prefixes + Chat Color
With this plugin, you can add prefixes to chat messages (such as [Admin], [Owner], [VIP], etc.) and you can also customize the chat color.

# Installation
- Just download the plugin and upload the .amxx file to your plugins folder on your server (or you can of course compile the .sma file and then upload the compilated .amxx file to your server).
- Then write the plugin name (with .amxx) to `/cstrike/addons/amxmodx/configs/plugins.ini`.
- Make sure the `prefixes.amxx` plugin is placed at the very bottom of the file. Otherwise, the chat commands might not work.

# Requirements
- AMX Mod X 1.10

# Features
- Setting prefixes in chat, including color (Green, Team, or Default)
- Setting the color of chat messages

# Config File
Default:
```
; Chat Prefixes - Config File
;
; Syntax:
; "<prefix>" "<admin_flags>" "<prefix_color>" "<chat_color>"
;
; Available colors for: "<prefix_color>" and "<chat_color>"
; green = Green Color
; team = Team Color
; default = Default (yellow) Color
;
"[Admin]" "m" "team" "team"
"[Player]" "z" "green" "default"
```
- After installing the plugin on the server, a new .cfg file `chat_prefixes.cfg` will be created in the `/cstrike/addons/amxmodx/data` folder.
- The plugin reads the .cfg file from top to bottom, which means that admin flags are written in the order a->z. To clarify, sort the prefixes from highest to lowest rank (e.g., Owner, Admin, VIP, Player).

# Video Showcase
To be added later...

# Support
If you having any issues please feel free to write your issue to the issue section :) .
