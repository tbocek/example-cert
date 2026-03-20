FROM golang:1.26-alpine AS build
WORKDIR /src
COPY go.mod ./
RUN go mod download
COPY main.go ./
RUN CGO_ENABLED=0 go build -o /app main.go

FROM alpine:3.23
COPY --from=build /app /app
ENTRYPOINT ["/app"]
