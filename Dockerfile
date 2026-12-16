FROM golang:1.27-alpine@sha256:5f45016684b61f62471a0fb44e9f5db16a4583df2cd2897c8e601123415c124d AS build

WORKDIR /src

COPY go.mod ./
RUN go mod download

COPY *.go ./
RUN CGO_ENABLED=0 GOOS=linux go build \
  -trimpath \
  -ldflags="-s -w -buildid=" \
  -o /out/ezproxy-url-checker \
  .

FROM scratch

COPY --from=build /etc/ssl/cert.pem /etc/ssl/cert.pem
COPY --from=build /out/ezproxy-url-checker /app/ezproxy-url-checker

WORKDIR /app
USER 1000:1000
EXPOSE 8888

ENTRYPOINT ["/app/ezproxy-url-checker"]
