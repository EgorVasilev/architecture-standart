workspace "Bank Standart" "Description" {

    !identifiers hierarchical

    model {
        user = person "Авторизованный клиент банка"
        userGuest = person "Неавторизованный клиент банка"
        managerFront = person "Менеджер front-офиса"
        managerDeposit = person "Менеджер по депозитам back-офиса"
        operator = person "Оператор call-центра"
        operatorPart = person "Оператор партнёрского call-центра"

        partnerCallCenter = softwareSystem "Система партнёрского call-центр" {
            tags "External"
            description "Дополнительный call-центр при высокой нагрузке на основной"
        }

        callCenter = softwareSystem "Система call-центра" {
            tags "External"
            description "Работает на платформе подрядчика Y"
        }

        telecom = softwareSystem "Телеком-оператор " {
            tags "External"
            description "Осуществляет рассылку SMS"
        }

        bank = softwareSystem "Банк Стандарт" {
            wa = container "Сайт" {
                tags "WebUI"
                description "Веб-сайт банка: маркетинговые предложения, создание заявок на открытие депозита"
                technology "PHP, React.js"
            }

            waDB = container "БД Сайта" {
                tags "Database"
                technology "MS SQL"
            }

            onlineBankApp = container "Онлайн-банк" {
                tags "WebUI"
                description "Приложение для клиентов, поддержка подрядчиком X"
                technology "ASP.NET MVC 4.5, .NET Framework 4.5, MS SQL"

                ui = component "Пользовательский интерфейс" {
                    tags "WebUI"
                    description "Поддерживается и банком, и подрядчиком Х"
                }

                core = component "Ядро системы" {
                    description "Основная логика, поддержка подрядчиком X"
                    technology "ASP.NET MVC 4.5, .NET Framework 4.5, MS SQL"
                }
            }

            onlineBankAppDB = container "БД Онлайн-банка" {
                tags "Database"
                technology "MS SQL"
            }

            abs = container "АБС" {
                tags "ABS"
                description "Десктопный клиент АБС"
                technology "Delphi"
            }

             absDB = container "АБС БД" {
                tags "Database"
                description "Основная логика работы системы (PL-SQL) и хранение данных"
                technology "Oracle, PL-SQL"
            }

            telecomGateway = container "SMS-шлюз" {
                description "Обеспечивает взаимодействие с телеком-оператором X"
            }

            filesStorage = container "Хранилище файлов" {
                tags "Database"
                description "XLS документы процентных ставок и т.д."
            }

            messageBus = container "Очередь сообщений" {
                tags "Bus"
                technology "Kafka"
            }

            ratesService = container "Процентные ставки" {
                tags "Microservice"
                description "Инкапсулирует процесс получения актуальных процентных ставок"
                technology "PHP, PhpSpreadsheet/SimpleXLSX"
            }
        }

        userGuest -> bank.wa "Просмотр акций, новостей, списка депозитов для открытия, заявки на открытие депозитов" "Web browser"
        user -> bank.wa "Просмотр акций, новостей, списка депозитов для открытия, заявки на открытие депозитов" "Web browser"
        user -> bank.onlineBankApp "Просмотр счёта(ов), депозитов, открытие новых депозитов" "Web browser"

        managerFront -> bank.abs "Осуществляет формирование заявок и открытие депозитов" "Web browser / Desktop App"

        managerDeposit -> bank.abs "Обработка заявок на открытие депозита" "Web browser / Desktop App"

        operator -> callCenter "Регистрирует заявки на открытие депозита"
        operatorPart -> partnerCallCenter "Регистрирует заявки на открытие депозита"

        bank.onlineBankApp -> bank.abs "Обращается за списком депозитов" "HTTP, JSON"
        bank.onlineBankApp -> bank.messageBus "Считывает изменения в процентных ставках, списка депозитов и их статусов" "JSON"
        bank.onlineBankApp -> bank.messageBus "Сообщает о заявке на открытие депозита" "JSON"
        bank.onlineBankApp -> bank.onlineBankAppDB "Читает и пишет" "SQL"

        bank.abs -> bank.absDB "Обработка и хранение данных" "PL-SQL"
        bank.abs -> bank.telecomGateway "Отправляет комманду на оповещение клиента"
        bank.abs -> callCenter "Запрашивает список открытых заявок, оставленных в call-центре"
        bank.abs -> bank.messageBus "Считывает заявки на открытие депозита с возможной для него"

        bank.ratesService -> bank.filesStorage "Считывает изменения в ежедневном XLS-отчёте по процентным ставкам" "Inotify/PhpSpreadsheet"
        bank.ratesService -> bank.messageBus "Сообщает об изменениях в процентных ставках" "JSON" \

        bank.wa -> bank.waDB "Читает список депозитов, пишет заявки" "SQL"
        bank.wa -> bank.messageBus "Сообщает о заявке на открытие депозита" "JSON"

        bank.telecomGateway -> telecom "Запрашивает отправку SMS" "HTTP, JSON"

        callCenter -> partnerCallCenter "Запрашивает список открытых заявок, оставленных в call-центре" "HTTPS, JSON"
    }

    views {
        systemContext bank "SystemDiagram" {
            include *
            autolayout lr
        }

        container bank "Containers" {
            include *
        }

        styles {
            element "Element" {
                color #0773af
                stroke #0773af
                strokeWidth 7
                shape roundedbox
            }
            element "Person" {
                shape person
            }
            element "Database" {
                shape cylinder
            }

            element "WebUI" {
                shape WebBrowser
            }

            element "Microservice" {
                shape Hexagon
            }

            element "Bus" {
                shape Pipe
            }

            element "Boundary" {
                strokeWidth 5
            }

            element "External" {
                stroke gray
            }

            relationship "Relationship" {
                thickness 4
            }
        }
    }

    configuration {
        scope softwaresystem
    }

}