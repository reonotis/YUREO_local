# YUREO ローカル開発環境

愛犬のシルエットハンガー注文サイト YUREO の Docker 環境です。アプリ本体は `yureo_src/` に置き、別リポジトリで管理します（このリポジトリの管理対象外）。

本番は Xserver（共用レンタルサーバー）を想定しています。そのため DB は MariaDB 10.11 とし、Redis やキューワーカーなどの常駐プロセスは使いません。

## 構成

| コンテナ | 役割 | ホスト側 |
|---|---|---|
| web | Nginx | http://localhost:8004 （管理画面: http://localhost:8004/admin） |
| app | PHP-FPM 8.4 + Laravel 13 | (内部のみ) |
| db | MariaDB 10.11 | localhost:3310 |
| phpmyadmin | DB管理画面 | http://localhost:8084 |
| mailpit | メール確認 | http://localhost:8029 （SMTP: 1029） |
| node | Vite（profile: tools） | http://localhost:5177 |

ポートはルートの `.env` で変更できます。`VITE_PORT` を変える場合は `yureo_src/vite.config.js` の `origin` / `clientPort` も、`APP_PORT` を変える場合は同ファイルの `cors` と `yureo_src/.env` の `APP_URL` も変更してください。

## 初回セットアップ

`yureo_src/` にアプリ本体を配置してから実行します。

```bash
cp .env.example .env
cp yureo_src/.env.example yureo_src/.env
docker compose build app
docker compose run --rm --no-deps app composer install
docker compose up -d
docker compose exec app php artisan key:generate
docker compose exec app php artisan migrate
docker compose run --rm node npm install
docker compose run --rm node npm run build
```

ホストの UID / GID が 1000 でない場合は、ルートの `.env` に `HOST_UID` / `HOST_GID` を書いてからビルドしてください。

## よく使うコマンド

```bash
docker compose up -d
docker compose down
docker compose logs -f app
docker compose exec app php artisan <command>
docker compose exec app php artisan test
docker compose exec app php artisan make:filament-user   # 管理者を作成

docker compose run --rm --service-ports node npm run dev  # 開発サーバー
docker compose run --rm node npm run build                # 本番用ビルド
docker compose run --rm node npm run typecheck            # 型チェック
```
