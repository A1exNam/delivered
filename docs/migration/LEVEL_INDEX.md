# Адреса, коды и проверенные моменты торможения

Снимок правил 1.0 из [LEVELS.csv](../LEVELS.csv), [Book](../../content/book.gd), [summary.csv](../../reports/summary.csv) и [787 строк диапазонов](../../reports/level_windows.csv). Здесь собраны фактические ответы модели. У исходного замысла и прототипных параметров отдельный [первичный источник](prompts/DELIVERED_Godot_4_8_Prompt.txt#L254-L413). После новой калибровки актуальны заново принятые результаты перебора.

Каждое n — номер тика на частоте 60 Гц после старта. Границы включены. Время в секундах равно n/60. Например, на 01 идеал достигается при n=146–154, центральный тест n=150 — через 2,5 с. В игровом интерфейсе выбирают момент торможения, технический тик передают только тесту.

```bash
godot --headless --path . --script res://tests/level_sweep.gd -- --level=01 --tick=150
```

## Районы, маршруты и косметика


| Район | Маршрут | Заказы | Сосед | Награда маршрута |
| --- | --- | --- | --- | --- |
| Happy Suburbs | Wedding Run | 01–05 | R01 | Heart decal |
| Happy Suburbs | Morning Rush | 06–10 | R02 | Double horn |
| Downtown | Dinner & TV | 11–15 | R03 | Pizza decal |
| Downtown | Moving In | 16–20 | R04 | Window stamp |
| Rich Hills | Handle With Care | 21–25 | R05 | Racing stripe |
| Rich Hills | Pool Party | 26–30 | R06 | Squeaky horn |
| Construction Site | Heavy Notes | 31–35 | R07 | Music stamp |
| Construction Site | Up in the Air | 36–40 | R08 | Balloon decal |
| Absolute Chaos | In Transit | 41–45 | R09 | Checkered wrap |
| Absolute Chaos | The Penthouse | 46–50 | R10 | Wing stamp |

За каждые пять новых особых фото открывается следующая рамка. По порядку — Corner frame, Perforated frame, Double frame, Ribbon frame.

## Грузы в принятой версии

| ID | Груз | Размер | kx / ky / kg | Ядро | Единиц | Адресов |
| --- | --- | --- | --- | --- | --- | --- |
| CA | Wedding Cake | 112×100 | 1 / 1 / 1 | tier_top | 3 | 7 |
| CF | 100 Coffees | 126×68 | 1.01 / 0.99 / 1 | tray | 100 | 8 |
| PZ | 50 Pizzas | 110×106 | 1.02 / 1 / 1 | box | 50 | 5 |
| TV | Big Screen | 124×76 | 1.02 / 1 / 1 | body | 2 | 5 |
| FR | Refrigerator | 76×128 | 0.97 / 1.03 / 1 | body | 2 | 6 |
| AQ | Empty Aquarium | 110×80 | 0.99 / 1.01 / 1 | base | 2 | 3 |
| SO | Sofa | 152×76 | 1.01 / 1 / 1 | body | 3 | 4 |
| EG | Giant Egg | 70×92 | 1 / 0.99 / 1 | capsule | 1 | 4 |
| DU | Rubber Duck | 104×90 | 1 / 0.98 / 0.98 | body | 2 | 3 |
| PO | Inflatable Pool | 96×62 | 1 / 1.01 / 1 | valve | 2 | 4 |
| PN | Grand Piano | 136×96 | 0.96 / 1.04 / 1 | body | 4 | 6 |
| BA | Balloon Bouquet | 96×128 | 0.93 / 0.87 / 0.82 | weight | 3 | 5 |

## Все 60 адресов

Три числа — количество моментов из 199 с результатами ≥1, ≥2, =3. Диапазоны доставки и идеала даны целиком, начиная с наиболее широкого. Тест n взят из representative_tick самого широкого точного окна. Цель указана по обозначению комнаты или опоры. Особые события идут отдельно ниже.

### Основная линия

| ID | Название | Груз → цель | Код | ≥1 / ≥2 / 3 | Доставка | Идеал | Тест n |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 01 | Special Delivery | CA → 3B | 2M5X | 59 / 45 / 9 | 115–173 | 146–154 | 150 |
| 02 | Penthouse | CA → 4A | 2REY | 70 / 30 / 6 | 129–198 | 168–173 | 170 |
| 03 | Café Bounce | CA → 3C | 2VPZ | 75 / 53 / 13 | 121–175, 101–113, 80–86 | 157–166, 111–113 | 161 |
| 04 | Table Service | CA → 3D | 2ZY2 | 57 / 42 / 11 | 115–171 | 138–148 | 143 |
| 05 | One Per Floor | CA → 4B | 369M | 72 / 30 / 6 | 127–198 | 167–172 | 169 |
| 06 | One Hundred | CF → 2A | 3AJN | 55 / 55 / 12 | 119–173 | 140–151 | 145 |
| 07 | Last Cup | CF → 3A | 3ETP | 70 / 62 / 9 | 129–198 | 152–160 | 156 |
| 08 | Air Roast | CF → 4C | 3K43 | 71 / 71 / 11 | 128–198 | 150–160 | 155 |
| 09 | Takeaway | CF → 3F | 3PD4 | 50 / 50 / 50 | 125–174 | 125–174 | 149 |
| 10 | Coffee Break | CF → 3B | 3TN5 | 68 / 63 / 22 | 136–198, 94–98 | 149–162, 191–198 | 155 |
| 11 | Pizza Tower | PZ → 3P | 3XX6 | 38 / 38 / 12 | 125–162 | 146–157 | 151 |
| 12 | Ten Downstairs | PZ → 4P | 448R | 64 / 47 / 8 | 135–198 | 168–175 | 171 |
| 13 | Live Broadcast | TV → 3T | 48HS | 43 / 43 / 12 | 131–173 | 149–160 | 154 |
| 14 | Closing Time | TV → 3C | 4CST | 67 / 32 / 8 | 132–198 | 156–163 | 159 |
| 15 | Pizza Channel | PZ → 4T | 4H37 | 100 / 100 / 15 | 135–198, 75–110 | 93–100, 160–166 | 96 |
| 16 | Upright Please | FR → 3K | 4MC8 | 29 / 29 / 8 | 127–155 | 148–155 | 151 |
| 17 | Door Policy | FR → 4K | 4RM9 | 31 / 23 / 9 | 141–171 | 151–159 | 155 |
| 18 | Night Shift | FR → 3M | 4VWA | 52 / 52 / 8 | 73–98, 130–155 | 148–155 | 151 |
| 19 | Fish Hotel | AQ → 3F | 527V | 37 / 37 / 10 | 124–160 | 136–145 | 140 |
| 20 | Aquarium Express | AQ → 4F | 56GW | 109 / 98 / 87 | 139–198, 65–113 | 65–113, 139–176 | 89 |
| 21 | Wide Load | SO → 3S | 5ARX | 64 / 64 / 11 | 129–172, 102–121 | 138–143, 114–118 | 140 |
| 22 | Mind the Gap | SO → 3V | 5F2B | 28 / 21 / 11 | 138–165 | 155–165 | 160 |
| 23 | Breakfast | EG → 3E | 5KBC | 40 / 40 / 11 | 123–162 | 148–158 | 153 |
| 24 | Sunny Side | EG → 4E | 5PLD | 39 / 34 / 7 | 129–155, 192–198, 119–123 | 192–198 | 195 |
| 25 | Room Service | EG → 3H | 5TVE | 37 / 37 / 17 | 134–170 | 150–166 | 158 |
| 26 | Rubber Royalty | DU → 3D | 5Y6S | 43 / 36 / 8 | 124–166 | 140–147 | 143 |
| 27 | High Dive | DU → 4D | 64F2 | 74 / 47 / 13 | 142–198, 85–101 | 170–178, 98–101 | 174 |
| 28 | Just Add Air | PO → 3P | 68Q3 | 64 / 40 / 13 | 135–198 | 151–163 | 157 |
| 29 | Tight Fit | PO → 3N | 6CZ4 | 48 / 46 / 7 | 151–198 | 170–176 | 173 |
| 30 | Double Splash | DU → 4W | 6HAG | 76 / 42 / 6 | 143–198, 116–135 | 163–167, 116 | 165 |
| 31 | First Note | PN → 3P | 6MKH | 36 / 33 / 7 | 124–159 | 136–142 | 139 |
| 32 | Grand Entrance | PN → 3G | 6RUJ | 40 / 40 / 9 | 132–164, 108–114 | 156–164 | 160 |
| 33 | Crane Solo | PN → 4C | 6W5W | 58 / 58 / 8 | 141–198 | 166–173 | 169 |
| 34 | Freight Lift | FR → 4L | 72E6 | 95 / 55 / 9 | 77–129, 147–169, 58–71, 73–75, 55–56 | 157–165 | 161 |
| 35 | Three Notes | PN → 4M | 76P7 | 102 / 102 / 15 | 138–198, 75–115 | 163–170, 91–97 | 166 |
| 36 | Balloon Mail | BA → 3B | 7AY8 | 83 / 69 / 11 | 116–198 | 139–149 | 144 |
| 37 | Sharp Turn | BA → 4B | 7F9L | 57 / 45 / 6 | 142–198 | 171–176 | 173 |
| 38 | Ribbon Cutter | BA → 3R | 7KJM | 45 / 14 / 14 | 117–161 | 117–130 | 123 |
| 39 | Wind Tunnel | TV → 4T | 7PTN | 61 / 61 / 8 | 138–198 | 188–195 | 191 |
| 40 | Soft Landing | SO → 4S | 7U42 | 85 / 85 / 6 | 141–198, 80–106 | 156–161 | 158 |
| 41 | Open Top | CF → B1 | 7YD3 | 55 / 55 / 11 | 113–167 | 131–139, 166–167 | 135 |
| 42 | Pizza Express | PZ → B2 | 84NB | 38 / 38 / 17 | 114–145, 193–198 | 132–142, 193–198 | 137 |
| 43 | Next Stop | EG → B3 | 88XC | 25 / 25 / 6 | 128–152 | 146–151 | 148 |
| 44 | Moving Picture | TV → B4 | 8D8Q | 63 / 34 / 6 | 136–198 | 151–156 | 153 |
| 45 | Parade Float | BA → B5 | 8HHR | 60 / 30 / 4 | 139–198 | 153–156 | 154 |
| 46 | Fold First | PO → 4P | 8MSS | 43 / 27 / 8 | 156–198 | 171–178 | 174 |
| 47 | Rooftop Concert | PN → 4C | 8S36 | 76 / 76 / 13 | 143–198, 92–111 | 168–174, 106–111 | 171 |
| 48 | The Long Way | FR → 4L | 8WC7 | 40 / 34 / 6 | 124–142, 70–80, 58–63, 65–68 | 136–141 | 138 |
| 49 | Hundred Guests | CF → 4F | 92MF | 89 / 50 / 23 | 136–198, 78–103 | 164–177, 190–198 | 170 |
| 50 | Delivered! | CA → 4B | 96WG | 94 / 40 / 7 | 132–198, 96–122 | 171–177 | 174 |

### Соседи

| ID | Название | Груз → цель | Код | ≥1 / ≥2 / 3 | Доставка | Идеал | Тест n |
| --- | --- | --- | --- | --- | --- | --- | --- |
| R01 | A Bigger Bowl | AQ → 2B | 9B7U | 18 / 18 / 13 | 91–108 | 91–103 | 97 |
| R02 | The Missing One | CF → 2B | 9FGV | 23 / 23 / 6 | 102–124 | 111–116 | 113 |
| R03 | Better Reception | TV → 2T | 9KRW | 17 / 17 / 17 | 107–123 | 107–123 | 115 |
| R04 | Spare Door | FR → 1M | 9Q2A | 19 / 17 / 11 | 97–115 | 105–115 | 110 |
| R05 | Shade Included | SO → 2S | 9UBB | 20 / 20 / 7 | 108–127 | 118–124 | 121 |
| R06 | No Diving | PO → 2D | 9YLC | 16 / 16 / 10 | 111–126 | 117–126 | 121 |
| R07 | Encore | PN → 2G | A4VL | 31 / 31 / 20 | 104–129, 84–88 | 104–120, 86–88 | 112 |
| R08 | Untangled | BA → 3R | A96Y | 95 / 95 / 9 | 51–102, 113–155 | 140–148 | 144 |
| R09 | Wait Here | PZ → S2 | ADFZ | 18 / 18 / 14 | 110–127 | 110–123 | 116 |
| R10 | Anniversary | CA → 3B | AHQ2 | 84 / 38 / 7 | 120–171, 74–105 | 157–163 | 160 |

## Особые кадры

Код F открывает испытание с тем же заказом и отдельной целью. В обычной игре это событие может совпасть с промахом. Текст подсказки взят из Book.SPECIAL.

| Фото | Название | Адрес | Код F | Подсказка | Тики | Тест n |
| --- | --- | --- | --- | --- | --- | --- |
| F01 | Fish Cake | 01 | AMZ3 | Give the fish a taste. | 88–113 | 100 |
| F02 | Wrong Wedding | 02 | ASAF | Find the other couple. | 94–113 | 103 |
| F03 | Calculated | 03 | AWKG | Bounce off the awning. | 101–113, 80–86 | 107 |
| F04 | Everybody Gets Cake | 05 | B2UQ | One tier on every plate. | 127–137 | 132 |
| F05 | 99 Problems | 07 | B754 | Lose just one cup. | 129–136 | 132 |
| F06 | Nothing Happened | 07 | BBE5 | Catch the last cup. | 180–187 | 183 |
| F07 | Dinner for Ten | 12 | BFP6 | Share exactly ten downstairs. | 135–151 | 143 |
| F08 | Still Works | 14 | BKY7 | Crack the screen and deliver. | 164–198 | 181 |
| F09 | Open House | 17 | BQ9K | Leave the door outside. | 164–171 | 167 |
| F10 | Lampshade | 19 | BUJL | Cover the lamp upside down. | 124–126 | 125 |
| F11 | Taking the Lift | 20 | BYTM | Ride the lift into the room. | 65–113 | 89 |
| F12 | Outdoor Seating | 21 | C548 | Park on the umbrella. | 122–127, 98–101 | 124 |
| F13 | Self Delivery | 24 | C9D9 | Hatch before the nest. | 119–123 | 121 |
| F14 | King of the Pool | 27 | CDNA | Keep the crown downstairs. | 102–105 | 103 |
| F15 | No More Balcony | 29 | CHXB | Inflate against the arch. | 114–142 | 128 |
| F16 | On the Beat | 35 | CN8P | Play three different notes. | 63–86 | 74 |
| F17 | One String Left | 38 | CSHQ | Land with one bunch. | 139–161 | 150 |
| F18 | Catch That Bus | 42 | CWSR | Catch a bus moving away. | 193–198 | 195 |
| F19 | Last Call | 49 | D33C | Send the last cup late. | 187–198 | 192 |
| F20 | Professional | 50 | D7CD | Perfect. No detours. | 171–177 | 174 |

## Откуда приходят жалобы

Тики относятся к исходному адресу. Код R относится уже к ответному заказу. Для проверки альтернативного пути закрыть соответствующую пятёрку без специального промаха. Сам заказ доступен и в Neighbors.

| Заказ | Пришёл с | Событие | Тики | Тест n | Письмо | Код R |
| --- | --- | --- | --- | --- | --- | --- |
| R01 | 01 | Ярус в аквариуме 2B | 88–113 | 100 | Need a new tank. Fish is in a salad bowl. | 9B7U |
| R02 | 10 | Потерян кофе или занят чужой этаж | 0–135 | 67 | Mine was the missing one. | 9FGV |
| R03 | 13 | Касание антенны | 82–106 | 94 | We can only get the weather. | 9KRW |
| R04 | 18 | Отделённая дверь осталась снаружи, касание вывески | 156–198, 104–129 | 177 | Keep the magnets. | 9Q2A |
| R05 | 21 | Диван остановился на зонте | 122–127, 98–101 | 124 | We needed a seat anyway. | 9UBB |
| R06 | 27 | Утка с короной в нижнем бассейне | 102–105 | 103 | The duck needs its own pool. | 9YLC |
| R07 | 32 | Касание навеса | 77–86 | 81 | Same tune. Lower floor. | A4VL |
| R08 | 38 | Контакт с иглами и лопнувшая связка | 131–165 | 148 | Please untie the crane. | A96Y |
| R09 | 42 | Контакт со скамьёй | 80–89 | 84 | We missed the bus, too. | ADFZ |
| R10 | 50 | Ярус в аквариуме 2B | 92–95, 88–89 | 93 | Same address. One piece, please. | AHQ2 |

## Порядок Daily Delivery

Отсчёт от нуля по остатку от деления номера дня UTC на 30. При недостоверной дате резервный адрес 03.

03 → 07 → F03 → 13 → 16 → R01 → 21 → 24 → 27 → F05 → 29 → 31 → R05 → 35 → 36 → F11 → 40 → 42 → 45 → R09 → 47 → F08 → 49 → 50 → 05 → F14 → 19 → 30 → 43 → F20.

## Как проверить происхождение таблицы

Все указанные диапазоны доставок, идеалов, фото и жалоб при подготовке сверены потиково со свежим полным прямым прогоном из чистого клона. Для каждого адреса проверены три суммы и две максимальные ширины. Коды сопоставлены с Book. Отдельные категории direct, direct_perfect, lift, bounce, причины промаха и X колеса см. в исходном CSV. Каждая строка сырого JSONL хранит в начале ID, тик, число штампов, индекс комнаты, путь, список F, код R и отпечаток. Полная схема описана в [отчёте](../../QA_REPORT.md).
