# Стратегический роадмап Data Mesh — «Будущее 2.0»

Горизонт — 3 года. Диаграмма — `roadmap.puml` (`roadmap.png`). Привязка каждого этапа к бизнес-целям — в разделе 5.

## 1. Ключевые роли Data Mesh

| Роль                  | Где сидит                 | Ответственность                                                              | KPI                                                           |
| --------------------- | ------------------------- | ---------------------------------------------------------------------------- | ------------------------------------------------------------- |
| Data Product Owner    | В домене                  | Контракт, SLO, адептство, приоритет, ценность data product для бизнеса.      | Adoption data product, соблюдение SLO, NPS потребителей.      |
| Data Engineer         | Embedded в домене         | Потоковые и batch витрины, Iceberg, lineage, качество.                       | p95 latency, процент хороших событий, обратная совместимость. |
| BI-аналитик           | В домене + Center         | Работа с бизнесом: срезы, конструкторы, обучение self-service пользователей. | Процент запросов, выполненных через self-service.             |
| Platform Engineer     | Центральная Platform team | Event Backbone, k8s, Trino, observability, security guardrails.              | SLA платформы, время подключения нового домена.               |
| ML Engineer           | AI-домен + Enablement     | MLOps pipelines, Feature Store, drift monitoring, shadow deploy.             | Model SLO, время от обучения до прода, drift coverage.        |
| Enablement / CoP      | Центральная               | Обучение domain teams, golden paths, templates, ревью архитектуры.           | Процент команд с соответствием golden paths.                  |
| Architecture Guild    | Cross-domain part-time    | ADR, технический радар, fitness functions, архитектурные review.             | Покрытие ADR, количество нарушений fitness functions.         |
| DPO / Privacy Officer | Compliance                | Privacy-by-Design ревью, DLP, audit trail, регуляторная отчётность.          | Zero critical privacy incidents, время аудита.                |
| SRE (per-domain)      | В домене или shared       | SLO, error budget, on-call, incidents post-mortems.                          | Соблюдение SLO, MTTR, количество self-inflicted инцидентов.   |

## 2. Фаза 1. Пилот (0–6 мес.)

### Цели этапа

Архитектурное решение сформировано и согласовано, границы доменов определены, запланированы конкретные проекты по развитию витрины данных.

### Scope

- **Домены-пилоты**: Payments (финтех) и Encounter (медицина) — разные по природе сценарии (финансовая консистентность vs клинический поток), что даёт честную проверку паттерна.
- **Платформенные основы**:
  - Event Backbone — Kafka + Schema Registry + DLQ в проде.
  - AsyncAPI-каталог в Backstage — единый реестр событий.
  - Transactional Outbox + Debezium CDC для первых доменов.
  - Vault + Keycloak + OPA — security backbone с первого дня.
- **Data Mesh MVP**:
  - Self-Service Portal v0: Trino + 2 data products (`fintech.*` без PCI-полей, `medical.*` ограниченный срез без медкарт).
  - Назначены 2 Data Product Owners.
  - Каталог DataHub — запущен, наполняется пилотами.
- **Legacy**: CDC из DWH (Debezium) на первые 2 сущности, без выключения источника.
- **Governance**: ADR-реестр в репозитории, первые 10–15 ADR (выбор Kafka, BACKWARD, partition key и т. д.).

### Artifacts

- ADR-реестр с первыми решениями.
- AsyncAPI-контракты для первых 10 событий.
- Data product template: код генератора + CI-pipeline + SLO-шаблон.
- FinOps showback-дашборд per-domain (теги `domain`, `owner`, `env`).
- Golden-path документация для новых сервисов.

### Exit criteria

- 1 critical path (Payments end-to-end) работает на event-driven в проде.
- 2 data products в каталоге, используются аналитиками вместо Power BI (пилотный срез пользователей).
- Потери сообщений в Kafka < 1% за квартал, p95 lag < 5 сек.
- Breaking schema changes блокируются CI — подтверждено тестовым PR.
- DPO одобрил privacy-flow для пилотных потоков.

## 3. Фаза 2. Масштабирование (6–18 мес.)

### Цели этапа

Self-service портал реализован, домены работают в новой архитектуре, допустимо временное сохранение legacy.

### Scope

- **Расширение event-driven**: Encounter, Lab, AI Inference, Loans, Pharmacy, IoT.
- **Streaming marts**: Flink → Iceberg для всех ключевых доменов; NRT-витрины поверх потоков.
- **ACL для Camel**: каждый Camel-маршрут заменяется на события или выводится, если больше не нужен.
- **Data products**:
  - Medical data product — строго без медкарт и историй болезни (прямое требование бизнеса).
  - Fintech, Pharma, Device, HR — по одному data product минимум.
- **Security & privacy**: Row/column-level security (Ranger + OPA), обезличивание через Presidio.
- **MLOps**: drift-мониторинг, shadow deploy, MLflow + Feast в продовом режиме.
- **Гео-подготовка**: первые 2 региональных namespace в Kafka, per-region OPA-политики, data residency.
- **Strangler**: первые сервисы переключают writes с DWH на новые БД (запись только через домен).

### Artifacts

- Data Mesh federated governance формализован в ADR: кто одобряет SLO, кто владеет каталогом, как поднять новый data product.
- Data contracts + SLO на каждый data product (latency, freshness, completeness, schema stability).
- Fitness functions в CI: запрет кросс-доменных импортов, проверка именования топиков, проверка наличия outbox в сервисе, публикующем события.
- Chaos game days раз в квартал (отказ брокера, отказ зоны, отказ провайдера БД).
- FinOps: per-domain бюджеты с квартальным review.

### Exit criteria

- Все 6 доменов публикуют минимум 1 data product.
- NRT-дашборды (< 1 мин lag) на 3 ключевых бизнес-метриках.
- Power BI выведен на ≥ 70% пользовательской базы (Metabase/Superset поверх Trino).
- Первый новый регион развёрнут в проде.
- Первое M&A-приобретение успешно интегрировано через ACL, без правок DWH.
- Legacy DWH: −40% входящего трафика от сервисов.
- Риск O1 (компетенции по Kafka/DDD) закрыт — Community of Practice устойчив, golden-paths используются.

## 4. Фаза 3. Вывод легаси и зрелость (18–36 мес.)

### Цели этапа

Слабосвязанная событийная платформа, Camel и DWH только как «мосты совместимости», доменная аналитика на потоках данных, гео-экспансия на 2–3 региона.

### Scope

- **Сворачивание DWH**: последние consumers переключаются на события/data products. DWH переводится в read-only, затем выключается.
- **Camel ESB → вывод**; остаётся минимальный ACL для исторического CDC.
- **Гео в проде**: 2–3 региона с per-region OPA, namespace, data residency.
- **Privacy evolution**: differential privacy для ML-наборов, regular re-identification red-team.
- **Data-as-a-product SLO** — официальные контракты: если data product не держит SLO, он не выходит в каталог.
- **Self-service зрелость**: 80%+ отчётов строится аналитиком без Data Engineer-а.
- **Event Sourcing** избирательно — Payments и Loans (полный аудит регулятора, компенсирующие транзакции).
- **IoT на масштабе**: новая партнёрская линейка медоборудования онбордится через Device Registry + IoT Gateway без изменений платформы.

### Artifacts

- Legacy sunset report (0 SQL-трафика в DWH за 30 дней подряд).
- Полный каталог data products (все домены) с SLO и owners.
- Annual architecture review с пересмотром радара.
- Обновлённый Technology Radar (minor quarterly, major annually).

### Exit criteria

- DWH SQL Server 2008 — выключен, резервные копии заморожены по регуляторному retention (7/10 лет).
- Camel ESB — выключен; ACL сжат до минимального набора исторических маршрутов.
- Новые приобретения интегрируются через события, а не через DWH — подтверждено на ≥ 1 M&A в фазе 3.
- NRT-отчётность — стандарт де-факто; batch-отчёты остаются только там, где бизнес явно требует «снимок на дату».
- SLA per-domain соблюдены 2+ квартала подряд.
- Риск A4 (legacy не выводится) — закрыт фактически.

## 5. Привязка к бизнес-целям «Будущего 2.0»

| Бизнес-цель                                                       | Когда закрывается              | Механизм                                                      |
| ----------------------------------------------------------------- | ------------------------------ | ------------------------------------------------------------- |
| Портал самообслуживания отчётности                                | Фаза 1 (MVP) → Фаза 2 (полный) | Trino + Iceberg + DataHub + Metabase/Superset                 |
| Интеграция новых направлений без правок DWH                       | Фаза 2                         | EDA + ACL + data product template                             |
| Независимое развитие 3 направлений + новых (фарма, IoT)           | Фаза 1 → Фаза 2                | Bounded contexts + domain ownership + Data Mesh governance    |
| Отказ от legacy-систем при весомом обосновании                    | Фаза 3                         | Strangler + ACL + legacy sunset report                        |
| Near-real-time вместо batch                                       | Фаза 2                         | Flink streaming ETL + NRT-витрины + event-driven intake       |
| Масштабирование по продуктам (финтех, медсервисы, ИИ-монетизация) | Фаза 2 → Фаза 3                | EDA + MLOps + Feature Store + data products                   |
| Масштабирование по географии (2–3 региона)                        | Фаза 2 (пилот) → Фаза 3        | MirrorMaker 2 + per-region namespace + OPA residency-политики |
| Масштабирование по данным (больше источников, больше событий)     | Фаза 1 → Фаза 3                | Kafka + Schema Registry + Lakehouse Iceberg                   |
| Отказоустойчивость и DR                                           | Фаза 1 (основы) → Фаза 3       | Multi-AZ, RF=3, chaos-drills, gep-репликация                  |
| Compliance ФЗ-152 / ФЗ-323 / ФЗ-161 / PCI-DSS / MDR               | Фаза 1 (основы) → Фаза 2       | Privacy-by-Design, OPA, Ranger, Vault envelope, DLP           |
