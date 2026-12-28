FROM ruby:4.1-alpine AS rack-base

WORKDIR /webapp
COPY Gemfile Gemfile.lock ./
ENV BUNDLE_DEPLOYMENT=1 \
    BUNDLE_PATH=/usr/local/bundle \
    BUNDLE_WITHOUT="development test"
RUN apk add --no-cache tzdata build-base linux-headers && \
  bundle install --jobs 4 && \
  apk del build-base linux-headers

# Time to drop privileges and switch workdir to the user itself
RUN adduser -D webapp -h /webapp
USER webapp
COPY --chown="webapp" . /webapp

# Set the correct Rack env
# Outside of production Sinatra only answers to localhost and bare IPs
ARG RACK_ENV=production
ENV RACK_ENV=$RACK_ENV

# Now create the result image
FROM rack-base AS app
WORKDIR /webapp

# Tag the image with the git sha, but only _after_ all software is done
# installing/compiling since it creates another Docker layer.
ARG APP_REVISION=unspecified
ENV APP_REVISION=$APP_REVISION
LABEL app_revision=$APP_REVISION

EXPOSE 9292
CMD ["bundle", "exec", "puma", "--port", "9292"]
