# federatednode (counterblock-api branch)

Monaparty の **counterblock API（`/_api`）を、自前の monacoind と既存の IPFS の上で動かす**ための
構成です。`indexd` + `counterparty-server`（v9）+ `counterblock` + `mongodb` + `redis` を
Docker Compose で起動します。mainnet 専用です。

> `fednode.py` は使いません。`docker compose` を直接使ってください。

## 事前に必要なもの

| 項目 | 内容 |
|---|---|
| OS / Docker | Linux、Docker Engine、**Docker Compose v2**（`docker compose`） |
| monacoind | v0.20.4.0。**同じマシンで mainnet が最新まで同期済み**であること |
| IPFS | kubo の API が `127.0.0.1:5001` で動いていること |
| ディスク | monacoind のチェーンと txindex、counterparty DB、mongodb の分 |

### monacoin.conf（必須の項目）

```ini
server=1
txindex=1
rpcuser=<ユーザー>
rpcpassword=<パスワード>
rpcallowip=127.0.0.1
rpcbind=127.0.0.1
rpcthreads=16
rpcworkqueue=128
rpcservertimeout=300
[main]
zmqpubhashtx=tcp://127.0.0.1:28832
zmqpubhashblock=tcp://127.0.0.1:28832
```

addrindex パッチ版は不要です。`rpcworkqueue` が小さいと、monacoind の再起動直後に
counterparty が `503 Service Unavailable` で止まります。

## 使い方

```bash
git clone -b counterblock-api https://github.com/namuyan/federatednode.git
cd federatednode
./setup-cb-api.sh          # src/ の取得、依存の版の調整、設定ファイルの雛形作成
```

1. `config/` の下の次のファイルを編集し、**RPC のユーザー名とパスワードを揃える**。
   - `monacoin/monacoin.conf`（参考用。実際の monacoind の設定に合わせる）
   - `indexd/indexd.env`、`counterparty/server.conf`、`counterparty/client.conf`、`counterblock/server.conf`
2. 起動する。

```bash
docker compose -f docker-compose.base.yml -f docker-compose.cb.yml -p federatednode build
docker compose -f docker-compose.base.yml -f docker-compose.cb.yml -p federatednode up -d
```

毎回打つのは長いので、`.bashrc` に alias を登録すると便利です。

```bash
alias dc='docker compose -f ~/federatednode/docker-compose.base.yml -f ~/federatednode/docker-compose.cb.yml -p federatednode'
```

## ポート

| サービス | ポート | 備考 |
|---|---|---|
| counterparty-server | 4000 | API（認証あり） |
| counterblock | 4100 | `/api/`。公開するときはリバースプロキシ経由 |
| indexd | 8432 | 内部用 |
| mongodb / redis | 27017 / 6379 | 127.0.0.1 のみ |

## 同期について

- counterparty が創世から追いつくまで、**日単位**かかります。
- 同期中、counterblock は `Monaparty database is behind backend` (503) を繰り返しますが、
  正常です。追いつけば自動で進みます。
- 進み具合は、`blocks` 表の最大の `block_index` と `monacoin-cli getblockcount` を比べて確認します。
- monacoind を再起動するときは、先に `dc stop counterblock counterparty indexd` で止めます。

## 公開するとき（Caddy の例）

```caddyfile
example.com {
	@cb path /_api /_api/
	handle @cb {
		rewrite * /api/
		reverse_proxy 127.0.0.1:4100
	}
}
```

## 既知の制約

古いイメージ（Python 3.5）に合わせるため、次の暫定対応をしています。

- `counterblock/setup.py` の `flask`、`pillow`、`lxml`、`ipfshttpclient` の版を、イメージに入っているものに下げています（`setup-cb-api.sh`）。
- `ipfshttpclient` 0.4.13 を、新しい kubo に対応させるため、派生イメージでパッチしています（`docker/counterblock-fix`）。
- `monaparty/indexd-server:latest`（2020-10-01 ビルド）は、アドレスの検索範囲が高さ 2,500,000 までに固定されていて、それより後の UTXO・取引を返しません（`get_unspent_txouts`、`search_raw_transactions`、counterblock の `get_chain_address_info` などが空になる）。派生イメージで 25,000,000 に広げています（`docker/indexd-fix`。`monaparty/indexd-server` の `c24102d` と同じ変更）。索引の取り直しは要りません。既に動かしている場合は `dc build indexd && dc up -d indexd` で入れ替えます。
- **`pillow 3.2.0` には既知の脆弱性があります。** 外部の IPFS データを扱うため、公開する場合は注意してください。

## ライセンス・元のリポジトリ

[monaparty/federatednode](https://github.com/monaparty/federatednode) の fork です。

