## Status

Environment constraints for this run:

- Repository is empty (only `.gitkeep`).
- External git clone access to Arti upstream is blocked from this container.

To still provide a useful deliverable, this commit includes:

- a Docker-based build scaffold expecting an `arti-src/` checkout,
- an evaluation script matching the requested test scenarios,
- implementation notes and a patch scaffold for enabling Unix sockets.

Once Arti source is available in `arti-src/`, complete implementation can be
applied and built reproducibly with Docker.
