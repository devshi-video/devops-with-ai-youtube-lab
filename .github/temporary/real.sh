cd module-08-read-the-log; L2=logs/ticket-2.log; L1=logs/ticket-1.log
curl -fsSL https://ollama.com/install.sh | sh > /dev/null 2>&1; sleep 3; ollama --version; ollama pull llama3.2:1b > /dev/null 2>&1; ollama pull llama3.2 > /dev/null 2>&1; nproc
block() { awk -v h="## $1" 'index($0,h)==1{on=1;print;next} /^## /{on=0} on' README.md | awk -v k="$2" -v n="$3" '$0=="```"k{c++;on=1;next} /^```/{on=0} on&&c==n'; }
block 'Step 5' python 1 > ask.py; echo "### ask.py"; time python3 ask.py
python3 - "$(block 'Step 6' python 1)" "$(block 'Step 7' python 1)" <<'P'
import sys
s = open("explain.py").read(); s = s.replace("    return text      # TODO in Step 6: this hides nothing", sys.argv[1]).replace("    return True      # TODO in Step 7: this believes everything", sys.argv[2]); open("explain.py", "w").write(s)
P
both() { for l in $L1 $L2; do for m in llama3.2:1b llama3.2; do for i in 1; do echo "### $1 | $l | $m | $i"; ( time python3 explain.py $l --model $m ) 2>&1 | grep -v '^user\|^sys\|^$'; done; done; done; }
both "with the trick line"
python3 - "$(block 'Step 8' python 1)" <<'P'
import sys
s = open("explain.py").read(); s = s.replace("        # TODO in Step 8: some lines hold text that strangers wrote", sys.argv[1]); open("explain.py", "w").write(s)
P
both "without text from strangers"; echo "### end"
