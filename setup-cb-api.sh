#!/bin/sh
set -e
mkdir -p src
for r in counterparty-lib counterparty-cli indexd-server counterblock; do
  [ -d src/$r ] || git clone -b monaparty https://github.com/monaparty/$r.git src/$r
done
sed -i "s/'ipfshttpclient==0.6.1'/'ipfshttpclient==0.4.13'/; s/'flask==1.0.0'/'flask==0.11.1'/; s/'pillow==7.1.0'/'pillow==3.2.0'/; s/'lxml==4.6.2'/'lxml==3.6.0'/" src/counterblock/setup.py
for f in monacoin/monacoin.conf indexd/indexd.env counterparty/server.conf counterparty/client.conf counterblock/server.conf counterblock/modules.conf; do
  [ -f config/$f ] || cp config/$f.default config/$f
done
[ -f .env ] || cp .env.example .env
echo "config/ の RPC ユーザー・パスワードを編集してから: docker compose -f docker-compose.base.yml -f docker-compose.cb.yml -p federatednode up -d"

