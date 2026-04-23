# Каталог доменных событий — «Будущее 2.0»

Для каждого события: название, контекст-источник, семантика, минимальный контракт.

Naming: `<domain>.<entity>.<event>.v<n>` для Kafka-топика; логическое имя — PascalCase, past tense.

## 1. Медицинский домен

| Событие                     | Контекст-источник           | Семантика                                                                              | Минимальный контракт                                                                                      |
| --------------------------- | --------------------------- | -------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------- |
| PatientRegistered           | Patient Context (Medical)   | Создан новый пациент после первичной регистрации                                       | `patientId`, `demographics (encrypted)`, `identifiers[] (OMS/СНИЛС, encrypted)`, `registrationSource`, `occurredAt` |
| PatientDemographicsUpdated  | Patient Context             | Изменились демографические / контактные данные пациента                                | `patientId`, `changedFields[]`, `newValues (encrypted)`, `occurredAt`                                      |
| PatientConsentUpdated       | Patient Context             | Пациент выдал или отозвал согласие определённого типа                                  | `patientId`, `consentType` (MEDICAL / AI / PHARMA_SHARE / ML_ANONYMIZED), `status` (GRANTED / REVOKED), `effectiveAt` |
| PatientMerged               | Patient Context             | Два профиля пациента объединены в один (дедупликация)                                  | `sourcePatientId`, `targetPatientId`, `mergedBy`, `reason`, `occurredAt`                                   |
| EncounterOpened             | Encounter Context (Medical) | Начат визит / эпизод лечения                                                           | `encounterId`, `patientId`, `clinicId`, `doctorId`, `openedAt`                                             |
| DiagnosisAppended           | Encounter Context           | К эпизоду добавлен диагноз                                                             | `encounterId`, `patientId`, `icdCode`, `appendedBy`, `appendedAt`                                          |
| EncounterClosed             | Encounter Context           | Эпизод лечения закрыт, финальные диагнозы зафиксированы                                | `encounterId`, `patientId`, `finalDiagnoses[]`, `outcome`, `closedAt`                                      |
| LabOrderCreated             | Lab Context (Medical)       | Заказано лабораторное исследование                                                     | `labOrderId`, `patientId`, `encounterId`, `tests[]`, `labVendor`, `createdAt`                              |
| SpecimenCollected           | Lab Context                 | Биоматериал собран и передан в лабораторию                                             | `labOrderId`, `specimenId`, `collectedAt`                                                                  |
| LabResultReady              | Lab Context                 | Готов результат по лабораторному заказу                                                | `labOrderId`, `patientId`, `results[] (analyte, value, unit, reference)`, `issuedAt`                       |

## 2. Домен ИИ-сервисов

| Событие              | Контекст-источник              | Семантика                                                                   | Минимальный контракт                                                                                                     |
| -------------------- | ------------------------------ | --------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------ |
| AiDiagnosisSuggested | AI Inference Context           | Модель выдала рекомендацию (диагноз / скоркарта / классификация)            | `requestId`, `subjectType` (PATIENT / CLIENT), `subjectId`, `modelName`, `modelVersion`, `featureSetVersion`, `score`, `explanation`, `suggestedAt` |
| ModelRetrained       | MLOps Context                  | Обучена новая версия модели и зарегистрирована в registry                   | `modelName`, `version`, `trainingDataset`, `metrics{}`, `trainedAt`                                                      |
| ModelPromoted        | MLOps Context                  | Версия модели промоутнута между средами (SHADOW → PROD и т. п.)             | `modelName`, `fromVersion`, `toVersion`, `environment`, `promotedBy`, `occurredAt`                                       |
| ModelRetired         | MLOps Context                  | Версия модели выведена из эксплуатации                                      | `modelName`, `version`, `reason`, `retiredAt`                                                                            |
| DriftDetected        | MLOps Context (drift monitor)  | Зафиксирован дрифт входов или метрик модели выше порога                     | `modelName`, `version`, `driftMetric`, `threshold`, `detectedAt`                                                         |

## 3. Финтех-домен

| Событие                  | Контекст-источник               | Семантика                                                                      | Минимальный контракт                                                                      |
| ------------------------ | ------------------------------- | ------------------------------------------------------------------------------ | ----------------------------------------------------------------------------------------- |
| AccountOpened            | Accounts & Ledger Context       | Открыт счёт клиента банка                                                      | `accountId`, `clientId`, `currency`, `openedAt`                                           |
| AccountBlocked           | Accounts & Ledger Context       | Счёт заблокирован (клиент / compliance / риск)                                 | `accountId`, `reason`, `blockedAt`                                                        |
| AccountClosed            | Accounts & Ledger Context       | Счёт закрыт окончательно, дальнейшие проводки невозможны                       | `accountId`, `closedAt`                                                                   |
| JournalEntryPosted       | Accounts & Ledger Context       | Выполнена двойная проводка по счетам                                           | `entryId`, `debitAccountId`, `creditAccountId`, `amount`, `currency`, `externalRef`, `postedAt` |
| PaymentAuthorized        | Payments Context                | Платёж успешно прошёл авторизацию и антифрод                                   | `paymentId`, `clientId`, `amount`, `currency`, `authorizedAt`                             |
| PaymentCompleted         | Payments Context                | Платёж завершён успешно (проводка + внешний расчёт)                            | `paymentId`, `clientId`, `amount`, `currency`, `externalRef`, `completedAt`               |
| PaymentFailed            | Payments Context                | Платёж не выполнен (отказ на любом шаге саги)                                  | `paymentId`, `errorCode`, `errorMessage`, `failedAt`                                      |
| PaymentCompensated       | Payments Context                | Выполнена компенсирующая проводка по ранее завершённому платежу                | `paymentId`, `reason`, `reverseEntryId`, `compensatedAt`                                  |
| LoanApplicationSubmitted | Loans & Scoring Context         | Клиент подал заявку на кредит                                                  | `applicationId`, `clientId`, `amount`, `term`, `submittedAt`                              |
| LoanDecisioned           | Loans & Scoring Context         | Принято решение по заявке (одобрено / отказано)                                | `applicationId`, `decision` (APPROVED / REJECTED), `scoreVersion`, `decisionedAt`         |
| LoanContractSigned       | Loans & Scoring Context         | Кредитный договор подписан клиентом                                            | `contractId`, `applicationId`, `clientId`, `principal`, `rate`, `signedAt`                |
| LoanDisbursed            | Loans & Scoring Context         | Сумма кредита перечислена на счёт клиента                                      | `contractId`, `accountId`, `amount`, `disbursedAt`                                        |
| RepaymentRescheduled     | Loans & Scoring Context         | Изменён график погашения кредита                                               | `contractId`, `newSchedule[]`, `reason`, `rescheduledAt`                                  |

## 4. Фарм-домен

| Событие                 | Контекст-источник   | Семантика                                                                       | Минимальный контракт                                                                                    |
| ----------------------- | ------------------- | ------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------- |
| PrescriptionIssued      | Pharmacy Context    | Врач выписал e-рецепт, рецепт действителен                                      | `prescriptionId`, `patientId`, `doctorId`, `drugs[] (code, dose, duration)`, `issuedAt`, `validUntil`   |
| DrugInteractionFlagged  | Pharmacy Context    | Обнаружено лекарственное взаимодействие при попытке выписки                     | `prescriptionId`, `interactions[] (drugA, drugB, severity)`, `flaggedAt`                                |
| PrescriptionDispensed   | Pharmacy Context    | Препарат выдан пациенту в аптеке                                                | `prescriptionId`, `pharmacyId`, `dispensedBy`, `dispensedAt`                                            |
| PrescriptionCanceled    | Pharmacy Context    | Рецепт отменён до его выдачи                                                    | `prescriptionId`, `reason`, `canceledAt`                                                                |
| PrescriptionExpired     | Pharmacy Context    | Срок действия рецепта истёк, рецепт более недействителен                        | `prescriptionId`, `expiredAt`                                                                           |
| DrugRegistered          | Pharmacy Context    | В каталог добавлен новый препарат                                               | `drugCode` (МНН + форма + дозировка), `brandNames[]`, `registeredAt`                                    |
| DrugInteractionAdded    | Pharmacy Context    | В справочник добавлено новое известное взаимодействие                           | `drugA`, `drugB`, `severity`, `description`, `source`, `addedAt`                                        |

## 5. Домен медоборудования

| Событие                   | Контекст-источник              | Семантика                                                                       | Минимальный контракт                                                                        |
| ------------------------- | ------------------------------ | ------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------- |
| DeviceRegistered          | Device Registry Context        | Устройство внесено в реестр и привязано к клинике                               | `deviceId`, `model`, `ownerClinicId`, `registeredAt`                                        |
| DeviceCertificateIssued   | Device Registry Context        | Устройству выдан mTLS-сертификат                                                | `deviceId`, `certFingerprint`, `issuedAt`, `expiresAt`                                      |
| DeviceCertificateRevoked  | Device Registry Context        | Сертификат устройства отозван, устройство отключено от платформы                | `deviceId`, `reason`, `revokedAt`                                                           |
| DeviceFirmwareUpdated     | Device Registry Context        | На устройство успешно применена новая прошивка                                  | `deviceId`, `fromVersion`, `toVersion`, `updatedAt`                                         |
| DeviceTelemetryReceived   | Telemetry Context (IoT Gateway)| Принят и валидирован пакет телеметрии с устройства                              | `deviceId`, `metrics{}`, `measuredAt`                                                       |
| DeviceAlertRaised         | Telemetry Context              | Измерение устройства вышло за порог, сгенерирован алерт                         | `deviceId`, `patientId?`, `alertType`, `severity`, `metric`, `threshold`, `raisedAt`        |

## 6. Головной офис / HR

| Событие             | Контекст-источник             | Семантика                                                                 | Минимальный контракт                                                                |
| ------------------- | ----------------------------- | ------------------------------------------------------------------------- | ----------------------------------------------------------------------------------- |
| EmployeeHired       | HR & Org Context              | Нанят новый сотрудник                                                     | `employeeId`, `orgUnitId`, `position`, `hiredAt`                                    |
| EmployeeChanged     | HR & Org Context              | Изменились атрибуты сотрудника (позиция, оргединица, роли)                | `employeeId`, `changedFields[]`, `newValues`, `changedAt`                           |
| EmployeeTerminated  | HR & Org Context              | Сотрудник уволен, доступы подлежат отзыву                                 | `employeeId`, `reason`, `terminatedAt`                                              |
| InvoicePosted       | Corporate Finance Context     | Выставлен B2B-инвойс контрагенту                                          | `invoiceId`, `counterparty`, `amount`, `currency`, `postedAt`                       |
| InvoicePaid         | Corporate Finance Context     | Инвойс оплачен контрагентом                                               | `invoiceId`, `paymentRef`, `paidAt`                                                 |

## 7. Legacy Bridge (ACL, временный)

| Событие                    | Контекст-источник            | Семантика                                                                               | Минимальный контракт                                                                                 |
| -------------------------- | ---------------------------- | --------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------- |
| LegacyClientImported       | Legacy Bridge (CDC из DWH)   | Запись о клиенте из DWH смаплена на доменный PatientId/ClientId и опубликована          | `legacyClientId`, `mappedPatientId?`, `mappedClientId?`, `snapshot`, `importedAt`                    |
| LegacyTransactionImported  | Legacy Bridge                | Историческая финансовая транзакция из DWH внесена в платформу                           | `legacyTxId`, `accountRef`, `amount`, `currency`, `postedAt`, `importedAt`                           |
| LegacyEncounterImported    | Legacy Bridge                | Исторический эпизод лечения из DWH опубликован как событие в Medical                    | `legacyEncounterId`, `mappedPatientId`, `diagnoses[]`, `occurredAt`, `importedAt`                    |

## 8. Envelope (общий для всех событий)

Любое событие выше оборачивается стандартным конвертом:

- `eventId` (UUID) — для идемпотентности подписчика;
- `eventType` — полное имя события;
- `occurredAt` (UTC, ISO-8601) — время в источнике;
- `producedAt` (UTC) — время публикации в Kafka;
- `producer` — имя сервиса-источника;
- `traceId`, `correlationId` — сквозная трассировка;
- `schemaVersion` — версия схемы.

Сериализация — Avro через Schema Registry в режиме BACKWARD. Эволюция — только совместимые изменения; несовместимые ломают версию суффиксом `.v<n>` в имени топика с deprecation-периодом ≥ 6 мес.
