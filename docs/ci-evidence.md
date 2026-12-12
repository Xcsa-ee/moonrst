# CI 证据（0.2.2）

数据取自 GitHub REST API（匿名请求，仓库 public）：

- run id: `48985902696`
- head_sha: `3e01b406cf7bbe6d0cde818e5d6c117b698d4d62`
- status/conclusion: `completed/success`
- created_at: `2026-12-12T14:31:19Z`
- html_url: https://github.com/Xcsa-ee/moonrst/actions/runs/48985902696

## Jobs

- `build / test (native)`: `success`
  - 1. Set up job: success
  - 2. Run actions/checkout@v4: success
  - 3. Install MoonBit: success
  - 4. moon update: success
  - 5. moon build (native): success
  - 6. moon test (native): success
  - 12. Post Run actions/checkout@v4: success
  - 13. Complete job: success
- `check / build / test (wasm-gc)`: `success`
  - 1. Set up job: success
  - 2. Run actions/checkout@v4: success
  - 3. Install MoonBit: success
  - 4. moon version: success
  - 5. moon update: success
  - 6. moon fmt --check: success
  - 7. moon check --deny-warn: success
  - 8. moon build: success
  - 9. moon test: success
  - 10. no local absolute paths: success
  - 20. Post Run actions/checkout@v4: success
  - 21. Complete job: success
