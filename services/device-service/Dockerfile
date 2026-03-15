FROM alpine:latest

RUN apk add --no-cache ca-certificates tzdata

WORKDIR /app

COPY device-service.exe .

EXPOSE 8002

CMD ["./device-service.exe"]