# ConnectionLab

**What happens when you tap Disconnect and the old Bluetooth connection finishes anyway?**

Reproduce a late callback without a radio, a timer or an unreliable test. This Swift package models one link and prints the same event stream through two implementations.

```sh
swift run race
swift run race +A - ok1
swift run race +A +A ok2 end1
swift test
```

| Event | Naive client | Guarded client | Guarded action |
| --- | --- | --- | --- |
| +A | pending A | pending A | open #1 |
| - | idle | idle | cancel #1 |
| +B | pending B | pending B | open #2 |
| ok2 | online B | online B | — |
| ok1 | online A | **online B** | close #1 |

## Replay your own sequence

Use `+name` to start a numbered attempt, `-` to disconnect, `okN` for a successful open and `endN` for failure or link loss. The CLI delivers callbacks in exactly the order you supply. Tests enumerate all six success orders for three attempts, including two connections to the same device.

## Why cancellation alone fails

A transport can deliver a success after you requested cancellation. Ignoring that callback leaves a live resource behind. The reducer returns a close effect for the stale handle while preserving the current connection. Device names alone cannot distinguish a retry from its predecessor.

Use one Link per driver lifetime, isolated on an actor. Store the returned attempt alongside the transport handle. Apply state changes before awaiting effects and make close idempotent. A real Core Bluetooth adapter may reuse its peripheral object across attempts. In that case serialize teardown before reusing it. Closing by peripheral name could kill the new connection.

Swift 6 · macOS 13+ demo · iOS 16+ library. Transport simulation only.
