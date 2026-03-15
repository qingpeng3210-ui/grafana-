FROM alpine:latest

RUN apk add --no-cache ca-certificates tzdata

WORKDIR /app

COPY user-service.exe .

EXPOSE 8001

CMD ["./user-service.exe"]