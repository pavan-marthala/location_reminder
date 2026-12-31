# Proposal

## Why

The alarm screen is inconsistent: sometimes it opens, sometimes it opens late or not at all, and the sound sometimes plays and sometimes does not. The code shows the tone is started only when the alarm page opens, and the page cancels the notification before its own tone starts. If the page is late or fails, the only sound left is the one-shot notification, or silence. The tone service also trusts a cached "playing" flag that can go stale.

## What Changes

- The alarm page starts the looping tone first and cancels the notification after, so there is no gap with silence.
- The tone service checks the real player state before starting, not a cached flag.
- Tone failures are logged with an `[ALARM]` tag so repro logs show what happened.

## Capabilities

### New Capabilities
- `alarm-playback`: an alarm sounds continuously from when it triggers until the user dismisses or snoozes it.

### Modified Capabilities
<!-- None. -->

## Impact

- `lib/features/reminders/presentation/pages/alarm_page.dart`: order of tone start and notification cancel.
- `lib/core/services/alarm_service.dart`: playback guard and failure logging.
- Not yet addressed: alarm screen opening from every trigger path, and the single-source tone decision.
