FROM monaparty/indexd-server:latest
# monaparty/indexd-server:latest（2020-10-01 ビルド）は、アドレスの検索範囲が高さ 0〜2,500,000 に固定されていて、
# それより後の UTXO・取引を返さない。monaparty/indexd-server の c24102d（2021-11-18）と同じく 25,000,000 に広げる。
# 索引の中身は変わらないので、取り直しは要らない。
RUN sed -i 's/heightRange: \[0, 2500000\]/heightRange: [0, 25000000]/' /indexd/lib/express.js \
 && grep -n "heightRange: \[0, 25000000\]" /indexd/lib/express.js
