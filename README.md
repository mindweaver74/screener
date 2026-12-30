# KB Securities Open API connection

Only the connection part was kept. Everything else (screens, backtests, pages) was removed on 2026-10-26; a backup zip exists.

- `kb_api.py`  token handling and `call(api, body)` (standard library only)
- `test_connection.py` / `.bat`  connection test (server date)
- `.env.txt`  fill in KB_APP_KEY / KB_APP_SECRET (never commit or share this file)

Known facts from earlier work (not re-verified in this reset):
- POST /api/v1/<api>, body wrapped as dataHeader (ipAddr, macAddr) and dataBody.
- Daily chart IVS11560: info_ccd 1 = raw price, 2 = adjusted (KOSPI/KOSDAQ only); mkt_clsf 0 KOSPI / 1 KOSDAQ; inq_cnt is a 4-character string; broken dates can appear in rows.
- Trading-value ranking IVU10210, quote IVU10140, trade restriction SIQM4900, server date SZQM0771, investor net buying IVU10430 (unit and sign unverified).

## Screener (screener.py)
Built from the screening prompt. `run_screen.bat` runs it and opens `result\screen_result.html`; `result\screen_result.csv` has all rows.
- Options: `py screener.py --cap-min 500` (market cap minimum in eok won, 500-3000), `--rank-count 400`, `--show 10`.
- Conditions 1-7 are applied in order and the cumulative counts are shown. Score items and the summary of the rules are printed in the page.
- Not confirmable through the API (written in the page as unconfirmed): unfaithful-disclosure, investment-attention (hwangi) and abnormal-surge stocks. Put them in `exclusions.csv` if you want them excluded.
- Preferred shares / SPAC / ETF are filtered by code, name and type text (heuristic).
- Trading value is the KRX daily-candle value; the ranking API value (includes the alternative exchange) is used only as a first cut.
- Tested only against a local mock server, not against the real KB server yet.

## GitHub Pages (docs/index.html + docs/screen.json)
`run_screen.bat` writes `docs/index.html` and `docs/screen.json` (plus `result/screen_result.csv`, local only).
The page loads `screen.json` when served over http(s); opened as a local file it uses the copy embedded in the HTML.
1. Create a GitHub repository, then in this folder: `git init`, `git add .`, `git commit -m init`, `git remote add origin <url>`, `git push -u origin main`. `.env.txt`, `result/`, `data/` and the token cache are in `.gitignore` - check `git status` before the first commit that `.env.txt` is not listed.
2. GitHub: Settings > Pages > Source "Deploy from a branch", Branch `main`, folder `/docs`.
3. Each time: `run_screen.bat`, then `publish.bat` (git add docs, commit, push). The page updates in about a minute.
Notes: Pages sites are public even from a private repo on most plans, so anyone with the URL can read the results (the page has a noindex tag). Check the KB Securities Open API terms before publishing its data.

## Trend marker (reference only)
Each result gets "trend kept" when price > 20-day MA > 60-day MA and the 60-day MA is higher than 5 trading days ago. Fewer than 65 daily bars = "cannot judge". Trend-kept stocks are listed first, then by score. It is not part of the score and has not been validated as a signal. CSV column: "추세 유지(A)".

## Daily chart (click a row)
Click a result row to open its daily candle chart (volume, 20-day MA orange, 60-day MA purple). The chart data (about 260 daily bars per stock) is stored in `docs/screen.json`, so it is published to GitHub Pages together with the results.
The chart library is TradingView Lightweight Charts 5.0.8 (Apache-2.0). `docs/lightweight-charts.js` and `docs/lightweight-charts.LICENSE.txt` must stay in the `docs` folder and be committed. The TradingView logo shown on the chart is the required attribution - do not turn it off.
During market hours the last candle is a provisional value.

## Condition 7 (close position) is score-only by default
Close position >= 0.7 is no longer a required condition. Stocks below 0.7 stay in the list with a "close position short" badge and a low close-position score (0 points at 0.0, 10 points at 0.7, 20 points at 1.0), so they sink in the ranking. Run `py screener.py --strict-pos` to make it required again.
During market hours, condition 6 (value >= 2x the 20-day average) compares today's cumulative value so far with full-day averages, so it is hard to pass before the close. Run after 15:40 for confirmed values.

## Progress display
While `run_screen.bat` runs, the console shows a progress bar with elapsed and remaining time for each step (Step 1/2 daily candles, Step 2/2 quotes and trade restrictions). The whole run takes a few minutes; do not close the window.
The result page shows "loading" text until the data is ready, and "drawing the chart" while a chart opens.

## If the page looks old after publishing
GitHub Pages and browsers can keep an old `index.html` for about 10 minutes while `screen.json` is always fresh. If they differ, the page shows a notice at the top. Press Ctrl+F5 to reload.

## Chart default
Daily charts are open by default for every listed stock. Click a row to fold it, click again to open it.

## Run on GitHub Actions (step 1: connection test)
1. Repo Settings -> Secrets and variables -> Actions -> New repository secret. Add `KB_APP_KEY` and `KB_APP_SECRET`. Leave `KB_BASE_URL` out unless it differs from the default.
2. Actions tab -> "KB connection test" -> Run workflow.
3. Open the run log. The first step prints the runner IP, the second calls the KB server-date API. "OK: connection works." means GitHub can reach KB.
The workflow has no schedule and commits nothing. Never put the key or secret in a file.

## Automatic runs on this PC (Task Scheduler)
GitHub-hosted runners cannot reach the KB server (connection timed out), so the screener runs on this PC.
1. Put `auto_run.bat`, `setup_schedule.bat`, `remove_schedule.bat` in the cloned repo folder (the one with `.git`).
2. Double-click `setup_schedule.bat` once. It registers weekdays 11:00 and 14:50.
3. Each run: screener -> git add docs -> commit -> push. Logs: `logs\auto_run.log`, `logs\last_screen.log`.
4. To stop: run `remove_schedule.bat`.
The PC must be on and logged in at those times. A run is skipped if the PC is off.

## Condition review changes (2026-12-22)
- Ranking no longer uses the score. Order: trend-kept first, then larger trading value. The score is shown as "reference score" only.
- Multiple score: 2-4x = full points, above 4x loses points (overheating, an assumption). It no longer rewards bigger surges.
- Intraday: the multiple is scaled by an assumed cumulative-volume profile (INTRADAY_PROFILE in screener.py, rough values, not measured). Hover the multiple (marked *) to see the raw value. `--no-adjust` turns it off. Below about 09:35 the scaling is not meaningful.
- Condition 1 (300 eok) is still raw cumulative value, so it is stricter in the morning.
- A notice at the top says the list is a watch list and is not validated as an entry signal.

## If git push is rejected ("fetch first")
The remote has commits this PC does not have (for example files added on the GitHub website). In the repo folder run `git pull --rebase` and then `git push`. auto_run.bat and publish.bat now run `git pull --rebase --autostash -X theirs` before pushing (on a conflict, the newly generated files win). If the pull itself fails, run `git status` and read the message.

If git says "cannot pull with rebase: You have unstaged changes", you overwrote tracked files (screener.py, README.md ...) and have not committed them. Run `git add .`, `git commit -m "update code"`, then `git pull --rebase` and `git push`. The .bat files now use --autostash so this no longer blocks them.
