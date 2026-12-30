# Ready images

GitHub builds these images, tests them, and keeps them in its own image store. So a lab starts faster, because nobody has to wait for a build.

| Image | What is inside | Used in |
| --- | --- | --- |
| `ghcr.io/devshi-video/quickcart` | The QuickCart shop | From Module 5 |
| `ghcr.io/devshi-video/quickcart-server` | The practice server with the full disk | Module 3 |

Try the shop with one command, then open <http://localhost:8000>:

```bash
docker run --rm -p 8000:8000 ghcr.io/devshi-video/quickcart
```

The work is in `.github/workflows/test-labs.yml`, in the job `images`. It runs only after all tests have passed.
