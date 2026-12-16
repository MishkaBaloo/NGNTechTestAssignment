# Premium Bricks

**iOS 26+ · Swift 6 · SwiftUI · MVVM**

Один екран підписки для iPhone. Покупки й відновлення імітуються локально, без StoreKit, реальних списань і сторонніх залежностей.

## Запуск

Відкрийте `NGNTechTestAssignment.xcodeproj` у Xcode. Виберіть схему `NGNTechTestAssignment` і симулятор iPhone з iOS 26+.

- **⌘R** відкриває екран підписки з вибраним тарифом **Yearly**.
- **⌘U** запускає [чотири UI-тести](NGNTechTestAssignmentUITests/PaywallUITests.swift), зокрема перевірку зі збільшеним шрифтом.

## Як перевірити екран

Виконайте кроки по черзі за один запуск.

| Дія | Очікуваний результат |
| --- | --- |
| Натисніть **Restore Purchases** до першої покупки | **No purchases found** |
| Виберіть **Monthly** і натисніть **Start Free Trial** | **Free trial started** |
| Виберіть **Yearly** і натисніть **Restore Purchases** | **Purchases restored**. Знову вибрано **Monthly** |
| Виберіть **Yearly** і натисніть **Continue** | **Subscription activated** |

Під час операції приблизно на секунду з’являється індикатор завантаження, а кнопки блокуються. Перезапуск застосунку скидає покупки.

Щоб перевірити підвищений контраст, увімкніть **Settings → Accessibility → Display & Text Size → Increase Contrast**. Текст, кнопки й позначки вибору стануть темнішими.

## Архітектура

- [SubscriptionPlan](NGNTechTestAssignment/Enums/SubscriptionPlan.swift) задає ціни й підписи кнопок.
- [PaywallView](NGNTechTestAssignment/Core/Paywall/Views/PaywallView.swift) відображає стан [PaywallViewModel](NGNTechTestAssignment/Core/Paywall/ViewModels/PaywallViewModel.swift). Картка й основна кнопка оновлюються разом, а під час покупки ViewModel блокує повторні дії.
- ViewModel отримує [PurchaseServicing](NGNTechTestAssignment/Core/Paywall/Services/PurchaseServicing.swift) через ініціалізатор. [MockPurchaseService](NGNTechTestAssignment/Core/Paywall/Services/MockPurchaseService.swift) зберігає останню покупку окремо від поточного вибору. Сервіс можна замінити без змін у SwiftUI.

## Макети й припущення

Обидва макети показують той самий екран. Лише **Monthly** має 7-денний пробний період. Початковий тариф не вказано, тож я вибрав **Yearly** через позначку **Best Value**.

- Зберіг **Save 30%** із макета. За наведеними цінами річна підписка за `$129.99` дає близько 27,7% економії проти 12 платежів по `$14.99`.
- Для **×**, **Terms of Use** і **Privacy Policy** використав системні повідомлення, бо попереднього екрана й адрес документів у завданні немає.

## Мій внесок

Спроєктував архітектуру MVVM і провів повне рев’ю коду. Розділив `Views` і `ViewModels` у `Core/Paywall`, а спільні кольори виніс у [розширення Color](NGNTechTestAssignment/Extensions/Color.swift). Виділив список переваг в окремий компонент і додав `#Preview` для перевірки верстки.

Запропонував тактильний відгук, іконку й екран запуску з логотипом NGN. Особисто звірив обидва стани з макетами, перевірив застосунок на фізичному iPhone та запустив UI-тести.

## Використання AI

Доручив **OpenAI Codex (GPT-6)** першу версію інтерфейсу, підготовку ресурсів із SVG, реалізацію сервісу покупок, хаптиків, контрастної палітри та UI-тестів. Codex також допоміг із README. Для збільшення логотипа використав ImageGen.

У першій версії AI зменшив ілюстрацію й обрізав другий рядок умов підписки. Зі збільшеним шрифтом текст накладався на годинник, хоча тест доступності кнопок проходив. Порівняння скриншотів допомогло виявити обидві проблеми. Codex виправив масштаб, висоту текстових блоків і відображення під час прокручування.
