# Verification record

**PeerTubeVR 0.1.0 · 12 December 2026 · Local developer preview**

## Coverage

| Area | Observed result |
| --- | --- |
| Rust core | Release unit tests passed. Cases include altered ciphertext, wrong stream, altered signed grant, duplicate and conflicting settlement, overdraft, self-payment, monthly limit, restart persistence, cumulative allocation and attempted over-allocation. |
| Local swarm | Four distinct local processes, a publisher, relay and two viewers, passed over loopback QUIC. The two viewers had to go through the relay. FFmpeg decoded audio and video. The relay earned exactly 483,082 bytes for two deliveries in the recorded run. Re-requesting a fragment did not double-charge. |
| Access and search | Missing bearer token and an admin call with an Origin header were rejected. A one-byte budget failed before payload fetch. Nickname, tag and projection search, exact tag filtering, session closure, stream stop and listing removal passed. |
| Earn now, view later | Restarted the same publisher with new grants disabled. A fresh receiver with zero balance failed to play. The relay raised its allocation twice to the same total. The receiver was credited once and decrypted a later fragment after the relay shut down. The receiver was a separate Rust process modeling the headset. The publisher remained the same. |
| Mac desktop | The UI test rendered the startup, live demo, broadcast, relay and network screens. The demo reached live status. A regression test confirmed exiting stops a synthetic capture started on a pre-existing relay and leaves that relay online. The unpacked app passed code signature verification and its CLI reported 0.1.0. |
| 2D webcam | A simulated 4:3 source followed the Mac camera command path through FFmpeg, a second node and decoding. The received 1280 × 720 video had 160-pixel bars on both sides and no audio track. Capture consent, device list parsing and flat layout checks passed. No physical camera or microphone was opened. |
| Virtual LAN | Two Linux x64 containers with separate addresses discovered each other using mDNS without manual peers. Both advertised flat video and received the other’s initialization and media bytes intact while still broadcasting. Both listings disappeared on stop. The camera inputs used host-generated HLS fixtures. |
| Browser | Chrome with a temporary profile played actual locally streamed 2D, 360° mono, 180° mono and 180° L/R stereo test feeds. The test exercised dragging, recenter, advancing video time and Stop, and checked WebGL errors. Stereo uses the left eye on desktop. It did not measure headset depth. |
| Linux x64 | Desktop and both console binaries built. CLI and relay ran in an isolated x64 Debian Bookworm container on the Mac, with external networking disabled. Identity, nickname, QUIC peer connection, relay mode and shutdown passed. No Linux graphical session was tested. |
| Windows x64 | GUI and console PE binaries built. Headers and DLL imports inspected. No Windows runtime test. |
| Meta Quest | Gradle assembled a debug APK. APK signature verification passed and the ARM64 Rust library was present. No installation or physical headset test. |
| Static site | Verified relative file links, four download links, offline loading and page width at six viewports between 320 and 1440 pixels. All entries in SHA256SUMS passed. |

## Short relay benchmark

Run `PTVR_ENCODER=videotoolbox python3 -B tests/benchmark.py` from the node repository after building release binaries. The recorded run used Apple silicon, macOS 27.0.1, FFmpeg 8.1, VideoToolbox, a synthetic 3840 × 1920 image at 30 fps, a 12 Mbps target and 50 Mbps upload limits. Two local viewer processes requested the same ten consecutive two-second media fragments concurrently through one local relay.

| Measurement | Result |
| --- | ---: |
| Encoded payload rate for one copy | 8.443 Mbps |
| Broadcast command to first decrypted fragment for both viewers | 8.48 s |
| Median time for both copies of one fragment, including key release | 1.111 s |
| Slowest pair of ten | 1.250 s |
| Relay upstream payload | 21,110,153 bytes |
| Relay forwarded payload | 42,220,306 bytes |
| Seller earnings excluding initialization and encryption overhead | 42,217,294 bytes |
| Cache hits including initialization | 11 |
| Relay resident memory, one sample before viewers joined | 12.6 MiB |
| Largest of ten post-delivery resident memory samples | 52.7 MiB |

The byte totals demonstrate cache reuse on one machine. Timing starts after process setup and includes a three-fragment startup threshold. First decrypted media precedes decoder and display latency. The benchmark decodes the first fragment using FFmpeg. It does not render continuously, measure total network traffic or establish sustained capacity on a home uplink. The memory samples can miss peaks.

## Remaining release checks

- Exercise real laptop webcams, stitched cameras and microphones, FFmpeg hardware backends, VLC, FFplay, Safari, native Windows and Linux GUI sessions and a Quest 3 or 3S. Check audio sync, stereo eye order, recentering, device permissions and lifecycle.
- Exercise multiple physical networks, NAT traversal, churn, packet loss, many viewers, sustained bitrate, storage growth, power consumption and thermal limits.
- The balance system trusts one publisher at a time. Test grants, identity creation and collusion prevent a production-wide contribution guarantee. Define issuance, cross-publisher settlement, recovery and revocation before treating credits as scarce.
- Review untrusted peer messages, decoding isolation, key storage, resource exhaustion, rate accounting, dependency licensing, signing and updates. The reviewed desktop and node pass strict Clippy checks. A local allowance covers generated code from libp2p’s NetworkBehaviour derive macro.
