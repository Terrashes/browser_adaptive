# Otus Food

[Открыть приложение в браузере](https://terrashes.github.io/browser_adaptive/)

Каталог рецептов на Flutter для браузера и Android. Чтобы добавить рецепт,
нажмите «+», введите название, добавьте ингредиент и шаг с таймером.
После сохранения рецепт появится в начале списка.

В горизонтальной ориентации форма занимает половину ширины окна.
Рецепты сохраняются через `shared_preferences`. В браузере они доступны
в том же профиле по тому же адресу и порту.

## Запуск

```sh
flutter pub get
flutter run -d edge
```

Для Android выберите устройство из `flutter devices` и выполните
`flutter run -d <id>`.

## Готовая сборка

Распакуйте [web.zip](web.zip) и в папке с `index.html` запустите
локальный сервер, например с помощью Python 3.

```sh
python -m http.server 8080 --bind 127.0.0.1
```

Откройте [127.0.0.1:8080](http://127.0.0.1:8080/).

## Проверка и сборка

```sh
flutter analyze
flutter test
flutter build web --release --no-web-resources-cdn
```

В архив входит содержимое папки `build/web`.
