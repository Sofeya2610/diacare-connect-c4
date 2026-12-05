workspace "DiaCare Connect" "Модель C4 веб-системи моніторингу діабету DiaCare Connect (ЛР № 8)" {

    !impliedRelationships false

    model {

        // Особи - актори ЛР № 6 та одержувач alert (ST-04, ЛР № 1)
        patient = person "Пацієнт" "Веде щоденник самоконтролю, отримує alert про критичні значення глюкози, шукає аптеки"
        doctor = person "Лікар-ендокринолог" "Переглядає дані прикріплених пацієнтів, встановлює межі діапазону, коментує звіти, отримує alert"
        admin = person "Адміністратор системи" "Керує довідниками системи (типи інсуліну, порогові значення)"
        trusted = person "Довірена особа" "Не має облікового запису; лише отримує alert про критичний стан пацієнта як SMS або e-mail" "Recipient"

        // Зовнішні системи - другорядні актори ЛР № 6 (ES-01, ES-02 з ЛР № 1)
        overpass = softwareSystem "Overpass API" "Відкритий геосервіс OpenStreetMap: повертає перелік аптек у заданому радіусі (ES-01)" "External"
        notify = softwareSystem "Сервіс сповіщень" "Зовнішній SMTP / SMS-шлюз: доставляє alert одержувачам (ES-02)" "External"

        // Розроблювана система
        dcc = softwareSystem "DiaCare Connect" "Щоденник самоконтролю діабету, контроль критичних значень з alert, звіти TIR і eA1c, взаємодія пацієнта з лікарем, пошук аптек" {

            web = container "Веб-застосунок" "Форми, звіти, межі діапазону, довідники, карта аптек; застереження QR-09 на екранах зі звітом" "TypeScript, React (SPA)" "Browser"

            api = container "Сервер DiaCare" "Логіка прецедентів, автентифікація за роллю, перевірка критичності, розсилання alert, геопошук аптек" "Node.js 22, NestJS (TypeScript), модульний моноліт" {

                group "Шар представлення" {
                    authFilter = component "Фільтр автентифікації" "Перевіряє токен, роль і чинність облікового запису для кожного захищеного запиту (QR-03, QR-04)" "NestJS Guard, JWT"
                    authCtl = component "Контролер входу" "Приймає облікові дані й повертає токен доступу (UC-01)" "NestJS Controller (REST)"
                    diaryCtl = component "Контролер щоденника" "Приймає запит на внесення показника й файл імпорту історії (UC-02, UC-03)" "NestJS Controller (REST)"
                    linkCtl = component "Контролер прикріплення" "Приймає запит на прикріплення, його підтвердження й запит списку пацієнтів (UC-06, UC-07, UC-08)" "NestJS Controller (REST)"
                    reportCtl = component "Контролер звітів" "Віддає динаміку пацієнта й приймає коментар до звіту (UC-09, UC-10)" "NestJS Controller (REST)"
                    limitsCtl = component "Контролер меж" "Приймає запит на встановлення меж (UC-11)" "NestJS Controller (REST)"
                    pharmacyCtl = component "Контролер пошуку аптек" "Приймає параметри пошуку аптек (UC-12)" "NestJS Controller (REST)"
                    refCtl = component "Контролер довідників" "Приймає зміни довідників від адміністратора (UC-13)" "NestJS Controller (REST)"
                }

                group "Шар застосунку й домену" {
                    authSvc = component "Сервіс автентифікації" "Перевіряє облікові дані й видає токен із роллю (UC-01)" "NestJS Provider, JWT"
                    diaryMgr = component "Керування щоденником" "Координує внесення показника й імпорт історії; для кожного запису викликає перевірку критичності (UC-02, UC-03)" "NestJS Provider"
                    criticality = component "Сервіс критичності" "Класифікує показник за діючими межами; для критичного ініціює alert (UC-04)" "NestJS Provider"
                    notifMgr = component "Керування сповіщеннями" "Визначає одержувачів, створює сповіщення й доставки, реєструє статуси (UC-05)" "NestJS Provider"
                    linkMgr = component "Керування прикріпленням" "Створює й підтверджує прикріплення пацієнта до лікаря, формує список пацієнтів лікаря (UC-06, UC-07, UC-08)" "NestJS Provider"
                    reportSvc = component "Сервіс звітів" "Розраховує TIR і eA1c за межами пацієнта, зберігає коментар лікаря (UC-09, UC-10)" "NestJS Provider"
                    limitsMgr = component "Керування межами" "Перевіряє й зберігає межі діапазону пацієнта (UC-11)" "NestJS Provider"
                    refMgr = component "Керування довідниками" "Перевіряє й зберігає записи довідників (UC-13)" "NestJS Provider"
                    pharmacySvc = component "Сервіс пошуку аптек" "Відбирає аптеки за наявністю медикаменту (UC-12)" "NestJS Provider"
                }

                group "Шар інфраструктури" {
                    repos = component "Репозиторії MySQL" "Реалізують ІРепозиторійПацієнтів, Щоденника, Сповіщень, Лікарів, Довідників (патерн Repository)" "TypeORM"
                    notifyAdapter = component "Адаптер сервісу сповіщень" "Реалізує ІСповіщення: надсилає alert, повертає статуси, ставить у чергу (патерн Adapter)" "TypeScript, SMTP/HTTP-клієнт, amqplib"
                    overpassAdapter = component "Адаптер Overpass API" "Формує запит Overpass QL і розбирає відповідь" "TypeScript, HTTP-клієнт"
                }
            }

            db = container "База даних diacare_connect" "Схема ЛР № 4: 13 таблиць (Користувач, Пацієнт, Лікар, ЗаписПоказника, Сповіщення та ін.)" "MySQL 8" "Database"

            queue = container "Черга повторного надсилання" "Недоставлені alert-сповіщення, які очікують повторної спроби" "RabbitMQ 3" "Queue"

            worker = container "Обробник повторного надсилання" "Бере сповіщення з черги, повторно передає їх Сервісу сповіщень, оновлює статус доставки" "Node.js 22, NestJS standalone (фоновий процес)"
        }

        // Рівень 1 - системний контекст (без технологій)
        patient -> dcc "Вносить показники, переглядає статистику, шукає аптеки"
        doctor -> dcc "Переглядає дані пацієнтів, встановлює межі, коментує звіти"
        admin -> dcc "Веде довідники системи"
        dcc -> overpass "Запитує перелік аптек поблизу пацієнта"
        dcc -> notify "Передає alert для доставки одержувачам"
        notify -> patient "Доставляє alert про критичне значення"
        notify -> doctor "Доставляє alert про критичне значення"
        notify -> trusted "Доставляє alert про критичне значення"

        // Рівень 2 - контейнери
        patient -> web "Вносить показники, переглядає статистику, шукає аптеки" "HTTPS"
        doctor -> web "Переглядає дані пацієнтів, встановлює межі, коментує звіти" "HTTPS"
        admin -> web "Веде довідники системи" "HTTPS"
        web -> api "Викликає API з токеном доступу" "JSON/HTTPS"
        api -> db "Читає й записує дані" "SQL/TCP (TLS)"
        api -> notify "Передає alert пацієнту, лікарю й довіреній особі" "SMTP / HTTPS"
        api -> overpass "Запитує аптеки в радіусі від пацієнта" "HTTPS (Overpass QL)"
        api -> queue "Ставить недоставлене сповіщення в чергу" "AMQP" "Async"
        worker -> queue "Отримує сповіщення для повторної спроби" "AMQP" "Async"
        worker -> notify "Повторно передає alert для доставки" "SMTP / HTTPS"
        worker -> db "Оновлює статус доставки" "SQL/TCP (TLS)"

        // Рівень 3 - компоненти контейнера «Сервер DiaCare»
        web -> authCtl "Надсилає облікові дані" "JSON/HTTPS"
        web -> authFilter "Надсилає запити з токеном доступу" "JSON/HTTPS"
        authCtl -> authSvc "Передає облікові дані"
        authFilter -> diaryCtl "Передає запит пацієнта"
        authFilter -> linkCtl "Передає запит пацієнта або лікаря"
        authFilter -> reportCtl "Передає запит лікаря"
        authFilter -> limitsCtl "Передає запит лікаря"
        authFilter -> pharmacyCtl "Передає запит пацієнта"
        authFilter -> refCtl "Передає запит адміністратора"
        diaryCtl -> diaryMgr "Передає дані показника або файл імпорту"
        linkCtl -> linkMgr "Передає запит прикріплення"
        reportCtl -> reportSvc "Передає запит звіту або коментар"
        limitsCtl -> limitsMgr "Передає нові межі"
        pharmacyCtl -> pharmacySvc "Передає параметри пошуку"
        refCtl -> refMgr "Передає зміни довідника"
        diaryMgr -> criticality "Викликає перевірку критичності (include UC-04)"
        criticality -> notifMgr "Ініціює alert для критичного значення (extend UC-05)"
        authSvc -> repos "Читає обліковий запис"
        diaryMgr -> repos "Читає пацієнта, зберігає запис"
        linkMgr -> repos "Зберігає прикріплення, читає пацієнтів лікаря"
        reportSvc -> repos "Читає записи й межі, зберігає коментар"
        limitsMgr -> repos "Перевіряє прикріплення, зберігає межі"
        refMgr -> repos "Читає й зберігає довідники"
        notifMgr -> repos "Зберігає сповіщення й статуси"
        notifMgr -> notifyAdapter "Передає доставки на відправлення"
        pharmacySvc -> overpassAdapter "Передає запит пошуку"
        repos -> db "Читає й записує дані" "SQL/TCP (TLS)"
        notifyAdapter -> notify "Передає alert для доставки" "SMTP / HTTPS"
        notifyAdapter -> queue "Ставить недоставлене в чергу" "AMQP" "Async"
        overpassAdapter -> overpass "Запитує аптеки" "HTTPS (Overpass QL)"

        // Розгортання
        prod = deploymentEnvironment "Production" {

            deploymentNode "Пристрій користувача" "" "ПК або смартфон, веб-браузер" {
                webInst = containerInstance web
            }

            deploymentNode "Серверна інфраструктура" "" "Сервери з розташуванням згідно з вимогами CON-02" {

                deploymentNode "Сервер застосунків" "" "Ubuntu Server 24.04 LTS, Docker Engine" {
                    proxy = infrastructureNode "Зворотний проксі" "Завершує TLS, роздає статичні файли SPA, маршрутизує /api" "nginx"
                    apiInst = containerInstance api
                    workerInst = containerInstance worker
                    queueInst = containerInstance queue
                }

                deploymentNode "Сервер бази даних" "" "Ubuntu Server 24.04 LTS" {
                    deploymentNode "СКБД" "" "MySQL 8 Community Server, шифрування таблиць (at rest)" {
                        dbInst = containerInstance db
                    }
                }
            }
        }

        webInst -> proxy "Завантажує SPA й надсилає запити до API" "HTTPS, порт 443"
        proxy -> apiInst "Передає запити до API" "HTTP, порт 3000"
    }

    views {

        // у веб-інтерфейсі Structurizr ховає опис і дату під діаграмою; назва лишається
        properties {
            "structurizr.description" "false"
            "structurizr.metadata" "false"
        }

        systemContext dcc "Context" "Діаграма системного контексту" {
            title "DiaCare Connect: системний контекст"
            include *
            include trusted
            autoLayout lr
        }

        container dcc "Containers" "Діаграма контейнерів" {
            title "DiaCare Connect: контейнери"
            include *
            // зв'язки доставки alert одержувачам показано на діаграмах контексту й UC-05
            exclude relationship==notify->patient
            exclude relationship==notify->doctor
            exclude relationship==notify->trusted
            autoLayout tb
        }

        component api "Components" "Діаграма компонентів контейнера «Сервер DiaCare»" {
            title "Сервер DiaCare: компоненти"
            include *
            // зв'язок показано на діаграмі контейнерів
            exclude relationship==web->api
            autoLayout tb
        }

        dynamic dcc "UC05" "Динамічна діаграма UC-05 «Отримати alert про критичне значення»" {
            title "DiaCare Connect: UC-05 «Отримати alert про критичне значення»"
            patient -> web "Підтверджує внесення показника (UC-02)"
            web -> api "Надсилає запит на внесення показника"
            api -> db "Зберігає запис, читає межі; показник критичний (UC-02, UC-04)"
            api -> db "Реєструє сповіщення й доставки (UC-05, кр. 1-2)"
            api -> notify "Передає alert пацієнту (UC-05, кр. 3-4)"
            api -> notify "Передає alert лікарю й довіреній особі (паралельно)"
            notify -> patient "Доставляє alert пацієнту (SMS або e-mail)"
            notify -> doctor "Доставляє alert лікарю"
            notify -> trusted "Доставляє alert довіреній особі"
            api -> db "Зберігає статуси доставки (UC-05, кр. 6)"
            api -> queue "[помилка доставки] Ставить у чергу повтору (виняток 6a)"
            autoLayout lr 300 260
        }

        deployment dcc prod "Deployment" "Діаграма розгортання, середовище Production" {
            title "DiaCare Connect: розгортання, середовище Production"
            include *
            // запити від браузера проходять через зворотний проксі
            exclude relationship==webInst->apiInst
            autoLayout lr
        }

        styles {
            element "Element" {
                color #ffffff
            }
            element "Person" {
                shape Person
                background #08427b
            }
            element "Recipient" {
                background #5b7fa6
            }
            element "Software System" {
                background #438dd5
            }
            element "External" {
                background #8b8b8b
            }
            element "Container" {
                background #438dd5
            }
            element "Browser" {
                shape WebBrowser
            }
            element "Database" {
                shape Cylinder
            }
            element "Queue" {
                shape Pipe
            }
            element "Component" {
                background #b7d6f4
                color #000000
            }
            element "Deployment Node" {
                color #000000
                background #ffffff
            }
            element "Infrastructure Node" {
                background #e5e5e5
                color #000000
            }
            relationship "Relationship" {
                style dashed
            }
            relationship "Async" {
                style dotted
            }
        }
    }
}
