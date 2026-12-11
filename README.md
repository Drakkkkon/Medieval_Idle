# Medieval Idle

Идле-игра в духе средневековой гравюры. Godot 4.4 (GDScript), портретная ориентация.

- Развивайте ремёсла, армию и двор — ресурсы идут сами, в том числе пока вас нет (офлайн до 4 часов, «Хроники» продлевают).
- Нажимайте на замок — собираете дань.
- Отправляйте отряды на гекс-карту, захватывайте земли ради дохода и славы.
- Рынок обменивает зерно, железо и руны на золото и обратно.
- Сохранение автоматическое.

## Сборка
Сборка идёт в GitHub Actions (`.github/workflows/build.yml`): при каждом push в `main` получаются
`MedievalIdle.apk` (Android) и `MedievalIdle.exe` (Windows) в релизе **latest**.

Локально: откройте папку в Godot 4.4.1 и запустите, либо `godot --headless --export-release "Windows Desktop" build/windows/MedievalIdle.exe`.

Графика — гравюры, сгенерированные для проекта. Шрифты Old Standard TT и UnifrakturCook — SIL OFL.
