# bookworm: debian:12
FROM ruby:3.2-bookworm

RUN apt-get update -y \
    && apt-get install -y --no-install-recommends build-essential \
    && apt-get install -y procps

# Source code
COPY ./ ./app

WORKDIR ./app

RUN bundle install

RUN bundle exec jekyll build

EXPOSE 4000

# Start Jekyll server
# bundle exec jekyll serve --host  0.0.0.0  --port 4000
# CMD ["bundle", "exec", "jekyll", "serve", "--host", "localhost", "--port", "4000"]
CMD ["bundle", "exec", "jekyll", "serve"]


# CMD /bin/bash
