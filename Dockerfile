# Build logpulse using the official Salam Docker image:
#   docker build -t salam-logpulse .
#   docker run --rm -v "$PWD:/work" salam-logpulse --file examples/app.log
FROM basemax/salam:latest AS build
USER root
WORKDIR /src
COPY main.salam ./
COPY src ./src
RUN mkdir -p /out && salam build main.salam --output=/out/logpulse

FROM basemax/salam:latest
COPY --from=build /out/logpulse /usr/local/bin/logpulse
WORKDIR /work
ENTRYPOINT ["/usr/local/bin/logpulse"]
