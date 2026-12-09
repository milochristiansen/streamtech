FROM golang:1.26-alpine3.22 AS build-go

WORKDIR /Bot

# Cache module downloads separately from the source tree.
COPY go.mod go.sum ./
RUN go mod download

COPY . .

RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o server.bin

########################################################################################################################

FROM alpine:3.22

# Twitch/AI API calls need CA certificates.
RUN apk add --no-cache ca-certificates tzdata

WORKDIR /Bot

COPY --from=build-go /Bot/server.bin .

ENTRYPOINT ["/Bot/server.bin"]
