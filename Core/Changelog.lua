local ADDON_NAME, ns = ...

ns.Changelog = {
	{
		version = "2.2.3",
		date = "2026-12-15",
		sections = {
			{ head = "Bug Fixes", items = {
				"Classic and WoW Forever: Route by Length now sorts your buffs by how long they last. With the option on, a buff such as Battle Shout skipped it and went to the Buffs category's Default Lane instead of the lane its length called for. Now it goes to the short, medium or long lane, just as a cooldown does. Thanks to CookieCurse on CurseForge for reporting it.",
			} },
			{ head = "Improvements", items = {
				"The Route by Cooldown Length card is now called Route by Length, and its labels and tooltips say it sorts buffs as well as cooldowns.",
			} },
		},
	},
	{
		version = "2.2.2",
		date = "2026-12-14",
		sections = {
			{ head = "Bug Fixes", items = {
				"Custom cooldowns keep working during Test Mode. A custom triggered by a spell you cast or a buff you gain now starts on time while a test is running. Before, one triggered by a cast was lost, and one triggered by a buff started late, as a fresh full timer, once the test ended.",
				"Retail and WoW Forever: a real cooldown you use during Test Mode now shows where it really is when you stop the test. On retail it used to start at the far end of its lane, as if you had just cast it, and on WoW Forever it appeared late, or not at all if it was about to come ready.",
			} },
			{ head = "Improvements", items = {
				"A smaller download. The packaged addon no longer includes its libraries' documentation, examples and tests, which the game never loads.",
			} },
		},
	},
	{
		version = "2.2.1",
		date = "2026-12-13",
		sections = {
			{ head = "Improvements", items = {
				"Right-click Opens Settings, a new switch in Global > General. Untick it and a right-click on an unlocked lane, ready box or bar frame, or its name tag, no longer opens the settings window. It is on by default, so nothing changes until you untick it. A right-click in combat now never opens the window, whatever the switch says. Thanks to mmfw13 on CurseForge for asking.",
			} },
		},
	},
	{
		version = "2.2.0",
		date = "2026-12-07",
		sections = {
			{ head = "New Features", items = {
				"Search the settings window. Type in the search box at the top of the sidebar, and every option whose name matches is listed with the page it is on. Click one to go straight to it, and the option flashes so you can spot it.",
				"Restore Backup on the Profiles page undoes your last import, reset, copy or delete. Each of those now saves the profile it changes first, so a wrong import string or a reset you did not mean is one click from coming back. Restoring brings that profile back as it was, including what Cooldown Master had learned about your cooldowns on it, and switches to it, even if you had deleted it. What a restore replaces is saved the same way, so you can undo a restore too. /cm reset saves a backup first as well. There is one backup at a time, shared by every character on your account.",
				"Right-click a lane, ready box or bar frame to open its settings. While Unlock Frames is on, right-click any of them, or its name tag, and the settings window opens on that frame's page with that frame already picked. If you are already on a page for that kind of frame, the window stays on that page and switches to the frame you clicked.",
				"WoW Forever: the lanes' Swing timer. The Secondary Tracking card under Lanes > General now appears on WoW Forever, where Primary and Secondary Tracking can follow your main-hand swing, as they do on Classic. It takes each swing's length straight from the game, so it keeps up with attack speed changes such as Slice and Dice, and it works mid-fight without the combat log. GCD tracking is not offered on WoW Forever, because the game hides your cooldowns from addons in combat there, so a lane set to GCD on another client shows nothing on Forever.",
			} },
			{ head = "Improvements", items = {
				"An exported profile string now says which game client it came from. Importing one made on a different client, such as a Classic Era string on retail, prints a note naming that client, because its settings for single spells may not match.",
				"More of Cooldown Master's messages are translated. Locking and unlocking frames, turning Test Mode on and off, and the Test Mode warning about a category hidden in Filters now read in German, French, Russian, Korean and Chinese on those clients.",
				"Filters > Buffs explains itself while it is empty on Classic and WoW Forever. Instead of asking you to log in or reload, it now says a buff is listed once it has been up on you, and stays listed after a /reload.",
				"/cm help lists only the commands that work on your client. The About page and the Unlock Frames tooltip also mention bar frames now, alongside lanes and ready boxes.",
			} },
		},
	},
	{
		version = "2.1.4",
		date = "2026-12-07",
		sections = {
			{ head = "Improvements", items = {
				"Ready sounds now play on the game's Master channel. They follow your Master Volume instead of the Sound Effects slider, so you hear them even with game sound effects turned down or off. To silence them, set Ready Sound and Highlight Sound to None on the Ready page.",
				"Several cooldowns coming ready at once no longer stack their sound. When two or more pop at the same moment with the same sound, it plays once instead of stacking into one loud burst.",
				"Classic Era, Burning Crusade Classic and Mists of Pandaria Classic: Offensives listens to the combat log only while it is turned on. Offensives is off by default, so most players no longer pay for it reading the constant stream of combat log events in a busy group or raid. Turning it on under Filters > Offensives starts it listening at once. A lane's Swing timer still uses the combat log while one is set.",
				"Cooldown Master keeps your lanes and bars moving if one of its own steps runs into an error. Each step now runs on its own, so an error in one no longer stops the others or the drawing, and the error goes once to BugSack, or to the game's error display when Display Lua Errors is on, so it can be reported. An error while updating your saved settings at login or on a profile switch no longer stops the rest of the load either.",
				"Retail TOC update for the upcoming 12.2.0 patch. The retail .toc now lists 12.1.7 and the upcoming 12.2.0, so Cooldown Master does not show as out of date when that patch arrives.",
			} },
		},
	},
	{
		version = "2.1.3",
		date = "2026-11-23",
		sections = {
			{ head = "Improvements", items = {
				"WoW Forever: Slice and Dice now shows on your lanes mid-fight. Forever hides your buffs from addons in combat, so Cooldown Master starts a buff's icon from your cast. Slice and Dice lasts longer for each combo point you spend, so Cooldown Master never knew how long a new one would last, and it showed only in its last seconds after the fight ended. It now reads how many combo points you spend on it, and whenever it is still up on you when a fight ends, it learns its length for that many. From then on, casting it with that many starts its icon at the right length, even mid-fight. At a count it has not learned yet, it still waits for the fight to end, as before. It remembers these lengths on that character through a /reload and into your next session.",
			} },
			{ head = "Bug Fixes", items = {
				"WoW Forever: casting a buff mid-fight no longer clears the icon of a buff whose length varies. When you cast a buff, Cooldown Master clears the icon of any other buff of the same length that has never been up beside it, which is how one seal replaces another. A buff that has been up on you at more than one length, such as Slice and Dice, could match that by chance and lose its icon while it was still up.",
			} },
		},
	},
	{
		version = "2.1.2",
		date = "2026-11-15",
		sections = {
			{ head = "Bug Fixes", items = {
				"WoW Forever: a cooldown no longer turns into a buff icon after you log in or reload with its buff up. If a spell with a cooldown and a buff of its own, such as Evasion or Fear Ward, had that buff up on you at a login or /reload, every cast of it in combat for the rest of that session showed its cooldown as a buff, and no ready box popped when the cooldown ended.",
			} },
			{ head = "Improvements", items = {
				"Filters > Buffs keeps listing your buffs after a /reload. On Classic and WoW Forever the Buffs list showed only the buffs it had seen on you since the last reload, plus any you track through a spell's Buff column, so after a reload most of it was gone until you cast each buff again. It now remembers every buff it has seen on the character, so you can hide a buff or change where it goes while it is down. Each buff joins the list the first time it is up after this update (on WoW Forever, the first time it is up out of combat). After a reload, a buff you know at several ranks comes back as one row, the rank last up on you. Set All on the Buffs page clears that setting on every buff the list remembers, including ranks it does not show.",
				"WoW Forever: a buff you cast in the first fight after a /reload shows at once. Forever hides your buffs from addons in combat, so Cooldown Master learns each buff's length out of combat and starts its icon from your cast mid-fight. It forgot all of that on every reload or login, so a seal cast in the first fight after one showed only once the fight ended. It now remembers it per character, along with which buffs have been up together, so casting one seal over another also clears the old seal's icon in that fight, once the new seal has been up on you beside another buff. Each buff is remembered once it has been up on you out of combat after this update. After a /reload mid-fight, a buff you track through a spell's Buff column still waits for that fight to end.",
			} },
		},
	},
	{
		version = "2.1.1",
		date = "2026-11-14",
		sections = {
			{ head = "Improvements", items = {
				"A ready box's Box Alpha no longer fades its icons. It now fades only the box's background, border, name tag and status line, the way Lane Alpha already works on the lanes, and the icons follow their own Transparency setting under Icons. If you had lowered Box Alpha, your icons look exactly as they did, because the update moves that dimming into the icons' Transparency once. Only the Transparency number changes. Thanks to \"Nothing\" on Discord for the report.",
			} },
		},
	},
	{
		version = "2.1.0",
		date = "2026-11-10",
		sections = {
			{ head = "New Features", items = {
				"The settings window can now hang partly off your screen, and it opens where you left it. Drag it by its title bar past the left, right or bottom edge of your screen, so it stops covering the lane, bar or ready box you are setting up. Part of its title bar always stays on screen, so you can always drag it back. It keeps its place after a /reload and on every character on your account, and switching or importing a profile never moves it. Thanks to aisenfaire on CurseForge for asking.",
			} },
			{ head = "Bug Fixes", items = {
				"A cooldown that comes ready while you shoot a wand on WoW Forever no longer pops a few seconds late. This is the first of the two known issues listed in 2.0.6. The game sends nothing when a cooldown runs out, so Cooldown Master caught that moment with a check once a second, and while you kept shooting, that check only now and then landed in the short ready moment between two shots. Now a cooldown that has reached its expected end is checked about every tenth of a second, and its ready icon pops the moment the game reports it ready. The game still holds that report back until the current shot's second-long reading ends, so a cooldown that runs out mid-shot can still pop up to about a second late. A cooldown your talents shorten can still pop late until Cooldown Master has seen it running out of combat once, which teaches it the exact length, and so can one that was already running when you logged in or reloaded.",
				"Late ready icons no longer teach Cooldown Master a cooldown longer than the game's own on WoW Forever. This is the second one. Cooldown Master learns how long a cooldown lasts by timing it, so a late ready icon made a spell's cooldown look longer than it is, and its lane icon then ran long. On Forever a cooldown never lasts longer than the game's own length for that spell, because talents there only shorten cooldowns, so a longer timing is now cut back to that length. A too-long length learned before this update is read the same way, so there is nothing to reset. If you route cooldowns by length or set an Ignore Threshold right at a spell's length, a spell whose learned length ran long now goes by the game's own length for it.",
			} },
		},
	},
	{
		version = "2.0.6",
		date = "2026-11-09",
		sections = {
			{ head = "Bug Fixes", items = {
				"Shooting a wand on WoW Forever no longer pops a ready icon for every spell that was already ready. 2.0.5 fixed this for seal casts, but not for wands. While you kept shooting, spells such as Fade, Psychic Scream, Power Word: Shield and your racials still flashed onto your bars and lanes together, again and again, and each one popped a ready icon. After every wand shot the game reports each ready spell as cooling down for about a second. Cooldown Master waits for a spell you did not just cast to stay on cooldown for longer than a global cooldown, but it rarely looked during the short ready moment between two shots, so a steady stream of shots looked like one long cooldown on every ready spell. It now looks about every tenth of a second, and that ready moment, or a global cooldown, starts the wait over. That covers weaving an instant spell such as Shadow Word: Pain between shots too. A spell you cast still shows the moment you cast it.",
				"Turning Test Mode on and off while you shoot a wand on WoW Forever no longer pops every ready spell. Cooldown Master does not read your cooldowns during a test, so a ready spell that looked like it was cooling down when the test started was still waiting when the test ended, and the read at the end took it for a real cooldown. Cooldown Master now keeps watching for that ready moment during a test.",
			} },
			{ head = "Known Issues", items = {
				"A cooldown that comes ready while you shoot a wand on WoW Forever can pop up to a few seconds late. If a spell's cooldown, such as Mind Blast's, runs out while you keep shooting, its ready icon can appear a few seconds after the spell is really ready, because that second-long reading after every shot hides the moment the cooldown ends. Earlier versions do the same. I know the cause, and the fix is coming in the next update.",
				"Those late ready icons can teach Cooldown Master too long a cooldown on WoW Forever. Cooldown Master learns how long a cooldown lasts by watching it, so a late ready icon makes a spell's cooldown look longer than it is, and its lane icon can then run a little long. This is fixed in the next update too.",
			} },
			{ head = "Thanks", items = {
				"TheBigBadGRIM on CurseForge - for reporting that wand shots still popped every ready spell on WoW Forever in 2.0.5.",
				"coderhyme on CurseForge - for confirming it on 2.0.5, and for a detailed write-up that pinned down the late ready icons.",
			} },
		},
	},
	{
		version = "2.0.5",
		date = "2026-11-07",
		sections = {
			{ head = "Bug Fixes", items = {
				"A seal cast or a wand shot no longer flashes every ready spell onto your bars on WoW Forever. Now and then a seal cast, and almost every wand shot, put every cooldown that was already ready onto your bars and lanes for a moment. When the flash lasted long enough, as it usually did with a wand, each of those spells also popped a ready icon. The game does not always mark the global cooldown as the global cooldown, so for a moment every ready spell looked like it had just started a cooldown. Cooldown Master now waits until a spell you did not just cast has stayed on cooldown for longer than a global cooldown before it shows it. A spell you cast still shows the moment you cast it. A cooldown that starts without you casting that spell, such as one started by a shared cooldown, appears about two seconds later than before.",
			} },
			{ head = "Improvements", items = {
				"Updated the retail interface versions to 12.1.5 and 12.1.7. The retail load file no longer lists the retired 12.1.0.",
			} },
			{ head = "Thanks", items = {
				"mmfw13 on CurseForge - for reporting the wand shots on WoW Forever.",
			} },
		},
	},
	{
		version = "2.0.4",
		date = "2026-10-28",
		sections = {
			{ head = "Bug Fixes", items = {
				"Test Mode no longer shows your real buffs on Classic Era, Burning Crusade Classic, Mists of Pandaria Classic and WoW Forever. Whenever your buffs changed during a test, for example when you recast a seal, your real buff icons came back among the sample ones, and a buff that wore off during the test popped a real ready icon. A test now shows only its samples, and your buffs come back the moment it ends.",
				"Test Mode no longer shows debuffs you put on your target. With Offensives turned on, a debuff you cast on your target during a test on Classic Era, Burning Crusade Classic or Mists of Pandaria Classic appeared among the sample icons and stayed there after it wore off, until the test ended. On retail, a test started mid-fight could pick one up when combat ended. A debuff still on your target when the test ends shows again right away.",
			} },
			{ head = "Improvements", items = {
				"Marked compatible with retail patch 12.1.7. The retail load file now lists the 12.1.7 interface version, so Cooldown Master does not show as out of date on that patch.",
			} },
		},
	},
	{
		version = "2.0.3",
		date = "2026-10-27",
		sections = {
			{ head = "Bug Fixes", items = {
				"A spell with ranks no longer shows its cooldown twice on Classic Era and Burning Crusade Classic. After you cast rank 2 or higher of a spell that puts a buff on you and has a cooldown, such as Divine Protection, Divine Shield, Blessing of Protection or Sprint, a second copy of its cooldown appeared once the buff wore off: a second bar, a second lane icon and a second ready icon. Cooldown Master lists a spell under its first rank, so it took the higher rank's buff for a separate spell and then read the shared cooldown for it too. The buff still shows while it is up, and the cooldown now shows once.",
				"A higher rank's buff no longer pops a ready icon while its spell is still on cooldown. Casting Divine Protection rank 2, for example, popped a \"Divine Protection\" ready icon the moment its buff wore off, with nearly 5 minutes of cooldown left. A buff that outlasts its cooldown, such as Ice Barrier, still pops when it ends, since the spell really is ready by then.",
				"Ticking the Buff column on a spell with ranks now works at every rank, the same as at rank 1. It only ever matched rank 1's buff, so from rank 2 up the buff ignored the lane, ready box and bar you chose for it, and Filters > Buffs listed the spell twice.",
				"Aura gained custom cooldowns no longer raise a Lua error in every fight on retail. Since patch 12.1 the game raises an error when an addon reads your buffs during combat, where it used to hand back hidden values. With an Aura gained custom cooldown set up, that error came up again and again through every fight. Cooldown Master now reads your buffs only once combat ends, as it already did on WoW Forever. An Aura gained custom still cannot fire mid-fight on retail, because the game keeps your buffs hidden until combat ends. /cm buffs in combat now says the read was blocked instead of raising an error.",
				"Pressing Detect on a custom cooldown during a fight on retail no longer raises a Lua error or fills in a buff you already had. Detect now does nothing until combat ends, as on WoW Forever, so press it after the fight.",
			} },
		},
	},
	{
		version = "2.0.2",
		date = "2026-10-20",
		sections = {
			{ head = "Bug Fixes", items = {
				"Turning off a Cooldown Master group in Masque no longer leaves its icons as black squares. Masque moves an icon behind its border while it skins it, and nothing moved it back when you switched the group off, so Cooldown Master's own black icon border covered the art until a /reload. Lane icons, ready boxes and bars now come straight back the moment you turn a group off, including icons that were not on screen at the time, and bar icons no longer keep a leftover Masque ring.",
				"Buffing a groupmate mid-fight on WoW Forever no longer shows up as your own buff. Forever blocks addons from reading your buffs in combat, so Cooldown Master follows what you cast, and until now it could not tell who a buff landed on. A blessing you put on a groupmate appeared on your own lane and could clear the icon of your own blessing until combat ended. Cooldown Master now reads who each buff was cast on. Seals and anything you cast on yourself restart at once, as before. When the buff you put on someone else shares its name with one you are wearing, or is a party-wide buff such as Arcane Brilliance or Prayer of Fortitude that may have reached you too, your own icon keeps its old timer and leaves quietly instead of popping a ready box, and comes back with its real timer if the buff is still up when combat ends.",
				"/cm help no longer lists the offensives commands on WoW Forever, where offensive tracking does not run.",
			} },
			{ head = "Thanks", items = {
				"yisisixu on GitHub - for the Filters page suggestions that shaped 2.0.0's search box, per-category defaults and Defaults overview, which went uncredited in 2.0.0's notes.",
			} },
		},
	},
	{
		version = "2.0.1",
		date = "2026-10-13",
		sections = {
			{ head = "Bug Fixes", items = {
				"A spell you use again the moment it comes off cooldown no longer gets stuck at the ready end of its lane on WoW Forever. Holy Strike showed it most, but any spell with ranks could do it, Hammer of Justice included. Forever reports the rank you cast, while Cooldown Master had the spell listed under a different rank, so it never saw the recast. The icon sat at the ready end through the whole next cooldown, its ready box came a full cooldown late, and it stayed stuck for as long as you kept using the spell the moment it came back. It now restarts the instant you cast. This is Forever only. Classic Era, Burning Crusade Classic, Mists of Pandaria Classic and retail are untouched. Thanks to wimpby on Discord for the report.",
			} },
		},
	},
	{
		version = "2.0.0",
		date = "2026-10-12",
		sections = {
			{ head = "New Features", items = {
				"A brand new settings window. Cooldown Master's options now open in the same window as Everything Quests, EQ Objective Tracker and Everything Delves. A sidebar on the left holds Global, Lanes, Ready, Bars, Filters, Colors, Profiles and About, and each page is laid out in cards. Lanes, Ready and Bars open into their sections, and a switch across the top of each page picks which lane, box or bar frame you are editing. Click an open group again to fold it away. The window opens on the last page you used, per character. Every setting carries over exactly as you left it, and nothing resets.",
				"Unlock Frames and Test sit at the bottom of every page that changes what you see, so you can drag a lane or run a test without leaving the page you are tuning. Test turns into Stop Test while one is running, and closing the window ends it, as before.",
				"Click any slider's number to type an exact value.",
				"Find a cooldown in seconds. Each category's list in Filters has a search box that narrows it as you type, and the column headings carry the explanations instead of every row. The Defaults page now shows at a glance where each category sends its cooldowns, and clicking one opens it.",
				"What's New now appears only for releases that bring new features. A release with only fixes stays quiet, and the next feature release lists it too, so nothing is missed. If you have been away for several versions, it lists everything since you last looked, and a first install no longer opens it at all. The chat link option and Don't show these again work as before.",
			} },
			{ head = "Improvements", items = {
				"Settings that do nothing in your current setup are hidden, and settings a switch turns off are dimmed. Grow Direction and Height disappear for a Spread lane, for example, In Group and In Instance dim while Always is ticked, and Raise On Mouseover dims unless tooltips are on and frames are locked.",
				"A lane's labels are one table in its Text section, a row per label, with each label's position in percent or seconds to match how it is anchored.",
				"Bars has its own Text section for the name and time text, which makes its other sections much shorter.",
				"Highlight Style offers None, Border and Flash. Glow and Border + Flash always drew exactly what Flash draws, so they are gone from the list. If you had one picked, it keeps drawing as it always has and shows as Flash.",
				"Four tooltips that described their setting wrongly are corrected: a lane's Mode, Hand Off Below, Flags and Route by Cooldown Length. Many settings that had no tooltip now have one, and the bars' time font settings no longer claim to work on retail only. They work on every client.",
				"Medium Up To can no longer be set below Short Up To. Cooldown Master already treated it that way, so the slider now matches what it does.",
				"Copying a profile now asks first. It used to overwrite your current profile the moment you clicked. Everything in the window that erases or overwrites settings now asks in red: Copy, Delete, Reset, Import, Set All and deleting a custom cooldown.",
				"Profiles is one list. Your active profile is highlighted, and every other one has Switch, Copy and Delete beside it. New Profile, Duplicate Current, Export and Import are on the same page.",
				"The Colors page lists your own class first.",
				"Test Mode no longer offers Buff Bars on Classic Era, Burning Crusade Classic, Mists of Pandaria Classic or WoW Forever, where that category does not exist.",
				"Links open in a copy box you cannot accidentally edit, for Discord, CurseForge, GitHub and exported profiles.",
				"The Options Window scale now stops at the largest size that fits your screen.",
				"The About page lists EQ Objective Tracker with the other addons.",
				"Escape closes the window out of combat. In combat, use its close button.",
				"All seven languages are complete for this release.",
			} },
			{ head = "Bug Fixes", items = {
				"Detect no longer raises a Lua error on WoW Forever in combat. Forever blocks reading your buffs mid-fight, so in combat Detect now does nothing. Press it out of combat, then gain the buff.",
				"Detect no longer fills in a custom cooldown you have moved on from. If you changed that cooldown to Spell cast, deleted it or switched profiles while Detect was waiting, the buff used to land on it anyway.",
				"/cm lock, /cm unlock and the minimap button now update an open settings window, so the Unlock Frames tick always matches.",
			} },
		},
	},
	{
		version = "1.18.1",
		date = "2026-10-03",
		sections = {
			{ head = "Bug Fixes", items = {
				"Cooldown Master recognizes WoW Forever again after the October 1 game update. That update changed how Forever identifies itself to addons, and Cooldown Master began treating it as a Classic client in two places. The lanes' GCD and Swing tracking options reappeared on Forever, where picking either could raise a Lua error in every fight or a warning that Cooldown Master had been blocked from an action. The color picker's opacity slider also ran backwards, so dragging it toward solid made a color more see-through. Both are fixed. If you changed a color's opacity on Forever since October 1, set it again.",
				"A buff whose length varies no longer pops a false ready box on WoW Forever. Some buffs last a different time each cast, such as Slice and Dice, which runs longer the more combo points you spend. Cooldown Master cannot know the new length of one you recast mid-fight, so it left the icon on its old timer, and when that ran out it popped a ready box even though the buff was still up. Now the icon leaves quietly instead, and if the buff is still up when combat ends, it comes back with its real timer.",
				"Both fixes are Forever only. Classic Era, Burning Crusade Classic, Mists of Pandaria Classic and retail are untouched.",
			} },
		},
	},
	{
		version = "1.18.0",
		date = "2026-09-20",
		sections = {
			{ head = "New Features", items = {
				"Recasting a buff on WoW Forever now restarts its icon right away. Forever blocks addons from reading your buffs mid-fight, so a buff you refreshed during a fight used to sit there stale until the fight was over. Cooldown Master now watches what you cast instead. Recast a buff it has already seen on you and the icon restarts at once, so a seal you refresh mid-fight shows immediately. A buff it has never read on you out of combat still waits for combat to end, so spend a moment out of combat with your buffs up and it will have them all.",
				"Swapping one buff for another now clears the icon of the one it replaced. Cast a different seal and the old seal's icon used to keep counting down to nothing for the rest of the fight. Cooldown Master works out which of your buffs can never be up at the same time and drops the replaced one the moment you cast over it.",
				"A buff that runs out mid-fight now pops its ready box then and there, instead of at the end of combat. An icon it started from a cast alone never pops one, because casting a buff does not prove it landed on you.",
				"All of this is Forever only. Classic Era, Burning Crusade Classic, Mists of Pandaria Classic and retail are untouched. One limit to know about in a group: the game does not tell addons who a buff was cast on, so buffing a groupmate mid-fight can show that buff on your own lane, and can clear the icon of your own buff of the same kind, such as your own blessing. Both put themselves right when combat ends. Forever support is still a work in progress, so please keep the reports coming on CurseForge or Discord.",
			} },
			{ head = "Improvements", items = {
				"Potions and trinkets are confirmed working on WoW Forever, in combat and out. They shipped there untested in 1.17.0 and behave exactly as they do everywhere else.",
				"The Buff Bars filter tab is hidden on WoW Forever. It lists a Blizzard category that only exists on retail, so it could never fill there, and its note sent you to an Offensives tab that Forever does not have.",
				"The offensives commands now say so on WoW Forever. Offensive tracking does not run there, but typing one of its commands still ran it. They now tell you it is not available instead.",
			} },
		},
	},
	{
		version = "1.17.0",
		date = "2026-09-17",
		sections = {
			{ head = "New Features", items = {
				"Cooldown Master now runs on WoW Forever. This is a work in progress, so expect bugs. Forever plays by the original game's rules, but it runs on the modern client, and that client hides cooldown numbers from addons in combat and blocks reading your buffs mid-fight. So on Forever, Cooldown Master finds your spells the Classic way and reads their cooldowns the way it does on retail. Spell cooldowns travel your lanes and fill your bars and ready boxes, in and out of combat.",
				"Some things are limited on Forever for now. Buffs pause in combat. A buff already on a lane keeps counting down, but one you cast mid-fight appears when combat ends, and one that runs out mid-fight pops its ready box when combat ends. Offensives and the lanes' GCD and swing tracking are switched off, because they rely on the combat log, or on cooldown numbers Forever hides from addons in combat. The health and power text tags are hidden, because Forever hides those values from addons too. Potions and trinkets have not been tested there yet.",
				"If something looks wrong on Forever, please report it on CurseForge or Discord.",
			} },
			{ head = "Bug Fixes", items = {
				"No more Lua errors or blocked warning on Forever. Anyone who tried 1.16.0 there got a Lua error in every fight, and a warning at login that Cooldown Master had been blocked from an action. Both are gone.",
			} },
		},
	},
	{
		version = "1.16.0",
		date = "2026-09-13",
		sections = {
			{ head = "New Features", items = {
				"A lane can now stay up while a cooldown is still running on it. With Auto-hide Frames on, a lane's background, border, name and markers vanish the moment you leave combat, but your cooldown icons keep traveling, so an icon still counting down is left floating with no bar underneath it. Tick Keep Shown While Running under Lanes > a lane > General > Auto-hide and that lane holds its chrome until the last cooldown on it finishes, then hides as usual. Off by default, and set per lane, so you can give it to one lane and leave the others alone. Override Autohide still wins where you have ticked it, and the option stands aside while Unlock Frames is on so a lane never changes shape under your cursor mid-drag.",
				"Ready boxes can use your own background and border textures. Lanes and bars have had texture dropdowns since they shipped, while ready boxes quietly carried two texture settings of their own that nothing ever read, so a box was always drawn flat. Both work now, under Ready > a box > Appearance, and every LibSharedMedia texture you have installed is offered. The defaults are unchanged, so a box you have not touched looks exactly as it did.",
			} },
			{ head = "Bug Fixes", items = {
				"Switching profiles now moves cooldowns that are already running. Which lane and which bar a cooldown belongs to is worked out once, when it starts. A profile switch rebuilt everything around that without revisiting it, so anything already counting down stayed where the old profile had put it until it finished. A three minute cooldown sat in the wrong lane for three minutes, or disappeared entirely if the new profile sent it to a lane that is switched off. Show and hide updated instantly at the same moment, which is what made it read as a profile that had only half loaded. Importing a profile and switching spec with automatic profiles were both affected too.",
				"Border Texture set to None now draws no border. None is offered in every border texture list, but it resolves to nothing at all, which reads exactly like a texture that failed to load, so Cooldown Master fell back to its plain solid border and the setting looked dead. Unticking Show Border was the only way to actually remove one. None now means none, on lanes and on ready boxes alike.",
			} },
			{ head = "Improvements", items = {
				"Cooldown Master no longer asks the game to load Titan Panel or Bazooka. Both were listed as optional dependencies from an early version, which asks the game to load them at startup whether or not you use them. Neither needs it, they find Cooldown Master's minimap and broker data on their own, and a line of exactly this kind caused a real problem with another display addon back in 1.14.0. Masque is still listed, because it genuinely does have to load first.",
				"All seven languages are complete for this release, this feature included.",
			} },
		},
	},
	{
		version = "1.15.1",
		date = "2026-09-09",
		sections = {
			{ head = "Improvements", items = {
				"Marked compatible with retail patch 12.1.5. The retail load file now lists the 12.1.5 interface version, so Cooldown Master no longer shows as out of date on that patch.",
			} },
		},
	},
	{
		version = "1.15.0",
		date = "2026-09-05",
		sections = {
			{ head = "New Features", items = {
				"A bar frame can hand a cooldown over to a lane. A new Hand Off Below (sec) setting under Bars > a bar frame > General makes that frame let go once a cooldown has this many seconds left, so a lane carries it the rest of the way. The bar takes the long haul, the lane the final approach. Set it to a lane's Max Time, with that lane's Hide Long Timers ticked, and a ten minute cooldown sits on the bar until it reaches two minutes, leaves the bar, and starts traveling the lane. It applies to everything routed to that frame, not only to long cooldowns. 0, the default, keeps every cooldown on the bar right through to ready. Requested by dannyboy1262 on CurseForge.",
				"Bars can now show your very longest cooldowns. Ticking Show Extremely Long Cooldowns, on the same page, lets that one frame reach past the Ignore Threshold that keeps half-hour abilities off your lanes, up to 60 minutes. Everything shorter is covered too, so a 45 minute cooldown shows, not only the very longest ones. It applies to the frame you tick it on, so your lanes and ready boxes carry on as they were, and a cooldown you hid by hand on its Filters row stays hidden. A cooldown only a bar can see also finishes quietly rather than popping a ready box an hour after you cast it. Off by default. Also suggested by dannyboy1262.",
				"The two go together. Tick them on the frame your cooldowns actually go to, which is Default Bar under Filters, and remember an hour-long bar keeps its place in the list for the whole hour, so raise Max Bars or give it a frame of its own.",
			} },
			{ head = "Improvements", items = {
				"/cm cdv and /cm itemcd no longer contradict the screen. Both report whether a cooldown is visible, and with a bar frame showing extremely long cooldowns that answer differs per surface. They now name the bar frame that is allowed to draw it instead of flatly reporting it hidden.",
				"All seven languages are complete for this release, this feature included.",
			} },
		},
	},
	{
		version = "1.14.1",
		date = "2026-08-30",
		sections = {
			{ head = "Improvements", items = {
				"Lanes can now be up to 1300 wide. The Width slider stopped at 600, which was simply the number I picked when I first built the lane and never went back to. It reaches 1300 now. Height moves with it, because a vertical lane travels along its height rather than its width. Requested by cloudcaller on CurseForge.",
				"A Linear lane no longer offers a label anchor it cannot honor. Linear gives every icon its own clock, so there is no single number of seconds a label could name, and the two Time choices under Lanes > a lane > Text > Anchor By quietly drew a percent instead. The dropdown said one thing and the lane did another. Those choices are now withheld on a Linear lane and Position (seconds) is dimmed, so the panel shows what the lane actually does. A Time anchor you already saved is kept, and comes back the moment you move that lane to Timeline, Logarithmic or Split.",
			} },
			{ head = "Bug Fixes", items = {
				"Refreshed debuffs no longer read 30 percent long on Era and TBC. When a debuff you applied was refreshed, Cooldown Master rolled the unspent remainder into the new timer, capped at 30 percent of the base length. That is how the modern game works, but it arrived in Mists of Pandaria. On Era and TBC a refresh throws the remainder away and starts clean. So a 10 second Judgement of the Crusader showed 13 and jumped back up every time a melee swing refreshed it.",
				"Debuffs you put on yourself no longer show up under Offensives. Offensives tracks the harmful effects you apply to somebody else, and the check that you were the source had no matching check on who received it. Anything you were both the source and the target of was picked up too, so Forbearance from your own Divine Shield or Lay on Hands sat in the list alongside the Fall down and Dropped Weapon effects from falling. The list rebuilds itself every session, so those clear on their own after the next login.",
				"An offensive dot no longer strands an icon on the lane after a target swap. Cooldown Master keeps a backstop for a dot that vanished without the combat log saying so, dispelled while you were out of range or dropped when a mob reset. That backstop only arms for a dot it has watched on the target, and swapping targets rebuilt the tracking from scratch and lost that state, so it never armed again. The icon then rode out its full length and popped a ready box for a dot that had been gone for a while.",
				"A learned debuff length can no longer run away. For a dot Cooldown Master cannot read a timer off directly, it learns the length by timing one from application to removal. If the refresh in the middle never reaches you, that measurement covers the whole time you kept the dot up, so a 12 second dot maintained for three minutes could teach itself three minutes and hold onto it. A single measurement can now at most double what it already knows.",
			} },
		},
	},
	{
		version = "1.14.0",
		date = "2026-08-25",
		sections = {
			{ head = "New Features", items = {
				"Route cooldowns to lanes by how long they are. A new Route by Cooldown Length section at the top of Filters > Defaults. Tick Sort cooldowns into lanes by length, set a Short Up To and a Medium Up To threshold, and pick the lane each band goes to. The reason to want this is a fast lane and a slow lane: send everything under a minute to Lane 1 with a short Max Time so it reads like a rotation helper, and everything longer to Lane 2 with a long Max Time so your big cooldowns get their own space. It routes on the cooldown's real length, so it covers spells, potions and trinkets, pet abilities, and your own custom cooldowns alike. A lane you picked for an individual spell still wins over it, and anything whose length has not been learned yet falls back to the category defaults. Test mode previews it too. Off by default.",
				"Icons can pulse as they travel. Lanes > a lane > Icons > Pulse makes an icon breathe in and out, so a lane you care about is easier to catch out of the corner of your eye. Pulse Within (sec) holds the pulsing back until a cooldown is that close to ready, or set it to 0 to pulse the whole way along the lane, and Pulse Strength is how many pixels the icon grows at the peak. A Masque skin draws its own icon, so the pulse stands down while one is active.",
				"Textures and borders now preview in their dropdowns. A media list used to give you a name and nothing else, which is no help when the names are things like Glass and Gradient. Statusbar textures now draw a filled swatch of the actual texture beside each name, and border textures draw a small box with that border around it. Fonts have previewed themselves for a while, and this brings the rest of the media pickers up to match.",
			} },
			{ head = "Bug Fixes", items = {
				"Cooldown Master no longer resets Arcana's bar layout. Our TOC listed ChocolateBar as an optional dependency, dating from when ChocolateBar was the broker display addon. Arcana, which replaced it, now ships a load-on-demand stub folder under that same old name to migrate old profiles, and naming a load-on-demand addon as an optional dependency force-loads it. So every login, Cooldown Master was quietly triggering Arcana's migration path: Arcana re-ran its ChocolateBar import, replaced its own live database with the result, and re-initialized, which reset bar tile positions and display settings and threw an error about its options panel being registered twice. The entry is gone. It bought nothing, because broker displays pick up new data objects through a callback regardless of load order. Reported by RoadBlock.",
				"A font left behind by an addon you removed no longer errors. Font dropdowns draw each entry in the font it names, and that list comes from LibSharedMedia, which hands back a registered path without checking the file is still on disk. Opening a font dropdown called on every registered path including dead ones, which threw an invalid font asset error and, on the Ready and Bars pages, could leave the form half-built. Font paths are now checked before use and fall back to the default face. Reported by RoadBlock.",
				"The Classic options panel no longer runs out of time. This is the cost I said I was going after in 1.13.0. Every dropdown built one button and one backdrop for every option in its list the moment the panel was created, and with a media pack installed LibSharedMedia reports around 500 statusbar textures. A single lane's Appearance section was building thousands of frames before it drew anything, which is what pushed it past the game's script watchdog and left sections with controls missing. Dropdowns now build nothing until you first open one, and then only the rows you can see, repainting them as you scroll. The 1.13.0 fix stopped the panel breaking when this happened. This stops it happening.",
				"The label position sliders no longer offer time a lane cannot reach. Position (seconds) ran to 360 regardless of the lane's own Max Time, so on a three-minute lane typing 360 snapped back to 180 and looked like the sliders were fighting each other. It now stops at the lane's Max Time, and rebuilds when you change it. Reported by RoadBlock.",
				"Potions sharing a cooldown no longer go blank. Item IDs and spell IDs share one numeric range, so an item could land on a key a spell already held. The item then claimed the shared cooldown start on behalf of every potion grouped with it but could not draw anything itself, so all of them went empty for that cooldown.",
				"A cooldown that lost a shared-cooldown grouping no longer pops a false ready. Only one icon shows for a group, and the ones that lose were being left behind rather than cleared, so the next sweep read them as having just come up and fired a ready box for a cooldown that had not finished.",
				"A disabled lane reads (off) everywhere you can route to it. Turning a lane off updated the label in some routing dropdowns but not others, so a lane could look available on one screen and disabled on another.",
			} },
			{ head = "Improvements", items = {
				"All seven languages are complete again. The 1.13.0 features arrived faster than the translations did and left English showing through in places. French, German, Russian, Korean, Simplified Chinese, and Traditional Chinese are all back to full coverage, this release included.",
				"GCD and swing tracking is read once per frame rather than up to six times, once for each lane and bar asking separately.",
				"Ready box icons restyle a few times a second instead of on every frame. Nothing about them changes fast enough to need 60 readings a second.",
				"Cooldown Master now declares itself under the Combat category on the retail addon list.",
			} },
		},
	},
	{
		version = "1.13.0",
		date = "2026-08-23",
		sections = {
			{ head = "New Features", items = {
				"Lane labels can be moved off the bar. A new Label Placement setting - Above lane, On lane, Below lane - plus X and Y offsets. On a short lane with large icons the labels used to sit underneath the icons where you could not read them. On a vertical lane, Above and Below become right and left. Requested by RoadBlock.",
				"Lane labels can now write their own text. Until now a label was text you typed, pinned to a fixed spot, with no idea what the lane measured. So if you typed 30s and later changed the lane's Mode or Max Time, it stayed put and quietly became wrong.",
				"Each label now has an Anchor By setting. Percent of lane is what you have today: you type the text and pick the spot. Percent of lane (auto label) still lets you pick the spot, and Cooldown Master writes the text - park a label at the halfway mark of a two-minute Timeline lane and it reads 1m, switch that lane to Logarithmic and the same label re-reads itself as 10s, push Max Time to six minutes and it becomes 3m. Time (seconds) works the other way round: you pin the label to a number of seconds and it finds its own spot. Time (auto label) does both.",
				"On a Linear lane an auto label reads a percent rather than a time. Linear gives every icon its own clock - halfway along the bar means halfway through that spell's cooldown, which is thirty seconds for one spell and ninety for another. No single number of seconds is true there, but the percent is true for all of them, so that is what the label names.",
				"Lanes can now cover six minutes. Max Time used to stop at three. It reaches 360 seconds now, and Split mode's point timers go with it, so a long lane can still be shaped across its whole length.",
			} },
			{ head = "Bug Fixes", items = {
				"Tooltips on lane icons no longer block mouse-turning. With Enable Tooltips on and frames locked, hovering an icon swallowed the right mouse button, so you could not turn your character while the cursor sat over one. Icons now take mouse movement without taking clicks. Reported by RoadBlock.",
				"The Lanes options panel no longer garbles itself. Opening a lane's General or Appearance section can exceed the game's script watchdog on Classic clients and get cut short. A section's frame is created visible, so an interrupted build was left on screen but never registered, which meant nothing could hide it again and it stacked on top of every section opened afterwards until a reload. Interrupted builds are now contained and reported. This has been present since well before this release.",
				"Split points set past Max Time no longer strand the end of your lane. Such a point can never be reached, and it stopped the curve short of the bar's own end, leaving that tail as dead space no icon could occupy. Those points are now dropped from the curve. If you have a lane configured this way, your icons will spread across the full bar after updating.",
				"A split curve that folds back on itself is no longer honored. Setting a later point's position below an earlier one's made the curve double back, leaving no single answer for what a spot on the bar was worth. Points that fail to move forward on both axes are now ignored.",
				"Labels can no longer claim more time than the lane shows. A label anchored past Max Time parked itself at the end of the bar while still reading its original number.",
			} },
			{ head = "A note for Classic players", items = {
				"The cost behind that panel bug is still there. A lane's General and Appearance sections are heavy enough to reach the script watchdog on Classic clients, so they can come up with some controls missing. The panel no longer breaks when it happens, and the cost itself is the next thing I am fixing. Retail is not affected.",
			} },
			{ head = "Improvements", items = {
				"Labels pin to the end of a lane only when the text would genuinely run off it, so two labels near the same end no longer land on the same pixel. At default sizes the first and last labels now line up with their icons rather than sitting a few pixels from the bar's edge, which is most visible on a vertical lane.",
				"The two Position sliders mirror each other and re-check themselves whenever you open the Text page, so neither can show a number that is no longer true.",
			} },
		},
	},
	{
		version = "1.12.0",
		date = "2026-08-21",
		sections = {
			{ head = "New Features", items = {
				"German is here, and it covers the whole addon. Every options label, tooltip, message and popup reads in German, joining French, Russian, Korean, Simplified Chinese and Traditional Chinese. That makes six languages complete end to end. Contributed through the shared translation store by Stonetwist.",
				"The translators are credited on the About tab, under Translations, with a note about which part of the text is actually their work.",
			} },
			{ head = "Bug Fixes", items = {
				"Fixed a potion spending its whole cooldown wearing another potion's name. Every potion shares one cooldown, so Cooldown Master works out which one to show from the potion you actually drank. That did not survive a /reload or a login, so with a potion cooldown still running it fell back to whichever potion had the lowest item ID and kept that name for the rest of the run.",
				"Unequipping an on-use trinket no longer pops a ready box for it minutes early.",
				"/cm tracking no longer fills your chat with Lua errors on retail. It samples the global cooldown and swing timer, which are Classic-only, and asked you to be in combat to do it, where retail will not hand those numbers to addons at all. It now says so and stops.",
				"Closed a rare Lua error that could break cooldown tracking for the rest of a session. A cast whose spell ID retail declines to reveal was being used as a lookup key.",
				"Corrected the Simplified Chinese credit in the 1.10.0 entry below.",
			} },
		},
	},
	{
		version = "1.11.0",
		date = "2026-08-18",
		sections = {
			{ head = "New Features", items = {
				"Cooldown Master is now fully translated in all five languages. French, Russian and Korean went from covering only the phrases shared with my other addons to the whole addon, and Traditional Chinese went from a third of it to all of it. Every options label, tooltip, message and popup now reads in your client's language.",
				"The tag help you get when you hover a Text or Label Text box now translates too. It was English for everyone before, which made it the largest block of untranslated text left in the addon.",
			} },
			{ head = "A note on the translations", items = {
				"I am not able to test these in a non-English client - I do not have the other languages installed. Everything passes the automated checks, but those cannot catch a label that runs off its button or a tooltip that sends you to a setting you cannot find.",
				"So if you see anything off, please tell me and I will fix it. The Discord button on this About tab, the comments on the CurseForge page, or a GitHub issue all reach me. Corrections from native speakers are very welcome.",
			} },
			{ head = "Bug Fixes", items = {
				"Fixed the Default Lane dropdown in Filters falling back to English. It was built with translated lane names and then quietly overwritten with hardcoded English ones whenever the list refreshed, so on any translated client it reverted the moment you toggled a lane.",
				"The Edit button on each custom cooldown, and the message shown when a profile export fails, were hardcoded English and now translate.",
				"The icon nudge slider on the Lanes and Ready tabs shared a name with the Offset stacking style, so one word had to serve an adjective and a noun. It has its own name now and reads correctly in every language.",
				"Corrected three Simplified Chinese tooltips that pointed you at controls using words those controls do not use, so following the instructions led nowhere.",
				"Swept every language for tooltips that named a setting differently from the setting's own label, for two different settings that had ended up with the same name on one panel, and for text that overflowed its button.",
			} },
		},
	},
	{
		version = "1.10.0",
		date = "2026-08-15",
		sections = {
			{ head = "New Features", items = {
				"Cooldown Master is now translated. Everything the addon draws - options, tooltips, ready boxes, this popup - reads in your client's language where a translation exists, and falls back to English where it does not. French, Russian and Korean cover the phrases Cooldown Master shares with my other addons and will fill in over time. Simplified Chinese covers the whole addon, but only the shared phrases are the work of the translator credited on my other addons - the rest was a machine-assisted first pass that no native speaker had reviewed.",
				"Translations are bundled in the addon, so there is nothing to install and nothing to download. Your client language decides, and switching languages switches the addon with it.",
			} },
			{ head = "Bug Fixes", items = {
				"Fixed custom cooldowns never picking up their real name on a non-English client. A new custom starts out called \"New Custom\", and entering a Trigger ID is meant to replace that with the ability's actual name. The placeholder was being translated while the check looking for it was not, so the two never matched and the custom kept the placeholder name for good.",
				"Fixed translated frame names being written into your saved settings. The default names for lanes, ready boxes and bar frames were saved in whatever language you first logged in with, and switching your client language afterwards would have left them stuck in the old one permanently. They are stored in plain English again and are yours to rename as always.",
				"The Filters column headers (Show, Lane, Bar, Ready Box, Flags) stayed English while the Remove and Buff headers beside them were translated, so one header row read as two languages at once.",
				"Several strings that had been missed now translate too, including the lane tooltip for a custom cooldown, the profile import failure message, the on/off button on each custom, and the copy-a-link hint.",
			} },
		},
	},
	{
		version = "1.9.3",
		date = "2026-08-14",
		sections = {
			{ head = "Bug Fixes", items = {
				"Retail: fixed an error that fired every time one of your tracked effects on a target ran out. A tidy-up step added in 1.9.2 for the Classic flavors reached for your target's unique ID, which Midnight keeps secret on a hostile target, and looking it up at all was enough to trigger the error. Your ready boxes and lanes were behaving correctly throughout - the cost was the error itself. Retail only, and only with Offensives switched on.",
				"Classic: an effect that leaves nothing to read on your target now keeps improving its own timing. Something like a Paladin's Consecration puts nothing on your target that Cooldown Master can inspect, so it works out the length from when the combat log says the effect ended, and revises upward as it sees longer runs. The same 1.9.2 step was discarding the record it needed, so the estimate was pinned to whatever the first run gave - and if that run was cut short, the ready box fired early on every cast afterwards. Estimates now keep correcting themselves as you play.",
			} },
		},
	},
	{
		version = "1.9.2",
		date = "2026-08-13",
		sections = {
			{ head = "Bug Fixes", items = {
				"Classic: an effect with no debuff on the target, like a Paladin's Consecration, no longer flashes onto a lane for a second and vanishes. Cooldown Master checked your target for it once a second, could not find it there, and removed it. It now lets the combat log and the effect's own length decide when it ends.",
				"The Offensives tab no longer says \"No harmful effects discovered yet\" while the category is switched off. Offensives is the one category that ships switched off, so if you went looking for your effects on a target and found nothing, this is why. It now says so plainly and points at the tick box that turns it on. Thanks to yisisixu for the report.",
				"Turning a category on or off updates the panel straight away, and the same setting on the Defaults tab keeps in step instead of showing the old value until you reload.",
				"Classic: the Buff Bars tab no longer tells you to reload to fill a list that can never fill on this version of the game. It explains what the category is for and points you at Offensives.",
				"Retail: the Offensives tab no longer walks you through a /cm offlearn setup your client will refuse. On 12.1 the game withholds what that procedure reads, so it could only end in \"could not read anything\". The tab now says an effect it has not already learned cannot be picked up on such a client, and that anything already learned keeps working.",
			} },
			{ head = "Improvements", items = {
				"Offensives is described as what it actually tracks: the harmful effects you put on your target, damage-over-time effects and debuffs like stuns alike, not damage-over-time alone.",
			} },
		},
	},
	{
		version = "1.9.1",
		date = "2026-08-11",
		sections = {
			{ head = "Bug Fixes", items = {
				"Retail: fixed an error that fired every time your target's auras changed in combat. Midnight hands addons that update in a form they are not allowed to read mid-fight, and Cooldown Master read one of those values directly. It checks first now, and falls back to its once-a-second sweep, so your dots keep appearing and clearing as before. Heads up: a dot Cooldown Master has never seen cannot be learned mid-fight while the game withholds this - cast it once out of combat and it sticks.",
				"/cm offlearn says when your client will not let it read your dots, instead of answering \"could not read that dot yet\" every time.",
			} },
			{ head = "Improvements", items = {
				"/cm auraprobe and the /cm off traces survive an unreadable aura update, and name what they could not read.",
			} },
		},
	},
	{
		version = "1.9.0",
		date = "2026-08-08",
		sections = {
			{ head = "Bug Fixes", items = {
				"Retail: other players' damage-over-time effects no longer end up in your Offensives list. Cooldown Master learns which of your abilities applies which dot by watching what lands right after you cast, and in a group a teammate's dot landing at that moment could be attributed to one of your abilities instead. Once learned it stayed learned, so their dot appeared on your lanes as if it were yours. The game reports a debuff as coming from you even when it does not, and that is what the check relied on. It now confirms the source directly and refuses anything it cannot positively tie to you. Heads up: because every existing mapping was learned through the faulty check, the learned dot list is cleared once on your first login after updating. Filters > Offensives will be empty until your own dots relearn, which happens as you cast them. Anything you had set up for those dots is kept - a dot you routed to Lane 3, sent to a particular bar or ready box, or unticked Show on, comes straight back to that setting the moment it is relearned. Retail only, and only if you turned Offensives on.",
				"Classic Era: your potions are tracked at all now. Era does not tell addons whether a consumable is a potion, an elixir or a piece of food, so the filter that picks out potions matched nothing and Filters > Potions was permanently empty. Every consumable is now listed on Era. Heads up: food and drink are listed there too, because Era gives nothing to tell them apart. They have no cooldown, so they never draw an icon or a ready box - untick Show on their rows if you would rather not see them in the list.",
				"TBC: Fishliver Oil is tracked. It carries a real two minute cooldown, but Blizzard files it outside the potion and elixir categories, so it was never picked up.",
				"Items looted or used during Test Mode are picked up when you leave it. Anything you looted or drank while Test Mode was running was ignored until an unrelated bag change happened to trigger a rescan. Drinking a potion during Test Mode could also hand its cooldown to the wrong potion's icon for the rest of that cooldown.",
			} },
			{ head = "New Features", items = {
				"Font dropdowns show each font in its own typeface. Every font list in the options now draws each name in the font it names, and the closed dropdown previews your current choice, so you can see what you are picking before you apply it.",
			} },
			{ head = "Improvements", items = {
				"The download is about 728 KB smaller. Four bundled libraries - AceGUI, AceConfig, AceDBOptions and the shared-media widgets - were being loaded on every login without anything using them. The options panel is hand-built and never needed them.",
				"Dropdown lists size themselves to their longest entry, so options like \"Lane 3 (off)\" no longer run past the edge of the list they sit in.",
				"Better diagnostics. /cm off arm now takes a length, so /cm off arm 45 traces long enough to cover combat ending, which is when dot learning actually happens, and it reports exactly why a dot was learned or refused. /cm bagscan and /cm itemcd now describe the rule your flavor uses.",
			} },
		},
	},
	{
		version = "1.8.0",
		date = "2026-08-03",
		sections = {
			{ head = "Bug Fixes", items = {
				"Retail: ready boxes no longer pop before the cooldown is actually up. When a cooldown's last second ran out underneath the global cooldown, the game reported it identically to a spell that was already ready, and Cooldown Master read that as the cooldown ending. The ready box fired early and the lane icon vanished before finishing its travel - measured at 0.7 to 0.9 seconds early on a 9.3 second cooldown. Any cooldown whose real length has been learned now holds until it genuinely finishes.",
				"Lane time markers line up with the icons again. The 25% and 75% labels sat about 9 pixels off the icons they were labeling, in opposite directions. Markers measured across the whole lane, while an icon travels across the lane minus its own width. All five markers ship switched on, so every lane showed this out of the box. They now stay aligned at any icon size.",
				"Frame Scale no longer knocks your frames out of place. Rescaling rewrites every lane, box and bar offset so they hold their position on screen, and at smaller scales those numbers could run past what the X and Y Offset sliders were able to represent. The next nudge of one of those sliders then clamped your frame somewhere else entirely. Those sliders now widen as the scale shrinks, so the value always fits.",
				"Turning off a Masque group gives Cooldown Master its icon zoom and border back. Unticking Enabled on one of its groups in Masque left the icons stripped of the skin and of Cooldown Master's own zoom and border, with no way to recover them. Masque re-skins a disabled group with its default skin rather than releasing it, which was being read as still skinned.",
				"Your pet dying no longer pops a ready box for each of its abilities. A dead pet stops reporting its cooldowns all at once, which read as every pet ability coming off cooldown together. They now leave quietly while the pet is down.",
				"Classic: dying no longer pops a ready box for every buff you were tracking. Death strips your buffs in a single pass, and each one fired its own box and sound, filling the display and pushing out anything real. They now clear silently.",
				"Hovering a stacked lane icon no longer drops it underneath its neighbors. Moving the mouse away returned the icon to the bottom of the stack instead of its own layer, where it stayed until its position in the stack happened to change. Needs Stacking and Raise On Mouseover, both off by default.",
				"A frame that hides mid-drag no longer chases your cursor. If a lane, ready box or bar frame hid while you were dragging it, it kept believing the drag was still going and snapped to wherever your cursor had reached by the time it reappeared.",
				"A dragged lane's border is crisp again. Dropping a lane left it sitting between physical pixels, which smears a one-pixel border across two rows until some unrelated setting changed. Lanes, ready boxes and bar frames all re-align the moment you let go now.",
			} },
			{ head = "Improvements", items = {
				"Sharper diagnostics for cooldown timing. /cm anchor arm now takes a length and a spell name, so /cm anchor arm 30 blade of justice traces one spell for 30 seconds instead of your entire tracked set, short enough to read and to paste into a bug report. /cm masque reports a group you have disabled in Masque and no longer claims a failed group registered fine, and /cm petprobe reports whether your pet is alive.",
			} },
		},
	},
	{
		version = "1.7.0",
		date = "2026-07-31",
		sections = {
			{ head = "New Features", items = {
				"Conjured mana gems and healthstones are now tracked. A Mage's Mana Agate through Mana Emerald, and a Warlock's healthstones including the Improved and Master ranks, now appear under Filters > Potions without you adding them by hand. CDM only recognized what Blizzard files as a potion, elixir or flask, and conjured items sit outside all three, so they were invisible to it. They also tend to carry their cooldown on the spell they cast rather than on the item itself, which CDM now reads as well. Thanks to Dr. Hangover for the report. Heads up: if you play a Warlock, your healthstone will start appearing where it did not before - untick Show on its row under Filters > Potions if you would rather it stayed hidden.",
			} },
			{ head = "Bug Fixes", items = {
				"Retail: the Potions list no longer shows potions you are not carrying. CDM was seeding a small built-in set of retail potion IDs on top of scanning your bags. One of them no longer exists in the game and appeared as a nameless \"Item 258318\" row that could never do anything, and two others were alternate versions sharing a name with potions you would actually have, so Light's Potential and Flask of the Magisters each showed up twice. Your bags are the only source now, on every flavor.",
				"Hiding one potion no longer hides another. All combat potions share a single cooldown, and unticking Show on one could leave a potion you had not hidden with no icon, no bar and no ready box at all. Hidden items now step aside instead of claiming the shared cooldown, which is how spells have always behaved.",
				"Using the last of a potion no longer loses its icon. Drinking your final one removes the item from your bags, and the timer used to vanish with it about half a second later, or hand the countdown to a different potion, so a mana potion you drank would finish its run wearing another potion's name. It now runs to the end as itself and pops a ready box when the cooldown is up.",
			} },
			{ head = "Improvements", items = {
				"Two new diagnostics for working out why an item is not showing. /cm bagscan lists every consumable in your bags with what CDM decided about it and why, and /cm itemcd <itemID> reads a single item's cooldown even after you have used your last one.",
			} },
		},
	},
	{
		version = "1.6.0",
		date = "2026-07-28",
		sections = {
			{ head = "New Features", items = {
				"Ignore Threshold now works on the Classic flavors, and on every flavor for potions and trinkets. The slider under Filters has always promised to stop tracking anything whose full cooldown runs longer than the number you set, but on Era, TBC and MoP it never had a length to compare against, so it quietly did nothing at all. It now learns each ability's real cooldown the first time you use it, and remembers that between sessions. Heads up: with the default threshold of 1800 seconds, abilities longer than 30 minutes will now start dropping off your lanes where they used to show - Shaman Reincarnation is the usual example. Tick Show on the spell's row under Filters to keep any of them.",
			} },
			{ head = "Bug Fixes", items = {
				"Ready icons no longer double or triple up for abilities with charges. On retail, spending one charge of something like Blade of Justice looks briefly identical to the ability going on cooldown, and under a fast rotation that could pop a ready box for a cooldown that had not finished - sometimes two or three times over. The false pops are gone, and a ready box now shows one icon per cooldown regardless.",
				"The profile import window opens again on retail. Midnight renamed part of Blizzard's popup dialog, which made the Import window throw an error the instant it appeared, so importing a profile was impossible. Exporting was never affected.",
				"The color picker's opacity slider runs the right way round on retail. It was treating the value as transparency where Midnight reports opacity, so the slider opened at the inverse of your real setting and dragging it to full made things disappear. Cancel now restores the transparency you started with, too.",
				"Bar frames no longer vanish part-way through a cooldown. If the estimated length came in short, a bar could disappear while the lane still showed the same spell running. It now holds until the cooldown genuinely ends, matching the lanes.",
				"Locked ready boxes and bar frames stop swallowing mouse clicks. Both kept taking the mouse after you locked your frames, so clicking where an invisible box sat did nothing in the world behind it. The lanes already handled this correctly.",
				"Importing a profile no longer risks breaking your settings. An import built from an older version could permanently drop any setting that string did not carry, which left blanks behind and could error. An import now starts from a clean set of defaults and layers the imported values over it, so anything the string omits simply keeps its default.",
				"Right-clicking the minimap icon now unlocks bar frames too, and Test Mode brings your ready boxes up straight away instead of leaving them hidden until a sample expired.",
				"The Unlock Frames checkbox no longer ignores your first click after you had locked or unlocked from the minimap button or /cm lock. The Options panel was showing a stale tick.",
				"The Options panel no longer leaks frames while it is closed. Looting, changing spec or switching profiles rebuilt hidden option lists every time, and those frames stack up for the rest of your session. Rebuilds now wait until the panel is actually open.",
			} },
			{ head = "Improvements", items = {
				"Profile exports no longer carry per-character learning. Exported strings were including the cooldown lengths and dot attribution your character had picked up, which is personal runtime data rather than a setting. Exports are smaller now, and importing someone's profile leaves your own learning untouched.",
				"The frame Status Line explains what it cannot do. Per-cooldown tags like [cd.name] have no single cooldown to name on a frame-wide line, so they render blank there. The box now says so - put those on an Icon Label instead.",
			} },
		},
	},
	{
		version = "1.5.1",
		date = "2026-07-22",
		sections = {
			{ head = "Compatibility", items = {
				"Updated for Classic Era 1.15.9.",
			} },
		},
	},
	{
		version = "1.5.0",
		date = "2026-07-22",
		sections = {
			{ head = "New Features", items = {
				"Track a spell's buff alongside its cooldown. On the Classic flavors, a spell that has a cooldown and also gives you a buff - Icy Veins, Arcane Power and the like - can now show a second icon that counts down the buff itself, separate from the cooldown timer. Tick Buff on the spell's row under Filters > Spells, then set where it goes under Filters > Buffs. Off by default, so nothing new appears until you ask for it. Retail surfaces tracked buffs through Blizzard's own list already, so this is Classic-only.",
			} },
			{ head = "Bug Fixes", items = {
				"Cooldown Master shows up in Masque even with an empty timeline. It was only registering its skinnable groups once an icon had been drawn, so opening Masque before any cooldown appeared left CooldownMaster missing from the Skin Settings list. Its three groups - Lane Icons, Ready Icons and Bar Icons - are now registered up front.",
			} },
			{ head = "Compatibility", items = {
				"Updated for Burning Crusade Classic 2.5.6.",
			} },
			{ head = "Thanks", items = {
				"Dr. Hangover - for the idea of tracking a cooldown's buff as its own icon.",
			} },
		},
	},
	{
		version = "1.4.1",
		date = "2026-07-20",
		sections = {
			{ head = "Bug Fixes", items = {
				"The Detect button on a custom cooldown now fills in the buff's real duration instead of always defaulting to 30 seconds. It already had the value from the buff you gained, it just was not using it. On Classic the duration reads straight off the buff, and on retail it fills in whenever the game will let an addon read it.",
			} },
			{ head = "Thanks", items = {
				"Dr. Hangover - for spotting that the custom Detect button was ignoring the buff's duration.",
			} },
		},
	},
	{
		version = "1.4.0",
		date = "2026-07-19",
		sections = {
			{ head = "Bug Fixes", items = {
				"Offensives no longer pick up other players' damage-over-time effects. This is the raid leak from the last update's Known Issues - target a mob other people have already dotted and their Flame Shock or Ignite could land in your Filters > Offensives list. A dot now only enters your list once one of your own casts has claimed it, so someone else's dots stay out even on a shared target. Any that were already collected clear themselves on your next login, or use /cm offreset to wipe them now.",
				"Offensive dots track more cleanly under a busy rotation. The way a dot is matched to the ability that applied it was reworked, so dots learned mid-fight no longer intermittently vanish, freeze at the start of the lane, or double up - which mostly showed on abilities that apply more than one debuff at once.",
			} },
			{ head = "New Features", items = {
				"/cm offlearn - a guided way to teach your dots. Because the game hides a debuff's identity in combat, Offensives are learned out of combat. Type /cm offlearn, cast one dot ability, then stop and let combat end - it reads what that ability applied, learns it, and tells you what it learned. Repeat for each ability, then /cm offlearn stop. Especially handy for an ability that applies more than one debuff at once. Retail only - on the Classic flavors dots are still detected automatically.",
			} },
			{ head = "Improvements", items = {
				"Custom cooldowns are a clean list now. After a few of them the old layout stacked into a long scroll. They now show as a compact list - icon, name, an on/off toggle, Edit and a delete button on each row - and only the one you are editing opens its full editor below. Adding one opens its editor straight away. Filters > Custom.",
				"The Offensives tab now explains how to learn your dots, with the /cm offlearn steps right there on the panel.",
			} },
		},
	},
	{
		version = "1.3.0",
		date = "2026-07-17",
		sections = {
			{ head = "Changed Defaults", items = {
				"A fresh install now starts with all three lanes on, and potions in their own lane. Lane 1 carries your spells, utility, buffs and trinkets. Lane 2 carries potions, flasks and elixirs, so your consumables stop competing with your rotation. Lane 3 is on but deliberately has nothing routed to it - it is a spare, so you can send something to it or just turn it off, whichever suits you. It is meant to make the first five minutes make sense for someone who just installed the addon.",
				"This will reach you even if you have been using the addon a while. Any setting you have actually changed is kept, but anything you never touched picks up the new default - so if you never went near Lane 2 or Lane 3 you will see them switch on, and potions move to Lane 2. Turning a lane back off is one tick under Lanes > that lane > General > Enabled, and potions go back under Filters > Defaults > pick Potions > Default Lane.",
				"This is the last time I change the defaults. I am sorry for any re-setup this costs you. It is only to give new users a sensible starting layout, and it will not happen again.",
			} },
			{ head = "New Features", items = {
				"Masque support. If you use Masque, Cooldown Master now registers three groups you can skin or disable independently in Masque's own options: Lane Icons, Ready Icons and Bar Icons. Nothing changes until you pick a skin for a group. While a group is skinned the skin owns that icon's border and crop, so Cooldown Master's own icon border and zoom step aside for it.",
				"Ready boxes now do text, like lanes and bars. They support an icon label on each ready icon (the ability name by default) and a status line on the box itself, with the same click-to-insert tag picker and full font, size, outline and color control. Both are off by default. Ready > a box > Icons > Icon Label, and Ready > a box > Text > Status Line.",
				"Elixirs are tracked now. Potions and flasks were tracked, elixirs were quietly skipped. They show up alongside them under Filters > Potions.",
			} },
			{ head = "Bug Fixes", items = {
				"Health and resource tags never worked on retail, and no longer pretend to. [player.hp.pct] and [player.power.pct] rendered blank for every retail user since 1.2.0. Retail returns your health and power as protected values addons are not allowed to read, even out of combat, so a percentage cannot be worked out at all. Those tags are now offered on the Classic flavors only, where they work, instead of sitting in the picker doing nothing. [cd.time] has always been Classic-only for the same reason - on retail the icon's own countdown covers it.",
				"A stale status line no longer flashes when a ready box comes back after auto-hiding.",
				"The About tab no longer claims to complement Blizzard's Cooldown Manager on Classic, which does not have one. Same for the addon list description on the three Classic flavors.",
			} },
			{ head = "Improvements", items = {
				"Every row in Filters has tooltips now. Hover a spell or item's name for its real in-game tooltip, and hover Show, Lane, Bar, Ready Box or Flags to find out exactly what each one does - including what Important and Pinned really mean.",
				"/cm tagprobe joins the diagnostic commands, reporting what each text tag resolves to on your client.",
			} },
			{ head = "Known Issues", items = {
				"Offensives can pick up other players' damage-over-time effects in a raid. If you target a boss or a trash pack that other people have already put dots on, those dots can end up in your Filters > Offensives list - Flame Shock or Ignite or Sunfire showing up on a Paladin, for example. It only happens on a target someone else has already dotted, which is why it shows up in raids and never when you are out solo. I have tracked down the cause and a fix is coming very soon in the next update. Until then, /cm offreset clears the whole list, and the per-spell Remove (X) button clears them one at a time. Sorry about this one.",
			} },
			{ head = "Thanks", items = {
				"Rocker57 - for pointing out that the default lanes were wrong, and for all the help along the way making this a better addon. Genuinely appreciated.",
			} },
		},
	},
	{
		version = "1.2.0",
		date = "2026-07-15",
		sections = {
			{ head = "New Features", items = {
				"Icon labels. You can now show text on each cooldown icon in a lane, by default the ability name. Build it from tags like [cd.name] and [cd.type], with a click-to-insert picker so you do not have to remember them, plus full font, size, outline and color. Turn it on under Lanes > a lane > Icons > Icon Label. Off by default.",
				"Status line. A line of live text you can add to any lane or bar frame - the name of the next cooldown coming up, how many are on cooldown, your target's name and more. Same click-to-insert tag picker. Turn it on under a lane's Text tab or a bar's Bar tab. Off by default.",
				"Remove button on Offensives. Each spell in the Offensives category now has a small Remove button. Use it to clear a damage-over-time effect that got picked up from another player on a shared target dummy. If the spell is really yours, it comes back the next time you cast it.",
			} },
			{ head = "Improvements", items = {
				"The Debuffs filter tab is now labeled Buff Bars. It was always a mislabel - that category is Blizzard's bar-style tracked buffs, what the built-in Cooldown Manager shows as bars, not debuffs. Your own damage-over-time effects live in the Offensives category. Your existing settings for the category are kept.",
			} },
		},
	},
	{
		version = "1.1.0",
		date = "2026-07-14",
		sections = {
			{ head = "New Features", items = {
				"Offensives. A new Filters category that tracks your own damage-over-time effects and debuffs on your current target, so you can see when a dot is about to fall off. It is off by default - turn it on under Filters > Offensives. On retail the game hides a target's auras from addons in combat, so Offensives learns each dot from the spell you cast rather than by reading the target. A brand new dot may take a cast or two to start showing, and it follows your current target only.",
				"Pet Spells. A new Filters category that tracks your pet's ability cooldowns, for Hunters, Warlocks, Death Knights and anyone with a pet bar. It is on by default. Your pet's basic attack and its command and stance buttons are left out, so only real cooldowns show.",
				"Scale controls, on the Global tab. Cooldown Frames resizes all of your lanes, bars and ready boxes together while keeping them where they are. Options Window resizes this settings window itself. Both run from half size to double size.",
			} },
			{ head = "Improvements", items = {
				"Each Filters category now has its own Track this category checkbox on its own tab, instead of only being reachable from the Defaults tab.",
				"Disabled lanes now read Lane N (off) in the lane dropdowns, so it is clear why a routed spell is not showing.",
				"The Custom cooldown editor keeps its scroll position while you add or edit entries.",
			} },
			{ head = "Bug Fixes", items = {
				"Custom aura-gained triggers are reliable on retail now. In combat they could fire only every other time, and a buff first gained during a fight could fire late once combat ended. On retail your own buffs are hidden from addons in combat, so an aura-gained custom cannot start mid-combat at all. The editor now says so and points you to the Spell cast trigger, which does work in combat.",
				"Fixed a cooldown that could travel the whole lane with no countdown and no swipe if it was recast the instant it came off cooldown. This was easiest to see with a pet ability the pet recasts on its own, such as Growl.",
				"Fixed a potion or other consumable showing the wrong name when several of them shared a single cooldown.",
			} },
			{ head = "Thanks", items = {
				"Thanks to user_1y22hxslizrfxfxf4w on CurseForge for suggesting the UI scale slider.",
			} },
		},
	},
	{
		version = "1.0.0",
		date = "2026-07-12",
		sections = {
			{ head = "Out of Beta - Please Read", items = {
				"Cooldown Master is officially out of beta. Thank you to everyone who tested, reported bugs, and asked for features along the way. This release earns the 1.0 by rebuilding the default look from scratch, and I owe you an apology up front, because that may change how the addon looks for you.",
				"What happens to your settings: anything you personally changed is kept exactly as it is. Your saved settings are never overwritten. But any setting you never touched follows the default, so it picks up the new value. If you have customized things heavily, you will likely notice nothing. If you have been running the addon as it came, you will see a difference.",
				"The most visible changes, if you never adjusted them: Lane 2 and Lane 3 now start turned off (they used to be on), lanes are thinner (height 10 instead of 17), lane and ready-box icons now have a thin border, backgrounds are a lighter gray and more transparent, borders are thinner and softer, and a Bars 1 frame is now on by default.",
				"Why I did it: the beta defaults grew one piece at a time over about thirty releases, and nobody ever sat down and asked what a brand new user should actually see on their first login. Three lanes stacked up with heavy black borders was a lot to hand someone before they had changed a single setting. The 1.0 defaults are a deliberate pass at a clean, quiet starting point.",
				"How to put it back the way it was: every one of these is a normal option. Lanes tab, pick Lane 2 or Lane 3, and tick Enabled to bring the extra lanes back. Lanes > Appearance sets Height back to 17 and Border Size back to 2. Lanes > Icons unticks Icon Border. Bars tab, pick Bars 1, and untick Enabled to remove the new bar frame. If you would rather start over completely, Profiles > Reset Profile gives you the new defaults from a clean slate.",
			} },
			{ head = "New Features", items = {
				"Bar frames. A whole new way to see your cooldowns, sitting alongside the lanes rather than replacing them: up to 3 frames of depleting status bars, each with an icon, the spell name, and a live countdown, sorted by whichever is coming up next. Style the fill texture and color (or use your class color), choose which side the icon sits on, cap how many bars show at once, and give your Important spells an emphasis border. Route any category or any individual spell to a bar from the Filters tab.",
				"Custom cooldowns. Track anything, including things the game will not tell you about. Give it a name, a duration, and a trigger (either a spell you cast or a buff you gain) and Cooldown Master runs the timer itself. Because entering an aura ID by hand is miserable, there is a Detect button: click it, gain the buff, and it fills in the ID, name, and icon for you. Custom cooldowns flow through the same lanes, bars, and ready boxes as everything else. Find them under Filters > Custom.",
				"Test Mode is now properly configurable. Pick what kind of sample cooldowns to show, how many (1 to 20), the range of durations they span, and whether they loop. Settings apply live as you drag, and the samples obey your real Filters routing, so what you see while setting up is what you get in combat.",
				"Set All. Each Filters category now has Set All buttons next to its Default Lane, Ready Box, and Default Bar, so you can apply a category's routing to every cooldown in it at once instead of one spell at a time.",
				"Three original Cooldown Master textures are now bundled: CDM Gradient, CDM Glass, and CDM Soft Edge. They show up in every texture picker alongside any SharedMedia packs you already have.",
				"Font, size, outline, and color controls for the lane markers (Ready, 25%, 50%, 75%, 100%), the frame name tags, and the countdown number on bars.",
			} },
			{ head = "Bug Fixes", items = {
				"Fixed a passive talent showing up as a tracked cooldown. Some talents (for example the Paladin talent Undisputed Ruling) are listed by the game as their own cooldown entry, flagged as hidden, and carry their parent ability's artwork. Blizzard's own Cooldown Manager skips those entries and Cooldown Master was not, so a passive could appear as a bar or lane icon wearing another spell's icon and showing the wrong name and timer. Those hidden entries are now skipped, which also fixes the wrong spell tooltip on hover and the wrong name in the Filters list.",
				"A spell still on cooldown while you changed spec or talents kept its old name and icon until it finished. Cooldowns now refresh immediately.",
				"Fixed color opacity never taking effect on text. Dragging a font's opacity slider changed the color but the text never faded. Two separate problems were behind it, and both are fixed, which also corrects background, border, and highlight opacity at the extremes.",
				"Fixed lanes and frames showing a lighter or darker border than each other depending on where they sat on screen. Frames are now aligned to the pixel grid, so identically configured frames look identical.",
				"Fixed a ready box briefly drawing as two boxes when two cooldowns became ready at the same time (visible only with Auto-hide on).",
				"Changing a cooldown's lane or bar now moves it immediately, instead of waiting until the next time you use it.",
				"The Unlock Frames and Auto-hide options now apply to bar frames, which previously ignored both.",
			} },
			{ head = "Thanks", items = {
				"Thanks to everyone who ran the beta and sent feedback. Special thanks to cliffclive, whose CooldownTimeline2 is the reason this addon exists.",
			} },
		},
	},
	{
		version = "0.21.0",
		date = "2026-07-11",
		sections = {
			{ head = "New Features", items = {
				"Auto-hide now works while your frames are unlocked. Previously it only took effect once you locked your frames. With Auto-hide on, empty lanes and ready boxes now hide out of combat even while unlocked, and each hidden frame shows a small labeled tag you can grab to drag it into place. Lock your frames and the tags disappear, as before.",
			} },
			{ head = "Bug Fixes", items = {
				"Detect Shared Cooldowns no longer hides a different ability. Two unrelated abilities that happened to share a cooldown length and were used together (for example Arcane Power and Icy Veins from one macro) were merged into a single icon, hiding one of them. Abilities now merge only when they are genuinely the same cooldown, so every ability shows.",
				"A repositioning tag hidden in the middle of a drag (for example when a cooldown popped into the box you were moving) could keep chasing the cursor afterward. The drag now finalizes cleanly.",
				"Ready-box repositioning tags now hide in combat, matching the lane tags.",
			} },
			{ head = "Thanks", items = {
				"Thanks to Agaman for knocking this one out for me.",
			} },
		},
	},
	{
		version = "0.20.0",
		date = "2026-07-09",
		sections = {
			{ head = "New Features", items = {
				"Center stacking: a new Center grow direction makes stacked cooldowns straddle the lane line and grow both ways (Up/Down/Center on horizontal lanes, Left/Right/Center on vertical lanes), so a busy lane stays balanced instead of piling in one direction.",
				"Offset stacking style: a new style that fans every stacked icon evenly across the stack Height, alongside Grouped (rows) and Spread (along the lane).",
			} },
			{ head = "Bug Fixes", items = {
				"The What's New popup, the first-run welcome, and automatic profile switching by specialization now run reliably on a fresh login instead of only after a /reload.",
				"Fixed the color picker's opacity being inverted on modern (12.0) clients, so a color's transparency now matches what you set and Cancel restores the correct alpha.",
				"The Filters options no longer rebuild and leak interface frames on every spec, talent, or spellbook change while the options window is closed. The rebuild now happens only while the panel is open.",
				"Fixed the Filters tab sometimes coming up blank after a profile change or options rebuild.",
				"Merely viewing a spell in Filters no longer saves an empty per-spell override into your settings.",
				"Fixed the secondary tracking bar (GCD and Swing) on vertical lanes, which was sized and oriented for a horizontal lane. It now travels correctly along the full length of vertical lanes.",
				"Fixed a post-combat flicker on ready boxes holding a pinned icon. Pinned icons stay shown while unpinned ones clear, and the box no longer relayouts every frame.",
				"The selected Options tab now keeps its yellow highlight when you hover or click it instead of briefly flashing red.",
				"Classic Era and Burning Crusade (Anniversary) no longer set up specialization-change tracking that does not apply on those flavors.",
			} },
			{ head = "Improvements", items = {
				"Grouped stacking now compresses its rows to keep the whole pile within the configured Height, so stacked icons overlap instead of spilling off the lane. Raise Height to reduce the overlap.",
				"Raised the default lane stacking Height to 150 so stacked icons have more room before they overlap.",
				"Overlapping stacked icons now draw in a stable front-to-back order.",
				"Added hover tooltips explaining the Grouped, Offset, and Spread stacking styles, the Center grow direction, and how raising Height reduces overlap.",
				"On Classic and Mists of Pandaria, buff tracking batches rapid aura changes into a single scan instead of scanning on every change, cutting allocation churn and smoothing combat.",
				"Updated the interface versions for the current Classic clients (Classic Era, Burning Crusade/Anniversary, and Mists of Pandaria) so Cooldown Master loads cleanly and is no longer flagged out of date.",
			} },
		},
	},
	{
		version = "0.19.0",
		date = "2026-07-05",
		sections = {
			{ head = "New Features", items = {
				"What's New popup: after an update, Cooldown Master shows a short summary of what changed. Choose how you are notified under Global > After an update: a Popup window, a quiet clickable Chat link in your chat, or Off. Reopen it any time with /cm whatsnew, or tick 'Don't show these again' to turn it off for good.",
				"Per-lane icon borders: each cooldown icon can now have a solid border in a size and color you pick, on both lanes (Lanes > Appearance) and ready boxes (Ready > Icons). Off by default.",
				"Vertical lanes: a new Vertical toggle (Lanes > General) runs a lane top to bottom instead of left to right, swapping its Width and Height so the bar keeps its shape.",
				"Sound preview: a Play button next to Ready Sound and Highlight Sound (Ready tab) lets you hear the sound without waiting for a cooldown to pop.",
			} },
			{ head = "Bug Fixes", items = {
				"Fixed icon shake with Spread stacking. In Linear mode, an icon catching up to the one ahead of it would bump and shake several times before passing. Stacked icons now slide smoothly at full frame rate.",
			} },
			{ head = "Improvements", items = {
				"The Ignore Threshold now works. Previously a dead slider, it now hides any spell whose full base cooldown is longer than its category's Ignore Threshold. A per-spell override still wins.",
				"Empty ready boxes now honor Auto-hide instead of always hiding when empty. With Auto-hide off (the default), empty ready boxes stay visible.",
				"Stronger highlight for Important spells: a full-icon glow instead of a thin hollow border, so it stands out at a glance.",
				"Added hover tooltips to every option on the Global tab.",
				"The per-spell Filters list now has an aligned Show / Lane / Ready Box / Flags column header.",
				"Simplified the lane icon-text settings to a single Show Timer toggle under a Countdown Timer header.",
			} },
		},
	},
	{
		version = "0.18.1",
		date = "2026-07-04",
		sections = {
			{ head = "Bug Fixes", items = {
				"Fixed a Lua error that could fire repeatedly in dungeons and instances and quietly interrupt cooldown tracking (a combat-protected value was being read at the wrong moment).",
				"Fixed cooldown icons sometimes appearing at the front of the lane already counting down, instead of traveling from the start. This was most noticeable on charge and builder abilities such as Blade of Justice and Templar Strike during fast rotations. The lane now anchors each cooldown to when it actually started.",
				"Fixed a brief one-frame flash an icon could show at the wrong spot when cooldowns started or reordered.",
				"Newly talented abilities are now picked up without a /reload.",
			} },
			{ head = "Improvements", items = {
				"Smoother lane travel: trimmed redundant per-frame work and spread the periodic background scan across frames, removing a faint recurring stutter as icons move.",
				"Steadier countdown text: the number on each icon now holds to the pixel grid, so it stays crisp while the icon glides.",
				"Learned cooldown durations now self-heal: stale or GCD-length values saved by older versions are cleaned up on load, and learned durations reload correctly when you switch profiles.",
			} },
		},
	},
	{
		version = "0.18.0",
		date = "2026-07-04",
		sections = {
			{ head = "New Features", items = {
				"GCD and Swing tracking on the lanes: each lane can show your global cooldown or main-hand swing timer as a recurring indicator, either a fill across the whole lane (Primary Tracking) or a small bar that slides along it (Secondary Tracking), configurable under Lanes > General with size, color, and direction. Classic flavors only. On retail this is handled by Blizzard's Cooldown Manager.",
				"Max Ready Icons: each ready box now caps how many ready icons show at once (Ready > General), so a burst of cooldowns coming off together no longer floods the box. Newest readies take priority.",
				"The /cm shortcut: every slash command now also works as /cm (for example /cm, /cm lock, /cm test) in addition to /cdmaster.",
			} },
			{ head = "Bug Fixes", items = {
				"Fixed the Filters list on Classic showing the same spell multiple times (for example Soul Reaper appearing three times on a Mists Death Knight) and listing off-spec abilities you cannot use (like a Frost ability on a Blood Death Knight). The list now shows only what your current specialization can actually cast.",
			} },
			{ head = "Improvements", items = {
				"Death Gate is now filed under the Utility filter instead of Spells on Classic.",
				"Added hover tooltips to several options: Mode, Primary and Secondary Tracking, ST Height, Stack Style, Highlight Style, and the ready-box Anchor.",
			} },
		},
	},
	{
		version = "0.17.0",
		date = "2026-07-03",
		sections = {
			{ head = "New Features", items = {
				"Mists of Pandaria Classic support: Cooldown Master now runs on the MoP Classic client (5.5.x), using the same spellbook-scan cooldown tracking as the other Classic flavors. The Colors tab covers MoP's full class list, including Death Knight and Monk.",
			} },
			{ head = "Bug Fixes", items = {
				"Fixed the Profiles tab showing blank (with a Lua error) on Mists of Pandaria Classic. The per-specialization auto-switch controls now use that client's specialization API. The same fix also covers spec-based profile auto-switching at login.",
			} },
			{ head = "Improvements", items = {
				"Renamed the lane's 'Background' appearance settings to 'Lane' (Lane, Lane Texture, Lane Color, Use Class Color), since they control the visible lane strip.",
				"Removed the non-functional 'Foreground' lane appearance controls, a leftover from an unused bar-style display model.",
			} },
		},
	},
	{
		version = "0.16.8",
		date = "2026-07-03",
		sections = {
			{ head = "Bug Fixes", items = {
				"Classic potions now show properly. On Classic Era and Burning Crusade Classic, tracked potions previously appeared as unnamed 'Item ######' placeholder rows that never resolved. Potions are now discovered from your bags and display their real name and icon. Retail was unaffected.",
				"Fixed editing a class color on the Colors tab being able to alter the built-in default colors shared by other profiles.",
			} },
			{ head = "New Features", items = {
				"Class-color opacity: the class-color pickers on the Colors tab now include an opacity slider, so a class-tinted lane background can be made semi-transparent.",
			} },
			{ head = "Improvements", items = {
				"Ready frames now have a default sound: when a cooldown becomes ready it plays a short click by default instead of being silent. Change it or turn it off under Ready > Sound for each ready box.",
			} },
		},
	},
	{
		version = "0.16.7",
		date = "2026-07-03",
		sections = {
			{ head = "Bug Fixes", items = {
				"Fixed a spell hidden in Filters still popping into a ready frame (or suppressing a visible spell) when Detect Shared Cooldowns was enabled. Hidden spells are now kept out of the ready-frame logic entirely, matching how the lanes already hide them.",
			} },
		},
	},
	{
		version = "0.16.6",
		date = "2026-07-03",
		sections = {
			{ head = "Improvements", items = {
				"Test Mode is now a live preview: clicking Test plays a looping demo where sample cooldowns (drawn from your own tracked spells and buffs) travel the lane and then pop into the ready frame at the finish, so you can watch the full flow and fine-tune your settings. Samples route through your actual lane, ready-box, and filter settings, on both retail and Classic.",
				"Added a Stop Test button next to Test, and closing the options window now ends the test automatically.",
			} },
		},
	},
	{
		version = "0.16.5",
		date = "2026-07-03",
		sections = {
			{ head = "New Features", items = {
				"WoW Classic support: Cooldown Master now runs on Classic flavors that lack retail's Cooldown Viewer. It scans your spellbook and tracks abilities whose cooldown is longer than the global cooldown, reading live cooldown times directly. Class buffs with no cooldown (Paladin Seals and Blessings, and the like) are tracked by remaining duration under the Buffs category, and the tracked set refreshes as you learn spells or swap talents.",
			} },
			{ head = "Improvements", items = {
				"Lane transparency now fades the bar, not the icons: a lane's Box Alpha dims only the bar background, border, name, and markers, while the cooldown icons keep their own Icon Alpha and stay fully visible.",
				"Refreshed default layout for new installs: thinner, wider lanes with tighter borders, slightly smaller icons, and a repositioned first ready box. Existing profiles are untouched.",
				"Lane and ready-box names now float just above the frame instead of centered inside it, so the label never overlaps the bar or its markers.",
			} },
		},
	},
	{
		version = "0.16.4",
		date = "2026-07-03",
		sections = {
			{ head = "Improvements", items = {
				"Cooldown Master is now available on CurseForge.",
				"Added a Credits section to the About tab acknowledging CooldownTimeline2 (CDTL2) by cliffclive, whose addon inspired this one.",
			} },
		},
	},
	{
		version = "0.16.3",
		date = "2026-07-03",
		sections = {
			{ head = "Maintenance", items = {
				"Internal code comment cleanup and tidying. No functional, gameplay, or settings changes.",
			} },
		},
	},
	{
		version = "0.16.2",
		date = "2026-07-02",
		sections = {
			{ head = "Improvements", items = {
				"Auto-hide Frames now hides only each lane's background, border, name, and markers -- your tracked cooldown icons stay visible out of combat and return with the chrome in combat. Use a lane's Override Autohide to keep its chrome pinned.",
				"Added tooltips to the Auto-hide Frames, Override Autohide, and per-category Enabled / Show by Default options so their effect is clear at a glance.",
			} },
			{ head = "Bug Fixes", items = {
				"Locked lanes no longer capture mouse clicks over their area. Clicks now pass through to the game world beneath them.",
			} },
		},
	},
	{
		version = "0.16.1",
		date = "2026-07-02",
		sections = {
			{ head = "Improvements", items = {
				"New addon icon, used on the minimap button, addon list, and data-broker displays.",
			} },
		},
	},
	{
		version = "0.16.0",
		date = "2026-06-30",
		sections = {
			{ head = "New Features", items = {
				"Split lane mode (Lanes > General > Mode): a timeline mode where you set the time curve yourself with up to three control points -- a cooldown with this many seconds left sits at this percent along the lane -- spreading imminent cooldowns near the ready edge and compressing far ones at the back.",
				"Lane icon highlights (Lanes > Icons > Highlight): spells flagged Important can stand out on the lane with a Border, Glow, Flash, or Border + Flash style in a color you pick. Off by default per lane.",
				"Background and border textures (Lanes > Appearance): both are now selectable from any LibSharedMedia texture you have installed, instead of the single built-in fill.",
				"Editable lane labels (Lanes > Text): each of the five labels now has its own text and position, so you can rename and reposition them (Ready / 25% / 50% / 75% / 100% are just the defaults).",
			} },
			{ head = "Improvements", items = {
				"Smoother lane motion: icons glide at sub-pixel precision every frame instead of stepping a whole pixel at a time, so slow cooldowns travel smoothly. Most noticeable on long cooldowns and in Logarithmic mode.",
				"Ready-pop fade-in: icons popping into a ready frame fade in softly instead of appearing instantly.",
				"Logarithmic mode does a little less work per frame (no behavior change).",
			} },
		},
	},
	{
		version = "0.15.0",
		date = "2026-06-24",
		sections = {
			{ head = "Improvements", items = {
				"Detect Shared Spell Cooldowns now also collapses duplicate ready-frame pops: an ability tracked under two spell IDs that share a cooldown pops a single ready icon instead of one per ID, mirroring the lane dedupe. Off by default, gated on the same Global option.",
				"Minor internal code cleanup (comment tidy-up, no behavior change).",
			} },
		},
	},
	{
		version = "0.14.1",
		date = "2026-06-22",
		sections = {
			{ head = "Bug Fixes", items = {
				"Fixed multi-charge spells (such as Roll) not showing on the lane when fully out of charges (a 0.14.0 regression). They now correctly track the recharge once depleted, without flickering on individual charge uses.",
			} },
		},
	},
	{
		version = "0.14.0",
		date = "2026-06-22",
		sections = {
			{ head = "New Features", items = {
				"Icon Zoom (Global tab): a slider to zoom lane and ready-frame icons in. 1 = the default look. Higher crops the icon border further.",
				"Unusable icon tint (Global tab): tint and/or desaturate icons for spells you currently can't cast, in a color you choose (Tint Unusable Icons, Desaturate Unusable Icons, Unusable Tint Color).",
				"Spread stacking (Lanes > Stacking): a new stacking style that pushes overlapping icons apart along the lane instead of into rows.",
				"Detect Shared Spell Cooldowns (Global tab): collapse spells that share a cooldown into a single lane icon instead of showing duplicates.",
			} },
			{ head = "Bug Fixes", items = {
				"Fixed certain cooldowns (such as Rising Sun Kick and Strike of the Windlord) tracking at the wrong spot on the lane. The addon now uses the exact learned cooldown length, re-anchors the timer to each cast, and re-learns lengths that changed in a patch.",
				"Fixed multi-charge spells (such as Roll) briefly flashing onto the lane and popping a ready frame on each charge use. They now appear only once you're fully out of charges.",
			} },
		},
	},
	{
		version = "0.13.1",
		date = "2026-06-22",
		sections = {
			{ head = "New Features", items = {
				"Countdown font options (Lanes > Icons > Timer Font): set the font face, size, outline, and color of the timer text on each lane's icons. Size 0 = auto (scales with the icon size).",
			} },
			{ head = "Bug Fixes", items = {
				"Fixed certain cooldowns (such as Supernova and Arcane Orb) sliding to the ready end of the lane and staying there while still on cooldown. The addon now learns each cooldown's true length from how long it actually runs, so the icon tracks the right position. The countdown number and swipe were always correct.",
			} },
		},
	},
	{
		version = "0.13.0",
		date = "2026-06-21",
		sections = {
			{ head = "New Features", items = {
				"Logarithmic lane mode (Lanes > General): a new Mode that lays cooldowns out on a logarithmic seconds axis, so the last several seconds spread across most of the lane and long cooldowns compress toward the far end. Shares the lane's Max Time setting.",
				"Grouped icon stacking (Lanes > Stacking): lane icons that would overlap are packed into rows instead of sitting on top of each other, within the Height you set and in your chosen Grow Direction. Raise On Mouseover brings a stacked icon to the front when you hover it.",
			} },
		},
	},
	{
		version = "0.12.0",
		date = "2026-06-21",
		sections = {
			{ head = "New Features", items = {
				"Per-spec profile auto-switch: map each specialization to a profile on the Profiles tab and the addon switches when you change spec (and on login).",
				"Profile import/export: copy the current profile to a string and paste one back, from the Profiles tab.",
				"Potions and flasks in your bags are auto-discovered, and equipped on-use trinkets (slots 13/14) are tracked under a new Trinkets filter category.",
				"Cooldown Tint slider (Lanes > Appearance > Icons) lightens the cooldown darkening so you can see the spell art, or turns it off at 0.",
			} },
			{ head = "Bug Fixes", items = {
				"Locking the frames no longer hides lanes. It only disables dragging now. Lane visibility follows your Always / In Group / In Instance and Auto-hide settings.",
				"Using a single potion no longer pops several ready frames at once: combat potions share one cooldown, so they show and notify as a single icon.",
			} },
		},
	},
	{
		version = "0.11.0",
		date = "2026-06-21",
		sections = {
			{ head = "New Features", items = {
				"Added a Show Minimap Button checkbox to the Global tab to hide or show the minimap icon.",
				"Hovering a lane icon now shows the spell or item tooltip. Turn it on with the Enable tooltips option on the Global tab (off by default). While frames are unlocked the icons stay click-through, so you can still drag lanes freely.",
			} },
		},
	},
	{
		version = "0.10.2",
		date = "2026-06-21",
		sections = {
			{ head = "Bug Fixes", items = {
				"Fixed every tracked spell popping into the ready frames at once after a loading screen or zone change. The cooldown state the game reports during a loading screen is briefly unreliable, so the addon now waits for it to settle instead of treating every cooldown as ready.",
			} },
			{ head = "Improvements", items = {
				"Switching, copying, or resetting profiles no longer leaks frames: lane and ready boxes are reused instead of destroyed and recreated, and the About tab is no longer rebuilt each time.",
				"Lane icons reposition only when they actually move (not on every frame) and keep a stable order, so they no longer reshuffle as cooldowns come and go.",
				"The in-game changelog now shows the release date for each version.",
			} },
		},
	},
	{
		version = "0.10.1",
		date = "2026-06-21",
		sections = {
			{ head = "Bug Fixes", items = {
				"Fixed a repeating Lua error in combat for multi-charge spells (such as Shimmer). The addon no longer reads the protected in-combat charge count. Multi-charge spells are detected from their maximum charges, so the recharge still shows once fully on cooldown.",
				"Creating a profile now warns on an empty, duplicate, or current name, and clears the box with a confirmation on success.",
				"Hardened active-profile switching so the dropdown can't tear itself down mid-click.",
			} },
			{ head = "Maintenance", items = {
				"Removed charge-count text code paths that can't work under Midnight's in-combat value protection.",
			} },
		},
	},
	{
		version = "0.10.0",
		date = "2026-06-21",
		sections = {
			{ head = "New Features", items = {
				"Ready Frames routing: each Filters category has a Ready Box setting, and any spell can override it, so ready popups can be split across the three boxes (or turned off per spell) instead of all landing in one box.",
				"Highlight for Important spells: flag a spell Important to make its ready popup stand out with a Border, Glow, or Flash in a color you choose, with its own hold time and sound (new Highlight section per box).",
				"Pinned spells: flag a spell Pinned to keep its ready icon up until the box is rebuilt.",
				"More ready grow directions: Down, Up, Left, Right, or centered.",
				"Pop-in flash on ready icons, and built-in ready sounds so you can hear an alert without extra sound media.",
				"Post-Combat Hide: an optional per-box timer that clears the box a set time after combat ends.",
			} },
			{ head = "Bug Fixes", items = {
				"The minimap button's hide state and position now follow profile switches.",
				"Cooldowns first seen in combat re-center once their real length is learned instead of keeping the approximate position.",
				"Charge spells (Shimmer, Fire Blast) again show only when fully on cooldown, not while a charge is still available.",
			} },
			{ head = "Improvements", items = {
				"Ready boxes fade out smoothly when they empty.",
			} },
		},
	},
	{
		version = "0.9.0",
		date = "2026-06-21",
		sections = {
			{ head = "New Features", items = {
				"Ready Frames: when a tracked spell or item comes off cooldown its icon pops into a dedicated on-screen box, holds for a set time, then fades. Three movable boxes, configured on the new Ready tab (General / Appearance / Icons).",
				"Lane visibility (Always / In Group / In Instance) now controls when each lane shows, re-evaluated on combat, group, and zone changes.",
				"Auto-hide out of combat, with a per-lane Override Autohide toggle.",
				"Lane Timeline mode: positions icons by real seconds-until-ready on a shared Max Time axis. The default per-spell mode is unchanged.",
			} },
			{ head = "Bug Fixes", items = {
				"Multi-charge spells (Shimmer, Fire Blast) show their recharge swipe and countdown instead of a blank icon, and appear while a charge is regenerating.",
			} },
			{ head = "Maintenance", items = {
				"Removed dead code: the unused Bar Frames file, undefined frame-discovery calls and their slash subcommands, and stale diagnostic counters.",
			} },
		},
	},
	{
		version = "0.8.1",
		date = "2026-06-21",
		sections = {
			{ head = "Other", items = {
				"Some code cleanup.",
			} },
		},
	},
	{
		version = "0.8.0",
		date = "2026-06-18",
		sections = {
			{ head = "Improvements", items = {
				"Retail interface compatibility updated to WoW 12.0.7, so the addon loads without the out-of-date warning on the current Midnight patch.",
			} },
			{ head = "Maintenance", items = {
				"Corrected the Author field on the Classic Era and TBC Classic builds to match the retail build.",
			} },
		},
	},
	{
		version = "0.7.0",
		date = "2026-06-10",
		sections = {
			{ head = "New Features", items = {
				"Baseline cooldown coverage for all classes and specs, seeded from the game's own base-cooldown data, so icons start in the right place on any class.",
			} },
			{ head = "Bug Fixes", items = {
				"Spells listed in more than one Cooldown Viewer category keep their primary category instead of being reassigned to the wrong sub-tab.",
				"Per-category Filters lists now rebuild when the spell registry does, instead of being a one-time snapshot.",
				"Test mode now works from all three entry points (slash, Global tab button, minimap middle-click).",
				"Learned cooldown durations now persist between sessions instead of re-learning every login.",
				"Changing specialization no longer leaves cooldown positions wrong until a reload.",
				"A party member changing spec no longer wipes your own learned durations.",
			} },
			{ head = "Improvements", items = {
				"Engine allocation pass: the cooldown scan is event-driven with a low-frequency safety sweep, cutting steady-state memory churn in combat.",
				"Lane configuration is applied once at build and on change, not every render frame.",
				"Dragging the Width, Height, X, Y, or Anchor sliders no longer leaks a frame per step.",
			} },
		},
	},
	{
		version = "0.6.0",
		date = "2026-05-30",
		sections = {
			{ head = "New Features", items = {
				"Combat-accurate cooldown display: each lane icon renders Blizzard's native swipe and countdown, fed the cooldown object directly, so timers stay exact in combat.",
				"Real-time lifecycle: icons appear and clear exactly when the real cooldown starts and ends, including proc and talent resets.",
				"Continuous M:SS countdown text (4:59, 4:58, ...) for spells and potions.",
			} },
			{ head = "Improvements", items = {
				"Event-driven engine keyed on cooldown-state changes. Removed unused curve-evaluation code from the live path.",
				"Removed developer chat output on login and reload (still available on demand via /cdmaster api).",
			} },
			{ head = "Known Limitations", items = {
				"Icon position is approximate for haste- or talent-scaled cooldowns. The countdown number is always exact.",
				"Charge-based spells may not show their recharge until fully on cooldown.",
			} },
		},
	},
	{
		version = "0.5.0",
		date = "2026-05-23",
		sections = {
			{ head = "New Features", items = {
				"Potions: item cooldowns polled via C_Container.GetItemCooldown, with a new Filters > Potions sub-tab.",
				"Mage fallback durations for all three specs plus shared utility and defensives.",
				"Filters > Items relabeled Utility to reflect its real contents (Blizzard's Utility-tagged spells, not inventory items).",
			} },
			{ head = "Bug Fixes", items = {
				"Fixed a stray token in Core/Init.lua that prevented the addon from loading.",
				"Backdrop changes (border size, color, padding) now apply immediately instead of needing a reload.",
			} },
			{ head = "Improvements", items = {
				"Engine performance: hoisted pcall closures, multi-value pollers, reused scratch tables, and debounced SPELL_UPDATE_COOLDOWN.",
				"Lane renderer performance: prebuilt time-string lookup tables and cached backdrop tables.",
			} },
		},
	},
	{
		version = "0.4.0",
		date = "2026-05-03",
		sections = {
			{ head = "New Features", items = {
				"Filters > Defaults: per-category Enabled, Show by Default, Ignore Threshold, and Default Lane.",
				"Filters > Spells / Items / Buffs / Debuffs: per-spell visibility checkbox and lane override.",
				"Three-layer visibility model: category enabled, then per-spell override, then category default.",
			} },
			{ head = "Bug Fixes", items = {
				"Multi-lane rendering now gates each entry by its resolved lane, so spells only appear in the lane they are routed to.",
			} },
			{ head = "Migration", items = {
				"Legacy perSpellRouting folded into spellOverrides. The obsolete key is removed (idempotent).",
			} },
		},
	},
	{
		version = "0.3.0",
		date = "Undated",
		sections = {
			{ head = "Removed", items = {
				"Bar Frames and Ready Frames features and their tabs (Blizzard's Cooldown Manager already covers those).",
			} },
			{ head = "Migration", items = {
				"One-time SavedVariables cleanup strips the orphaned bar and ready data (idempotent).",
			} },
		},
	},
	{
		version = "0.2.0",
		date = "2026-05-03",
		sections = {
			{ head = "New Features", items = {
				"Curve-evaluation cooldown engine that routes numeric math through Blizzard's privileged DurationObject, avoiding Midnight secret-value taint.",
				"Persistent learning: each spell's duration is remembered across reload and login once it has been observed.",
			} },
		},
	},
	{
		version = "0.1.0",
		date = "Undated",
		sections = {
			{ head = "Implemented", items = {
				"First playable build: Ace3 addon, themed options panel, LibDataBroker launcher and minimap button, and slash commands. Loads on Midnight, Classic Era, and TBC Classic.",
			} },
		},
	},
}
