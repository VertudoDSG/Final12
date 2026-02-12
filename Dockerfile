# Используем официальный образ Golang для сборки
FROM golang:1.22-alpine AS builder

# Устанавливаем рабочую директорию внутри контейнера
WORKDIR /app

# Копируем файлы зависимостей
COPY go.mod ./
# Если есть go.sum, раскомментируйте следующую строку
# COPY go.sum ./

# Загружаем зависимости
RUN go mod download

# Копируем исходный код
COPY . .

# Собираем приложение
# CGO_ENABLED=0 для статической линковки (важно для scratch/alpine)
# GOOS=linux указываем целевую ОС
RUN CGO_ENABLED=0 GOOS=linux go build -o main .

# Используем минимальный образ для финального запуска
FROM alpine:latest

# Устанавливаем рабочую директорию
WORKDIR /root/

# Копируем скомпилированный бинарник из builder
COPY --from=builder /app/main .
COPY --from=builder /app/tracker.db . 

# Открываем порт (если приложение слушает порт, например 8080)
# EXPOSE 8080

# Запускаем приложение
CMD ["./main"]
