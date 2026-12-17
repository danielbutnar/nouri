# The private store

Restricted data never goes into this public repository or the GitHub Pages build (0002 audit answer C; 0006 "Prices: Daniel's override"). It lives in the **private store**: the folder `~/.nouri/private/` on a machine, saved to a **private** GitHub repository in Daniel's account. This page says what is in it, how it is built, and the steps only Daniel can take to set it up.

## Nothing private is retained today (2026-12-17)

Until Daniel does the steps below, no durable private store exists. Everything phase 3 put in a "private store" was in `~/.nouri/private/` of a throwaway cloud development container, and it is lost when that container is reclaimed:

- the 0-price pack of the first live price run (2026-12-17), its request ledger and its weekly-guard record, and the diagnosis answer saved that day;
- the 134 share-alike (CC BY-SA 4.0) recipe YAML files and their `NOTICE.md` (`recipes/by-sa/`), the import candidates, and the compiled private recipe pack (`packs/nouri-recipes-by-sa.json`).

None of it was copied anywhere else, and it cannot be checked from outside that container (review finding 5). The app and the public build do not depend on any of it: with no pack loaded the app shows no prices and plans only the public recipes.

The first live price run was made from that container, not from Daniel's machine. That was a one-off deviation from 0013 Q8 ("the pipeline runs on Daniel's machine or CI"), recorded there. Its weekly-guard state went with the container, so the setup below records that run in every new store (`prices/log/last-run.json`, date 2026-12-17), and the next live run is allowed from 2026-12-23.

## The design

Chosen from the evidence: the repository and Pages are public, so the public build can never fetch a private pack; 0013 Q8 puts the price pipeline on Daniel's machine or CI; the weekly guard and the daily ledger protect the monitor only if they outlive the machine (review finding 3).

- **Where it is saved.** A private GitHub repository, `danielbutnar/nouri-private` (free; no paid service). Its git data sits beside the folder, in `~/.nouri/private.git`, never inside it. So `~/.nouri/private/` is not a git working tree, and the tools that refuse to write private data into one keep working.
- **One script.** `tool/private_store.sh` sets the store up on a machine (`init`), brings it up to date (`pull`), commits and pushes (`save`), and runs the weekly price collection (`weekly`: pull, collect, save whatever the outcome). Before every push it checks with `gh` that the remote is PRIVATE, and it refuses the public `nouri` repository by name, in any letter case. A local remote (a folder or `file://`, used by the tests) is accepted only if it is a bare repository with no remotes of its own, so a local clone of Nouri can never receive the store. It checks every URL a push would really go to (`git remote get-url --push --all origin`), and refuses outright a `remote.origin.pushurl`, `receivepack` or `vcs`, or any `url.<base>.insteadOf`/`pushInsteadOf` rule, in the store's own, global or system git config, that rewrites the remote (review finding 6): if your git config rewrites GitHub URLs, give the remote URL in the form the rule rewrites it to. A remote URL with a user name, password or token in it (`https://x-access-token:…@github.com/…`) is refused and never printed, shown by `status` or written to the marker (finding 9): git logs in through `gh auth setup-git` (step 1) instead.
- **One collector machine.** `init --collector` writes a random id to `~/.nouri/collector-id` (outside the store, never committed) and the same id into the store's marker, `nouri-private-store.json`. The price collector refuses a live run unless the marker is there and this machine's id matches it (exit 10, before any request; `durableStoreProblem` in `packages/engine/tool/prices/src/collector.dart`). A development container never has the id, so **no live price run happens from a development container**. `init --collector` refuses to take the role from another machine named in the store; only `--collector --take-over`, for a collector machine that is gone for good, moves it. The id is not a secret (it is in the marker): it prevents mistakes, not a deliberate bypass, so a session never runs `--collector` or writes `~/.nouri/collector-id`. Dry runs against our fixtures need no store.
- **Sessions.** A cloud session that should work on the store (for example to recreate the share-alike recipes) attaches the private repository and runs `tool/private_store.sh init <url>` without `--collector`. Its work is pushed to the private repository and survives the container. It can never run the collector live.
- **The phone.** Unchanged: Daniel loads a pack file in Me › Data › Private data ([prices.md](prices.md#loading-it-on-the-iphone)). The app keeps it on the device under the local-only key `privateData`: never uploaded, and "Export my data" writes only a reference to it.

What the store holds, by folder:

| Folder | What | Written by |
|---|---|---|
| `prices/` | weekly price packs `YYYY-MM-DD.json` | `tool/private_store.sh weekly` |
| `prices/log/` | `last-run.json` (weekly guard), `requests-DATE.json` (daily ledger), `diagnose-*.xml` | the collector |
| `recipes/by-sa/` | share-alike recipe YAML and `NOTICE.md` (CC BY-SA 4.0) | the recipe importers, a session |
| `foodcom/` | Food.com candidates (private use only) | `tool/recipes/foodcom_import.dart` |
| `packs/` | compiled private recipe packs | `tool/build_private_recipes.dart` |
| `nouri-private-store.json` | the marker: format, remote, collector id | `tool/private_store.sh init` |

## Steps for Daniel

Each needs Daniel's own GitHub account or his own machine. Run them in a terminal on the computer that will run the weekly collection. Daniel has no Mac (0010), so that is a Linux or Windows desktop: on Linux, a normal terminal; on Windows, a WSL terminal (Ubuntu), because the script is bash and the schedule is cron, and every command below then runs inside WSL (Flutter, `git` and `gh` installed there too). macOS works the same way. `<TOWN>` is a placeholder for the area as the monitor names it (prices.md, `--uat`).

1. **Create the private repository.** This makes an empty private repository in your account and lets `git` push to it with your `gh` login.
   ```sh
   gh auth status || gh auth login
   gh repo create danielbutnar/nouri-private --private --description "Nouri private store. Never make it public."
   gh auth setup-git
   ```
   Verify: `gh repo view danielbutnar/nouri-private --json visibility -q .visibility` prints `PRIVATE`.

2. **Get the tooling on this machine.** The store script and the collector are on the integration branch until a tested build reaches `main`.
   ```sh
   [ -d ~/nouri ] || git clone https://github.com/danielbutnar/nouri.git ~/nouri
   cd ~/nouri && git fetch origin && git checkout claude/focused-hawking-xurfby && git pull
   (cd packages/engine && dart pub get)
   ```
   Verify: `dart --version` prints a Dart SDK (it comes with Flutter 3.50.3), and `ls ~/nouri/tool/private_store.sh` finds the script.

3. **Set up the store here, as the collector machine.** This creates `~/.nouri/private/` (or keeps what is there), saves it to the private repository, records the lost 2026-12-17 run for the weekly guard, and makes this computer the one machine allowed to run the collector live.
   ```sh
   ~/nouri/tool/private_store.sh init https://github.com/danielbutnar/nouri-private.git --collector
   ~/nouri/tool/private_store.sh status
   ```
   Verify: `status` prints `collector: this machine` and `last run: {"date":"2026-12-17",…}`; the repository on github.com shows `nouri-private-store.json`, `.gitignore` and `prices/log/last-run.json`.

4. **Add the monitor's missing certificate.** The monitor's server leaves out its intermediate certificate. This only adds a certificate to trust; verification stays on. The commands are in [prices.md](prices.md#running-it-on-daniels-machine) ("Missing intermediate certificate"); they put it in `~/.nouri/certs/monitor-intermediate.pem`.
   Verify: `openssl x509 -in ~/.nouri/certs/monitor-intermediate.pem -noout -subject` names `Sectigo Public Server Authentication CA DV R36` (the intermediate seen on 2026-12-17).

5. **Make the first run by hand, on or after 2026-12-23.** This pulls the store, runs the collector once (about 10 to 20 requests, 5 s apart) and pushes the pack and the guard state to the private repository.
   ```sh
   ~/nouri/tool/private_store.sh weekly "<TOWN>" --ca-file ~/.nouri/certs/monitor-intermediate.pem
   echo "exit $?"
   ```
   Verify: exit 0 and a line "Wrote …/prices/YYYY-MM-DD.json: N prices"; `~/nouri/tool/private_store.sh status` shows that date as the last run. Any other exit code is explained in [prices.md](prices.md#running-it-on-daniels-machine) (exit codes); the store is saved either way, and the weekly guard then waits a week. If it says the area matched several places, run it again the next week with the exact name it listed.

6. **Schedule it weekly.** Monday at 06:37. The weekly guard refuses a second run within 6 days, so a schedule that fires twice does no harm. Open `crontab -e` and add one line (adjust the `PATH` to where `dart`, `git` and `gh` are: `which dart git gh`):
   ```cron
   37 6 * * 1  PATH=$HOME/flutter/bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin $HOME/nouri/tool/private_store.sh weekly "<TOWN>" --ca-file $HOME/.nouri/certs/monitor-intermediate.pem >> $HOME/.nouri/collect.log 2>&1
   ```
   Verify: `crontab -l` shows the line; after the next Monday, `tail ~/.nouri/collect.log` ends with "Wrote …" or an exit explained in prices.md, and `status` shows the new date.

7. **Load a pack on the iPhone.** As in [prices.md](prices.md#loading-it-on-the-iphone): move `~/.nouri/private/prices/YYYY-MM-DD.json` to the iPhone's Files app (iCloud Drive, also on Windows through iCloud for Windows; under WSL the file is at `\\wsl$\Ubuntu\home\<user>\.nouri\private\prices\`), then Me › Data › Private data › Load private data file.
   Verify: the Private data row shows "Prices · Monitorul Prețurilor · <date>".

8. **Let a cloud session rebuild the share-alike recipes (optional).** The 134 CC BY-SA recipes of 2026-12-16 are lost with their container. A session can import and adapt them again, into the private repository, once the Claude GitHub App may read and push it: install the app on `danielbutnar/nouri-private` from https://claude.ai/connect-github, then start a session with that repository selected and ask for the private recipes to be rebuilt.
   Verify: the private repository gains `recipes/by-sa/` with a `NOTICE.md`; nothing of it appears in the public repository (CI's privacy check fails if it does).

## How to stop

- **Pause the weekly run:** `crontab -e` and delete the line. Nothing else runs it.
- **An objection from the Council or a retailer:** set the stop switch, `knowledge/shop/prices_stop.yaml` ([prices.md](prices.md#stopping)). Every later run exits before any request.
- **Take this machine off collection:** `rm ~/.nouri/collector-id`. The collector then refuses live runs here (exit 10).
- **Delete the store everywhere (cannot be undone):**
  ```sh
  gh auth refresh -s delete_repo
  gh repo delete danielbutnar/nouri-private
  rm -rf ~/.nouri/private ~/.nouri/private.git ~/.nouri/collector-id
  ```
  Then remove the packs from each phone (Me › Data › Private data › Remove).

## Checks and blind spots

- `packages/engine/test/private_store_test.dart` runs the script against a local bare repository: setup, a second machine joining, the collector id staying out of the store, dry runs not saved, the public repository and a store that is a working tree refused, a second machine refused the collector role unless it takes over explicitly, the public repository refused in any letter case, a local remote that is a working copy or has remotes refused, a pushurl, a second origin URL or an insteadOf/pushInsteadOf rewrite (local or global) refused, a remote URL with a token refused and masked everywhere, and `weekly` on a machine that is not the collector stopping with exit 10 before any request (every request in that test is pointed at a closed local port). `test/price_collector_test.dart` covers the collector's check.
- **Not checked:** the script against GitHub itself (the `gh` visibility check and a push over HTTPS), cron on Linux, under WSL (cron runs only while WSL is running; Windows Task Scheduler can start `wsl -e` with the same command instead) or on macOS (cron may lack access to the keychain that holds the `gh` login; then use a launchd agent), and anything on Daniel's computer, whose operating system is not recorded here. If the schedule does not fire, step 5's command by hand each week does the same.
