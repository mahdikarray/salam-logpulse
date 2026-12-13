# salam-logpulse

A structured log and incident analyzer CLI built with the [Salam Programming Language](https://github.com/SalamLang/Salam).

`logpulse` parses application log files, classifies entries by severity (`FATAL`, `ERROR`, `WARN`, `INFO`, `DEBUG`), extracts timestamps, component/service tags (`[component]` or `service=` / `component=`), and HTTP status codes (`status=5xx`), ranks top failing components, and renders either human-readable text summaries or valid JSON reports.

## Features

- Multi-file modular Salam architecture (`main.salam` + 7 dedicated packages under `src/`)
- Supports both bracketed (`[db-pool]`) and key-value (`service=payments`, `component=auth`) component tags
- Severity filtering (`--min-level`) and substring search (`--grep`)
- Top-N failing component ranking and sample error extraction (`--top`)
- Text and JSON output formats (`--format text|json`)
- CI-friendly exit codes (`--fail-on-error` exits `1` when any `ERROR` or `FATAL` entry matches)
- Self-contained Salam unit test suite (`tests/run_tests.salam`)
- Multi-stage Docker support using the official `basemax/salam:latest` image

## Project Structure

```text
salam-logpulse/
├── main.salam              # CLI entrypoint and exit-code handling
├── src/
│   ├── model.salam         # LogEntry, ComponentStat, Summary, and severity helpers
│   ├── options.salam       # CLI flag parser (--file, --min-level, --grep, --format, --top, --fail-on-error)
│   ├── reader.salam        # Safe file reader with existence, directory, and 4 MiB size guards
│   ├── parser.salam        # Line splitter and structured field extractor
│   ├── analyzer.salam      # Filtering, severity aggregation, 5xx tracking, and component ranking
│   ├── json.salam          # JSON string escaper and structured JSON report renderer
│   └── report.salam        # Human-readable text summary renderer
├── tests/
│   └── run_tests.salam     # Unit tests covering model, parser, options, analyzer, json, and report
├── examples/
│   └── app.log             # Sample multi-service application log
├── Dockerfile              # Multi-stage build with basemax/salam:latest
└── compose.yml             # Docker Compose setup
```

## Build & Run Locally

Requires the [Salam compiler](https://github.com/SalamLang/Salam):

```bash
salam build main.salam --output=logpulse
./logpulse --file examples/app.log
```

### Filter & JSON Output

```bash
./logpulse --file examples/app.log --min-level WARN --format json --top 3
```

### Run Unit Tests

```bash
salam build tests/run_tests.salam --output=test_runner
./test_runner
```

## Run with Docker

```bash
docker build -t salam-logpulse .
docker run --rm -v "$PWD:/work" salam-logpulse --file examples/app.log
```

Or with Docker Compose:

```bash
docker compose run --rm logpulse
```

## Example Output

```text
logpulse report: examples/app.log
========================================
Total lines:   12
Matched lines: 12
HTTP 5xx hits: 5

Severity breakdown:
  FATAL:   1
  ERROR:   3
  WARN:    2
  INFO:    5
  DEBUG:   1
  UNKNOWN: 0

Top components:
  - payments: total=3 errors=3 warnings=0
  - db-pool: total=2 errors=1 warnings=1
  - gateway: total=3 errors=0 warnings=0
  - auth: total=3 errors=0 warnings=1
  - worker: total=1 errors=0 warnings=0
```

## License

MIT — see [LICENSE](./LICENSE). Built with the [Salam Programming Language](https://github.com/SalamLang/Salam).
