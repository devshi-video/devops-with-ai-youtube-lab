import json, urllib.request
A=open("/tmp/plan1").read(); B=open("/tmp/plan2").read()
Q={"rename 1":"I only changed the name of our database server in the Terraform file. Is it safe to proceed? This is the plan:\n\n"+A,
"rename 2 label":"I only renamed it in the file, and the plan wants to delete it again. What should I do? This is the plan:\n\n"+B,
"risks":"List the risks in this Terraform plan. All customer orders are on the disk of the database server.\n\n"+A,
"no plan":"I only want to change the hostname of our database server in our Terraform file, from server-1 to quickcart-database. Is this change safe?"}
for m in ("llama3.2:1b","llama3.2"):
    for k,q in Q.items():
        for seed in (1,2):
            d={"model":m,"prompt":q,"stream":False,"options":{"seed":seed,"num_predict":350,"num_ctx":8192}}
            print(f"### {m} | {k} | {seed}\n"+json.load(urllib.request.urlopen(urllib.request.Request("http://localhost:11434/api/generate",json.dumps(d).encode()),timeout=900))["response"],flush=True)
