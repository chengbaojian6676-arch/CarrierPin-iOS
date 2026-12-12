# CarrierLab + Singtel PNR experiment

This source build adds an explicit opt-in toggle on the Installation screen for CarrierLab.
When enabled, the app extracts the matching `SingTel_sg.bundle` from the same pinned catalog,
checks that both bundles have the same version, copies only
`PhoneNumberRegistrationGatewayAddress` into CarrierLab's `carrier.plist`, and then uses the
existing installation transport. CarrierLab's other settings (including SA/VoNR fields) and
all other package files are preserved byte-for-byte.

## Verified source metadata

The included catalog metadata reports the following for the iOS 27.2.1 / Carrier bundle 73.0
family `ios2721-v63`, including the V64 board override:

- SingTel_sg 73.0: `PhoneNumberRegistrationGatewayAddress` contains ten values
  `+447937985220` through `+447937985229`.
- CarrierLab 73.0: the field is absent in the capability extraction.
- Both profiles expose a V64 board override in the same catalog family.

This confirms the source and target metadata for 73.0. It does not establish that those values
are the active PNR endpoint selected by Apple's preflight service on a live device.

## Important signature limitation

The patch deliberately leaves `signatures/*` untouched and does not fabricate an Apple
signature. Changing `carrier.plist` means the original signature material no longer authenticates
the modified content. The app can attempt to submit the experimental IPCC, but iOS may reject
it, discard the modified bundle, or ignore the PNR field. A successful transfer is not proof
that CommCenter loaded it. Verify the active carrier bundle and iMessage/FaceTime activation
on-device before treating the experiment as successful.

This is an experimental test path, not a production-ready signed IPCC. The app toggle is off by
default and affects only an explicitly selected CarrierLab profile.
