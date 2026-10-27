# The Price of Tomorrow — Stage 18 CLOSED PLAYTEST

**This is an unfinished prototype, NOT a commercial game release.**
You can play existing economic, civic and social simulation systems, but
graphics, controller support, art direction and balance are not approved.

## Run
**Windows x86_64:** Extract the entire Windows ZIP. Double-click
`ThePriceOfTomorrow.exe`; keep `ThePriceOfTomorrow.pck` beside it.
The build is **unsigned**. Do not disable security software or circumvent
workplace security policies to run it.

**Linux x86_64:** Extract the entire Linux ZIP. Run
`chmod +x ThePriceOfTomorrow.x86_64` and start that executable from a
graphical desktop. Both the executable and matching `.pck` must remain
together.

Start a new life on the native opening screen, then enter Old Market via
the City tab and Explore. Windows/desktop GPU compatibility has NOT been
established just because CI can render using software Mesa.

## Native 3D controls
WASD or arrows move; **left-click outdoor walkable ground to walk there, or click a visible person to physically approach them**\n(no auto-interactions). Any keyboard/stick movement cancels the highlighted\nwalking route. Buildings/blocked ground cannot be selected, and interiors\nremain manually navigated. Shift runs, Q/R or right-drag changes camera angle;
mouse wheel changes zoom. **Interact** acts near people or entrances.
The **Advance week** button now opens a Stage 19 review. Read the estimated\nhousehold bill and debt interest, then choose **Not yet** or explicitly\n**Accept and begin next week**. The following receipt shows actual\ncash, debt and household charges; forecasts are never guaranteed.\n\n**F2** optional Life Threads, **F3** graphics, **F4** witnessed NPC City Echoes,
**F5** optional FPS recorder, **F6** reduced motion, and **F7** locally
recorded voluntary playtest diagnostics.

## Stage 18: offline human feedback form and safe sharing
After a real physical PC play session, open the included
`STAGE18_OFFLINE_FEEDBACK.html` file in your normal browser. The page
works offline and exports a JSON feedback file only when you choose
**Export JSON to my device**. It does not transmit or auto-upload any data.
The developer can review that file locally using:
`python3 release/stage18_triage.py feedback1.json feedback2.json --out local-summary.json`
Do not submit a form you did not actually test. Before sharing, inspect
for accidental personal information (including free-text issue details).
The automatic summary strips all issue descriptions, machine details and
local filenames, but does not independently verify who tested anything.

## Human testing protocol (target 30–60 minutes)
Begin with no imported saves. Walk and interact with two distinct NPCs;
return after a week. Purchase/sell stock and record how profit compares
with weekly household bills. Apply for actual work and complete a paid
shift. Visit Civic Square, gather signatures, file a petition, and see
the eventual council reply; evaluate the wait and household costs. Visit
the Learning Centre and compare learning time/fees with career prospects.
Use all three graphics presets and confirm save/quit/reload. Note which
decisions felt compelling versus confusing, and whether setbacks arose
from actual systems rather than scripted moral judgment.

## Local privacy and voluntary performance diagnostics
F5 and F7 are **opt-in**. Neither automatically transmits data. The F7
report contains only locally observed duration, action category counts,
sampled frame rates and *not* a player's name, detailed financial record,
NPC utterances, GPS location or contact information. Inspect it before
sharing; feel free to delete it. Avoid using your real name as the game's
protagonist during any public test session.

If you choose to provide feedback, include your OS, optional CPU/GPU,
graphics profile, time played, FPS p10/median, confusing interactions and
a short written enjoyment/clarity assessment. Do not share entire save
files without reviewing them. Only a real human session can validate
gameplay engagement and artistic suitability.

## Binary provenance
`PLAYTEST_BUILD_MANIFEST.json` documents Godot 4.7.2, source commit,
exact file sizes and SHA-256 checksums. Linux CI attempts a clean-folder
startup smoke. Windows executable structure is verified but **it has not
been booted on real Windows hardware**. Both are closed-test packages,
not store-ready builds.


### Stage 22 — real district dayparts and lighting

While exploring one of the three outdoor hubs, select the **Local light** shift
button to cycle **Opening → Midday → Dusk**. The same physical world now
changes directional sun, ambient sky, night-ready window panes and lampposts;
Low graphics omits point lights but preserves visible emissive cues. Return to
the hub to confirm the daypart is remembered. Dusk is not a weekly clock or
an economic wage: the existing Advance week choice is still separate.

Playtest: check late-day legibility on a real monitor, whether any room looks
too dark, how the window glow reads in the environment and actual GPU FPS on
Low/Balanced/High. Software-rendered CI images are not physical PC results.


### Stage 23 — real owned stock rendered in the 3D market

In Old Market, approach the **seller** and actually purchase stock in dialogue. The stall now displays one visible bundle for each real owned unit (up to 24 shown per type, with an exact total label if more). Pay for quality bundles at the **cooperative clerk inside the actual room**; on return, the other display visibly changes. Real sales remove parcels; every fourth week may spoil some unsold everyday bundles. Use **E / gamepad A** at the nearby physical stock audit marker for a free read-only account of holdings, receipts and conditional spoilage exposure. Report misleading layouts, occlusion or unreadable labels on your real screen; software-rendered CI is not real-player hardware approval.


### Stage 24 — Trade with informed consent

At the real outdoor trader or indoor cooperative clerk, select a legitimate
purchase, sale or cooperative action. The market displays a full-screen,
keyboard/controller-accessible **before-trade quote**: current cash, remaining
time, real inventory, exact inflation-adjusted purchasing expense or clearly
uncertain sale volume. **Not yet** costs nothing. **Commit this trade** executes
one canonical paid action and shows your real cash, stock and time changes.
Try to confirm stale prices, move away from the counter, switch a room or
open the week-review modal: no stale merchant quote should execute. Report
accessibility, framing, controller tab-order and economic clarity problems.


### Stage 25 — Public market stall rental (optional, actual weekly obligation)

At Old Market, stand beside your physical stock stall and press **E / A** at
**Manage public market stall lease and weekly rent**. Inspect the displayed
registration fee, indexed weekly rent, cash, goods and outstanding arrears.
Consider paying for a lease, selling owned goods from your occupied stall,
closing it, or settling rent debt. Each commitment shows a separate confirm
screen. **Not yet** must leave money and time unchanged. Weekly rent is in
addition to household costs, even if the player travels to another district.
Two consecutive unpaid rent weeks can terminate occupancy without confiscating
remaining owned bundles, while rent debt survives. Report any sign or UI
visibility issues, balance/fairness concerns and real-PC performance results.
