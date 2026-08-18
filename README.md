# AudioDelayPOC

## Purpose
Build a native UIKit application to investigate real-time microphone monitoring with adjustable delay and Bluetooth routing behavior. This repository serves as a technical Proof of Concept demonstrating the underlying mechanics of `AVAudioSession`, `AVAudioEngine`, and iOS audio routing limitations.

## Technical Goals
- **Real-time Delay**: Test the capability to monitor the microphone with an adjustable delay in real time using `AVAudioEngine`.
- **Bluetooth Routing Behavior**: Understand how iOS manages Bluetooth headsets, external speakers, and playback vs record states.
- **Mix With Others**: Ensure that other applications can continue playing background audio using `.mixWithOthers`.
- **Audio Session Dynamics**: Inspect what happens when microphone capture begins, how the iOS audio route changes in response to session reconfiguration, and log all disruptions.

## Architecture
This POC adheres to modern UIKit best practices:
- **MVVM**: Separation of concerns using `DelayViewController` and `DelayViewModel`.
- **Programmatic UI**: No Storyboards. Layout relies entirely on `SnapKit`.
- **Dependency Injection**: Minimal coupling between UI and Core managers.
- **Core Components**:
  - `PermissionManager`: Handles privacy requests for microphone access.
  - `AudioSessionManager`: Configures `AVAudioSession` options and broadcasts routing notifications.
  - `AudioEngineManager`: Configures the `AVAudioEngine` node graph.
  - `RouteLogger`: Logs every route change, interruption, and diagnostic event for deep inspection.

## How AVAudioSession is Configured
The session is primarily configured for `.playAndRecord`. We expose UI options to swap between categories, modes, and options to observe differences:

### Category
- `.playAndRecord`: Essential for microphone input. By default, this routes audio to the receiver (earpiece) to avoid feedback, which is why `.defaultToSpeaker` is necessary if we want output from the bottom speakers.
- `.playback`: Used to verify pure output paths. Microphone input is disabled in this category.

### Options
- `.mixWithOthers`: Allows other background audio apps (like Music or Spotify) to continue playing when our app activates its audio session.
- `.defaultToSpeaker`: Directs audio to the built-in bottom speaker instead of the top receiver when recording.
- `.allowBluetooth`: Allows routing to Bluetooth Hands-Free Profile (HFP) devices.
- `.allowBluetoothA2DP`: Allows higher quality audio output over Advanced Audio Distribution Profile (A2DP). A2DP does not support microphone input.

## How AVAudioEngine Works
1. **Input Node**: `engine.inputNode` taps into the microphone.
2. **Delay Node**: An `AVAudioUnitDelay` sits in the middle. We adjust `delayTime` dynamically via the UI (0 to 12 seconds). `wetDryMix` is set to 100% so only the delayed signal is passed through.
3. **Output Node**: `engine.mainMixerNode` sends the final processed buffer to the active audio route.

## Bluetooth Routing Investigation
- **HFP (Hands-Free Profile)**: Low bandwidth, low latency, bidirectional (supports mic). Selected automatically when `.playAndRecord` and `.allowBluetooth` are combined. Audio quality drops significantly.
- **A2DP (Advanced Audio Distribution Profile)**: High bandwidth, high latency, unidirectional (output only). If you use `.allowBluetoothA2DP` with `.playAndRecord`, iOS will try to route playback to the A2DP device. However, since A2DP cannot send microphone input, the device will fall back to its internal microphone (or fail).
- **Speaker Fallback**: iOS sometimes routes audio back to the built-in speaker when a Bluetooth device is disconnected, or if the current session category does not support the connected device's profile capabilities.

## Current Findings
- **Latency**: There is an inherent latency in `AVAudioEngine` due to hardware buffer sizes. Attempting 0.0s delay still results in a few milliseconds of delay (often perceived as a slight echo or phase issue).
- **HFP Quality**: Utilizing AirPods as a microphone degrades the playback quality for the entire system because iOS drops the Bluetooth link to HFP mode.

## Known iOS Limitations
- You cannot forcefully override a user's route (e.g. force play through speakers while headphones are plugged in) natively without using low-level Core Audio property overrides, which are generally discouraged and unreliable.
- A2DP cannot be used for input. If you need high-quality stereo playback to AirPods while recording, you must record from the iPhone's built-in microphone.

## Testing Checklist
- [ ] Verify `mixWithOthers`: Start a song in Apple Music, open the app, and start listening. Music should not pause.
- [ ] Verify Delay: Set delay to 3 seconds. Speak into the microphone. You should hear yourself 3 seconds later.
- [ ] Bluetooth Switching: Connect AirPods. Observe the log output for `NewDeviceAvailable`. Verify input switches to AirPods.
- [ ] Interruptions: Trigger a phone call while the engine is running and observe the log.

## Devices Tested
- *To be filled during active testing on physical hardware.*

## Things Still Under Investigation
- Granular control over the hardware I/O buffer duration using `setPreferredIOBufferDuration`. 
- Measuring the exact round-trip latency when connecting via AirPlay.

## Future Work
- Add AUv3 plugin support for the delay node.
- Add an equalizer `AVAudioUnitEQ` node to demonstrate filtering out feedback frequencies.
