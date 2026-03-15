FROM alpine:latest

RUN apk add --no-cache ca-certificates tzdata

WORKDIR /app

COPY call-service.exe .

EXPOSE 8003

CMD ["./call-service.exe"]