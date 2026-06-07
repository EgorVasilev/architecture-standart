workspace "Bank Standart" "Description" {

    !identifiers hierarchical

    model {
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

        bank = softwareSystem "Банк Стандарт" {
            filesStorage = container "Облачное хранилище файлов" {
                tags "Bucket"
                description "XLS документы процентных ставок и т.д."
                technology "GoogleSheets/Яндекс Документы/МойОфис"
            }

            ratesSpreadsheetsGateway = container "Шлюз доступа к таблицам процентных ставок" {
                description "Политики доступа к облачным документам, proxy к облачным документам"
                technology "Google Workspace Admin Policies, Google Drive API"
            }
        }

        callCenter -> partnerCallCenter "Запрашивает список открытых заявок, оставленных в call-центре" "HTTPS, JSON"

        bank.ratesSpreadsheetsGateway -> bank.filesStorage "Доступ к документам и таблицам"
        operator -> bank.ratesSpreadsheetsGateway "Открывает документ с процентными ставками по ссылке (Read-only)"
        operatorPart -> bank.ratesSpreadsheetsGateway "Открывает документ с процентными ставками по ссылке (Read-only)"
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

            element "Bucket" {
                shape bucket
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