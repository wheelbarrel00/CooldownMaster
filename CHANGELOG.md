# Cooldown Master Changelog

## 2.2.3 (2026-12-15) — Route by Length sorts buffs too

### Bug Fixes

- **Classic and WoW Forever: Route by Length now sorts your buffs by how long they last.** With the option on, a buff such as Battle Shout skipped it and went to the Buffs category's Default Lane instead of the lane its length called for. Now it goes to the short, medium or long lane, just as a cooldown does. Thanks to CookieCurse on CurseForge for reporting it.

### Improvements

- **The Route by Cooldown Length card is now called Route by Length,** and its labels and tooltips say it sorts buffs as well as cooldowns.

## 2.2.2 (2026-12-14) — Test Mode keeps your cooldowns current

### Bug Fixes

- **Custom cooldowns keep working during Test Mode.** A custom triggered by a spell you cast or a buff you gain now starts on time while a test is running. Before, one triggered by a cast was lost, and one triggered by a buff started late, as a fresh full timer, once the test ended.

- **Retail and WoW Forever: a real cooldown you use during Test Mode now shows where it really is when you stop the test.** On retail it used to start at the far end of its lane, as if you had just cast it, and on WoW Forever it appeared late, or not at all if it was about to come ready.

### Improvements

- **A smaller download.** The packaged addon no longer includes its libraries' documentation, examples and tests, which the game never loads.

## 2.2.1 (2026-12-13) — A switch for right-click to settings

### Improvements

- **Right-click Opens Settings, a new switch in Global > General.** Untick it and a right-click on an unlocked lane, ready box or bar frame, or its name tag, no longer opens the settings window. It is on by default, so nothing changes until you untick it. A right-click in combat now never opens the window, whatever the switch says. Thanks to mmfw13 on CurseForge for asking.

## 2.2.0 (2026-12-07) — Settings search, profile backups and a swing timer on WoW Forever

### New Features

- **Search the settings window.** Type in the search box at the top of the sidebar, and every option whose name matches is listed with the page it is on. Click one to go straight to it, and the option flashes so you can spot it.

- **Restore Backup on the Profiles page undoes your last import, reset, copy or delete.** Each of those now saves the profile it changes first, so a wrong import string or a reset you did not mean is one click from coming back. Restoring brings that profile back as it was, including what Cooldown Master had learned about your cooldowns on it, and switches to it, even if you had deleted it. What a restore replaces is saved the same way, so you can undo a restore too. `/cm reset` saves a backup first as well. There is one backup at a time, shared by every character on your account.

- **Right-click a lane, ready box or bar frame to open its settings.** While Unlock Frames is on, right-click any of them, or its name tag, and the settings window opens on that frame's page with that frame already picked. If you are already on a page for that kind of frame, the window stays on that page and switches to the frame you clicked.

- **WoW Forever: the lanes' Swing timer.** The Secondary Tracking card under Lanes > General now appears on WoW Forever, where Primary and Secondary Tracking can follow your main-hand swing, as they do on Classic. It takes each swing's length straight from the game, so it keeps up with attack speed changes such as Slice and Dice, and it works mid-fight without the combat log. GCD tracking is not offered on WoW Forever, because the game hides your cooldowns from addons in combat there, so a lane set to GCD on another client shows nothing on Forever.

### Improvements

- **An exported profile string now says which game client it came from.** Importing one made on a different client, such as a Classic Era string on retail, prints a note naming that client, because its settings for single spells may not match.

- **More of Cooldown Master's messages are translated.** Locking and unlocking frames, turning Test Mode on and off, and the Test Mode warning about a category hidden in Filters now read in German, French, Russian, Korean and Chinese on those clients.

- **Filters > Buffs explains itself while it is empty on Classic and WoW Forever.** Instead of asking you to log in or reload, it now says a buff is listed once it has been up on you, and stays listed after a `/reload`.

- **`/cm help` lists only the commands that work on your client.** The About page and the Unlock Frames tooltip also mention bar frames now, alongside lanes and ready boxes.

## 2.1.4 (2026-12-07) — Ready sounds, a quieter combat log and the 12.2.0 TOC

### Improvements

- **Ready sounds now play on the game's Master channel.** They follow your Master Volume instead of the Sound Effects slider, so you hear them even with game sound effects turned down or off. To silence them, set Ready Sound and Highlight Sound to None on the Ready page.

- **Several cooldowns coming ready at once no longer stack their sound.** When two or more pop at the same moment with the same sound, it plays once instead of stacking into one loud burst.

- **Classic Era, Burning Crusade Classic and Mists of Pandaria Classic: Offensives listens to the combat log only while it is turned on.** Offensives is off by default, so most players no longer pay for it reading the constant stream of combat log events in a busy group or raid. Turning it on under Filters > Offensives starts it listening at once. A lane's Swing timer still uses the combat log while one is set.

- **Cooldown Master keeps your lanes and bars moving if one of its own steps runs into an error.** Each step now runs on its own, so an error in one no longer stops the others or the drawing, and the error goes once to BugSack, or to the game's error display when Display Lua Errors is on, so it can be reported. An error while updating your saved settings at login or on a profile switch no longer stops the rest of the load either.

- **Retail TOC update for the upcoming 12.2.0 patch.** The retail `.toc` now lists 12.1.7 and the upcoming 12.2.0, so Cooldown Master does not show as out of date when that patch arrives.

## 2.1.3 (2026-11-23) — Slice and Dice mid-fight on WoW Forever

### Improvements

- **WoW Forever: Slice and Dice now shows on your lanes mid-fight.** Forever hides your buffs from addons in combat, so Cooldown Master starts a buff's icon from your cast. Slice and Dice lasts longer for each combo point you spend, so Cooldown Master never knew how long a new one would last, and it showed only in its last seconds after the fight ended. It now reads how many combo points you spend on it, and whenever it is still up on you when a fight ends, it learns its length for that many. From then on, casting it with that many starts its icon at the right length, even mid-fight. At a count it has not learned yet, it still waits for the fight to end, as before. It remembers these lengths on that character through a `/reload` and into your next session.

### Bug Fixes

- **WoW Forever: casting a buff mid-fight no longer clears the icon of a buff whose length varies.** When you cast a buff, Cooldown Master clears the icon of any other buff of the same length that has never been up beside it, which is how one seal replaces another. A buff that has been up on you at more than one length, such as Slice and Dice, could match that by chance and lose its icon while it was still up.

## 2.1.2 (2026-11-15) — Buffs remembered after a reload

### Bug Fixes

- **WoW Forever: a cooldown no longer turns into a buff icon after you log in or reload with its buff up.** If a spell with a cooldown and a buff of its own, such as Evasion or Fear Ward, had that buff up on you at a login or `/reload`, every cast of it in combat for the rest of that session showed its cooldown as a buff, and no ready box popped when the cooldown ended.

### Improvements

- **Filters > Buffs keeps listing your buffs after a `/reload`.** On Classic and WoW Forever the Buffs list showed only the buffs it had seen on you since the last reload, plus any you track through a spell's Buff column, so after a reload most of it was gone until you cast each buff again. It now remembers every buff it has seen on the character, so you can hide a buff or change where it goes while it is down. Each buff joins the list the first time it is up after this update (on WoW Forever, the first time it is up out of combat). After a reload, a buff you know at several ranks comes back as one row, the rank last up on you. Set All on the Buffs page clears that setting on every buff the list remembers, including ranks it does not show.

- **WoW Forever: a buff you cast in the first fight after a `/reload` shows at once.** Forever hides your buffs from addons in combat, so Cooldown Master learns each buff's length out of combat and starts its icon from your cast mid-fight. It forgot all of that on every reload or login, so a seal cast in the first fight after one showed only once the fight ended. It now remembers it per character, along with which buffs have been up together, so casting one seal over another also clears the old seal's icon in that fight, once the new seal has been up on you beside another buff. Each buff is remembered once it has been up on you out of combat after this update. After a `/reload` mid-fight, a buff you track through a spell's Buff column still waits for that fight to end.

## 2.1.1 (2026-11-14) — Ready box Box Alpha fix

### Improvements

- **A ready box's Box Alpha no longer fades its icons.** It now fades only the box's background, border, name tag and status line, the way Lane Alpha already works on the lanes, and the icons follow their own Transparency setting under Icons. If you had lowered Box Alpha, your icons look exactly as they did, because the update moves that dimming into the icons' Transparency once. Only the Transparency number changes. Thanks to "Nothing" on Discord for the report.

## 2.1.0 (2026-11-10) — A settings window that moves out of the way, and the wand fixes I promised

### New Features

- **The settings window can now hang partly off your screen, and it opens where you left it.** Drag it by its title bar past the left, right or bottom edge of your screen, so it stops covering the lane, bar or ready box you are setting up. Part of its title bar always stays on screen, so you can always drag it back. It keeps its place after a `/reload` and on every character on your account, and switching or importing a profile never moves it. Thanks to aisenfaire on CurseForge for asking.

### Bug Fixes

- **A cooldown that comes ready while you shoot a wand on WoW Forever no longer pops a few seconds late.** This is the first of the two known issues listed in 2.0.6. The game sends nothing when a cooldown runs out, so Cooldown Master caught that moment with a check once a second, and while you kept shooting, that check only now and then landed in the short ready moment between two shots. Now a cooldown that has reached its expected end is checked about every tenth of a second, and its ready icon pops the moment the game reports it ready. The game still holds that report back until the current shot's second-long reading ends, so a cooldown that runs out mid-shot can still pop up to about a second late. A cooldown your talents shorten can still pop late until Cooldown Master has seen it running out of combat once, which teaches it the exact length, and so can one that was already running when you logged in or reloaded.

- **Late ready icons no longer teach Cooldown Master a cooldown longer than the game's own on WoW Forever.** This is the second one. Cooldown Master learns how long a cooldown lasts by timing it, so a late ready icon made a spell's cooldown look longer than it is, and its lane icon then ran long. On Forever a cooldown never lasts longer than the game's own length for that spell, because talents there only shorten cooldowns, so a longer timing is now cut back to that length. A too-long length learned before this update is read the same way, so there is nothing to reset. If you route cooldowns by length or set an Ignore Threshold right at a spell's length, a spell whose learned length ran long now goes by the game's own length for it.

## 2.0.6 (2026-11-09) — WoW Forever wand fix

### Bug Fixes

- **Shooting a wand on WoW Forever no longer pops a ready icon for every spell that was already ready.** 2.0.5 fixed this for seal casts, but not for wands. While you kept shooting, spells such as Fade, Psychic Scream, Power Word: Shield and your racials still flashed onto your bars and lanes together, again and again, and each one popped a ready icon. After every wand shot the game reports each ready spell as cooling down for about a second. Cooldown Master waits for a spell you did not just cast to stay on cooldown for longer than a global cooldown, but it rarely looked during the short ready moment between two shots, so a steady stream of shots looked like one long cooldown on every ready spell. It now looks about every tenth of a second, and that ready moment, or a global cooldown, starts the wait over. That covers weaving an instant spell such as Shadow Word: Pain between shots too. A spell you cast still shows the moment you cast it.

- **Turning Test Mode on and off while you shoot a wand on WoW Forever no longer pops every ready spell.** Cooldown Master does not read your cooldowns during a test, so a ready spell that looked like it was cooling down when the test started was still waiting when the test ended, and the read at the end took it for a real cooldown. Cooldown Master now keeps watching for that ready moment during a test.

### Known Issues

- **A cooldown that comes ready while you shoot a wand on WoW Forever can pop up to a few seconds late.** If a spell's cooldown, such as Mind Blast's, runs out while you keep shooting, its ready icon can appear a few seconds after the spell is really ready, because that second-long reading after every shot hides the moment the cooldown ends. Earlier versions do the same. I know the cause, and the fix is coming in the next update.

- **Those late ready icons can teach Cooldown Master too long a cooldown on WoW Forever.** Cooldown Master learns how long a cooldown lasts by watching it, so a late ready icon makes a spell's cooldown look longer than it is, and its lane icon can then run a little long. This is fixed in the next update too.

### Thanks

- **TheBigBadGRIM** on CurseForge — for reporting that wand shots still popped every ready spell on WoW Forever in 2.0.5.
- **coderhyme** on CurseForge — for confirming it on 2.0.5, and for a detailed write-up that pinned down the late ready icons.

## 2.0.5 (2026-11-07) — WoW Forever cooldown flash fix

### Bug Fixes

- **A seal cast or a wand shot no longer flashes every ready spell onto your bars on WoW Forever.** Now and then a seal cast, and almost every wand shot, put every cooldown that was already ready onto your bars and lanes for a moment. When the flash lasted long enough, as it usually did with a wand, each of those spells also popped a ready icon. The game does not always mark the global cooldown as the global cooldown, so for a moment every ready spell looked like it had just started a cooldown. Cooldown Master now waits until a spell you did not just cast has stayed on cooldown for longer than a global cooldown before it shows it. A spell you cast still shows the moment you cast it. A cooldown that starts without you casting that spell, such as one started by a shared cooldown, appears about two seconds later than before.

### Improvements

- **Updated the retail interface versions to 12.1.5 and 12.1.7.** The retail `.toc` no longer lists the retired 12.1.0.

### Thanks

- **mmfw13** on CurseForge — for reporting the wand shots on WoW Forever.

## 2.0.4 (2026-10-28) — Test Mode fixes

### Bug Fixes

- **Test Mode no longer shows your real buffs on Classic Era, Burning Crusade Classic, Mists of Pandaria Classic and WoW Forever.** Whenever your buffs changed during a test, for example when you recast a seal, your real buff icons came back among the sample ones, and a buff that wore off during the test popped a real ready icon. A test now shows only its samples, and your buffs come back the moment it ends.

- **Test Mode no longer shows debuffs you put on your target.** With Offensives turned on, a debuff you cast on your target during a test on Classic Era, Burning Crusade Classic or Mists of Pandaria Classic appeared among the sample icons and stayed there after it wore off, until the test ended. On retail, a test started mid-fight could pick one up when combat ended. A debuff still on your target when the test ends shows again right away.

### Improvements

- **Marked compatible with retail patch 12.1.7.** The retail `.toc` now lists the 12.1.7 interface version, so Cooldown Master does not show as out of date on that patch.

## 2.0.3 (2026-10-27) — Ranked spell and retail combat fixes

### Bug Fixes

- **A spell with ranks no longer shows its cooldown twice on Classic Era and Burning Crusade Classic.** After you cast rank 2 or higher of a spell that puts a buff on you and has a cooldown, such as Divine Protection, Divine Shield, Blessing of Protection or Sprint, a second copy of its cooldown appeared once the buff wore off: a second bar, a second lane icon and a second ready icon. Cooldown Master lists a spell under its first rank, so it took the higher rank's buff for a separate spell and then read the shared cooldown for it too. The buff still shows while it is up, and the cooldown now shows once.

- **A higher rank's buff no longer pops a ready icon while its spell is still on cooldown.** Casting Divine Protection rank 2, for example, popped a "Divine Protection" ready icon the moment its buff wore off, with nearly 5 minutes of cooldown left. A buff that outlasts its cooldown, such as Ice Barrier, still pops when it ends, since the spell really is ready by then.

- **Ticking the Buff column on a spell with ranks now works at every rank, the same as at rank 1.** It only ever matched rank 1's buff, so from rank 2 up the buff ignored the lane, ready box and bar you chose for it, and Filters > Buffs listed the spell twice.

- **Aura gained custom cooldowns no longer raise a Lua error in every fight on retail.** Since patch 12.1 the game raises an error when an addon reads your buffs during combat, where it used to hand back hidden values. With an Aura gained custom cooldown set up, that error came up again and again through every fight. Cooldown Master now reads your buffs only once combat ends, as it already did on WoW Forever. An Aura gained custom still cannot fire mid-fight on retail, because the game keeps your buffs hidden until combat ends. `/cm buffs` in combat now says the read was blocked instead of raising an error.

- **Pressing Detect on a custom cooldown during a fight on retail no longer raises a Lua error or fills in a buff you already had.** Detect now does nothing until combat ends, as on WoW Forever, so press it after the fight.

## 2.0.2 (2026-10-20) — Masque and WoW Forever fixes

### Bug Fixes

- **Turning off a Cooldown Master group in Masque no longer leaves its icons as black squares.** Masque moves an icon behind its border while it skins it, and nothing moved it back when you switched the group off, so Cooldown Master's own black icon border covered the art until a `/reload`. Lane icons, ready boxes and bars now come straight back the moment you turn a group off, including icons that were not on screen at the time, and bar icons no longer keep a leftover Masque ring.

- **Buffing a groupmate mid-fight on WoW Forever no longer shows up as your own buff.** Forever blocks addons from reading your buffs in combat, so Cooldown Master follows what you cast, and until now it could not tell who a buff landed on. A blessing you put on a groupmate appeared on your own lane and could clear the icon of your own blessing until combat ended. Cooldown Master now reads who each buff was cast on. Seals and anything you cast on yourself restart at once, as before. When the buff you put on someone else shares its name with one you are wearing, or is a party-wide buff such as Arcane Brilliance or Prayer of Fortitude that may have reached you too, your own icon keeps its old timer and leaves quietly instead of popping a ready box, and comes back with its real timer if the buff is still up when combat ends.

- **`/cm help` no longer lists the offensives commands on WoW Forever,** where offensive tracking does not run.

### Thanks

- **yisisixu** on GitHub — for the Filters page suggestions that shaped 2.0.0's search box, per-category defaults and Defaults overview, which went uncredited in 2.0.0's notes.

## 2.0.1 (2026-10-13) — Holy Strike fix for WoW Forever

### Bug Fixes

- **A spell you use again the moment it comes off cooldown no longer gets stuck at the ready end of its lane on WoW Forever.** Holy Strike showed it most, but any spell with ranks could do it, Hammer of Justice included. Forever reports the rank you cast, while Cooldown Master had the spell listed under a different rank, so it never saw the recast. The icon sat at the ready end through the whole next cooldown, its ready box came a full cooldown late, and it stayed stuck for as long as you kept using the spell the moment it came back. It now restarts the instant you cast. This is Forever only. Classic Era, Burning Crusade Classic, Mists of Pandaria Classic and retail are untouched. Thanks to **wimpby** on Discord for the report.

## 2.0.0 (2026-10-12) — A new settings window

### New Features

- **A brand new settings window.** Cooldown Master's options now open in the same window as Everything Quests, EQ Objective Tracker and Everything Delves. A sidebar on the left holds Global, Lanes, Ready, Bars, Filters, Colors, Profiles and About, and each page is laid out in cards. Lanes, Ready and Bars open into their sections, and a switch across the top of each page picks which lane, box or bar frame you are editing. Click an open group again to fold it away. The window opens on the last page you used, per character. Every setting carries over exactly as you left it, and nothing resets.

- **Unlock Frames and Test sit at the bottom of every page that changes what you see,** so you can drag a lane or run a test without leaving the page you are tuning. Test turns into Stop Test while one is running, and closing the window ends it, as before.

- **Click any slider's number to type an exact value.**

- **Find a cooldown in seconds.** Each category's list in Filters has a search box that narrows it as you type, and the column headings carry the explanations instead of every row. The Defaults page now shows at a glance where each category sends its cooldowns, and clicking one opens it.

- **What's New now appears only for releases that bring new features.** A release with only fixes stays quiet, and the next feature release lists it too, so nothing is missed. If you have been away for several versions, it lists everything since you last looked, and a first install no longer opens it at all. The chat link option and Don't show these again work as before.

### Improvements

- **Settings that do nothing in your current setup are hidden, and settings a switch turns off are dimmed.** Grow Direction and Height disappear for a Spread lane, for example, In Group and In Instance dim while Always is ticked, and Raise On Mouseover dims unless tooltips are on and frames are locked.

- **A lane's labels are one table** in its Text section, a row per label, with each label's position in percent or seconds to match how it is anchored.

- **Bars has its own Text section** for the name and time text, which makes its other sections much shorter.

- **Highlight Style offers None, Border and Flash.** Glow and Border + Flash always drew exactly what Flash draws, so they are gone from the list. If you had one picked, it keeps drawing as it always has and shows as Flash.

- **Four tooltips that described their setting wrongly are corrected:** a lane's Mode, Hand Off Below, Flags and Route by Cooldown Length. Many settings that had no tooltip now have one, and the bars' time font settings no longer claim to work on retail only. They work on every client.

- **Medium Up To can no longer be set below Short Up To.** Cooldown Master already treated it that way, so the slider now matches what it does.

- **Copying a profile now asks first.** It used to overwrite your current profile the moment you clicked. Everything in the window that erases or overwrites settings now asks in red: Copy, Delete, Reset, Import, Set All and deleting a custom cooldown.

- **Profiles is one list.** Your active profile is highlighted, and every other one has Switch, Copy and Delete beside it. New Profile, Duplicate Current, Export and Import are on the same page.

- **The Colors page lists your own class first.**

- **Test Mode no longer offers Buff Bars on Classic Era, Burning Crusade Classic, Mists of Pandaria Classic or WoW Forever,** where that category does not exist.

- **Links open in a copy box you cannot accidentally edit,** for Discord, CurseForge, GitHub and exported profiles.

- **The Options Window scale now stops at the largest size that fits your screen.**

- **The About page lists EQ Objective Tracker** with the other addons.

- **Escape closes the window out of combat.** In combat, use its close button.

- **All seven languages are complete for this release.**

### Bug Fixes

- **Detect no longer raises a Lua error on WoW Forever in combat.** Forever blocks reading your buffs mid-fight, so in combat Detect now does nothing. Press it out of combat, then gain the buff.

- **Detect no longer fills in a custom cooldown you have moved on from.** If you changed that cooldown to Spell cast, deleted it or switched profiles while Detect was waiting, the buff used to land on it anyway.

- **/cm lock, /cm unlock and the minimap button now update an open settings window,** so the Unlock Frames tick always matches.

## 1.18.1 (2026-10-03) — WoW Forever fixes after its October update

### Bug Fixes

- **Cooldown Master recognizes WoW Forever again after the October 1 game update.** That update
  changed how Forever identifies itself to addons, and Cooldown Master began treating it as a
  Classic client in two places. The lanes' GCD and Swing tracking options reappeared on Forever,
  where picking either could raise a Lua error in every fight or a warning that Cooldown Master
  had been blocked from an action. The color picker's opacity slider also ran backwards, so
  dragging it toward solid made a color more see-through. Both are fixed. If you changed a
  color's opacity on Forever since October 1, set it again.

- **A buff whose length varies no longer pops a false ready box on WoW Forever.** Some buffs last
  a different time each cast, such as Slice and Dice, which runs longer the more combo points you
  spend. Cooldown Master cannot know the new length of one you recast mid-fight, so it left the
  icon on its old timer, and when that ran out it popped a ready box even though the buff was
  still up. Now the icon leaves quietly instead, and if the buff is still up when combat ends,
  it comes back with its real timer.

  Both fixes are Forever only. Classic Era, Burning Crusade Classic, Mists of Pandaria Classic
  and retail are untouched.

## 1.18.0 (2026-09-20) — Buffs that keep up in a fight on WoW Forever

### New Features

- **Recasting a buff on WoW Forever now restarts its icon right away.** Forever blocks addons
  from reading your buffs mid-fight, so a buff you refreshed during a fight used to sit there
  stale until the fight was over. Cooldown Master now watches what you cast instead. Recast a
  buff it has already seen on you and the icon restarts at once, so a seal you refresh mid-fight
  shows immediately. A buff it has never read on you out of combat still waits for combat to
  end, so spend a moment out of combat with your buffs up and it will have them all.

- **Swapping one buff for another now clears the icon of the one it replaced.** Cast a different
  seal and the old seal's icon used to keep counting down to nothing for the rest of the fight.
  Cooldown Master works out which of your buffs can never be up at the same time and drops the
  replaced one the moment you cast over it.

- **A buff that runs out mid-fight now pops its ready box then and there,** instead of at the end
  of combat. An icon it started from a cast alone never pops one, because casting a buff does not
  prove it landed on you.

  All of this is Forever only. Classic Era, Burning Crusade Classic, Mists of Pandaria Classic
  and retail are untouched. One limit to know about in a group: the game does not tell addons who
  a buff was cast on, so buffing a groupmate mid-fight can show that buff on your own lane, and
  can clear the icon of your own buff of the same kind, such as your own blessing. Both put
  themselves right when combat ends. Forever support is still a work in progress, so please keep
  the reports coming on CurseForge or Discord.

### Improvements

- **Potions and trinkets are confirmed working on WoW Forever,** in combat and out. They shipped
  there untested in 1.17.0 and behave exactly as they do everywhere else.

- **The Buff Bars filter tab is hidden on WoW Forever.** It lists a Blizzard category that only
  exists on retail, so it could never fill there, and its note sent you to an Offensives tab that
  Forever does not have.

- **The offensives commands now say so on WoW Forever.** Offensive tracking does not run there,
  but typing one of its commands still ran it. They now tell you it is not available instead.

## 1.17.0 (2026-09-17) — A first look at WoW Forever

### New Features

- **Cooldown Master now runs on WoW Forever — a work in progress, so expect bugs.** Forever plays
  by the original game's rules, but it runs on the modern client, and that client hides cooldown
  numbers from addons in combat and blocks reading your buffs mid-fight. So on Forever, Cooldown
  Master finds your spells the Classic way and reads their cooldowns the way it does on retail.
  Spell cooldowns travel your lanes and fill your bars and ready boxes, in and out of combat.
  Some things are limited there for now:
  - **Buffs pause in combat.** A buff already on a lane keeps counting down, but one you cast
    mid-fight appears when combat ends, and one that runs out mid-fight pops its ready box when
    combat ends.
  - **Offensives and the lanes' GCD and swing tracking are switched off.** They rely on the combat
    log, or on cooldown numbers Forever hides from addons in combat.
  - **The health and power text tags are hidden,** because Forever hides those values from addons
    too.
  - **Potions and trinkets have not been tested there yet.**

  If something looks wrong on Forever, please report it on CurseForge or Discord.

### Bug Fixes

- **No more Lua errors or "blocked" warning on Forever.** Anyone who tried 1.16.0 there got a Lua
  error in every fight, and a warning at login that Cooldown Master had been blocked from an
  action. Both are gone.

## 1.16.0 (2026-09-13) — Lanes that wait, and ready boxes with a look of their own

### New Features

- **A lane can now stay up while a cooldown is still running on it.** With **Auto-hide Frames**
  on, a lane's background, border, name and markers vanish the moment you leave combat, but your
  cooldown icons keep traveling — so an icon still counting down is left floating with no bar
  underneath it. Tick **Keep Shown While Running** under **Lanes > a lane > General > Auto-hide**
  and that lane holds its chrome until the last cooldown on it finishes, then hides as usual.
  Off by default, and set per lane, so you can give it to one lane and leave the others alone.
  **Override Autohide** still wins where you have ticked it, and the option stands aside while
  **Unlock Frames** is on so a lane never changes shape under your cursor mid-drag.

- **Ready boxes can use your own background and border textures.** Lanes and bars have had
  texture dropdowns since they shipped, while ready boxes quietly carried two texture settings of
  their own that nothing ever read, so a box was always drawn flat. Both work now, under
  **Ready > a box > Appearance**, and every LibSharedMedia texture you have installed is offered.
  The defaults are unchanged, so a box you have not touched looks exactly as it did.

### Bug Fixes

- **Switching profiles now moves cooldowns that are already running.** Which lane and which bar a
  cooldown belongs to is worked out once, when it starts. A profile switch rebuilt everything
  around that without revisiting it, so anything already counting down stayed where the old
  profile had put it until it finished — a three minute cooldown sat in the wrong lane for three
  minutes, or disappeared entirely if the new profile sent it to a lane that is switched off.
  Show and hide updated instantly at the same moment, which is what made it read as a profile
  that had only half loaded. Importing a profile and switching spec with automatic profiles were
  both affected too.

- **Border Texture set to None now draws no border.** None is offered in every border texture
  list, but it resolves to nothing at all, which reads exactly like a texture that failed to
  load, so Cooldown Master fell back to its plain solid border and the setting looked dead.
  Unticking **Show Border** was the only way to actually remove one. None now means none, on
  lanes and on ready boxes alike.

### Improvements

- **Cooldown Master no longer asks the game to load Titan Panel or Bazooka.** Both were listed as
  optional dependencies from an early version, which asks the game to load them at startup
  whether or not you use them. Neither needs it — they find Cooldown Master's minimap and broker
  data on their own — and a line of exactly this kind caused a real problem with another display
  addon back in 1.14.0. Masque is still listed, because it genuinely does have to load first.

- All seven languages are complete for this release, this feature included.

## 1.15.1 (2026-09-09) — Ready for 12.1.5

### Improvements

- **Marked compatible with retail patch 12.1.5.** The retail `.toc` now lists the 12.1.5
  interface version, so Cooldown Master no longer shows as out of date on that patch.

## 1.15.0 (2026-09-05) — Bars for the long haul, lanes for the last stretch

### New Features

- **A bar frame can hand a cooldown over to a lane.** A new **Hand Off Below (sec)** setting under
  **Bars > a bar frame > General** makes that frame let go once a cooldown has this many seconds left,
  so a lane carries it the rest of the way. The bar takes the long haul, the lane the final
  approach. Set it to a lane's **Max Time**, with that lane's **Hide Long Timers** ticked, and a ten
  minute cooldown sits on the bar until it reaches two minutes, leaves the bar, and starts traveling
  the lane. It applies to everything routed to that frame, not only to long cooldowns. 0, the default,
  keeps every cooldown on the bar right through to ready. Requested by **dannyboy1262** on CurseForge.

- **Bars can now show your very longest cooldowns.** Ticking **Show Extremely Long Cooldowns**, on the
  same page, lets that one frame reach past the **Ignore Threshold** that keeps half-hour abilities off
  your lanes, up to 60 minutes. Everything shorter is covered too, so a 45 minute cooldown shows, not
  only the very longest ones. It applies to the frame you tick it on, so your lanes and ready boxes
  carry on as they were, and a cooldown you hid by hand on its Filters row stays hidden. A cooldown
  only a bar can see also finishes quietly rather than popping a ready box an hour after you cast it.
  Off by default. Also suggested by **dannyboy1262**.

  The two go together. Tick them on the frame your cooldowns actually go to, which is **Default Bar**
  under Filters, and remember an hour-long bar keeps its place in the list for the whole hour, so
  raise **Max Bars** or give it a frame of its own.

### Improvements

- **`/cm cdv` and `/cm itemcd` no longer contradict the screen.** Both report whether a cooldown is
  visible, and with a bar frame showing extremely long cooldowns that answer differs per surface. They
  now name the bar frame that is allowed to draw it instead of flatly reporting it hidden.

- All seven languages are complete for this release, this feature included.

## 1.14.1 (2026-08-30) — Longer lanes, and honest timers on the Classic dot path

### Improvements

- **Lanes can now be up to 1300 wide.** The Width slider stopped at 600, which was simply the number
  I picked when I first built the lane and never went back to. It reaches 1300 now. Height moves with
  it, because a vertical lane travels along its height rather than its width. Requested by
  **cloudcaller** on CurseForge.

- **A Linear lane no longer offers a label anchor it cannot honor.** Linear gives every icon its own
  clock, so there is no single number of seconds a label could name, and the two Time choices under
  **Lanes > a lane > Text > Anchor By** quietly drew a percent instead. The dropdown said one thing
  and the lane did another. Those choices are now withheld on a Linear lane and **Position
  (seconds)** is dimmed, so the panel shows what the lane actually does. A Time anchor you already
  saved is kept, and comes back the moment you move that lane to Timeline, Logarithmic or Split.

### Bug Fixes

- **Refreshed debuffs no longer read 30 percent long on Era and TBC.** When a debuff you applied was
  refreshed, Cooldown Master rolled the unspent remainder into the new timer, capped at 30 percent of
  the base length. That is how the modern game works, but it arrived in Mists of Pandaria. On Era and
  TBC a refresh throws the remainder away and starts clean. So a 10 second Judgement of the Crusader
  showed 13 and jumped back up every time a melee swing refreshed it.

- **Debuffs you put on yourself no longer show up under Offensives.** Offensives tracks the harmful
  effects you apply to somebody else, and the check that you were the source had no matching check on
  who received it. Anything you were both the source and the target of was picked up too, so
  Forbearance from your own Divine Shield or Lay on Hands sat in the list alongside the Fall down and
  Dropped Weapon effects from falling. The list rebuilds itself every session, so those clear on
  their own after the next login.

- **An offensive dot no longer strands an icon on the lane after a target swap.** Cooldown Master
  keeps a backstop for a dot that vanished without the combat log saying so, dispelled while you were
  out of range or dropped when a mob reset. That backstop only arms for a dot it has watched on the
  target, and swapping targets rebuilt the tracking from scratch and lost that state, so it never
  armed again. The icon then rode out its full length and popped a ready box for a dot that had been
  gone for a while.

- **A learned debuff length can no longer run away.** For a dot Cooldown Master cannot read a timer
  off directly, it learns the length by timing one from application to removal. If the refresh in the
  middle never reaches you, that measurement covers the whole time you kept the dot up, so a 12
  second dot maintained for three minutes could teach itself three minutes and hold onto it. A single
  measurement can now at most double what it already knows.

## 1.14.0 (2026-08-25) — Two-speed lanes, and the Classic panel fix I promised

### New Features

- **Route cooldowns to lanes by how long they are.** A new **Route by Cooldown Length** section at
  the top of **Filters > Defaults**. Tick **Sort cooldowns into lanes by length**, then set a **Short
  Up To** and a **Medium Up To** threshold and pick the lane each band goes to.

  The reason to want this is a fast lane and a slow lane. Send everything under a minute to Lane 1
  with a short Max Time so it reads like a rotation helper, and everything longer to Lane 2 with a
  long Max Time so your big cooldowns get their own space, instead of every cooldown you own sharing
  one timeline regardless of length.

  It routes on the cooldown's real length, so it covers your spells, your potions and trinkets, your
  pet's abilities, and your own custom cooldowns alike. A lane you picked for an individual spell
  still wins over it, and anything whose length has not been learned yet falls back to the category
  defaults underneath. Test mode previews it too, so you can see your bands before a real fight. Off
  by default.

- **Icons can pulse as they travel.** **Lanes > a lane > Icons > Pulse** makes an icon breathe in and
  out, so a lane you care about is easier to catch out of the corner of your eye. **Pulse Within
  (sec)** holds the pulsing back until a cooldown is that close to ready, or set it to 0 to pulse the
  whole way along the lane, and **Pulse Strength** is how many pixels the icon grows at the peak. A
  Masque skin draws its own icon, so the pulse stands down while one is active.

- **Textures and borders now preview in their dropdowns.** A media list used to give you a name and
  nothing else, which is no help at all when the names are things like "Glass" and "Gradient".
  Statusbar textures now draw a filled swatch of the actual texture beside each name, and border
  textures draw a small box with that border around it. Fonts have previewed themselves for a while.
  This brings the rest of the media pickers up to match.

### Bug Fixes

- **Cooldown Master no longer resets Arcana's bar layout.** Our TOC listed ChocolateBar as an
  optional dependency, dating from when ChocolateBar was the broker display addon. Arcana, which
  replaced it, now ships a load-on-demand stub folder under that same old name to migrate old
  profiles, and naming a load-on-demand addon as an optional dependency force-loads it. So every
  login, Cooldown Master was quietly triggering Arcana's migration path: Arcana re-ran its
  ChocolateBar import, replaced its own live database with the result, and re-initialized, which
  reset bar tile positions and display settings and threw an error about its options panel being
  registered twice. The entry is gone. It bought nothing, because broker displays pick up new data
  objects through a callback regardless of load order. Reported by **RoadBlock**.

- **A font left behind by an addon you removed no longer errors.** Font dropdowns draw each entry in
  the font it names, and that list comes from LibSharedMedia, which hands back a registered path
  without checking the file is still on disk. Opening a font dropdown called on every registered path
  including dead ones, which threw "Invalid font asset" and, on the Ready and Bars pages, could leave
  the form half-built. Font paths are now checked before use and fall back to the default face.
  Reported by **RoadBlock**.

- **The Classic options panel no longer runs out of time.** This is the cost I said I was going after
  in 1.13.0. Every dropdown built one button and one backdrop for every option in its list the moment
  the panel was created, and with a media pack installed, LibSharedMedia reports around 500 statusbar
  textures. A single lane's Appearance section was therefore building thousands of frames before it
  drew anything, which is what pushed it past the game's script watchdog and left sections with
  controls missing. Dropdowns now build nothing until you first open one, and then only the rows you
  can actually see, repainting them as you scroll. The 1.13.0 fix stopped the panel breaking when this
  happened. This stops it happening. Retail was never affected, but it is quicker there too.

- **The label position sliders no longer offer time a lane cannot reach.** Position (seconds) ran to
  360 regardless of the lane's own Max Time, so on a three-minute lane typing 360 snapped back to 180
  and looked like the sliders were fighting each other. It now stops at the lane's Max Time, and
  rebuilds when you change it. Reported by **RoadBlock**.

- **Potions sharing a cooldown no longer go blank.** Item IDs and spell IDs share one numeric range,
  so an item could land on a key a spell already held. The item then claimed the shared cooldown start
  on behalf of every potion grouped with it, but could not draw anything itself, so all of them went
  empty for that cooldown.

- **A cooldown that lost a shared-cooldown grouping no longer pops a false ready.** Only one icon
  shows for a group, and the ones that lose were being left behind rather than cleared, so the next
  sweep read them as having just come up and fired a ready box for a cooldown that had not finished.

- **A disabled lane reads "(off)" everywhere you can route to it.** Turning a lane off updated the
  label in some routing dropdowns but not others, so a lane could look available on one screen and
  disabled on another.

### Improvements

- **All seven languages are complete again.** The 1.13.0 features arrived faster than the translations
  did and left English showing through in places. French, German, Russian, Korean, Simplified Chinese,
  and Traditional Chinese are all back to full coverage, this release included.
- GCD and swing tracking is read once per frame rather than up to six times, once for each lane and
  bar asking separately.
- Ready box icons restyle a few times a second instead of on every frame. Nothing about them changes
  fast enough to need 60 readings a second.
- Cooldown Master now declares itself under the Combat category on the retail addon list.

## 1.13.0 (2026-08-23) — Labels that write themselves, and tooltips that let go of the mouse

### New Features

- **Lane labels can be moved off the bar.** A new **Label Placement** setting — Above lane, On lane, Below lane — plus X and Y offsets. On a short lane with large icons the labels used to sit underneath the icons where you could not read them. Now you can drop them clear. On a vertical lane, Above and Below become right and left. Requested by **RoadBlock**.

- **Lane labels can now write their own text.** Until now a label was a piece of text you typed, pinned to a fixed spot on the bar. It had no idea what the lane measured — so if you typed `30s` and later changed the lane's Mode or Max Time, the label stayed put and quietly became wrong.

  Each label now has an **Anchor By** setting with four choices:

  - **Percent of lane** — what you have today. You type the text, you pick the spot.
  - **Percent of lane (auto label)** — you still pick the spot, and Cooldown Master writes the text. Park a label at the halfway mark of a two-minute Timeline lane and it reads `1m`. Switch that lane to Logarithmic and the same label re-reads itself as `10s`. Push Max Time to six minutes and it becomes `3m`. It never moves, and it is never out of date.
  - **Time (seconds)** — the other way round. You pin the label to a number of seconds and it finds its own spot. A label pinned to 30s sits at the quarter mark of a two-minute lane and slides to roughly three-quarters on Logarithmic, because that is where thirty seconds genuinely falls on a log curve.
  - **Time (auto label)** — the same, with the text written for you.

  The two Position sliders are two views of one place, so moving either moves the other to match.

  On a **Linear** lane an auto label reads a percent rather than a time. Linear gives every icon its own clock — halfway along the bar means halfway through *that spell's* cooldown, which is thirty seconds for one spell and ninety for another. No single number of seconds is true there, but the percent is true for all of them, so that is what the label names.

- **Lanes can now cover six minutes.** Max Time used to stop at three. It reaches 360 seconds now, and Split mode's point timers go with it, so a long lane can still be shaped across its whole length.

### Bug Fixes

- **Tooltips on lane icons no longer block mouse-turning.** With Enable Tooltips on and frames locked, hovering an icon swallowed the right mouse button, so you could not turn your character while the cursor sat over one. Icons now take mouse movement without taking clicks. Reported by **RoadBlock**.
- **The Lanes options panel no longer garbles itself.** Opening a lane's General or Appearance section can exceed the game's script watchdog on Classic clients and get cut short. A section's frame is created visible, so an interrupted build was left on screen but never registered — nothing could hide it again, and it stacked on top of every section opened afterwards until a reload. Interrupted builds are now contained and reported instead. Present since well before this release.
- **Split points set past Max Time no longer strand the end of your lane.** Such a point can never be reached, and it stopped the curve short of the bar's own end, leaving that tail as dead space no icon could occupy. Those points are now dropped from the curve. **If you have a lane configured this way, your icons will spread across the full bar after updating.**
- **A split curve that folds back on itself is no longer honored.** Setting a later point's position below an earlier one's made the curve double back, leaving no single answer for what a spot on the bar was worth. Points that fail to move forward on both axes are now ignored.
- **Labels can no longer claim more time than the lane shows.** A label anchored past Max Time parked itself at the end of the bar while still reading its original number.

### A note for Classic players

The cost behind that panel bug is still there. A lane's General and Appearance sections are heavy enough to reach the script watchdog on Classic clients, so they can come up with some controls missing. The panel no longer breaks when it happens, and the cost itself is the next thing I am fixing. Retail is not affected.

### Improvements

- Labels pin to the end of a lane only when the text would genuinely run off it, so two labels near the same end no longer land on the same pixel. At default sizes the first and last labels now line up with their icons rather than sitting a few pixels from the bar's edge, which is most visible on a vertical lane.
- The Position sliders mirror each other and re-check themselves whenever you open the Text page, so neither can show a number that is no longer true.

## 1.12.0 (2026-08-21) — German makes six, and the potion that wore the wrong name

### New Features

- **German (deDE).** Cooldown Master now ships in German, complete — every options label, tooltip, message and popup. It joins French, Russian, Korean, Simplified Chinese and Traditional Chinese, so six languages are covered end to end. Contributed through the shared translation store by **Stonetwist**.
- **The translators are credited on the About tab.** The people whose work Cooldown Master inherited through the shared store now appear by name under Translations, with a note about which part of the text is actually theirs.

### Bug Fixes

- **A potion could spend its whole cooldown wearing another potion's name.** Every potion shares one cooldown, so Cooldown Master works out which one to show from the potion you actually drank. That knowledge did not survive a `/reload` or a login — so if a potion cooldown was still running, it fell back to picking whichever potion had the lowest item ID and kept that name for the rest of the run. It now remembers which potion started the cooldown and picks it back up.
- **Unequipping an on-use trinket no longer announces it as ready.** Taking the trinket off mid-cooldown popped a ready box for it, minutes early.
- **`/cm tracking` no longer fills your chat with Lua errors on retail.** It samples the global cooldown and swing timer, which are Classic-only features, and it asked you to be in combat to do it — where retail will not hand those numbers to addons at all. It now says so and stops.
- **Closed a rare Lua error that could break cooldown tracking for the rest of a session.** A cast whose spell ID retail declines to reveal was being used as a lookup key, which could poison the table Cooldown Master tracks your spells in.
- **Corrected the Simplified Chinese credit** in the v1.10.0 entry below.

## 1.11.0 (2026-08-18) — Five languages, all the way through

### New Features

- **Cooldown Master is now fully translated in all five languages.** French, Russian and Korean went from covering only the phrases shared with my other addons to covering the whole addon, and Traditional Chinese went from a third of it to all of it. Every options label, tooltip, message and popup now reads in your client's language. Written in-house with each translator's permission and in their own style, then reviewed end to end.
- **The tag help now translates.** The panel you get when you hover a Text or Label Text box — the one listing `[cd.name]`, `[cd.next]` and the rest — was English for everyone. It was the largest block of untranslated text left in the addon.

### A note on the translations

I am not able to test these in a non-English client — I do not have the other languages installed. Everything passes the automated checks (format specifiers, color codes, key coverage, cross-references), but those cannot catch a label that runs off its button or a tooltip that sends you to a setting you cannot find.

**So if you see anything off, please tell me and I will fix it.** The Discord button on the addon's About tab, the comments on the CurseForge page, or a [GitHub issue](https://github.com/wheelbarrel00/CooldownMaster/issues) all reach me. Corrections from native speakers are very welcome — a screenshot and the language is plenty to go on.

### Bug Fixes

- **Fixed the Default Lane dropdown in Filters falling back to English.** It was built with translated lane names and then quietly overwritten with hardcoded English ones every time the list refreshed, so on any translated client it reverted the moment you toggled a lane.
- The **Edit** button on each custom cooldown, and the message shown when a profile export fails, were hardcoded English. Both translate now.
- The icon nudge slider on the Lanes and Ready tabs shared a name with the **Offset** stacking style, so one word had to serve as both an adjective and a noun. It has its own name now and reads correctly in every language.
- Corrected three Simplified Chinese tooltips that pointed you at controls using words those controls do not use, so following the instructions led nowhere.

### Improvements

- Swept every language for tooltips naming a setting differently from that setting's own label, for two different settings ending up with the same name on one panel, and for text overflowing its button.
- Simplified Chinese had its machine-assisted first pass reviewed against the English throughout. Wording, terminology and punctuation are consistent with the human-translated phrases now, rather than sitting beside them in a different register.

## 1.10.0 (2026-08-15) — Cooldown Master speaks five languages

### New Features

- **Cooldown Master is now translated.** Every piece of text the addon draws — options, tooltips, ready boxes, the What's New popup — reads in your client's language where a translation exists, and falls back to English where it does not. French, Russian and Korean cover the phrases Cooldown Master shares with my other addons, and will fill in over time.
- **Simplified Chinese covers the whole addon**, but honestly: only the phrases shared with my other addons are human-translated, from 失眠啤酒's work there. The rest is a machine-assisted first pass that no native speaker has reviewed yet. It should be understandable throughout and wrong in places. Corrections are very welcome — see the repo, or the Discord.
- Translations are bundled in the addon itself, so there is nothing to install and nothing to download. Your client language decides, and switching languages switches the addon with it.

### Bug Fixes

- **Fixed custom cooldowns never picking up their real name on a non-English client.** A new custom cooldown starts life called "New Custom", and entering a Trigger ID is supposed to replace that with the ability's actual name. The placeholder was being translated while the check that looked for it was not, so on a translated client the two never matched and the custom kept the placeholder name forever — on its icon tooltip, its bar, and in the custom list.
- **Fixed translated frame names being written into your saved settings.** The default names for lanes, ready boxes and bar frames were being saved in whatever language you first logged in with. Switching your client to another language afterwards would have left them stuck in the old one permanently, because they were no longer defaults but saved values. Frame names are stored in plain English again and are yours to rename as always.
- The Filters column headers (Show, Lane, Bar, Ready Box, Flags) were left in English while the Remove and Buff headers beside them were translated, so a single header row read as two languages at once.
- Several strings that had been missed now translate too, including the lane tooltip for a custom cooldown, the profile import failure message, the on/off button on each custom, and the copy-a-link hint.

### Improvements

- Authored Lua is pinned to LF line endings, so regenerating a translation no longer reports every line in the file as changed and buries the real edit.

## 1.9.3 (2026-08-14) — A retail error on every expiry, and a Classic length that stopped learning

### Bug Fixes

- **Retail: fixed an error that fired every time one of your tracked effects on a target ran out.** A tidy-up step added in 1.9.2 for the Classic flavors reached for your target's unique ID, which Midnight keeps secret on a hostile target, and looking it up at all was enough to trigger the error. That step never did anything useful on retail, and the case it was guarding against is now handled where it belongs — when a dot is restored after you switch targets. Your ready boxes and lanes kept working throughout. The cost was an error in your log on each expiry, and a dropped frame of movement with it. Retail only, and only with Offensives switched on.
- **Classic: an effect that leaves nothing to read on your target now keeps improving its own timing.** Something like a Paladin's Consecration puts nothing on your target that Cooldown Master can inspect, so it works out how long the effect lasts by watching when the combat log says it ended, and revises upward as it sees longer runs. The same 1.9.2 tidy-up step was discarding the record it needed to do that, so the estimate was pinned to whatever the first run happened to give — and if that run was cut short, the ready box fired early on every cast afterwards. Estimates now keep correcting themselves as you play.

## 1.9.2 (2026-08-13) — Offensives explains itself, and a Classic dot stops vanishing

### Bug Fixes

- **Classic: an effect that puts no debuff on your target no longer flashes onto a lane and disappears.** A Paladin's Consecration is the clearest case — the combat log reports it, but it never shows up in your target's debuff list, so the once-a-second check that looks for it there found nothing and removed the icon about a second after it appeared. That check now only removes an effect it has actually been able to see. Anything else is ended by the combat log or by its own length running out.
- **The Offensives tab no longer claims it is looking when it isn't.** Offensives is the one category that ships switched off, so if you went hunting for your effects on a target and found nothing tracked, this is why. The tab said "No harmful effects discovered yet", which reads as Cooldown Master searching for them and failing — it was never searching at all. It now says the category is off and points at the tick box that turns it on. Thanks to yisisixu for the report, and for narrowing it down on a second character.
- **Turning a category on or off updates the panel immediately.** The tick box and the matching Enabled setting on the Defaults tab used to drift apart until you reloaded, so one could show a category as tracked while the other had it switched off, and your first click on the stale one appeared to do nothing.
- **Classic: the Buff Bars tab stops giving advice that cannot work.** It told you to log in or reload to fill the list. That category is Blizzard's own bar-style tracked buffs, which only exist on retail, so no amount of reloading would ever fill it. It now explains that and points you at Offensives, which is where your effects on a target live.
- **Retail: the Offensives tab no longer walks you through a setup that your client will refuse.** It laid out a four-step `/cm offlearn` procedure for teaching Cooldown Master your effects. On 12.1 the game withholds the information that procedure reads, so it could only ever end in `/cm offlearn` reporting it could not read anything. The tab now says plainly that an effect it has not already learned cannot be picked up on such a client, that anything already learned keeps working, and it still describes the guided procedure for clients where the game does allow it. Measured on a live 12.1 client rather than assumed.
- **A long line of explanatory text no longer runs off the edge of the options panel.**

### Improvements

- **Offensives is described as what it actually tracks.** The panel and the README both called it "your damage-over-time effects", but it tracks every harmful effect you put on your target — a stun like Hammer of Justice counts, and always did. The wording now matches the behavior.

## 1.9.1 (2026-08-11) — A retail combat error, and diagnostics that survive it

### Bug Fixes

- **Retail: fixed an error that fired every time your target's auras changed in combat.** Midnight hands addons the target's aura update in a form they aren't allowed to read while you're in combat, and Cooldown Master tested one of those values directly, which the game now treats as an error. Every value in that update is checked before it is used. When the whole update is unreadable, Cooldown Master falls back to the once-a-second sweep it already runs, so your dots keep appearing and keep clearing on their own.
  - **Heads up:** while the game withholds that data in combat, a dot Cooldown Master has never seen before can't be learned mid-fight. Cast the ability once out of combat — a training dummy is ideal — and it's learned from then on. Dots you've already learned are unaffected.
- **`/cm offlearn` tells you when your client won't let it read the dots.** It used to answer "could not read that dot yet, still armed" after every attempt, which gave you no way to tell a mistimed cast from a client that can never answer. It now says so plainly and stops. It also no longer disarms on a later ability because an earlier one happened to hit an unreadable value.

### Improvements

- **Diagnostics survive what they were built to diagnose.** `/cm auraprobe` could itself be taken down by an unreadable aura update. It now names which part of the update was unreadable instead. `/cm off` traces say when an aura stream arrived unreadable rather than falling silent.

## 1.9.0 (2026-08-08) — Offensives learn the right dots, and Classic Era finds your potions

### Bug Fixes

- **Retail: other players' damage-over-time effects no longer end up in your Offensives list.** Cooldown Master learns which of your abilities applies which dot by watching what lands right after you cast. In a group, a teammate's dot landing at that moment could be attributed to one of your abilities instead — and once learned it stayed learned, so their dot appeared on your lanes as if it were yours. The game reports a debuff as coming from you even when it doesn't, and that was what the check relied on. It now confirms the source directly and refuses anything it cannot positively tie to you.
  - **Heads up:** because every existing mapping was learned through the faulty check, the learned dot list is cleared once on your first login after updating. Filters > Offensives will be empty until your own dots relearn, which happens as you cast them. Anything you had set up for those dots is kept — a dot you routed to Lane 3, sent to a particular bar or ready box, or unticked Show on, comes straight back to that setting the moment it is relearned. Cooldown Master tells you in chat when the reset happens. Retail only, and only if you turned Offensives on.
- **Classic Era: your potions are tracked at all now.** Era doesn't tell addons whether a consumable is a potion, an elixir or a piece of food — everything comes back as simply "consumable" — so the filter that picks out potions matched nothing and Filters > Potions was permanently empty. Every consumable is now listed on Era.
  - **Heads up:** food and drink are listed there too, because Era gives nothing to tell them apart. They have no cooldown, so they never draw an icon or a ready box. Untick **Show** on their rows if you'd rather not see them in the list.
- **TBC: Fishliver Oil is tracked.** It carries a real two minute cooldown, but Blizzard files it outside the potion and elixir categories, so it was never picked up.
- **Items looted or used during Test Mode are picked up when you leave it.** Anything you looted or drank while Test Mode was running was ignored until an unrelated bag change happened to trigger a rescan. Drinking a potion during Test Mode could also hand its cooldown to the wrong potion's icon for the rest of that cooldown.

### New Features

- **Font dropdowns show each font in its own typeface.** Every font list in the options now draws each name in the font it names, and the closed dropdown previews your current choice, so you can see what you are picking before you apply it.

### Improvements

- **The download is about 728 KB smaller.** Four bundled libraries — AceGUI, AceConfig, AceDBOptions and the shared-media widgets — were being loaded on every login without anything using them. The options panel is hand-built and never needed them.
- **Dropdown lists size themselves to their longest entry.** Options like "Lane 3 (off)" no longer run past the edge of the list they sit in.
- **Better diagnostics.** `/cm off arm` now takes a length, so `/cm off arm 45` traces long enough to cover combat ending, which is when dot learning actually happens, and it reports exactly why a dot was learned or refused. `/cm bagscan` and `/cm itemcd` now describe the rule your flavor uses.

## 1.8.0 (2026-08-03) — Ready boxes land on time, plus a batch of fixes

### Bug Fixes

- **Retail: ready boxes no longer pop before the cooldown is actually up.** When a cooldown's last second ran out underneath the global cooldown, the game reported it identically to a spell that was already ready, and Cooldown Master read that as the cooldown ending. The ready box fired early and the lane icon vanished before finishing its travel. Measured at 0.7 to 0.9 seconds early on a 9.3 second cooldown. Any cooldown whose real length has been learned now holds until it genuinely finishes.
- **Lane time markers line up with the icons again.** The 25% and 75% labels sat about 9 pixels off the icons they were labeling, in opposite directions. Markers measured across the whole lane, while an icon travels across the lane minus its own width. All five markers ship switched on, so every lane showed this out of the box. They now stay aligned at any icon size.
- **Frame Scale no longer knocks your frames out of place.** Rescaling rewrites every lane, box and bar offset so they hold their position on screen, and at smaller scales those numbers could run past what the X and Y Offset sliders were able to represent. The next nudge of one of those sliders then clamped your frame somewhere else entirely. Those sliders now widen as the scale shrinks, so the value always fits.
- **Turning off a Masque group gives Cooldown Master its icon zoom and border back.** Unticking Enabled on one of its groups in Masque left the icons stripped of the skin *and* of Cooldown Master's own zoom and border, with no way to recover them. Masque re-skins a disabled group with its default skin rather than releasing it, which was being read as still skinned.
- **Your pet dying no longer pops a ready box for each of its abilities.** A dead pet stops reporting its cooldowns all at once, which read as every pet ability coming off cooldown together. They now leave quietly while the pet is down.
- **Classic: dying no longer pops a ready box for every buff you were tracking.** Death strips your buffs in a single pass, and each one fired its own box and sound, filling the display and pushing out anything real. They now clear silently.
- **Hovering a stacked lane icon no longer drops it underneath its neighbors.** Moving the mouse away returned the icon to the bottom of the stack instead of its own layer, where it stayed until its position in the stack happened to change. Needs Stacking and Raise On Mouseover, both off by default.
- **A frame that hides mid-drag no longer chases your cursor.** If a lane, ready box or bar frame hid while you were dragging it, it kept believing the drag was still going and snapped to wherever your cursor had reached by the time it reappeared.
- **A dragged lane's border is crisp again.** Dropping a lane left it sitting between physical pixels, which smears a one-pixel border across two rows until some unrelated setting changed. Lanes, ready boxes and bar frames all re-align the moment you let go now.

### Improvements

- **Sharper diagnostics for cooldown timing.** `/cm anchor arm` now takes a length and a spell name, so `/cm anchor arm 30 blade of justice` traces one spell for 30 seconds instead of your entire tracked set, short enough to read and to paste into a bug report. `/cm masque` reports a group you have disabled in Masque and no longer claims a failed group registered fine, and `/cm petprobe` reports whether your pet is alive.

## 1.7.0 (2026-07-31) — Conjured items, and a tidier potion list

### New Features

- **Conjured mana gems and healthstones are now tracked.** A Mage's Mana Agate through Mana Emerald, and a Warlock's healthstones including the Improved and Master ranks, now appear under Filters > Potions without you adding them by hand. CDM only recognized what Blizzard files as a potion, elixir or flask, and conjured items sit outside all three — so they were invisible to it. They also tend to carry their cooldown on the spell they cast rather than on the item itself, which CDM now reads as well. Thanks to Dr. Hangover for the report.
  - **Heads up:** if you play a Warlock, your healthstone will start appearing where it didn't before. Untick **Show** on its row under Filters > Potions if you'd rather it stayed hidden.

### Bug Fixes

- **Retail: the Potions list no longer shows potions you aren't carrying.** CDM was seeding a small built-in set of retail potion IDs on top of scanning your bags. One of them no longer exists in the game and appeared as a nameless "Item 258318" row that could never do anything. Two others were alternate versions sharing a name with potions you'd actually have, so Light's Potential and Flask of the Magisters each showed up twice. Your bags are the only source now, on every flavor.
- **Hiding one potion no longer hides another.** All combat potions share a single cooldown, and unticking Show on one could leave a potion you hadn't hidden with no icon, no bar and no ready box at all. Hidden items now step aside instead of claiming the shared cooldown, which is how spells have always behaved.
- **Using the last of a potion no longer loses its icon.** Drinking your final one removes the item from your bags, and the timer used to vanish with it about half a second later — or hand the countdown to a different potion, so a mana potion you drank would finish its run wearing another potion's name. It now runs to the end as itself and pops a ready box when the cooldown is up.

### Improvements

- **Two new diagnostics for "why isn't this item showing".** `/cm bagscan` lists every consumable in your bags with what CDM decided about it and why, and `/cm itemcd <itemID>` reads a single item's cooldown even after you've used your last one.

## 1.6.0 (2026-07-28) — Ignore Threshold works on Classic, plus a long list of fixes

### New Features

- **Ignore Threshold now works on the Classic flavors** — and on every flavor for potions and trinkets. The slider under Filters has always promised to stop tracking anything whose full cooldown runs longer than the number you set, but on Era, TBC and MoP it never had a length to compare against, so it quietly did nothing at all. It now learns each ability's real cooldown the first time you use it and remembers that between sessions.
  - **Heads up:** with the default threshold of 1800 seconds, abilities longer than 30 minutes will now start dropping off your lanes where they used to show. Shaman Reincarnation is the usual example. Tick **Show** on the spell's row under Filters to keep any of them.

### Bug Fixes

- **Ready icons no longer double or triple up for abilities with charges.** On retail, spending one charge of something like Blade of Justice looks briefly identical to the ability going on cooldown, and under a fast rotation that could pop a ready box for a cooldown that hadn't finished — sometimes two or three times over. The false pops are gone, and a ready box now shows one icon per cooldown regardless.
- **The profile import window opens again on retail.** Midnight renamed part of Blizzard's popup dialog, which made the Import window throw an error the instant it appeared, so importing a profile was impossible. Exporting was never affected.
- **The color picker's opacity slider runs the right way round on retail.** It was treating the value as transparency where Midnight reports opacity, so the slider opened at the inverse of your real setting and dragging it to full made things disappear. Cancel now restores the transparency you started with, too.
- **Bar frames no longer vanish part-way through a cooldown.** If the estimated length came in short, a bar could disappear while the lane still showed the same spell running. It now holds until the cooldown genuinely ends, matching the lanes.
- **Locked ready boxes and bar frames stop swallowing mouse clicks.** Both kept taking the mouse after you locked your frames, so clicking where an invisible box sat did nothing in the world behind it. The lanes already handled this correctly.
- **Importing a profile no longer risks breaking your settings.** An import built from an older version could permanently drop any setting that string didn't carry, which left blanks behind and could error. An import now starts from a clean set of defaults and layers the imported values over it, so anything the string omits simply keeps its default.
- **Right-clicking the minimap icon now unlocks bar frames too**, and **Test Mode brings your ready boxes up straight away** instead of leaving them hidden until a sample expired.
- **The Unlock Frames checkbox no longer ignores your first click** after you'd locked or unlocked from the minimap button or `/cm lock`. The Options panel was showing a stale tick.
- **The Options panel no longer leaks frames while it's closed.** Looting, changing spec or switching profiles rebuilt hidden option lists every time, and those frames stack up for the rest of your session. Rebuilds now wait until the panel is actually open.

### Improvements

- **Profile exports no longer carry per-character learning.** Exported strings were including the cooldown lengths and dot attribution your character had picked up, which is personal runtime data rather than a setting. Exports are smaller now, and importing someone's profile leaves your own learning untouched.
- **The frame Status Line explains what it can't do.** Per-cooldown tags like `[cd.name]` have no single cooldown to name on a frame-wide line, so they render blank there. The box now says so — put those on an Icon Label instead.

## 1.5.1 (2026-07-22) — Classic Era 1.15.9 compatibility

### Compatibility

- **Updated for Classic Era 1.15.9.**

## 1.5.0 (2026-07-22) — Track a cooldown's buff, and a Masque visibility fix

### New Features

- **Track a spell's buff alongside its cooldown.** On the Classic flavors, a spell that has a cooldown *and* gives you a buff — Icy Veins, Arcane Power, and the like — can now show a second icon that counts down the buff itself, separate from the cooldown timer. Tick **Buff** on the spell's row under Filters > Spells, then set where it goes (its own lane, a bar) under Filters > Buffs. Off by default, so nothing new appears until you ask for it. (Retail surfaces tracked buffs through Blizzard's own list already, so this is Classic-only.)

### Bug Fixes

- **Cooldown Master shows up in Masque even with an empty timeline.** It was only registering its skinnable groups once an icon had been drawn, so opening Masque before any cooldown appeared left "CooldownMaster" missing from the Skin Settings list. Its three groups — Lane Icons, Ready Icons, Bar Icons — are now registered up front.

### Compatibility

- **Updated for Burning Crusade Classic 2.5.6.**

### Thanks

- **Dr. Hangover** — for the idea of tracking a cooldown's buff as its own icon.

## 1.4.1 (2026-07-20) — Custom Detect fills in the buff's duration

### Bug Fixes

- **The Detect button on a custom cooldown now fills in the buff's real duration** instead of always defaulting to 30 seconds. It already had the value from the buff you gained — it just wasn't using it. On Classic the duration reads straight off the buff, and on retail it fills in whenever the game will let an addon read it.

### Thanks

- **Dr. Hangover** — for spotting that the custom Detect button was ignoring the buff's duration.

## 1.4.0 (2026-07-19) — Offensives leak fixed, guided dot learning, and a custom-cooldown list

### Bug Fixes

- **Offensives no longer pick up other players' damage-over-time effects.** This is the raid leak from 1.3.0's Known Issues — target a mob other people have already dotted and their Flame Shock or Ignite could land in your Filters > Offensives list. A dot now only enters your list once one of *your own* casts has claimed it, so someone else's dots stay out even on a shared target. Anything already collected clears itself on your next login, or `/cm offreset` wipes it now.
- **Offensive dots track more cleanly under a busy rotation.** The way a dot is matched to the ability that applied it was reworked, so dots learned mid-fight no longer intermittently vanish, freeze at the start of the lane, or double up — which mostly showed on abilities that apply more than one debuff at once.

### New Features

- **`/cm offlearn` — a guided way to teach your dots.** Because the game hides a debuff's identity in combat, Offensives are learned out of combat. Type `/cm offlearn`, cast one dot ability, then stop and let combat end — it reads what that ability applied, learns it, and tells you what it learned. Repeat for each ability, then `/cm offlearn stop`. Especially handy for an ability that applies more than one debuff at once. Retail only — on the Classic flavors dots are still detected automatically.

### Improvements

- **Custom cooldowns are a clean list now.** After a few of them the old layout stacked into a long scroll. They now show as a compact list — icon, name, an on/off toggle, Edit and a delete button on each row — and only the one you're editing opens its full editor below. Adding one opens its editor straight away. Filters > Custom.
- **The Offensives tab explains how to learn your dots**, with the `/cm offlearn` steps right there on the panel.

## 1.3.0 (2026-07-17) — Masque, ready box text, and a new default layout

### Changed Defaults

- **A fresh install now starts with all three lanes on, and potions in their own lane.** Lane 1 carries your spells, utility, buffs and trinkets. Lane 2 carries potions, flasks and elixirs, so your consumables stop competing with your rotation. Lane 3 is switched on but deliberately has nothing routed to it — it is a spare, so you can send something to it or just turn it off, whichever suits you. This mirrors the layout a lot of people already expect from a timeline tracker, and it is meant to make the first five minutes make sense for someone who just installed the addon.
- **This will reach you even if you have been using the addon a while.** Any setting you have actually changed is kept — but anything you never touched picks up the new default, so if you never went near Lane 2 or Lane 3 you will see them switch on, and potions move to Lane 2. Turning a lane back off is one tick under Lanes > (that lane) > General > Enabled, and potions go back under Filters > Defaults > pick Potions > Default Lane.
- **This is the last time I change the defaults.** I am sorry for any re-setup this costs you. It is only to give new users a sensible starting layout, and it will not happen again.

### New Features

- **Masque support.** If you use Masque, Cooldown Master now registers three groups you can skin or disable independently in Masque's own options: **Lane Icons**, **Ready Icons**, and **Bar Icons**. Nothing changes until you pick a skin for a group. While a group is skinned, the skin owns that icon's border and crop, so Cooldown Master's own icon border and zoom step aside for it. Masque was listed as an optional dependency long before it actually did anything — that is now real.
- **Ready boxes now do text, like lanes and bars.** Ready boxes were the last display without it. They now support both an **icon label** on each ready icon (the ability name by default) and a **status line** on the box itself, with the same click-to-insert tag picker and full font, size, outline and color control. Both are off by default. Find them under Ready > (a box) > Icons > Icon Label, and Ready > (a box) > Text > Status Line.
- **Elixirs are tracked now.** Potions and flasks were tracked, elixirs were quietly skipped. They now show up alongside them under Filters > Potions.

### Bug Fixes

- **Health and resource tags never worked on retail, and no longer pretend to.** `[player.hp.pct]` and `[player.power.pct]` rendered blank for every retail user since 1.2.0. Retail returns your health and power as protected values that addons are not allowed to read — even out of combat — so a percentage cannot be worked out at all. Those tags are now offered on the Classic flavors only, where they work, instead of sitting in the picker doing nothing. `[cd.time]` has always been Classic-only for the same reason. On retail the icon's own countdown covers it.
- **A stale status line no longer flashes when a ready box comes back.** A box that had auto-hidden could show the text it froze at for a fraction of a second when it reappeared.
- **The About tab no longer claims to complement Blizzard's Cooldown Manager on Classic**, which does not have one. Same for the addon list description on the three Classic flavors.

### Improvements

- **Every row in Filters has tooltips now.** Hover a spell or item's name to see its real in-game tooltip, and hover Show, Lane, Bar, Ready Box or Flags to find out exactly what each one does — including what Important and Pinned really mean.
- **`/cm tagprobe`** joins the diagnostic commands, reporting what each text tag resolves to on your client.

### Known Issues

- **Offensives can pick up other players' damage-over-time effects in a raid.** If you target a boss or a trash pack that other people have already put dots on, those dots can end up in your Filters > Offensives list — Flame Shock or Ignite or Sunfire showing up on a Paladin, for example. It only happens on a target someone else has already dotted, which is why it shows up in raids and never when you are out solo. I have tracked down the cause and a fix is coming very soon in the next update. Until then, `/cm offreset` clears the whole list, and the per-spell **Remove (X)** button clears them one at a time. Sorry about this one.

### Thanks

- **Rocker57** — for pointing out that the default lanes were wrong, and for all the help along the way making this a better addon. Genuinely appreciated.

## 1.2.0 (2026-07-15) — Icon labels, status lines, and filter cleanups

### New Features

- **Icon labels.** You can now show text on each cooldown icon in a lane — by default the ability name. Build it from tags like `[cd.name]` and `[cd.type]`, with a click-to-insert picker so you don't have to remember them, plus full font, size, outline, and color control. Turn it on under Lanes > (a lane) > Icons > Icon Label. Off by default.
- **Status line.** A line of live text you can add to any lane or bar frame — the name of the next cooldown coming up, how many are on cooldown, your target's name, and more. Same click-to-insert tag picker. Turn it on under a lane's Text tab or a bar's Bar tab. Off by default.
- **Remove button on Offensives.** Each spell in the Offensives category now has a small **Remove (X)** button. Use it to clear a damage-over-time effect that got picked up from another player on a shared target dummy. If the spell is really yours, it comes back the next time you cast it.

### Improvements

- **The "Debuffs" filter tab is now labeled "Buff Bars."** It was always a mislabel — that category is Blizzard's bar-style tracked buffs (what the built-in Cooldown Manager shows as bars), not debuffs. Your own damage-over-time effects live in the **Offensives** category. Your existing settings for the category are kept.

## 1.1.0 (2026-07-14) — Offensives, Pet Spells, and scale controls

### New Features

- **Offensives** — a new Filters category that tracks your own damage-over-time effects and debuffs on your current target, so you can see when a dot is about to fall off. Off by default. Turn it on under Filters > Offensives. On retail the game hides a target's auras from addons in combat, so Offensives learns each dot from the spell you cast rather than by reading the target. A brand-new dot may take a cast or two to start showing, and it follows your current target only.
- **Pet Spells** — a new Filters category that tracks your pet's ability cooldowns, for Hunters, Warlocks, Death Knights, and anyone with a pet bar. On by default. Your pet's basic attack and its command and stance buttons are left out, so only real cooldowns show.
- **Scale controls**, on the Global tab. **Cooldown Frames** resizes all of your lanes, bars, and ready boxes together while keeping them where they are. **Options Window** resizes this settings window itself. Both run from half size to double size.

### Improvements

- Each Filters category now has its own **Track this category** checkbox on its own tab, instead of only being reachable from the Defaults tab.
- Disabled lanes now read "Lane N (off)" in the lane dropdowns, so it's clear why a routed spell isn't showing.
- The Custom cooldown editor keeps its scroll position while you add or edit entries.

### Bug Fixes

- **Custom "aura gained" triggers are reliable on retail now.** In combat they could fire only every other time, and a buff first gained during a fight could fire late once combat ended. On retail your own buffs are hidden from addons in combat, so an aura-gained custom can't start mid-combat at all — the editor now says so and points you to the Spell cast trigger, which does work in combat.
- A cooldown could travel the whole lane with **no countdown and no swipe** if it was recast the instant it came off cooldown (easiest to see with a pet ability the pet recasts on its own, like Growl).
- A potion or other consumable could show the **wrong name** when several of them shared a single cooldown.

### Thanks

- Thanks to user_1y22hxslizrfxfxf4w on CurseForge for suggesting the UI scale slider.

## 1.0.0 (2026-07-12) — Out of beta: bar frames, custom cooldowns, and a new default look

Cooldown Master is officially out of beta.

### A note on the new defaults

**Your settings are safe.** AceDB only fills in defaults for keys you never touched, so anything you have personally changed stays exactly as it is. If you've customized heavily, this release will barely look different to you.

But anything you left alone follows the default, and the defaults have all moved. If you've been running Cooldown Master roughly as it came out of the box, here's what will look different on your next login:

- **Lane 2 and Lane 3 are off.** They used to be on by default, so if you never touched them, they will simply not be there anymore. Tick Enabled under Lanes > Lane 2 / Lane 3 to bring them back.
- **Lanes are thinner** — 10px tall instead of 17.
- **Icons have a thin border now**, on both lanes and ready boxes.
- **Backgrounds and borders are much lighter.** The background went from near-black at 85% opacity to a paler gray at 58%, and the border from a solid 2px black to a soft 1px at about half opacity. The overall effect is a lot quieter.
- **A Bars 1 frame shows up.** Bar frames are new in this release and the first one is on by default.

**Why:** the beta defaults accumulated one release at a time across about thirty versions, and nobody ever stopped to ask what a brand-new user should actually see on their first login. Three lanes stacked up behind heavy black borders was a lot to hand someone before they'd changed a single setting. 1.0 is a deliberate pass at a clean, quiet starting point.

Every one of these is a normal option, and the in-game What's New popup spells out exactly where each one lives. If you'd rather start fresh, Profiles > Reset Profile gives you the new defaults from a clean slate.

### New Features

- **Bar frames** — a third display surface alongside the lanes and ready boxes. Up to 3 frames of depleting status bars, each with icon, spell name, and live countdown, sorted by what's coming up next. Per-frame fill texture/color (or class color), icon side, bar cap, and an emphasis highlight for Important spells. Route any category or individual spell to a bar from the Filters tab.
- **Custom cooldowns** — define your own tracked cooldown from a duration plus a trigger (a spell you cast, or a buff you gain). Runs on a purely local timer, so it covers things the cooldown API doesn't expose. Aura triggers get a **Detect** button that captures the next buff you gain and fills in the ID, name, and icon. Lives under Filters > Custom.
- **Configurable Test Mode** — sample type, count (1-20), first/last duration range, and a loop toggle. Applies live, and the samples honor your real Filters routing.
- **Set All** — bulk-apply a category's Default Lane / Ready Box / Default Bar to every cooldown in it at once.
- **Bundled textures** — three original CDM textures (Gradient, Glass, Soft Edge), registered through LibSharedMedia.
- **Text styling** — font, size, outline, and color for lane markers, frame name tags, and the bar countdown number.

### Bug Fixes

- **A passive talent could appear as a tracked cooldown.** Some talents (e.g. the Paladin talent Undisputed Ruling) are exposed by `C_CooldownViewer` as their own entry, flagged `HideByDefault`, and carry their parent ability's icon art. Blizzard's own Cooldown Manager skips those rows. We weren't. The passive rendered as a bar/lane icon wearing Judgment's icon with the wrong name and its own internal proc timer. Hidden rows are now skipped — which also fixes the wrong spell tooltip on hover and the wrong name (and sort position) in the Filters list.
- A spell still on cooldown across a spec or talent change kept its pre-swap name and icon until it expired. Entries now re-sync on rebuild.
- **Color opacity never took effect on text.** Two separate bugs: the color picker's opacity value is transparency (not alpha) and was being stored inverted, and a FontString's `SetAlpha` overrides the alpha passed to `SetTextColor`. Both fixed. This also corrects background, border, and highlight opacity at the extremes.
- Identically configured frames could show visibly different border darkness depending on their screen position (sub-pixel grid misalignment). Frames are now snapped to the physical pixel grid.
- A ready box could briefly render as two concentric boxes when two cooldowns came up in the same tick (only visible with Auto-hide on).
- Changing a cooldown's lane or bar routing now moves it immediately, instead of only taking effect the next time that cooldown is used.
- The global Unlock Frames and Auto-hide toggles now apply to bar frames, which previously ignored both.

### Thanks

Thanks to everyone who ran the beta and sent feedback, and to cliffclive, whose CooldownTimeline2 is the reason this addon exists.

## 0.21.0 (2026-07-11) — Auto-hide while unlocked, plus a shared-cooldown fix

### New Features
- **Auto-hide now works while frames are unlocked.** Previously Auto-hide only took effect once you locked your frames. Now, with Auto-hide on, empty lanes and ready boxes hide out of combat even while unlocked — and each hidden frame shows a small labeled tag you can grab to drag it into place. Lock your frames and the tags disappear, as before.

### Bug Fixes
- **Shared cooldowns no longer hide a different ability.** With Detect Shared Cooldowns on, two unrelated abilities that happened to share a cooldown length and were used together (for example Arcane Power and Icy Veins from one macro) were merged into a single icon, hiding one of them. Abilities now merge only when they are genuinely the same cooldown, so every ability shows.
- **Drag tag could follow the cursor.** A repositioning tag hidden in the middle of a drag (for example when a cooldown popped into the box you were moving) could keep chasing the cursor afterward. The drag now finalizes cleanly.
- **Ready-box tags in combat.** Ready-box repositioning tags now hide in combat, matching the lane tags.

### Thanks
- Thanks to Agaman for knocking this one out for me.

## 0.20.0 (2026-07-09) — Stacking: Center, Overlap, and Offset styles, plus fixes

### New Features
- **Center-stacked cooldowns.** A new **Center** grow direction makes stacked icons straddle the lane line and grow both ways (Up / Down / Center on horizontal lanes, Left / Right / Center on vertical lanes), so a busy lane stays balanced instead of piling in one direction.
- **Offset stacking style.** A new **Offset** style fans every stacked icon evenly across the stack Height, as an alternative to Grouped (rows) and Spread (along the lane).

### Bug Fixes
- **Reliable login.** The What's New popup, the first-run welcome message, and automatic profile switching by specialization now run reliably on a fresh login instead of only after a `/reload`.
- **Color-picker opacity on 12.0.** A color's transparency was inverted on modern clients. It now matches what you set, and Cancel restores the correct alpha.
- **Filters options no longer leak.** Every spec, talent, or spellbook change rebuilt the Filters options even while the window was closed, orphaning UI frames for the rest of the session. The rebuild now happens only while the panel is open.
- **Blank Filters tab.** After a profile change or options rebuild, the Filters tab could come up empty. It now rebuilds cleanly.
- **No stray override tables.** Merely viewing a spell in Filters no longer saves an empty per-spell override into your settings.
- **Vertical secondary tracking.** The GCD / Swing secondary bar was sized and oriented for a horizontal lane. It now travels correctly along the full length of vertical lanes.
- **Ready-box flicker.** A ready box holding a pinned icon no longer flickers after combat and no longer relayouts every frame. Pinned icons stay shown while unpinned ones clear.
- **Selected-tab highlight.** The selected Options tab keeps its yellow highlight when you hover or click it instead of briefly flashing red.
- **Classic spec tracking.** Classic Era and Burning Crusade (Anniversary) no longer set up specialization-change tracking that does not apply on those flavors.

### Improvements
- **Stacking overlaps to fit.** Grouped stacking now compresses its rows to keep the whole pile within the configured Height, so stacked icons overlap instead of spilling off the lane. Raise Height to reduce the overlap.
- **Taller default stack.** The default stacking Height is now 150, giving stacked icons more room before they overlap.
- **Consistent stack layering.** Overlapping stacked icons now draw in a stable front-to-back order.
- **Clearer stacking tooltips.** New hover tooltips explain the Grouped, Offset, and Spread styles, the Center grow direction, and how Height controls overlap.
- **Smoother Classic / MoP combat.** On Classic and Mists of Pandaria, buff tracking batches rapid aura changes into a single scan instead of scanning on every change, cutting allocation churn.
- **Current Classic clients.** Updated the interface versions for Classic Era, Burning Crusade (Anniversary), and Mists of Pandaria so Cooldown Master loads cleanly and is no longer flagged out of date.

## 0.19.0 (2026-07-05) — What's New popup, icon borders, vertical lanes

### New Features
- **What's New popup.** After an update, Cooldown Master shows a short summary of what changed. Choose how you're notified under **Global > After an update**: a **Popup window**, a quiet clickable **Chat link** in your chat, or **Off**. Reopen it any time with `/cm whatsnew`, or tick "Don't show these again" to silence it for good.
- **Per-lane icon borders.** Each cooldown icon can now have a solid border in a size and color you choose, on both lanes (**Lanes > Appearance**) and ready boxes (**Ready > Icons**). Off by default.
- **Vertical lanes.** A new **Vertical** toggle (**Lanes > General**) runs a lane top-to-bottom instead of left-to-right, swapping its Width and Height so the bar keeps its shape.
- **Sound preview.** A **Play** button next to Ready Sound and Highlight Sound (Ready tab) lets you audition the sound without waiting for a cooldown to pop.

### Bug Fixes
- **Fixed icon shake in Spread stacking.** In Linear mode with Spread stacking, an icon catching up to the one ahead would bump and shake several times before passing it. Stacked icons now slide smoothly at full frame rate.

### Improvements
- **The Ignore Threshold now works.** Previously a dead slider, it now hides any spell whose full base cooldown is longer than its category's Ignore Threshold (a per-spell override still wins) — handy for keeping very long cooldowns off a short lane.
- **Empty ready boxes honor Auto-hide.** They used to disappear whenever empty and locked. Now they follow your global Auto-hide setting. With Auto-hide off (the default), empty ready boxes stay visible.
- **Stronger Important-spell highlight.** The highlight for spells flagged Important is now a full-icon glow instead of a thin hollow border, so it stands out at a glance.
- **Global-tab tooltips.** Every option on the Global tab now has a hover tooltip explaining what it does.
- **Clearer Filters list.** The per-spell Filters list now has an aligned **Show / Lane / Ready Box / Flags** column header.
- **Tidier Countdown Timer option.** The lane icon-text settings were simplified to a single **Show Timer** toggle under a **Countdown Timer** header.

## 0.18.1 (2026-07-04) — Cooldown fixes & smoother lane travel

### Bug Fixes
- Fixed a Lua error that could fire repeatedly in dungeons and instances and quietly interrupt cooldown tracking (a combat-protected value was being read at the wrong moment).
- Fixed cooldown icons sometimes appearing at the **front** of the lane already counting down, instead of traveling from the start — most noticeable on charge and builder abilities (e.g. Blade of Justice, Templar Strike) during fast rotations. The lane now anchors each cooldown to when it actually started.
- Fixed a brief one-frame "ghost" an icon could flash at the wrong spot when cooldowns started or reordered.
- Newly talented abilities are now picked up without a `/reload`.

### Improvements
- **Smoother lane travel.** Trimmed redundant per-frame work and spread the periodic background scan across frames, removing a faint recurring stutter as icons move.
- **Steadier countdown text.** The number on each icon now holds to the pixel grid, so it stays crisp while the icon glides.
- **Self-healing learned durations.** Stale or GCD-length cooldown values saved by older versions are cleaned up on load, and learned durations reload correctly when you switch profiles.

## 0.18.0 (2026-07-04) — GCD/Swing tracking, ready-icon cap, Classic fixes

### New Features
- **GCD & Swing tracking on the lanes.** Each lane can now show your global cooldown or main-hand swing timer as a recurring indicator — either a fill across the whole lane (Primary Tracking) or a small bar that slides along it (Secondary Tracking), configurable under Lanes > General with its own size, color, and direction. (Classic flavors, on retail this is handled by Blizzard's built-in Cooldown Manager.)
- **Max Ready Icons.** Each ready box now caps how many ready icons show at once (Ready > General), so a burst of cooldowns coming off at the same time no longer floods the box. Newest readies take priority.
- **`/cm` shortcut.** Every slash command now also works as `/cm` (e.g. `/cm`, `/cm lock`, `/cm test`) in addition to `/cdmaster`.

### Bug Fixes
- Fixed the Filters list on Classic showing the same spell multiple times — for example **Soul Reaper appearing three times** on a Mists Death Knight — and listing **off-spec abilities** you can't use, like a Frost ability on a Blood Death Knight. The list now shows only what your current specialization can actually cast.

### Improvements
- **Death Gate** is now filed under the **Utility** filter instead of Spells on Classic.
- Added hover tooltips to several options: Mode, Primary/Secondary Tracking, ST Height, Stack Style, Highlight Style, and the ready-box Anchor.

## 0.17.0 (2026-07-03) — Mists of Pandaria Classic support

### New Features
- **Mists of Pandaria Classic support.** Cooldown Master now runs on the MoP Classic client (5.5.x), using the same spellbook-scan cooldown tracking as the other Classic flavors. The Colors tab covers MoP's full class list, including Death Knight and Monk. The addon now ships a Mists TOC so it loads without an out-of-date warning.

### Bug Fixes
- Fixed the **Profiles tab showing blank** (with a Lua error) on Mists of Pandaria Classic. The per-specialization auto-switch controls now use that client's specialization API. The same fix also covers spec-based profile auto-switching at login.

### Improvements
- Renamed the lane's **"Background" appearance settings to "Lane"** (Lane, Lane Texture, Lane Color, Use Class Color), since they control the visible lane strip.
- Removed the non-functional **"Foreground"** lane appearance controls, a leftover from an unused bar-style display model.

## 0.16.8 (2026-07-03) — Classic potions, class-color opacity, ready sound

### Bug Fixes
- **Classic potions now show properly.** On Classic Era and Burning Crusade Classic, tracked potions previously appeared as unnamed "Item ######" placeholder rows that never resolved. Potions are now discovered from your bags and display their real name and icon. (Retail was unaffected.)
- Fixed editing a class color on the Colors tab being able to alter the built-in default colors shared by other profiles.

### New Features
- **Class-color opacity.** The class-color pickers on the Colors tab now include an opacity slider, so a class-tinted lane background can be made semi-transparent.

### Improvements
- **Ready frames now have a default sound.** When a cooldown becomes ready it plays a short click by default, instead of being silent. Change it — or turn it off — under Ready > Sound for each ready box.

## 0.16.7 (2026-07-03) — Hidden-spell ready-pop fix

### Bug Fixes
- Fixed a spell hidden in Filters still popping into a ready frame (or suppressing a visible spell) when **Detect Shared Cooldowns** was enabled. Hidden spells are now excluded from the ready-frame logic entirely, matching how the lanes already hide them.

## 0.16.6 (2026-07-03) — Live Test Mode preview

### Improvements
- **Test Mode is now a live preview.** Clicking Test (Global tab) plays a looping demo: sample cooldowns — drawn from your own tracked spells and buffs — travel the lane timeline and then pop into the ready frame at the finish, so you can watch the full cooldown-to-ready flow and fine-tune your settings against it. The samples route through your actual lane, ready-box, and filter settings, on both retail and Classic.
- Added a **Stop Test** button next to Test, and closing the options window now ends the test automatically.

## 0.16.5 (2026-07-03) — WoW Classic support

### New Features
- **WoW Classic support.** Cooldown Master now runs on Classic flavors that don't have retail's Cooldown Viewer. It scans your spellbook and tracks every ability whose cooldown is longer than the global cooldown, reading live cooldown times directly (which stay readable in combat on Classic). Class buffs that have no cooldown — Paladin Seals and Blessings, and the like — are tracked by their remaining duration under the Buffs category. The tracked set refreshes automatically as you learn spells or swap talents.

### Improvements
- **Lane transparency now fades the bar, not the icons.** A lane's Box Alpha now dims only the bar background, border, name, and markers. The cooldown icons keep their own Icon Alpha and stay fully visible. Previously, lowering a lane's alpha faded the icons along with it.
- **Refreshed default layout.** Fresh installs start with a cleaner look — thinner, wider lanes with tighter borders, slightly smaller icons, and a repositioned first ready box. Existing profiles are left untouched.
- Lane and ready-box names now float just above the frame instead of sitting centered inside it, so the label never overlaps the bar or its percent markers at any size.

## 0.16.4 (2026-07-03) — Now on CurseForge

### Improvements
- Cooldown Master is now available on CurseForge.
- Added a Credits section to the in-game About tab acknowledging CooldownTimeline2 (CDTL2) by cliffclive, whose addon inspired this one.

## 0.16.3 (2026-07-03) — Code cleanup

### Maintenance
- Internal code comment cleanup and tidying. No functional, gameplay, or settings changes.

## 0.16.2 (2026-07-02) — Auto-hide keeps your icons

### Improvements
- **Auto-hide Frames** now hides only each lane's background, border, name, and markers. Your tracked cooldown icons stay visible out of combat and return with the chrome when you enter combat. Use a lane's Override Autohide to keep its chrome pinned.
- Added plain-language tooltips to the Auto-hide Frames, Override Autohide, and per-category Enabled / Show by Default options, so their effect is clear at a glance.

### Bug Fixes
- Locked lanes no longer capture mouse clicks over their area — clicks now pass through to the game world beneath them.

## 0.16.1 (2026-07-02) — New icon

### Improvements
- **New icon**: now shown on the minimap button, addon list, and data-broker displays.

## 0.16.0 (2026-06-30) — Smoother motion, Split mode, lane highlights, textures, and labels

A pass focused on matching the look and feel of CooldownTimeline2 (with the author's blessing): smoother icon motion, a new Split lane mode, lane highlights, texture options, and editable lane labels.

### New Features
- **Split lane mode** (Lanes > General > Mode): a timeline mode where you set the time curve yourself. Place up to three control points — "a cooldown with this many seconds left sits at this percent along the lane" — to spread imminent cooldowns near the ready edge and compress far ones at the back.
- **Lane icon highlights** (Lanes > Icons > Highlight): spells flagged Important can now stand out on the lane with a Border, Glow, Flash, or Border + Flash style in a color you pick — the same styles the ready frames use. Off by default per lane.
- **Background and border textures** (Lanes > Appearance): the lane background and border are now selectable from any LibSharedMedia texture you have installed, instead of the single built-in fill.
- **Editable lane labels** (Lanes > Text): each of the five lane labels now has its own text and position, so you can rename and reposition the markers (Ready / 25% / 50% / 75% / 100% are just the defaults).

### Improvements
- **Smoother lane motion.** Icons now glide along the lane at sub-pixel precision every frame instead of stepping a whole pixel at a time, so slow-moving cooldowns travel smoothly. Most noticeable on long cooldowns and in Logarithmic mode.
- **Ready-pop fade-in.** Icons popping into a ready frame now fade in softly alongside the existing pop animation, instead of appearing instantly.
- Logarithmic mode does a little less work per frame (no behavior change).

## 0.15.0 (2026-06-24) — Shared-cooldown ready-pop dedupe

### Improvements
- **Detect Shared Spell Cooldowns** now also de-duplicates ready-frame pops. An ability tracked under two spell IDs that share a cooldown (a base spell and its override, or the same ability in two Cooldown Viewer categories) now pops a single ready icon instead of one per ID, mirroring how the lanes already collapse it. Off by default, gated on the same Global option.
- Minor internal code cleanup (comment tidy-up, no behavior change).

## 0.14.1 (2026-06-22) — Charge-spell display hotfix

### Bug Fixes
- Fixed multi-charge spells (such as Roll) not appearing on the lane when fully out of charges. A check added in 0.14.0 was hiding them in every case. Depleted charge spells now correctly show their recharge again, while still not flickering on individual charge uses.

## 0.14.0 (2026-06-22) — Icon zoom, unusable tint, and cooldown-tracking fixes

New display options for lane and ready icons, plus fixes for cooldown position and charge-spell tracking.

### New Features
- **Icon Zoom** (Global tab): a slider to zoom lane and ready-frame icons in. 1 = the default look. Higher crops the icon border further.
- **Unusable icon tint** (Global tab): tint and/or desaturate icons for spells you currently can't cast (not enough resources, wrong form, and so on), in a color you choose — "Tint Unusable Icons", "Desaturate Unusable Icons", and "Unusable Tint Color".
- **Spread stacking** (Lanes > Stacking): a new stacking style that pushes overlapping icons apart along the lane instead of stacking them into rows, so clustered cooldowns stay readable in sequence.
- **Detect Shared Spell Cooldowns** (Global tab): collapse spells that share a cooldown into a single lane icon instead of showing duplicates.

### Bug Fixes
- Fixed certain cooldowns (such as Rising Sun Kick and Strike of the Windlord) tracking at the wrong spot on the lane. The addon now uses the exact learned cooldown length, re-anchors the timer to each cast, and re-learns lengths that changed in a patch. The countdown number was always correct.
- Fixed multi-charge spells (such as Roll) briefly flashing onto the lane and popping a ready frame on each charge use. They now appear only once you're fully out of charges.

## 0.13.1 (2026-06-22) — Countdown font options and a cooldown-position fix

Customizable countdown text on lane icons, plus a fix for some cooldowns showing at the wrong spot on the lane.

### New Features
- **Countdown font** (Lanes > Icons > Timer Font): set the font face, size, outline, and color of the timer text on each lane's icons. Size 0 = auto, scaling with the icon size.

### Bug Fixes
- Fixed certain cooldowns (such as Supernova and Arcane Orb) sliding to the "ready" end of the lane and staying there while still on cooldown. The addon now learns each cooldown's true length from how long it actually runs, so the icon tracks the right position. The countdown number and swipe were always correct.

## 0.13.0 (2026-06-21) — Logarithmic lane mode and icon stacking

Two new lane display options: a logarithmic timeline mode and grouped icon stacking.

### New Features
- **Logarithmic lane mode.** A new per-lane Mode (Lanes > General) that lays cooldowns out on a logarithmic seconds axis: the last several seconds of any cooldown spread across most of the lane while long cooldowns compress toward the far end, so abilities about to come up are easy to read. Shares the lane's Max Time setting.
- **Grouped icon stacking.** Turn on Stacking (Lanes > Stacking) and lane icons that would overlap are packed into rows instead of sitting on top of each other, within the Height you set and laid out in your chosen Grow Direction. The Raise On Mouseover option brings a stacked icon to the front when you hover it.

## 0.12.0 (2026-06-21) — Profiles, consumables, and visibility fixes

New profile tools, potion and trinket tracking, a cooldown-tint control, and two visibility fixes.

### New Features
- **Per-spec profile auto-switch.** On the Profiles tab, map each specialization to a profile and the addon switches to it when you change spec (and on login).
- **Profile import/export.** Export the current profile to a copy-paste string and import one back, from the Profiles tab.
- **Potion auto-discovery and trinket tracking.** Potions and flasks in your bags are found automatically, and equipped on-use trinkets (slots 13 and 14) are tracked under a new Trinkets filter category.
- **Cooldown Tint slider** (Lanes > Appearance > Icons) to lighten the cooldown darkening so you can see the spell art, or set it to 0 to turn it off.

### Bug Fixes
- Locking the frames no longer hides lanes. It now only disables dragging. Lane visibility follows your Always / In Group / In Instance and Auto-hide settings.
- Using a single potion no longer pops several ready frames at once. Combat potions share one cooldown, so they now show and notify as a single icon.

## 0.11.0 (2026-06-21) — Minimap toggle and icon tooltips

Two new options: a checkbox to show or hide the minimap button, and tooltips when you hover a lane icon.

### New Features
- **Show Minimap Button** checkbox on the Global tab to hide or show the minimap icon.
- **Icon tooltips.** Hovering a lane icon now shows the spell or item tooltip. Turn it on with the "Enable tooltips" option on the Global tab (off by default). While frames are unlocked the icons stay click-through, so you can still drag lanes freely.

## 0.10.2 (2026-06-21) — Stability and performance

A maintenance release: fixes a ready-frame bug on loading screens, cuts memory use when switching profiles, smooths the lane display, and shows release dates in the in-game changelog.

### Bug Fixes
- Fixed every tracked spell flooding the ready frames at once after a loading screen or zone change. The cooldown state the game reports during a loading screen is briefly unreliable. The addon now waits for it to settle instead of treating every cooldown as ready.

### Improvements
- Switching, copying, or resetting profiles no longer leaks frames. Lane and ready boxes are now reused instead of destroyed and recreated, and the About tab is no longer rebuilt each time.
- Lane icons reposition only when they actually move, instead of on every frame, and now keep a stable order so they no longer reshuffle as cooldowns come and go.
- The in-game changelog (About tab) now shows the release date for each version.

## 0.10.1 (2026-06-21) — Combat crash fix

Fixes a Lua error that could spam in combat for multi-charge spells, and adds feedback to the profile creation flow.

### Bug Fixes
- Fixed a repeating "secret number value" Lua error that fired in combat for multi-charge spells (such as Shimmer). The addon no longer reads the protected in-combat charge count. Multi-charge spells are detected from their maximum charges instead, so their recharge still shows once the spell is fully on cooldown.
- Creating a profile now gives feedback: it warns on an empty, duplicate, or current name, and clears the box with a confirmation on success.
- Hardened active-profile switching so the dropdown can't tear itself down mid-click.

### Maintenance
- Removed charge-count text code paths that can't work under Midnight's in-combat value protection.

## 0.10.0 (2026-06-21) — Ready Frames parity

Ready Frames gains the full feature set it was known for: spells route to any of the three boxes, important cooldowns can be highlighted, and boxes lay out and animate the way you'd expect.

### New Features
- **Per-box ready routing.** Each Filters category now has a Ready Box setting, and any spell can override it, so ready notifications can be split across boxes 1, 2, and 3 (or turned off per spell) instead of all landing in one box.
- **Highlight for important cooldowns.** Flag a spell as Important (Filters tab) to make its ready popup stand out with a Border, Glow, or Flash style in a color you pick, using its own hold duration and sound. Each box configures these on a new Highlight section.
- **Pinned spells.** Flag a spell as Pinned to keep its ready icon up until the box is rebuilt, instead of fading on the normal timer.
- **More grow directions.** Ready boxes can grow Down, Up, Left, Right, or centered vertically/horizontally.
- **Pop-in flash.** Ready icons now bounce in when they appear.
- **Post-Combat Hide.** An optional per-box timer that clears the box a set number of seconds after combat ends (0 = off).
- **Built-in ready sounds.** The Ready Sound list now includes a few built-in chimes, so you can hear a ready alert without installing extra sound media. Any LibSharedMedia sounds you have are still listed.

### Bug Fixes
- The minimap button's hide state and position now follow profile switches instead of staying stuck on the profile you logged in with.
- Cooldowns first seen during combat no longer keep an approximate resting position after their real length is learned. The icon re-centers once the true cooldown is known. The countdown number was always exact.
- Charge-based spells (Shimmer, Fire Blast) once again appear only when the spell is fully on cooldown, not while a charge is still available. A partial recharge isn't a cooldown, so it no longer shows in a lane or pops a ready frame.

### Improvements
- Ready boxes fade out smoothly when they empty instead of snapping off.

## 0.9.0 (2026-06-21) — Ready Frames

The timeline-style **Ready Frames** display is back, the lane visibility and auto-hide settings now work, lanes gain a Timeline mode, and charge-based spells display correctly.

### New Features
- **Ready Frames.** When a tracked spell or item comes off cooldown, its icon pops into a dedicated on-screen box, holds for a configurable time, then fades. Three independent, movable boxes, each configured on a new **Ready** tab with General / Appearance / Icons sections (size, position, grow direction, hold duration, sound, background, border, alpha). Built on the same combat-safe engine that drives the lanes.
- **Lane visibility** — Always / In Group / In Instance now control when each lane shows, re-evaluated on combat, group, and zone changes.
- **Auto-hide out of combat**, with a per-lane Override Autohide toggle.
- **Lane Timeline mode** — a new per-lane mode that positions every icon by real seconds-until-ready on a shared Max Time axis, so abilities can be compared directly. The default per-spell mode is unchanged.

### Bug Fixes
- Multi-charge spells such as Shimmer and Fire Blast now show their recharge swipe and countdown instead of a blank icon, and appear while a charge is regenerating rather than only once fully depleted.

### Maintenance
- Removed dead code: the unused Bar Frames file, undefined frame-discovery calls and their slash subcommands, and stale diagnostic counters.

## 0.8.1 (2026-06-21) — Some code clean up

Some code clean up.

## 0.8.0 (2026-06-18) — Midnight 12.0.7 compatibility

A maintenance release that brings the retail build current with the latest Midnight patch and tidies packaging metadata on the Classic builds. No gameplay or tracking behavior changes.

### Improvements
- Retail interface compatibility updated to WoW 12.0.7, so the addon loads without the out-of-date warning on the current Midnight patch.

### Maintenance
- Corrected the Author field on the Burning Crusade Classic and Vanilla Classic builds to match the retail build.

## 0.7.0 (2026-06-10) — All-class coverage and a reliability pass

Cooldown position baselines now cover every class and spec instead of just Paladin and Mage, so icons land in sensible places on first sight regardless of what you play. This release also fixes a cluster of Filters and spec-swap bugs, makes test mode actually work, and includes a substantial allocation-reduction pass on the live engine.

### New Features
- Baseline cooldown coverage for all classes and specs. The addon already discovered every class's spells dynamically, but the first-impression icon position relied on a hardcoded duration table that only covered Paladin and Mage. Every other class fell back to a flat default until each spell was seen once. Positions are now seeded from the game's own base-cooldown data for whatever you're playing, so icons start in the right place on any class. The countdown number on each icon was already exact in all cases. This improves only the icon's resting position along the lane.

### Bug Fixes
- Filters: spells that Blizzard lists in more than one Cooldown Viewer category (for example an Essential cooldown that is also a tracked buff) no longer get reassigned to the wrong sub-tab. Each spell now keeps its primary category, so it appears in the expected Filters list and routes to the lane you'd expect.
- Filters: the per-category spell lists were a one-time snapshot taken the first time you opened a sub-tab. Opening Filters before spell discovery finished left "No spells discovered yet" stuck for the session, and the lists didn't refresh after a spec change. They now rebuild whenever the spell registry does.
- Test mode now works from all three entry points (the `/cdmaster test` command, the Global tab button, and a minimap middle-click). Previously these printed "Test mode on" but nothing happened, because the toggle never reached the engine.
- Learned cooldown durations now persist between sessions as intended. The save step was never being called, so the addon re-learned every spell from scratch on each login instead of remembering them permanently.
- Changing specialization no longer leaves cooldown positions wrong until a `/reload`. The addon was clearing its learned durations on spec change without reloading the saved and baseline values, so every cooldown briefly extrapolated from a flat default.
- A party member changing spec no longer wipes your own learned durations. The specialization event is now filtered to the player.

### Improvements
- Engine allocation pass. The cooldown scan no longer runs on every frame tick. Cooldown changes are caught by game events (cast, cooldown-change, and bag-cooldown for potions) with a low-frequency safety sweep behind them. A cast that fires two events now collapses into a single scan instead of two. Together this removes the bulk of the addon's steady-state memory churn during sustained combat.
- Lane configuration (size, position, colors, markers) is no longer re-applied on every render frame. It is now applied once when a lane is built and again only when you actually change a setting, removing redundant layout work at roughly 30 updates per second across three lanes.
- Dragging the Width, Height, X, Y, or Anchor sliders in a lane's Appearance settings no longer leaks a frame per slider step. These now update the existing lane in place instead of destroying and recreating it.

### Developer notes
- Added `/cdmaster seedtest`, a diagnostic that reports how many of the current spec's tracked spells have a learned, hardcoded, or game-seeded baseline, with sample values to sanity-check against tooltips.
- Duration precedence is now explicit: learned (talent-adjusted, observed out of combat) takes priority over hardcoded fallbacks and game-seeded baselines, which take priority over a flat default. Hardcoded and seeded baselines no longer suppress learning the real value.

## 0.6.0 (2026-05-30) — Combat-accurate cooldowns

A ground-up engine rewrite so cooldowns display correctly in combat under Midnight's "secret value" API restrictions. Previously, in-combat timers were extrapolated guesses that were often wrong. Now each lane icon shows the real cooldown swipe and countdown, tracks the true cooldown state, and reads as a continuous clock.

### New Features
- Combat-accurate cooldown display. Under Midnight, addons can no longer read remaining cooldown time in combat — it is a protected value. Each lane icon now renders Blizzard's native cooldown swipe and countdown, fed the cooldown object directly, so the swipe and number stay exact in combat without the addon ever reading the number.
- Real-time lifecycle driven by the live cooldown state: icons appear and clear exactly when the real cooldown starts and ends, including early clears when a proc or talent resets a cooldown.
- Continuous M:SS countdown text (4:59, 4:58, ...), with whole seconds under a minute, instead of the default that collapses to bare minutes like "4m". Applies to spells and potions.

### Improvements
- Engine performance: replaced the per-tick numeric cooldown poll with an event-driven model keyed on cooldown-state changes (`SPELL_UPDATE_COOLDOWN` / `UNIT_SPELLCAST_SUCCEEDED`), and removed the unused curve-evaluation code from the live path.
- Removed developer chat output that printed on every login and reload ("Engine started", "Tracking N spells", "Curves built"). Engine state is still available on demand via `/cdmaster api`.

### Known limitations
- Icon position along the lane is approximate for haste- or talent-scaled cooldowns: the exact remaining time is unreadable in combat, so position is estimated from the base duration. The countdown number on the icon is always exact.
- Charge-based spells may not show their recharge until fully on cooldown.

### Developer notes
- Added `docs/EXPERIMENTS.md` recording the Midnight secret-value investigation (no readable cooldown number exists in combat, only `isActive`/`isOnGCD` are usable) and the `/cdmaster curvetest` diagnostic that established it.

## 0.5.0 (2026-05-23) — Potions, Mage support, and a performance pass

Adds item-cooldown tracking (potions), extends fallback duration coverage to Mage, and includes a broad allocation-reduction pass across the engine and the lane renderer. Also fixes a load-blocking syntax error and a backdrop live-update bug.

### New Features
- Potions category: the engine now polls a hardcoded list of potion item cooldowns directly via `C_Container.GetItemCooldown`. Items don't come from Blizzard's Cooldown Viewer (which only enumerates spells), so they're tracked in a parallel registry. A new `Filters > Potions` sub-tab lists tracked items with the same icon / visibility checkbox / per-item lane dropdown as spells. Item names and icons resolve asynchronously via `GET_ITEM_INFO_RECEIVED` and update their Filters row in place.
- Mage fallback durations: baseline cooldowns for all three Mage specs (Arcane, Fire, Frost) plus shared utility and defensives, so Mage cooldowns display correctly in combat before each spell has been observed once out of combat. The addon already discovered Mage spells dynamically from the Cooldown Viewer. This fills the in-combat seed gap that previously only covered Paladin.
- The `Filters > Items` sub-tab is relabeled `Utility` to reflect its real contents — Blizzard's Utility-tagged spells (Hammer of Justice, Lay on Hands, etc.), not inventory items. The internal saved-variable key stays `items` for compatibility. Actual consumables now live under Potions.

### Bug Fixes
- Fixed a stray token at the end of `Core/Init.lua` that produced a Lua compile error (`'=' expected near '<eof>'`) and prevented the addon from loading at all.
- Backdrop changes (border size, border color, padding) now take effect immediately instead of requiring a `/reload`. Blizzard's `BackdropTemplateMixin` reference-compares the backdrop table and skipped re-applying when the same reference came back. Lane code now swaps in a fresh table only when border settings actually change.

### Improvements
- Engine performance: hoisted per-tick `pcall` closures to module-level functions, switched the hot pollers (`PollOneSpell` / `PollOneItem`) to multi-value returns instead of allocating a result table per call, and reused scratch tables (`_seenSpells` / `_seenItems`) across ticks. `SPELL_UPDATE_COOLDOWN` is now debounced so cooldown-change bursts collapse into a single deferred poll.
- Lane renderer performance: pre-built integer/decimal time-string lookup tables to eliminate roughly 450 `string.format` allocations/sec from the per-icon `OnUpdate` and per-tick refresh. Extracted the `ApplyConfig` and `Refresh` bodies to module-level functions so their `pcall` wrappers no longer allocate a closure at ~30 Hz across three lanes. The backdrop table is cached for the steady-state case.

## 0.4.0 (2026-05-03) — Filters

The Filters tab is now functional. Users can decide which discovered spells, items, buffs, and debuffs render in lanes, and override per-spell lane routing on a case-by-case basis.

### New Features
- `Filters > Defaults` sub-tab: per-category Enabled toggle, Show by Default flag (controls whether brand-new discovered spells start visible), Ignore Threshold slider, and Default Lane dropdown.
- `Filters > Spells / Items / Buffs / Debuffs` sub-tabs: scrollable list of every spell the engine has discovered for that category, each row with an icon, spell name, visibility checkbox, and per-spell lane dropdown ("Default" or Lane 1/2/3).
- Three-layer visibility model in the engine: category-enabled → per-spell override → category `showByDefault` fallback.
- Per-spell lane override stored in `spellOverrides[spellID].lane`. Falls back to `filters[category].defaultLane`, then the engine's hardcoded category default.

### Bug Fixes
- Multi-lane rendering: the entries loop now correctly gates each entry by its resolved `laneIndex`, so spells only appear in the lane they're routed to. Previously every spell rendered in every enabled lane (latent bug — only invisible because most users ran a single lane).

### Migration
- `MigrateV030` extended to fold the legacy `perSpellRouting[spellID] = laneIndex` map into `spellOverrides[spellID].lane`, then strip the obsolete `perSpellRouting` key. Idempotent.

### Not yet implemented
- Filters sub-tabs for Offensives, Pet Spells, and Custom render a "Coming in v0.5" placeholder. Custom in particular requires an "add spell ID by hand" input flow, which is a feature unto itself.

## 0.3.0 (Undated) — Scope refocus: lanes only

Realized that Blizzard's built-in Cooldown Manager already covers the icon,
status bar, and "ready" notification use cases natively. What it does not
provide is a timeline-style **lane** display. Cooldown Master is now refocused
on that one job — and on doing it well.

### Removed
- Bar Frames feature and all related UI (`UI/BarFrames.lua` deleted, Bars tab
  removed from the options panel).
- Ready Frames feature and all related UI (`UI/ReadyFrames.lua` deleted, Ready
  tab removed from the options panel).
- Engine hook that fired ready transitions (no longer needed).
- `defaultBar` and `defaultReady` filter-routing fields (lanes only now).
- Sound enumeration helper from the options panel (was only used by Ready).

### Migration
- `OnInitialize` runs a one-time SavedVariables cleanup that strips the
  orphaned `barFrames` / `readyFrames` blocks and the obsolete
  `defaultBar` / `defaultReady` keys from each filter category. Idempotent —
  safe to run repeatedly. Nothing for users to do. Just `/reload` after
  upgrading.

### Kept and unchanged
- Lanes tab (General, Appearance, Icons, Stacking, Text sub-tabs).
- Global, Filters, Colors, Profiles, Import/Export, Changelog tabs.
- Curve-evaluation cooldown engine and persistent learning.
- LibDataBroker launcher, minimap button, slash commands.

## 0.2.0 (2026-05-03) — Engine cracked

Cooldown engine is live. Cracked the Midnight 12.0 secret-value problem by
routing all numeric math through Blizzard's privileged
`DurationObject:EvaluateRemainingDuration()` method (curve-evaluation
architecture, originally explored in the BetterCooldownManager and TweaksUI
Cooldowns research). The addon now produces real countdown values for tracked
spells without ever touching tainted secret values directly.

### New Features
- `Core/Engine.lua`: full curve-evaluation pipeline. Builds a Linear progress
  curve and a Step ready curve once at login, then per tick calls
  `dObj:EvaluateRemainingDuration(curve, default)` for every tracked spell.
- Hardcoded fallback duration table for 23 Paladin spells (Retribution focus)
  plus universal items like Hearthstone — used only when no learned duration
  exists.
- Persistent learning via SavedVariables: each spell only needs to be observed
  once (ever) for its true talent-adjusted duration to be remembered across
  `/reload` and login.
- Three-tier resolution hierarchy:
    1. Direct read via `EvaluateRemainingDuration` (most accurate, talent-aware).
    2. Cache extrapolation from a stored `cdStart`/`cdDuration` pair (used in
       combat when the curve method is unavailable).
    3. Fresh-cast inference via `UNIT_SPELLCAST_SUCCEEDED` (last resort, learns
       new spells the moment the player casts them).
- Diagnostic counters (`_curveEvalSuccess`, `_curveEvalFail`, `_fallbackUsed`)
  for verifying which strategy is firing in live play.

### Not yet implemented (next milestones)
- Stacking renderer in `UI/Lanes.lua` (defaults, options form, and hover-raise
  scripts are in place — only the `GROUPED` placement algorithm is missing).
- Bar frame status bar pool with transition animation.
- Ready frame fade animation and sound playback.
- Tab content: Lanes, Ready, Bars, Filters, Colors, Profiles, Import/Export, Changelog.
- Per-spell overrides, custom spell entry, import/export via LibDeflate.
- Fallback duration tables for the remaining 12 classes.

## 0.1.0 (Undated) — Scaffolding

First playable build. Loads cleanly on Mainline (Midnight 12.0+), Classic Era,
and TBC Classic. The structural skeleton is in place. Engine and tab content
are filled in incrementally from here.

### Implemented
- Project layout: `Core/`, `UI/`, `Libs/` with `.pkgmeta` and three TOC files.
- Ace3-based addon object, account-wide `AceDB` profile.
- Slash commands: `/cdmaster`, `/cdmaster lock`, `/cdmaster unlock`, `/cdmaster test`, `/cdmaster reset`, `/cdmaster version`.
- LibDataBroker launcher with left/right/middle click actions, plus minimap
  button via LibDBIcon (visible in Titan Panel, Bazooka, ChocolateBar).
- Themed options panel (red `#6D0501` tabs, yellow `#EBB706` text), with
  horizontal tab bar across the top.
- Global tab populated as a working example (Always / In Group / In Instance,
  Unlock Frames, Auto-hide, Tooltips, Shared CDs, Tint Unusable, Test button).
- Lane / Bar Frame / Ready Frame stub frames spawn on PLAYER_ENTERING_WORLD.
- Flavor-aware compatibility layer (`Core/Compat.lua`) gating Cooldown Manager
  hooks behind `HAS_BLIZZ_CDM`.

### Not yet implemented (next milestones)
- Cooldown engine: subscribing to Blizzard's Cooldown Manager on retail and
  legacy spell-cooldown polling on Classic / TBC.
- Lane icon rendering and timeline layout (the actual moving icons).
- Bar frame status bar pool with transition animation.
- Ready frame fade animation and sound playback.
- Tab content: Lanes, Ready, Bars, Filters, Colors, Profiles, Import/Export, Changelog.
- Per-spell overrides, custom spell entry, import/export via LibDeflate.
