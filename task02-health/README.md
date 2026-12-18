# Задание 2. Ожидание готовности

**Что делаем:** ждём, пока Artifactory полностью запустится, и проверяем
это через health-endpoint.

**Зачем:** Artifactory — большое Java-приложение. Контейнер стартует за
секунды, а вот сам сервис внутри поднимается 3–7 минут (при первом запуске
создаётся схема базы данных). Учимся проверять готовность сервиса,
а не гадать.

## Шаг 1. Запросите статус

```bash
curl http://localhost:8082/router/api/v1/system/health
```

Возможные ответы:
- ошибка соединения или пусто — сервис ещё не слушает порт;
- код 503 — сервис слушает, но ещё инициализируется;
- код 200 и JSON со статусами — **готово**.

## Шаг 2. Повторяйте проверку

Раз в 30–60 секунд запускайте команду из шага 1, пока не придёт код 200.

Хотите видеть, что происходит внутри? Откройте второй терминал:

```bash
docker compose logs -f
```

(выйти — `Ctrl+C`, контейнеры продолжат работать).

## Шаг 3. Убедитесь, что UI отвечает

```bash
curl -o /dev/null -w "%{http_code}\n" http://localhost:8082/ui/
```

Должно быть `200`.

## Результат

Health-проверка возвращает 200, UI отдаёт 200.

**В отчёт:** вывод health-проверки с кодом 200.

> Такая проверка называется healthcheck. В настоящих системах её выполняет
> оркестратор (Kubernetes, Docker) автоматически — посмотрите блок
> `healthcheck` в `docker-compose.yml`.

## Моё решение

При запуске роутер возвращал HTTP 503. После инициализации роутер и все девять служб перешли в состояние `HEALTHY`. Проверка готовности и запрос к веб-интерфейсу вернули HTTP 200.

```bash
curl -sS -w '\nHTTP %{http_code}\n' http://localhost:8082/router/api/v1/system/health
curl -sS -o /dev/null -w 'UI HTTP %{http_code}\n' http://localhost:8082/ui/
```

```text
{
	"router": {
		"node_id": "dca9cabff177",
		"state": "HEALTHY",
		"message": "OK",
		"required_service_types": [
			"jfrt",
			"jfac",
			"jfmd",
			"jffe",
			"jfob",
			"jfcfg",
			"jfevt",
			"jftpl",
			"jfbus"
		]
	},
	"services": [
		{
			"service_id": "jfac@01ma2chsrcc82r0p90asp70xm3",
			"node_id": "dca9cabff177",
			"state": "HEALTHY",
			"message": "OK"
		},
		{
			"service_id": "jfbus@01ma2chnxwmpx11dppqqe11rwe",
			"node_id": "dca9cabff177",
			"state": "HEALTHY",
			"message": "OK"
		},
		{
			"service_id": "jfcfg@01ma2chsrcc82r0p90asp70xm3",
			"node_id": "dca9cabff177",
			"state": "HEALTHY",
			"message": "OK"
		},
		{
			"service_id": "jfevt@01ma2chsrcc82r0p90asp70xm3",
			"node_id": "dca9cabff177",
			"state": "HEALTHY",
			"message": "OK"
		},
		{
			"service_id": "jffe@01ma2chsrcc82r0p90asp70xm3",
			"node_id": "dca9cabff177",
			"state": "HEALTHY",
			"message": "OK"
		},
		{
			"service_id": "jfmd@01ma2cht47tcdm7ghvtpr2v7zq",
			"node_id": "dca9cabff177",
			"state": "HEALTHY",
			"message": "OK"
		},
		{
			"service_id": "jfob@01ma2chnxwmpx11dppqqe11rwe",
			"node_id": "dca9cabff177",
			"state": "HEALTHY",
			"message": "OK"
		},
		{
			"service_id": "jfrt@01ma2chwwb4fng01j2q1q60m7b",
			"node_id": "dca9cabff177",
			"state": "HEALTHY",
			"message": "OK"
		},
		{
			"service_id": "jftpl@0000",
			"node_id": "dca9cabff177",
			"state": "HEALTHY",
			"message": "OK"
		}
	]
}
HTTP 200
UI HTTP 200
```
