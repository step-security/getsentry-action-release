# The multi stage set up *saves* up image size by avoiding the dev dependencies
# required to produce dist/
<<<<<<< 29b3cd3ba6037bc74216eb5a0ce9639941d15917
FROM node:24-alpine@sha256:a0b9bf06e4e6193cf7a0f58816cc935ff8c2a908f81e6f1a95432d679c54fbfd AS builder
=======
FROM node:24.22.3-alpine AS builder
>>>>>>> f5377444346ca5842b6e0fb86f93ea9423cfb973
WORKDIR /app
# This layer will invalidate upon new dependencies
COPY package.json yarn.lock ./
RUN export YARN_CACHE_FOLDER="$(mktemp -d)" \
  && yarn install --frozen-lockfile --quiet \
  && rm -r "$YARN_CACHE_FOLDER"
# If there's some code changes that causes this layer to
# invalidate but it shouldn't, use .dockerignore to exclude it
COPY . .
RUN yarn build

<<<<<<< 29b3cd3ba6037bc74216eb5a0ce9639941d15917
FROM node:24-alpine@sha256:a0b9bf06e4e6193cf7a0f58816cc935ff8c2a908f81e6f1a95432d679c54fbfd AS app
COPY package.json yarn.lock /getsentry-action-release/
=======
FROM node:24.22.3-alpine AS app
COPY package.json yarn.lock /action-release/
>>>>>>> f5377444346ca5842b6e0fb86f93ea9423cfb973
# On the builder image, we install both types of dependencies rather than
# just the production ones. This generates /getsentry-action-release/node_modules
RUN export YARN_CACHE_FOLDER="$(mktemp -d)" \
  && cd /getsentry-action-release \
  && yarn install --frozen-lockfile --production --quiet \
  && rm -r "$YARN_CACHE_FOLDER"

# Copy the artifacts from `yarn build`
COPY --from=builder /app/dist /getsentry-action-release/dist/
RUN chmod +x /getsentry-action-release/dist/index.js

RUN printf '[safe]\n    directory = *\n' > /etc/gitconfig

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
ENTRYPOINT ["/entrypoint.sh"]
