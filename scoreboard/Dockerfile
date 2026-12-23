# The scoreboard API from the Go series.
FROM golang:1.27-alpine AS build
ADD https://github.com/raqolbi/go-scoreboard.git#part-23 /src
WORKDIR /src
RUN CGO_ENABLED=0 go build -trimpath -o /server ./cmd/scoreboard-server

# Nothing but certificates, time zones and a user without rights: no shell.
FROM gcr.io/distroless/static-debian13:nonroot
COPY --from=build /server /server
CMD ["/server"]
