# City Work & Income Curator · ARA 6080

![demo](assets/demo.gif)

[English](README.md) · [Português](README.pt-BR.md) · [Español](README.es.md)

[![CI](https://github.com/allyxzs/ara6080/actions/workflows/ci.yml/badge.svg)](https://github.com/allyxzs/ara6080/actions/workflows/ci.yml)

<img src="assets/logo.svg" width="84" align="right" alt="City Work & Income Curator logo">

**Calculator of monthly urban income and spending.** Crystal, local-first, trilingual (EN/PT/ES).

## What it does

Calculator of monthly urban income and spending. The demo is offline and deterministic: same input, same output, every time.

- Separate fixed from variable before judging the month: rent and pass are geography, weekly spending is where choices actually live.
- Run the tight and intensive scenarios before payday, not after — the calculator is a rehearsal, not a verdict.
- Progress is information, not pressure: a slower week is data for the plan, and real life sets the pace before any deadline.
- Everything stays on this device: export a local JSON backup you control; nothing about you is sent anywhere.

![Screenshot](assets/print.png)

## Run it

You need [Crystal](https://crystal-lang.org/install/) 1.10+ (no shards, stdlib only).

```sh
make demo     # deterministic demo
make serve    # web UI + API
make check    # format, specs, demo, chart diff, build
```

Then open <http://127.0.0.1:60800> — EN by default, PT/ES in the selector (preference saved).

## Real example (deterministic demo)

Inputs (see `exemplo/entrada.json`):

- **Monthly income (all sources)** = `3200.0`
- **Fixed monthly costs (rent, bills, transport pass)** = `1450.0`
- **Variable spending per week (food, rides, extras)** = `260.0`
- **Weeks in the month** = `4.0`

Outputs:

- **Left after fixed costs**: `1750.0`
- **Variable spending in the month**: `1040.0`
- **Left at month end**: `710.0`
- **Left at month end (%)**: `22.19`

```console
$ ./bin/ara6080 demo
City Work & Income Curator
{"agent": "ara6080", "name": "City Work & Income Curator", "inputs": [3200.0, 1450.0, 260.0, 4.0], "result": [1750.0, 1040.0, 710.0, 22.19]}
$ ./bin/ara6080 calculate 3200.0 1450.0 260.0 4.0 1
```

![Headline figure by variant](assets/grafico.svg)

## API

| Route | Description |
|---|---|
| `GET /` | Trilingual web UI |
| `GET /api/health` | `{"ok":true,"agent":"ara6080","port":60800}` |
| `GET /api/demo` | Deterministic demo as JSON |
| `POST /api/calculate` | `{"a":..,"b":..,"c":..,"d":..,"variant":1}` → result JSON |

## Architecture

Single Crystal program: pure calculation core, CLI, and a stdlib `HTTP::Server` bound to `127.0.0.1` only. The trilingual page (EN default, PT, ES, preference saved in `localStorage`) is embedded in the binary; the same formula runs in the browser, the CLI and `POST /api/calculate`, and specs pin all three to the same numbers. Unknown routes answer JSON 404, wrong methods on known routes JSON 405, invalid input JSON 400.

## Privacy

Local-first and private: no account, no cloud, no telemetry, no external requests. Your data never leaves this machine; export and import are local JSON files you control.

## Honest limits

Educational, local-first tool: no accounts, no tracking, and no income or job-search data leaves this device. It does not guarantee a job or income and is not personalized financial advice; figures are your own estimates. Run the tight and intensive scenarios before payday, not after — the calculator is a rehearsal, not a verdict.

## Tests

`make check` runs `crystal tool format --check`, `crystal spec` (core math with a hand-checked case, variant factor, validation, educational limits in the three languages, local export/import, trilingual page, accessibility example - skip link, visible focus, aria-live, reduced motion, alt text - linked READMEs, deterministic chart), the demo, a chart diff and a clean build.

## License

MIT © 2026 allyxzs. Part of the ARA family (60xx · Neighborhood, City & Urban Life).
