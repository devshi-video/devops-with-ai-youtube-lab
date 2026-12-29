# The practice server. You do not need to understand this file yet. Module 5 explains it.
FROM python:3.13-slim-bookworm
RUN apt-get update && apt-get install -y --no-install-recommends curl iproute2 less lsof nano procps sudo \
 && rm -rf /var/lib/apt/lists/*
RUN useradd --system --home-dir /srv/quickcart --shell /usr/sbin/nologin quickcart \
 && useradd --create-home --shell /bin/bash asha \
 && echo "asha ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/asha
COPY quickcart.service.sh /etc/init.d/quickcart
COPY shop.py shop.html /opt/quickcart/
COPY fill-disk.sh /opt/quickcart/fill-disk.sh
COPY check.sh /home/asha/check.sh
RUN chmod 755 /etc/init.d/quickcart /opt/quickcart/fill-disk.sh /home/asha/check.sh && chown asha:asha /home/asha/check.sh
CMD ["sleep", "infinity"]
