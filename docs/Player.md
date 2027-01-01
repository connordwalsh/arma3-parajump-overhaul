# Jumper's guide

**Avoid Return to seat in flight.** The cargo transfer can be fatal. Stay standing, or restart the exercise for another pass.

## Before boarding

Confirm the aircraft is the passenger USAF C-130J. Agree on your door, order, calls, light policy and landing area. Equip a main **on your back**. An ordinary bag or an ACE reserve won't qualify. If using a chest system, move your equipment bag to your chest first, check its contents and then put on the main. The addon never issues your kit. The [Altis exercise](Missions.md) does.

## From bench to door

1. Board as cargo. Wait for your aisle to clear. Scroll and select **Stand** with the usual action key, normally the middle mouse button. A short fade may cover the transfer. Your body faces the ramp. Aircraft left is now on your right.
2. Walk with WASD, including sideways and diagonally. The default first-person view keeps the same scale at flying speed when you stand. Keep using your normal zoom controls. Look around with the mouse. By default looking off-axis changes where W takes you. Hold Alt or toggle free look to continue on the body axis while scanning. Turn **Walk in view direction** off for body-relative steps throughout.
3. Walk under your side's overhead cable. Select **Hook On**. Check that a yellow strap runs from the pack to the snap and that **Unhook** becomes available. The line limits your reach. With a short line at the aft cable stop, pushing straight away from the attachment stops you. Step along the limit or back toward the cable to continue. If assigned to the opposite door, unhook before crossing, then hook to the correct cable.
4. Stop just forward of the opening, still facing aft. The jumpmaster stands beyond the opening. Give them room to lean. Wait for the door to open fully and the master to return inside. Red means wait even when your unit uses procedural enforcement.
5. Listen for the call and check the lamp on your side. Read the **upper lens for red** and the **lower lens for green**. Use their position under night vision. An open door alone does not mean go. In **deliberate mode** (default), approach a green door normally. If already waiting there, release movement and take a fresh step aft or toward the opening. You can stay facing aft. You turn outward during departure.

In **immediate mode**, a hooked jumper waiting at the first mark can leave as soon as the signal and path allow. Stay back until ready. In **manual mode**, select **Jump** on the wheel or press Ctrl + Shift + ↓. The manual action is also available in automatic modes. A crew may enforce red or use procedural discipline. Automatic departures always require green, an open door, a clear path and your original hooked main.

## Freefall and landing

A hooked exit with the same eligible main arms one automatic opening request, normally 2.4 seconds after separation. A prior manual deployment into a canopy cancels that request. Changing or losing the main invalidates it. **An unhooked jump gets no automatic opening from this addon.**

Your first-person view lowers during the exit. You may still see a distinct change in height when native freefall takes over. Third person can put the camera near the floor inside the cabin, followed by a jump upward on exit. Include the door, view mode and direction of the movement if you report this. Someone watching from the cabin may see a delayed position change. Check that you actually entered the expected canopy. If you have no canopy, use the normal game or provider deployment controls. Fly the canopy using its own controls, land clear of other jumpers and check your weapon, chest load and reserve. A spent main may be gone. Fit a fresh one before a new jump.

## If an action is missing

| Symptom | Check |
|---|---|
| No Stand | Correct aircraft and passenger seat, clear aisle, active addon on all peers. Pilot and turret seats do not count. |
| No Hook On | Check the physical main, loaded provider and cable reach. Move closer under your cable and away from the centreline. |
| Can't advance | Look for another body, a bench or the end of the line. Turn your view along the aisle or use free look for body-relative motion. |
| No Jump | Check altitude off the ground, correct side, first position, fully open door, clear brace, current release policy and a valid hook if fitted. |
| Wrong pack in the drill | Check the selected parameter and [provider table](Compatibility.md). Missing training equipment can fall back to vanilla. |

See [bindings and options](Administration.md) and [known limits](Testing.md).

## Assistance on red

By default, inspect the worn pack and yellow line and confirm that **Unhook** is available. On servers that enable **Cabin checks**, stand, stop near the appropriate line and choose **Check my main and line**. The report shows your main and connected side. **None equipped** means the backpack slot is empty. **Unsupported pack** means the item on your back is not a recognized main. Equip the intended main before hooking on. Hooking on, unhooking, adding, removing or replacing a pack during the check cancels it. Repeat it when you’re ready. Choose **Cancel inspection** to stop it yourself.

If you stand still with your hands free, your character reaches up with the left hand and gives the harness a short pull. Other players can see this motion if they have it enabled. The report stays on your screen. Moving can stop the gesture. You can still walk, call a stop or jump. A shoulder movement alone never certifies equipment.

A completed check appears near the lower centre of your screen for about four seconds. It takes no input. A new check, a change of pack or line, or leaving the cabin clears it. If the map, a menu or a hidden HUD interrupts the view, return to the cabin view and check again. Other mission hints can still appear.

A short notice higher up tells you why an action was refused or when safety offers help. It clears on its own after about three seconds. The action menu is where you accept or decline an offer. The notice timing does not set your reply window. If your equipment changes, check the menu again. Turn off **Explain blocked actions** for a generic refusal or **Show feedback** to silence these notices.

A server can enable one optional safety assistant per aircraft. To volunteer, stand as an unhooked ordinary passenger, choose **Assist as safety**, and stay on the jumper’s side within 1.65 m. Use **Check nearest jumper** before offering help. With a red light, choose **Offer help with static line**. This asks to connect an unhooked jumper or disconnect a hooked one. Confirm the person and side over voice. No one can use the offer to change your line on their own.

As the recipient, read the specific action, then accept or decline from your own wheel. An unanswered offer expires after ten seconds. Moving away, changing sides, losing the role, starting another trip or going green cancels it. If you take off your main or replace it, even with another of the same type, check the pack again and ask the assistant for a fresh offer. A reply to the old offer cannot attach the new pack. While assisting, stay clear of the exit. Choose **End safety duty** before returning to the stick. A safety assistant never leaves automatically.

## Checking your harness and hearing commands

Use the wheel to confirm that **Unhook** is available after connecting. A team member who can see you should see the worn main and the yellow line. If a seated observer cannot see the jumper, confirm status by voice. Do not take silence or a missing visual as permission to jump.

Under **Options → Addon Options → Static Line → Presentation**, turn **Equipment movements** off to hide the shoulder pull and the overhead reach when hooking and unhooking. This affects your view of everyone, including yourself. Lower **Equipment and deck volume** for quieter snaps and boot contact. Lower **Open-door airflow** if it interferes with a command. Set either volume to zero to mute that layer. These local adjustments leave your actions, aircraft sounds and radio preferences alone.

## When your kit or position changes

Changing to another main breaks the original hookup, even if the two packs look identical. Stay clear of the exit. Confirm your main, move under the correct cable and use **Hook On** again. In immediate mode, reconnecting at a clear green exit can start a departure. Remember that a manual jump without a hookup has no automatic deployment from this mod.

A warning about the gap between jumpers means the previous departure is still within the interval set for your door. Wait for that interval and follow your jumpmaster. If another person blocks the lean, leave the space beside the frame clear. The first jumper can remain at the normal waiting mark.

**Show feedback** controls short action messages. For less detail, leave it enabled and turn off **Explain blocked actions**. Repeating the same unsuccessful action within two seconds does not repeat the same hint. The menu still hides unavailable actions. Keep avoiding **Return to seat** in flight.
