"""Check docs/PROGRESS.json and docs/work-orders/: the progress file is what a session reads first after a
restart, so it must stay readable by a program and name only orders that exist.
usage: python3 check_progress.py [ROOT]   (ROOT is the repository's root, by default the current folder)
Prints one line a fault and ends with status 1, or one line and status 0."""

import json
import re
import sys
from pathlib import Path

root = Path(sys.argv[1] if len(sys.argv) > 1 else ".")
faults = []
DATE = re.compile(r"^\d{4}-\d{2}-\d{2}$")
ORDER = re.compile(r"^([A-Z0-9]{2,}-\d{2}[a-z]?)-.+\.md$")
STATUS = re.compile(r"^> \*\*Status \d{4}-\d{2}-\d{2}:\*\* ")
LISTS = ["goals", "in_flight", "next", "decisions_in_force", "open_questions", "for_the_owner", "dead_ends",
         "deferred", "retired_rules"]

try:
    progress = json.loads((root / "docs/PROGRESS.json").read_text(encoding="utf8"))
except (OSError, ValueError) as error:
    sys.exit(f"docs/PROGRESS.json cannot be read: {error}")
orders_dir = root / "docs/work-orders"
files = sorted(orders_dir.iterdir()) if orders_dir.is_dir() else []
orders = {m.group(1) for path in files if (m := ORDER.match(path.name))}

for key in ["updated", "about"] + LISTS:
    if key not in progress:
        faults.append(f"PROGRESS.json has no key `{key}`")
if not DATE.match(str(progress.get("updated", ""))):
    faults.append("`updated` is not a date YYYY-MM-DD")
for key in LISTS:
    if key in progress and not isinstance(progress[key], list):
        faults.append(f"`{key}` is not a list")
for key in ["next", "open_questions", "for_the_owner"]:
    if any(not isinstance(item, str) or not item.strip() for item in progress.get(key, [])):
        faults.append(f"`{key}` holds an entry that is not a sentence")


def need(entry, where, *keys):
    for key in keys:
        if not isinstance(entry, dict) or not str(entry.get(key, "")).strip():
            faults.append(f"{where} has no `{key}`")


named = []
for goal in progress.get("goals", []):
    gid = goal.get("id", "?") if isinstance(goal, dict) else "?"
    need(goal, f"goal {gid}", "id", "name", "decides", "status")
    if not isinstance(goal, dict):
        continue
    if goal.get("status") not in ("open", "closed", "with_owner"):
        faults.append(f"goal {gid}: status is not open, closed or with_owner")
    rounds = goal.get("rounds")
    if not isinstance(rounds, int) or isinstance(rounds, bool) or not 0 <= rounds <= 3:
        faults.append(f"goal {gid}: rounds is not a whole number from 0 to 3")
    elif rounds == 3 and goal.get("status") == "open":
        faults.append(f"goal {gid} has had its three rounds and is still open")
    if goal.get("status") == "closed" and not str(goal.get("outcome", "")).strip():
        faults.append(f"goal {gid} is closed without an outcome")
    named += goal.get("orders", [])
for flight in progress.get("in_flight", []):
    need(flight, f"in_flight {flight.get('order', '?') if isinstance(flight, dict) else '?'}",
         "order", "with", "sent", "report")
    if isinstance(flight, dict) and flight.get("order"):
        named.append(flight["order"])
for decision in progress.get("decisions_in_force", []):
    need(decision, "a decision", "what", "why")
    if isinstance(decision, dict) and not DATE.match(str(decision.get("date", ""))):
        faults.append(f"decision {str(decision.get('what', '?'))[:40]!r} has no date YYYY-MM-DD")
for rule in progress.get("retired_rules", []):
    need(rule, "a retired rule", "rule", "retired", "why")
for order in dict.fromkeys(named):
    if order not in orders:
        faults.append(f"{order} has no file docs/work-orders/{order}-*.md")

for path in files:
    if path.name == "TEMPLATE.md" or path.suffix != ".md":
        continue
    m = ORDER.match(path.name)
    if not m:
        faults.append(f"docs/work-orders/{path.name}: the name is not <ID>-<name>.md")
        continue
    lines = path.read_text(encoding="utf8").splitlines() + ["", "", ""]
    if not lines[0].startswith(f"# {m.group(1)}: "):
        faults.append(f"docs/work-orders/{path.name}: the first line is not `# {m.group(1)}: ...`")
    if not STATUS.match(lines[2]):
        faults.append(f"docs/work-orders/{path.name}: line 3 is not `> **Status YYYY-MM-DD:** ...`")

for fault in faults:
    print(fault)
if faults:
    sys.exit(1)
print(f"progress: docs/PROGRESS.json and the order files ({len(orders)}) hold their shape")
