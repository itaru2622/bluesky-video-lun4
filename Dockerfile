FROM golang:1.27-trixie
ENV CGO_ENABLED=1

WORKDIR /src
ADD . /src
RUN go mod tidy
RUN go build -o douga

FROM debian:trixie
RUN apt update; apt install -y ca-certificates curl xz-utils jq
RUN dl="$(curl -fsSL https://api.github.com/repos/FFmpeg-Builds/FFmpeg-Builds/releases/tags/latest \
      | jq -r '.assets[].browser_download_url' | grep tar.xz$ | grep /ffmpeg-n | grep latest-linux64-gpl-shared | sort | tail -n 1 )" && \
    curl -L "$dl" --output /tmp/ffmpeg.tar.xz; \
    cat /tmp/ffmpeg.tar.xz | tar xvfJ - --strip-components=1 -C /usr/local; \
    rm -f /tmp/ffmpeg.tar.xz
RUN update-ca-certificates -f
COPY --from=0 /src/douga /douga
RUN mkdir /data
VOLUME /data
CMD ["/douga"]
