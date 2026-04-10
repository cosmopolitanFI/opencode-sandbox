FROM node:20-slim

RUN apt-get update && apt-get install -y -qq git openssh-client && rm -rf /var/lib/apt/lists/*
RUN npm install -g @anthropic-ai/claude-code@latest

WORKDIR /workspace
ENTRYPOINT ["bash"]
