# Focusa Licensing and Setup Boundary

Focusa is included as an optional architecture layer because it provides Workpoints, trajectory, evidence, recovery, predictions, and metacognition.

The tested local Focusa runtime reports an **evaluation tier** and explicitly warns that evaluation does not permit commercial use. This starter therefore:

- does not redistribute Joshua's Focusa binaries, state, or license;
- does not claim that the public source grants commercial runtime rights;
- requires the partner to confirm appropriate Focusa licensing before using it for revenue-generating business operations;
- installs Focusa only when `--with-focusa-eval` is explicitly requested;
- keeps Pi usable without Focusa if licensing is not yet resolved.

For evaluation, the WSL bootstrap checks out the pinned public tag and builds it locally. The partner must review the current upstream terms and obtain commercial rights from the Focusa publisher before commercial use.

No Focusa work loop is automatically enabled. The local daemon binds to loopback and operator steering remains authoritative.
