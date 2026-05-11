# node:16-slim is EOL (End of Life). It has known OS-level CVEs.
# This is intentional — Container Scanning lab will detect these.
# The fix (demonstrated in Module 01) is to upgrade to node:20-slim or node:22-slim.
FROM node:16-slim

WORKDIR /app

COPY package*.json ./
RUN npm ci --only=production

COPY app/ ./app/
COPY api/ ./api/

EXPOSE 3000

ENV NODE_ENV=production

CMD ["node", "app/index.js"]
