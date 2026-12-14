# Verification record

**Pepper Tube VR 0.1.0 · 13 December 2026 · Local developer preview**

## Coverage

| Area | Observed result |
| --- | --- |
| Pepper Tube VR upgrade | A previous Mac build created a temporary profile. The updated CLI contacted the running node and the renamed relay reopened the same wallet, nickname and credit after restart. A clean installation selected the new default path. The Mac UI displayed the full name at 790 × 580. The Linux CLI and `peppertubevr-node` connected over loopback in an offline container. |
| Network tab | The Mac test build displayed three connected devices and ran a speed test against one temporary peer. The results fit at 790 × 580. Disconnect cleared the rates and the last test. Reconnecting without a peer showed discovery instructions. The previous and current builds saw each other’s LAN broadcasts and the older device was excluded from speed testing. |
| Peer speed test | Two Linux containers discovered one another over mDNS and measured upload, download and response time before either started a stream. Local tests covered an absent peer, connection loss, cooldown, mismatched responses and expiration. Metered loopback recorded 250 KB each way per device and left video credit unchanged. A monthly limit below 500 KB at either end prevented the test. These measurements do not establish real Wi-Fi or internet speed. |
| Rust core | Release unit tests passed. Cases include upgrading the old credit schema, preventing spent earnings from being allocated, scoping later earnings to the original publisher, a simulated stalled camera listing, altered ciphertext, wrong stream, altered signed grant, duplicate and conflicting settlement, overdraft, self-payment, monthly limit, restart persistence, cumulative allocation and attempted over-allocation. |
| Local swarm | Four distinct local processes, a publisher, relay and two viewers, passed over loopback QUIC. The two viewers had to go through the relay. FFmpeg decoded audio and video. The relay earned exactly the sum of both media deliveries. Re-requesting a fragment did not double-charge. |
| Access and search | Missing bearer token and an admin call with an Origin header were rejected. A one-byte budget blocked new metered payloads before fetching. An already paid fragment could be replayed in a new one-byte session. A refused grant left the session limit unchanged. A stale stop command could not stop a replacement broadcast. Nickname, tag and projection search, exact tag filtering, session closure, stream stop and listing removal passed. |
| Earn now, view later | Restarted the same publisher with new grants disabled. A fresh receiver with zero balance failed to play. The relay raised its allocation twice to the same total. The receiver was credited once and decrypted a later fragment after the relay shut down. The receiver was a separate Rust process modeling the headset. The publisher remained the same. |
| Mac desktop | The UI test rendered the Watch grid with three synthetic streams, recent JPEG previews and the 1 GB balance. It also exercised playback, Broadcast, relay details and Network. Synthetic pointer events checked clicking both the title and preview and toggling Relay on and off. A regression test confirmed exiting stops a synthetic capture started on a pre-existing relay and leaves that relay online. The unpacked app passed code signature verification and its CLI reported 0.1.0. |
| 2D webcam | A simulated 4:3 source followed the Mac camera command path through FFmpeg, a second node and decoding. The received 1280 × 720 video had 160-pixel bars on both sides and no audio track. Capture consent, device list parsing and flat layout checks passed. No physical camera or microphone was opened. |
| Automatic camera format | Simulated device inputs and metadata on macOS exercised flat, 360° mono, 180° mono, 180° stereo and a failed video probe. Two loopback nodes verified the signed listing, the playback format and the encoded dimensions. Device-specific VR behavior still needs physical testing. |
| LAN and internet accounting | A loopback test fetched a signed still through a relay, played through one-byte limits and selected a direct path after the relay paused. With a second, metered route, a free session refused to switch to spending when its LAN route disappeared. Metered loopback tests verified one allowance across two publishers and restarts. A stale LAN selection with zero spend was refused without replacing the existing session. A remote source behind a local relay charged the viewer once and paid the publisher. A repeat search omitted the JPEG when the client already held its signed frame. No real public internet test. |
| Virtual LAN | Two Linux x64 containers with separate addresses discovered each other using mDNS without manual peers. Both advertised flat video and received the other’s initialization and media bytes intact while still broadcasting. Both containers had zero credit and one-byte monthly and session limits. LAN traffic appeared outside the metered counters. Both listings disappeared on stop. The camera inputs used host-generated HLS fixtures. |
| In-app playback | The Mac app rendered a moving 360° test pattern inside Watch. With two disposable profiles, the embedded decoder advanced through 140 frames each of a silent 2D feed, mono 180°, stereo 180° and mono 360°. The test sampled decoded sound for all panoramas, checked that the silent source stayed silent, attached to a CLI session and confirmed closure. The node rejected the old browser route and an outdated session close request. |
| Linux x64 | Desktop and both console binaries built. CLI and relay ran in an isolated x64 Debian Bookworm container on the Mac, with external networking disabled. Identity, nickname, QUIC peer connection, relay mode and shutdown passed. No Linux graphical session was tested. |
| Windows x64 | GUI and console PE binaries built. Headers and DLL imports inspected. No Windows runtime test. |
| Meta Quest | Gradle assembled a debug APK. APK signature verification passed and the ARM64 Rust library was present. No installation or physical headset test. |
| Static site | Verified relative file links, four download links, offline loading and page width at six viewports between 320 and 1440 pixels. All entries in SHA256SUMS passed. |

## Short relay benchmark

Run `PTVR_ENCODER=videotoolbox python3 -B tests/benchmark.py` from the node repository after building release binaries. The recorded run used Apple silicon, macOS 27.0.1, FFmpeg 8.1, VideoToolbox, a synthetic 3840 × 1920 image at 30 fps, a 12 Mbps target and 50 Mbps upload limits. Two local viewer processes requested the same ten consecutive two-second media fragments concurrently through one local relay.

| Measurement | Result |
| --- | ---: |
| Encoded payload rate for one copy | 8.442 Mbps |
| Broadcast command to first decrypted fragment for both viewers | 8.30 s |
| Median time for both copies of one fragment, including key release | 1.103 s |
| Slowest pair of ten | 1.126 s |
| Relay upstream payload | 21,107,254 bytes |
| Relay forwarded payload | 42,214,508 bytes |
| Seller earnings excluding initialization and encryption overhead | 42,211,496 bytes |
| Cache hits including initialization | 11 |
| Relay resident memory, one sample before viewers joined | 13.1 MiB |
| Largest of ten post-delivery resident memory samples | 51.9 MiB |

These measurements come from the standalone run. A second run during concurrent builds and playback tests had a median of 1.219 s and a maximum of 2.432 s, with two deliveries slower than the two-second fragment duration. Both runs had the same cache hits and byte totals.

The byte totals demonstrate cache reuse on one machine. Timing starts after process setup and includes a three-fragment startup threshold. First decrypted media precedes decoder and display latency. The benchmark decodes the first fragment using FFmpeg. It does not render continuously, measure total network traffic or establish sustained capacity on a home uplink. The memory samples can miss peaks.

## Remaining release checks

- Exercise real laptop webcams, stitched cameras and microphones, FFmpeg hardware backends, native Windows and Linux GUI sessions and a Quest 3 or 3S. Check audio sync, stereo eye order, recentering, device permissions and lifecycle.
- Exercise multiple physical networks, NAT traversal, churn, packet loss, many viewers, sustained bitrate, storage growth, power consumption and thermal limits.
- The balance system trusts one publisher at a time. Test grants, identity creation and collusion prevent a production-wide contribution guarantee. Define issuance, cross-publisher settlement, recovery and revocation before treating credits as scarce.
- Review untrusted peer messages, decoding isolation, key storage, resource exhaustion, rate accounting, dependency licensing, signing and updates. The reviewed desktop and node pass strict Clippy checks. A local allowance covers generated code from libp2p’s NetworkBehaviour derive macro.
