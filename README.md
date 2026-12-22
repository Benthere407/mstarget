# mstarget

Ashita v4 addon that lets Multisend's `[t]` work while Shorthand is loaded. It also runs on CatsEyeXI's VanaCore
client, which loads Ashita addons.

## Why

Multisend's `[t]` sends your main's current target to your other characters as a server id, so they receive a line
like:

```
/ma "Stone II" 16988193
```

Since 5 September 2024 CatsEyeXI ships a custom Shorthand that refuses actions on mobs by their mob id, so those lines
fail with `...A command error occurred.` The server's own advice is to unload Shorthand to use `[t]`. mstarget is the
other way round: Shorthand stays loaded, and each receiving character targets that mob and runs the line again with
`<t>`.

## Safeguards

- **The main must target the mob.** Mobs can't be targeted by typing a mob id.
- **Only Multisend's lines are rewritten.** A mob id typed into the chat box (or a macro) on a receiving character is
  left alone, and Shorthand refuses it as usual.
- **Mob ids can't be sent by hand.** On the sending character, a typed or macro Multisend line that ends in a mob id
  (`/mss /ma "Stone II" 16988193`) is stopped before it goes out. Only `[t]`, filled in from a target you picked
  yourself, gets through. This check is always on.
- **Your target only moves for mobs.** A line aimed at you or a party or alliance member by server id (SidekickCP
  sends its heals and buffs that way) is run with `<me>`, `<p1>`-`<p5>` or `<a10>`-`<a25>` instead, so your target
  stays on the mob. A line another addon already took (SidekickCP holding it until your cast lands) is left alone.
- **Not for claiming NMs.** CatsEyeXI's rules forbid claiming with Shorthand or anything that acts on a mob without
  manually targeting it. Turn mstarget off at NM camps.

## Install

Download `mstarget-v<version>.zip` from the
[latest release](https://github.com/Benthere407/mstarget/releases/latest) (not "Source code") and unzip it into your
addons folder, so that `mstarget.lua` ends up in:

| Client | Folder |
|--------|--------|
| Ashita v4 | `Ashita\addons\mstarget\` |
| CatsEyeXI VanaCore | `VanaCore\addons\ashita\mstarget\` |

Then on **every** character, the main included:

```
/addon load mstarget
```

To load it at startup, add that line to your `scripts\default.txt`, after `/load multisend`.

## Use

Your macros stay as they are:

```
/mss /ma "Stone II" [t] <wait5>
```

| Command | What it does |
|---------|--------------|
| `/mstarget` | Turns the rewriting on or off |
| `/mstarget on` / `/mstarget off` | Turns it on / off (the mob-id send check stays on) |
| `/mstarget debug` | Prints each line it rewrites |

It rewrites `/ma`, `/magic`, `/ja`, `/jobability`, `/pet`, `/ws`, `/weaponskill`, `/i`, `/item`, `/ra`, `/range`,
`/shoot`, `/throw`, `/a`, `/attack`, `/ta` and `/target`.

| Message | Meaning |
|---------|---------|
| `mstarget: 16988193 is not in range here.` | The alt doesn't see that mob; nothing is done |
| `mstarget: not sent. Use [t] ...` | A hand-typed mob id was blocked on the sender |

## Requirements

- Ashita v4, or CatsEyeXI's VanaCore client
- The Multisend plugin (`/load multisend`) on every character
- Shorthand is optional: mstarget does nothing harmful without it

## Check the mob-id block

Whether the sending-side check runs before Multisend sends the line depends on the order the client hands commands to
plugins and addons. Test it once on the main:

```
/mss /ma "Stone II" 12345678
```

You should see `mstarget: not sent...` and nothing should happen on the alts. If an alt reacts, the check isn't
working on your client: open an issue.

## Status

Version 1.4: ids of you and your party or alliance no longer move your target (1.3 left it stuck on you while
SidekickCP was loaded). 1.3 ported it to Ashita v4's API (`ashita.events`, `AshitaCore`). Version 1.2 (VanaCore's own
API) was tested on an LSB test server; 1.3 and 1.4 have not been tested in game yet.
