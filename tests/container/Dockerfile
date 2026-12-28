FROM debian:13.7-slim
RUN apt-get update \
    && apt-get install -y --no-install-recommends lua-check lua5.1 \
    && rm -rf /var/lib/apt/lists/*
