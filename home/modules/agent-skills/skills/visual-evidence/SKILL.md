---
name: visual-evidence
description: Tests visual workflows in isolated environments, records real interactions, and publishes viewable evidence to Shared. Use when asked for visual end-to-end tests, VM recordings, video proof, or to share UI test evidence.
---

# Visual Evidence

## Scope and safety

- Identify the real surface, user interactions, expected visible states, and failure/recovery paths. Test the actual application, not a recreated mockup. State which external services are real or simulated.
- Prefer existing project test infrastructure. For desktop/Wayland workflows, use a disposable VM or isolated compositor; for web, use an isolated browser session. Never disturb the user's existing desktop or navigate a borrowed tab without permission.
- Honor hardware and network constraints. When real devices are excluded, use virtual devices and deterministic inputs; verify actual data crosses the boundary, not merely that services started. Never capture secrets or private user data.

## Exercise and record

1. Launch the real application in the isolated environment and check readiness. Use the actual input path and bindings where feasible. Cover the requested success and error/recovery transitions.
2. Record the compositor or browser surface during the real interaction. For Wayland, `wf-recorder -f /path/workflow.mp4 -c libx264 -r 15` can record the guest output; stop it gracefully and wait for the encoder to finalize. Use `ffprobe` to verify the video is decodable and has a nonzero duration and expected dimensions.
3. Assert observable behavior independently of the recording: state transitions, data received by the destination, and output presented to the user. If checking transparency or disappearance, compare actual composited pixels or screenshots at the relevant points; do not infer transparency merely from CSS or a healthy process.
4. Inspect representative video frames or play the video. Capture enough time around each state to be understandable. Preserve failures and diagnostics rather than reporting a partial run as a pass.

For NixOS VM tests, use the existing test driver where possible. The test runs in a separate guest; no host configuration activation is required. Nix flake source snapshots omit untracked files, so account for new test inputs explicitly without staging unrelated changes. `machine.copy_from_vm` copies into a destination directory, not a file path. Avoid requiring real GPU acceleration in hardware-free tests.

## Publish to Shared

- Read `skill://shared-sites` before deploying. Shared is unauthenticated and trusted-network only; inspect the recording for secrets and private material before upload. Do not publish sensitive evidence.
- Check the proposed site name is unused, or use a unique test-specific name. Never force an overwrite or replace an existing site without authorization. Put an HTML page and video in a temporary directory, with a native `<video controls playsinline>` element, a direct download link, and brief truthful context identifying fixtures and limitations.
- Run `shared deploy <directory> --name <site-name>` and use the returned URL. The server may serve HTTP rather than HTTPS; use the URL returned by the command.
- Verify the deployed page in an actual browser, including video load and playback, and verify the video URL is reachable. Report the link, what ran and passed, what was simulated, and any checks that were not performed. Do not call a failed or incomplete run a success.
