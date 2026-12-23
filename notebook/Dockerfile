# The Notebook app from the SvelteKit Full-Stack series.
FROM node:24-slim AS build
ARG VERSION=part-18
ADD https://github.com/raqolbi/sveltekit-notebook.git#${VERSION} /src
WORKDIR /src
RUN npm ci --ignore-scripts && npm run build

# A second, clean image with only what the server needs to run.
FROM node:24-slim
WORKDIR /app
COPY --from=build /src/package.json /src/package-lock.json ./
RUN npm ci --omit=dev --ignore-scripts && mkdir /data && chown node:node /data
COPY --from=build /src/build ./build
COPY --from=build /src/drizzle ./drizzle
COPY --from=build /src/scripts/backup.js ./scripts/backup.js
ENV NODE_ENV=production PORT=3000 DATABASE_URL=/data/notebook.db
USER node
CMD ["node", "build"]
