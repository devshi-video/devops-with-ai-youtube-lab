# The practice server. You do not need to understand this file yet. Module 5 explains it.
FROM python:3.13-slim-bookworm
RUN apt-get update && apt-get install -y --no-install-recommends curl iproute2 less lsof nano procps sudo \
 && rm -rf /var/lib/apt/lists/*
RUN useradd --system --home-dir /srv/quickcart --shell /usr/sbin/nologin quickcart \
 && useradd --create-home --shell /bin/bash asha \
 && echo "asha ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/asha
# The user for AI. It may read the shop, and run one command as administrator: open-files, which takes no options
RUN useradd --create-home --shell /bin/bash ai-reader && chmod 750 /home/asha \
 && printf '#!/bin/sh\n# Shows which programs use the files of the shop.\nexec /usr/bin/lsof -w +D /srv/quickcart\n' > /usr/local/bin/open-files && chmod 755 /usr/local/bin/open-files \
 && echo 'ai-reader ALL=(root) NOPASSWD: /usr/local/bin/open-files ""' > /etc/sudoers.d/ai-reader
COPY quickcart.service.sh /etc/init.d/quickcart
COPY shop.py shop.html /opt/quickcart/
COPY fill-disk.sh /opt/quickcart/fill-disk.sh
COPY check.sh /home/asha/check.sh
RUN chmod 755 /etc/init.d/quickcart /home/asha/check.sh && chmod 700 /opt/quickcart/fill-disk.sh && chown asha:asha /home/asha/check.sh
CMD ["sleep", "infinity"]
