FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive
ENV LANG=C.UTF-8

WORKDIR /app

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       swi-prolog-nox \
       ca-certificates \
    && rm -rf /var/lib/apt/lists/*

COPY prolog/ ./prolog/

EXPOSE 8085

CMD ["swipl", "-q", "-s", "prolog/server.pl"]
