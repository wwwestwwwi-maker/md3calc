# M3 Calc — калькулятор в стиле Material 3 (SwiftUI, iOS 16+)

## Как получить .ipa (без Mac)
1. Создай репозиторий на GitHub и залей туда всё содержимое этой папки (включая `.github`).
2. Открой вкладку **Actions → Build IPA** (запустится сам после push, или Run workflow).
3. Когда сборка завершится, скачай артефакт **M3Calc-ipa** → внутри `M3Calc.ipa`.
4. IPA собран **без подписи** — подпиши и установи через Feather / AltStore / Sideloadly.

## Если есть Mac
`brew install xcodegen && xcodegen generate && open M3Calc.xcodeproj`
