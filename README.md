# EasyVault

EasyVault is a lightweight World of Warcraft addon that adds a convenient minimap button for quickly toggling the Weekly Rewards UI. This addon aims to improve the user experience by providing easy access to the Weekly Rewards without navigating through the game menu.

## Features
* **Minimap Button:** A draggable and clickable round launcher button managed through a LibDBIcon-style minimap integration.
* **Toggle Weekly Rewards:** Clicking the button toggles the Weekly Rewards frame, allowing you to open or close it without using the default game menu.
* **Tooltip Information:** Hover over the minimap button to see Blizzard-reported progress for each Great Vault slot in the available categories (Raids, Dungeons, World or PvP). Unlocked slots and identifiable ready rewards are distinguished. The tooltip also tells you when a reward is unclaimed, including an earlier reward period. Unavailable data is shown as unknown, never as zero; the tooltip cannot generate, select or claim a reward.
* **Persistent Positioning:** The minimap button and Weekly Rewards window remember their position between sessions.
* **Easy Access:** Provides quick and easy access to the Weekly Rewards, enhancing your in-game efficiency.

## Installation
* **Download the Addon:** Download the ZIP file containing the addon.

* **Extract the ZIP File:** Unzip the downloaded file into your World of Warcraft _retail_/Interface/AddOns directory.
* **Verify Installation:** Restart World of Warcraft or reload your UI. You can reload your UI by typing /reload in the game chat.
* **Check for the Button:** After installation, the minimap button should be visible around your minimap. You can click and drag the button to move it around the minimap.

## Usage
* **Opening/Closing Weekly Rewards:** Simply click on the minimap button to toggle the Weekly Rewards frame. If the frame is open, clicking the button will close it, and vice versa.
  Opening or closing through the addon is unavailable during combat.
* **Moving the Button:** Click and drag the button to reposition it around the edge of your minimap to suit your preference.
* **Moving the Weekly Rewards Window:** Open the Weekly Rewards UI and drag it with the left mouse button. The addon will remember its last position.

## Compatibility and API
Targets Retail 12.1.7 (interface `120107`). The summary uses the client’s read-only `C_WeeklyRewards.GetActivities`, `HasAvailableRewards` and `AreRewardsForCurrentRewardPeriod` APIs, and category enum (`WeeklyRewardChestThresholdType`). The underlying data may not be available until the client has received it. API reference: [WeeklyRewardsDocumentation](https://github.com/Gethe/wow-ui-source/blob/live/Interface/AddOns/Blizzard_APIDocumentationGenerated/WeeklyRewardsDocumentation.lua). Run `lua tests/smoke.lua` for mocked launcher/tooltip checks. Actual in-game layout and server data timing still need validation.

## Support
If you encounter any issues or have suggestions for improvements, please feel free to reach out or submit an issue on the addon's repository page.

## Contribution
Contributions are welcome! If you'd like to contribute, please fork the repository and submit a pull request with your proposed changes or improvements.

## License
This addon is released under the GPL-3.0 License. Feel free to use, modify, and distribute it as you see fit.
