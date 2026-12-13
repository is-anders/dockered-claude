FROM node:22-slim

# Match the host user so files in /work-projects keep their ownership.
ARG UID=1000
ARG GID=1000

# node:22-slim ships a "node" user on uid 1000; replace it with an unprivileged "claude" user.
RUN userdel -r node \
 && groupadd -g "${GID}" claude \
 && useradd -m -u "${UID}" -g "${GID}" -s /bin/sh claude \
 && install -d -m 0755 /etc/claude

RUN apt-get update \
 && apt-get install -y --no-install-recommends git ca-certificates \
 && rm -rf /var/lib/apt/lists/*

RUN npm install -g @anthropic-ai/claude-code && npm cache clean --force

# Seed state (onboarding done, /work-projects trusted). The entrypoint copies it
# into the tmpfs home on every start, because the root filesystem is read-only.
COPY --chmod=0644 claude-state.json /etc/claude/claude-state.json
COPY --chmod=0755 claude-entrypoint.sh /usr/local/bin/claude-entrypoint

ENV DISABLE_AUTOUPDATER=1

USER claude
WORKDIR /work-projects

ENTRYPOINT ["/usr/local/bin/claude-entrypoint"]
