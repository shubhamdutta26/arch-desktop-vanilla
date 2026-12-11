# Roadmap

The combined vanilla installer and optional personal profile are implemented.
A fresh personal installation has been reported working on physical hardware.
The current version is v0.7.0-dev. Personal appearance development is in
progress; release verification remains required.

## Release checks

See [release readiness](docs/RELEASE.md) for evidence and remaining gates and
[native acceptance](docs/ACCEPTANCE.md) for the full test matrix.

## Personal desktop appearance

- [x] Phase 1 — Strata integration
- [x] Phase 2 — Personalized keymap
- [ ] Phase 3.1 — Noctalia top bar (initial implementation; native acceptance pending)
- [ ] Phase 3.2 — Typography
- [ ] Phase 3.3 — Themes and application synchronization
- [ ] Phase 3.4 — Wallpapers
- [ ] Phase 3.5 — Window decorations
- [x] Phase 3.6 — Animations
- [ ] Phase 3.7 — Desktop components
- [ ] Phase 3.8 — Login screen
- [ ] Phase 3.9 — Personalization management
- [ ] Phase 3.10 — Testing and cleanup

Keep vanilla defaults unchanged and complete native acceptance before marking a phase done.

## After release

- Maintain reviewed upstream pins and verify compatibility after Arch updates.
- Expand hardware support only with native test evidence.
