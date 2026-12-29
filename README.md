# Token Clicker
**By Allison Andreyev**

![Alt text](game.png)

### Description:
The 'Token Clicker' is a cookie-clicker style game which adds an AI theme. The main currency is tokens which can be collected through prompting. Once the player has accumulated enough tokens, they can buy shop items like GPUs and data centers (more to come later) as well as upgrades like click-multipliers. The upgrades will only become visible once the user has at least 30% of their total cost saved up & once they become visible, they will remain visible. In the future, there will be blitz events and mini-games embedded within the game!

### Installation
This project runs on Godot 4.8. To install the project, clone this repository and import the project into the Godot Engine. From there, you can preview the game using Godot's play button (the main scene is main.tscn). You can also play the project on the web on the itch: [here](https://allisonandreyev.itch.io/token-clicker).

### How to Play (As of 12/29/26)
You can play the game on our itch website by clicking the 'prompt' button in the top left to collect tokens. Once you collect enough tokens, you will be able to purchase shop items and upgrades to automate the token collection process. There will be narratives, story-events, and mini-challenges that will be added to the game in the future! the game also saves all of your progress if you stop the game and return later.

### AI usage statement:
AI was used for minor debugging and version controls. All underlying algorithms and logic was developed by the author.

# Dev Logs
Dec 29, 3:05 PM
+3h

today i started off making token-clicker! there's a lot of updates:
- added 'prompt' button to earn primary currency (tokens) & clicking animation
- added upgrades shop & items shop, currently with gpu, datacenter, and compute_rack
- added descriptions to each upgrade & shop item to show upon hovering over it
- added option to sell purchased upgrades
- added JSON which compiles game state, so progress is always saved
- added disabled/visible buttons for buy/sell checks, so they're only available if the user has enough money to get them soon or has enough to sell
- added 'prestige' so user can surrender their empire for a permanent multiplier & start from scratch
