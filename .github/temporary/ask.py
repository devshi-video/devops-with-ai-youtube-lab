import json, urllib.request
D=open("/tmp/d1").read()
Q={"risks":"We release this change of our online shop on Friday evening. Compare the two versions and list the risks for our customers:\n\n"+D,
"risks db":"We release this change of our online shop. The live database already exists, and it is not new. What can go wrong when this code starts with the live database?\n\n"+D,
"pipeline":"Write the release pipeline for us. It is for GitHub Actions. It builds the Docker image of our shop, stores it in Amazon ECR, and brings it to our server on AWS. Give me only the YAML file."}
for m in ("llama3.2:1b","llama3.2"):
    for k,q in Q.items():
        for seed in (1,2,3):
            d={"model":m,"prompt":q,"stream":False,"options":{"seed":seed,"num_predict":700 if k=="pipeline" else 350,"num_ctx":8192}}
            print(f"### {m} | {k} | {seed}\n"+json.load(urllib.request.urlopen(urllib.request.Request("http://localhost:11434/api/generate",json.dumps(d).encode()),timeout=900))["response"],flush=True)
