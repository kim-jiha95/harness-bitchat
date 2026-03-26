# Bitchat — ChatViewModel injection candidates and `.shared` map

A grep-backed snapshot for deciding where to inject dependencies first when running sprint-contract + evaluator workflows.

## 1. ChatViewModel injection candidates (priority)

### P0 — immediate impact on testability and contract verification

| Candidate | Current state | Recommendation |
|-----------|---------------|----------------|
| **UserDefaults** | direct `UserDefaults.standard` usage (`sentReadReceipts`) | inject a store/protocol into `init`; use isolated test stores |
| **NostrRelayManager** | direct `.shared` usage from viewmodel/extensions | inject protocol instance; pass `shared` only at app composition boundary |
| **GeoRelayDirectory** | direct `.shared.closestRelays(...)` usage | inject protocol or closure-based relay lookup |
| **TorManager** | direct `.shared` checks in multiple paths | inject a small tor-state protocol |
| **LocationChannelManager** (`LocationStateManager`) | heavy direct `.shared` access | inject manager protocol into ChatViewModel/CommandProcessor |
| **FavoritesPersistenceService** | widespread direct `.shared` | inject protocol; align with `NostrTransport.Dependencies.live` and `UnifiedPeerService` |
| **NotificationService** | direct `.shared` for permission + local notifications | inject notification boundary protocol |
| **VerificationService** | direct `.shared` parsing/verification | inject protocol for parse/verify seams |

### P1 — coupling and determinism improvements

| Candidate | Current state | Recommendation |
|-----------|---------------|----------------|
| **TransferProgressManager.shared** | publisher subscribed directly | inject publisher/protocol |
| **`UIApplication.shared` / `NSApplication.shared`** | direct foreground checks | inject `isAppActive` closure |
| **Internal assembly in `init`** | builds processor/router/transport internally | move to factory (`ChatViewModelDependencies`) gradually |
| **`DispatchQueue.main.asyncAfter`** | timing delays in runtime paths | introduce scheduler/clock abstraction where tests need determinism |

### P2 — larger refactor tracks

- split ChatViewModel responsibilities into domain coordinators over time
- reduce global singleton usage starting from P0 seams

## 2. App-defined singletons (`static let shared`)

| Type | Definition file |
|------|-----------------|
| `VerificationService` | `Services/VerificationService.swift` |
| `TransferProgressManager` | `Services/TransferProgressManager.swift` |
| `NotificationService` | `Services/NotificationService.swift` |
| `NetworkActivationService` | `Services/NetworkActivationService.swift` |
| `LocationStateManager` | `Services/LocationStateManager.swift` |
| `GeohashPresenceService` | `Services/GeohashPresenceService.swift` |
| `FavoritesPersistenceService` | `Services/FavoritesPersistenceService.swift` |
| `NostrRelayManager` | `Nostr/NostrRelayManager.swift` |
| `GeoRelayDirectory` | `Nostr/GeoRelayDirectory.swift` |
| `WaveformCache` | `Features/voice/Waveform.swift` |
| `VoiceRecorder` | `Features/voice/VoiceRecorder.swift` |
| `VoiceNotePlaybackCoordinator` | `Features/voice/VoiceNotePlaybackController.swift` |
| `NotificationDelegate` | `BitchatApp.swift` |

Local package singletons:

- `TorManager` (`localPackages/Arti/Sources/TorManager.swift`)
- `TorURLSession` (`localPackages/Arti/Sources/TorURLSession.swift`)

## 3. High-frequency `.shared` usage areas

- `LocationChannelManager.shared`
- `FavoritesPersistenceService.shared`
- `NostrRelayManager.shared`
- `GeoRelayDirectory.shared`
- `TorManager.shared`
- `NotificationService.shared`
- `VerificationService.shared`

System-framework wrappers worth considering:

- `UIApplication.shared`
- `NSWorkspace.shared`
- `NSApplication.shared`

## 4. Useful sprint contract test targets

- `swift test --filter GeoRelayDirectoryTests`
- `swift test --filter NostrTransportTests`
- `swift test --filter NostrRelayManagerTests`
- `swift test --filter ChatViewModelTests`
- `swift test --filter CommandProcessorTests`

Use this document as a backlink from sprint contracts when defining DI scope per sprint.
