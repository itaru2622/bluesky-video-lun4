FROM golang:1.27-trixie
ENV CGO_ENABLED=1

WORKDIR /src
ADD . /src
RUN go mod tidy
RUN go build -o douga

FROM debian:trixie
RUN apt update; apt install -y ca-certificates curl xz-utils
ARG ver_ffmpeg=9.1
RUN curl -L https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-n${ver_ffmpeg}-latest-linux64-gpl-shared-${ver_ffmpeg}.tar.xz --output /tmp/ffmpeg.tar.xz; \
    cat /tmp/ffmpeg.tar.xz | tar xvfJ - --strip-components=1 -C /usr/local; \
    rm -f /tmp/ffmpeg.tar.xz
RUN update-ca-certificates -f
COPY --from=0 /src/douga /douga
RUN mkdir /data
VOLUME /data
CMD ["/douga"]
