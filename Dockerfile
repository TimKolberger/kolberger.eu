FROM node:26-alpine AS development-dependencies-env
RUN npm install --global corepack@0.37.0 && corepack enable
COPY ./package.json pnpm-lock.yaml pnpm-workspace.yaml /app/
WORKDIR /app
RUN pnpm install --frozen-lockfile

FROM node:26-alpine AS production-dependencies-env
RUN npm install --global corepack@0.37.0 && corepack enable
COPY ./package.json pnpm-lock.yaml pnpm-workspace.yaml /app/
WORKDIR /app
RUN pnpm install --frozen-lockfile --prod

FROM node:26-alpine AS build-env
COPY . /app/
COPY --from=development-dependencies-env /app/node_modules /app/node_modules
WORKDIR /app
RUN node --run build

FROM node:26-alpine
COPY ./package.json /app/

ENV PORT="8080"
ENV NODE_ENV="production"

COPY --from=production-dependencies-env /app/node_modules /app/node_modules
COPY --from=build-env /app/build /app/build

WORKDIR /app
CMD ["node", "--run", "start"]