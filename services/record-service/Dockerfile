FROM alpine:latest

RUN apk add --no-cache ca-certificates tzdata

WORKDIR /app

COPY record-service.exe .

EXPOSE 8004

CMD ["./record-service.exe"]