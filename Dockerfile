# Stage 1 — build the React frontend (Vite bakes REACT_APP_* from .env.production)
FROM node:22.23.4-alpine AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npx vite build

# Stage 2 — runtime: boardgame.io server + static build output
# Pinned to a release whose bundled Node CA store and Alpine ca-certificates
# (20261020) no longer trust the compromised eMudhra intermediates.
FROM node:22.23.4-alpine
WORKDIR /app
ENV NODE_ENV=production
COPY package*.json ./
RUN npm ci --omit=dev --omit=optional
COPY src ./src
COPY --from=build /app/build ./build
EXPOSE 9119
CMD ["node", "src/server.js"]
