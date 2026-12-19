
FROM ubuntu:24.04

# Install required packages
RUN apt-get update && apt-get install -y \
    bash \
    netcat-openbsd \
    fortune-mod \
    cowsay \
    tini \
    && rm -rf /var/lib/apt/lists/*

# Add cowsay to PATH
ENV PATH="/usr/games:${PATH}"

# Create a non-root application user
RUN useradd --system --uid 10001 --create-home appuser

WORKDIR /app

# Allow the non-root application user to create the response FIFO
RUN chown appuser:appuser /app

COPY --chown=appuser:appuser wisecow.sh .

RUN chmod +x wisecow.sh

USER appuser

EXPOSE 4499

# Handle process signals and container shutdown cleanly
ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["./wisecow.sh"]
