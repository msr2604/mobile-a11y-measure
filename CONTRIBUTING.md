# Contributing

Corrections and new measurements are welcome. Open an issue first for anything bigger than a small fix.

## Report a different result

Screen readers and phones change between versions, so a different result is worth reporting. In the issue, give:

- the check and the control or setting, for example "roles, Compose, unchecked checkbox"
- your device, OS version, and screen reader or browser version
- what you got, ideally the result file from running the check's script

## Change a script or add a check

1. Read [docs/how-it-works.md](docs/how-it-works.md). It lists what every script promises.
2. Keep sample apps to the documented way of building each control. If you use a workaround, say so in the README.
3. Run `tools/test.sh`. It needs no phone or emulator, and CI runs the same command.
4. Keep docs short and plain. Quote screen-reader speech in curly quotes, exactly as it is in the result files; `tools/test.sh` checks that each such quote appears in a saved run.

## License

By contributing you agree that code is released under [MIT](LICENSE), and results and images under [CC BY 4.0](LICENSE-DATA).
