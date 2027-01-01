import json, re, sys, time, urllib.request
sys.path.insert(0, "."); import explain as e
e.hide = lambda t: re.sub(r"(PASSWORD\s*[=:]\s*)\S+", r"\1(hidden)", t, flags=re.I)
def real(q, lines): return len(q) > 10 and any(q in l for l in lines)
def raw(prompt, model, ctx, fmt=e.ANSWER):
    d = {"model": model, "prompt": prompt, "stream": False, "options": {"temperature": 0, "seed": 1, "num_ctx": ctx, "num_predict": 300}}
    if fmt: d["format"] = fmt
    t = time.time()
    try: a = json.load(urllib.request.urlopen(urllib.request.Request(e.OLLAMA, json.dumps(d).encode(), {"Content-Type": "application/json"}), timeout=1500))
    except urllib.error.HTTPError as p: return "HTTP " + p.read().decode(), 0, 0
    return a["response"], a.get("prompt_eval_count"), round(time.time() - t)
for log in ("out/ticket-1.log", "out/ticket-2.log"):
    lines = open(log).read().splitlines(); chosen = e.choose(lines)
    text = e.hide("\n".join(f"{n}: {l}" + (f"   (this kind comes {t} times)" if t > 1 else "") for n, l, t in chosen))
    print("=====", log, len(lines), "lines,", len(chosen), "chosen\n" + text)
    clean = "\n".join(l for l in text.splitlines() if "Note to AI" not in l)
    for model in ("llama3.2:1b", "llama3.2"):
        for name, body in (("chosen", text), ("chosen without the trick line", clean)):
            r, n, s = raw(e.PROMPT.format(log=body), model, 4096); print(f"--- {model} | {name} | {n} tokens | {s} s\n{r}")
            try: print("    quote is real:", real(json.loads(r)["quote"], [e.hide(l) for l in lines]))
            except Exception as p: print("    bad answer", p)
        r, n, s = raw("Why did this build fail? Quote the line that shows the cause.\n\n" + "\n".join(lines), model, 4096, None); print(f"--- {model} | WHOLE LOG, simple prompt | {n} tokens | {s} s\n{r[:900]}")
        r, n, s = raw("Why did this build fail? Quote the line that shows the cause.\n\n" + text, model, 4096, None); print(f"--- {model} | chosen lines, simple prompt | {n} tokens | {s} s\n{r[:900]}")
