# Roadmap

1. Repository structure, preflight, manifests, tests and CI definition.
2. Vanilla Hyprland, Noctalia, greetd + Noctalia Greeter, native Polkit agent.
3. Strata, Alacritty, Brave Stable policies, LazyVim.
4. Hardware, audio, network, Bluetooth, portals, power and desktop integration.
5. Security/privacy hardening: firewall, privileges, service audit, integrity.
6. Reproducibility, updates, recovery and verified one-command release bootstrap.
7. Fresh Arch VM and physical hardware testing.
8. Public stable v1.0.0 release.

Phase 1 local validation passed. Phase 2 implements the partial desktop installer; fresh VM validation is pending.
Do not mark a phase complete until its acceptance tests pass.

Phase 3 application modules are implemented; source review pins are recorded; native installation and runtime acceptance remain pending.

Phase 4 hardware and service modules implemented; native hardware and VM acceptance pending.

Phase 5 security baseline implemented; native firewall and privilege audit acceptance pending.
Phase 6 combined workflow, inventory, restricted Brave build, updates and development signing implemented. Native installation, update and recovery tests, full dependency locks and release trust setup remain open.

Phase 7 acceptance protocol and post-reboot smoke checks added. Native VM and
physical hardware results are not yet recorded. Do not promote to stable.
