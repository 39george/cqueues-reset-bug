models = require("models")
inspect = require("inspect")

-- Создание пользователя
user = models.Users:create({ username = "test", email = "test@example.com" })
print("Created user:", user.id)

-- Поиск по email
found = models.Users.find_by_email("test@example.com")
print("Found user:", found.username)

-- Создание запроса
request =
  models.Requests:create({ name = "Test User", phone_number = "+79991234567" })
print("Created request:", request.id)

-- Получение последних запросов
recent = models.Requests.recent(3)
print("Recent requests:", #recent)

-- Количество запросов сегодня
today = models.Requests:count_today()
print("Requests today:", today)
