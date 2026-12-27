# Spacea

A small tile-exploration game: pilot a ship across a procedurally generated
sector, scavenge salvage, and dock at the station to refuel before your fuel
or oxygen runs out. Built with Elm (rules and state machine in
`src/Main.elm`) and a hand-drawn Canvas 2D renderer (`src/port.js`).

## Play

<https://rickcursive.github.io/space-a/>

## Social

- Dev diary (YouTube playlist): <https://www.youtube.com/watch?v=EIAMFVe8fJA>
- Twitch: <https://www.twitch.tv/rickcursive>
- Bluesky: <https://bsky.app/profile/rickcursive.bsky.social>

## Run locally

The project uses [devenv](https://devenv.sh) for its toolchain (Nix). See
[`docs/setup.md`](docs/setup.md) for one-time setup, then:

- `devenv shell --no-tui -- dev` — dev server on <http://localhost:8000>
- `devenv test` — run the test suite (`elm-test-rs`)
- `devenv shell --no-tui -- build` — build `elm.js` with `elm make`

## License

No license has been chosen yet, so all rights are reserved.
