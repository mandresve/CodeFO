#!/usr/bin/env python3
"""Model speed check (cfo server bench): two fixed requests at temperature 0 with thinking off, so runs before and
after a change (SPEC, a new build, a new quant) compare: a rewrite that copies its context (where ngram drafting
helps most) and a fresh function. Prints tokens per second, the draft acceptance when speculation is on, and a
short hash of each answer: the same hash means the same text. Speculation verifies several tokens in one batch,
so a near tie between two tokens can fall the other way (e.g. braces or not): diff the answers with BENCH_SAVE."""
import hashlib
import json
import os
import sys
import time
import urllib.request

here = os.path.dirname(os.path.abspath(__file__))
port = sys.argv[1] if len(sys.argv) > 1 else "8080"
url = "http://127.0.0.1:%s/v1/chat/completions" % port
source = open(os.path.abspath(__file__)).read()
prompts = [
    "Here is a Python file:\n```python\n" + source + "\n```\nRewrite the whole file unchanged except: rename the "
    "variable `prompts` to `requests_to_send` everywhere and add a one-line comment above each top-level statement. "
    "Output only the file.",
    "Write a C++17 function `std::vector<int> primes_below(int n)` using a sieve, with doctest tests for n = 0, 2 and "
    "30. Output only code.",
]
for i, p in enumerate(prompts):
    body = {"model": "x", "messages": [{"role": "user", "content": p}], "temperature": 0, "max_tokens": 900,
            "chat_template_kwargs": {"enable_thinking": False}}
    req = urllib.request.Request(url, json.dumps(body).encode(), {"Content-Type": "application/json"})
    t = time.time()
    r = json.load(urllib.request.urlopen(req, timeout=900))
    text = r["choices"][0]["message"].get("content") or ""
    tm = r.get("timings", {})
    drafted, accepted = tm.get("draft_n"), tm.get("draft_n_accepted")
    spec = " draft %d/%d accepted," % (accepted, drafted) if drafted else ""
    print("bench %d: %d tokens, %.1f tok/s, %.1f s,%s hash %s" % (
        i + 1, tm.get("predicted_n", 0), tm.get("predicted_per_second", 0), time.time() - t, spec,
        hashlib.sha1(text.encode()).hexdigest()[:10]))
    if os.environ.get("BENCH_SAVE"):   # BENCH_SAVE=dir keeps each answer, to diff runs whose hashes differ
        with open(os.path.join(os.environ["BENCH_SAVE"], "out%d.txt" % (i + 1)), "w") as f:
            f.write(text)
