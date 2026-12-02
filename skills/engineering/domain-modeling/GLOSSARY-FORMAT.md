# GLOSSARY.md の形式

## 構造

```md
# {コンテキスト名}

{このコンテキストが何で、なぜ存在するかの1〜2文の説明。}

## Language

**Order**:
{用語の1〜2文の説明}
_Avoid_: Purchase, transaction

**Invoice**:
配送後に **Order** の **Customer** へ送る、**Order** に対する支払い請求。
_Avoid_: Bill, payment request

**Customer**:
**Order** を行う個人または組織。
_Avoid_: Client, buyer, account
```

`## Language` と `_Avoid_` は形式上のキーワードなので、そのまま使う。用語そのものと説明は、プロジェクトの言語に合わせて書いてよい。

## ルール

- **意見を持つ。** 同じ概念に複数の言葉があるときは、最良のものを1つ選び、他は `_Avoid_` に挙げる。
- **定義は簡潔に。** 最大1〜2文。何をするかではなく、何で*ある*かを定義する。
- **定義内の他の用語集の用語は太字にする。** 定義が別の用語に言及するときは `**Order**` のように書き、周囲の文で両者の関係を述べる。
- **このプロジェクトのコンテキスト固有の用語だけを含める。** 一般的なプログラミング概念(タイムアウト、エラーの種類、ユーティリティのパターン)は、プロジェクトが多用していても含めない。用語を追加する前に、これはこのコンテキスト固有の概念か、一般的なプログラミング概念かを自問する。前者だけが対象である。
- **自然にまとまりができたら、小見出しでグループ化する。** すべての用語が1つのまとまった領域に属するなら、フラットなリストでよい。

## 単一コンテキストと複数コンテキストのリポジトリ

**単一コンテキスト(ほとんどのリポジトリ):** リポジトリのルートに `GLOSSARY.md` を1つ置く。

**複数コンテキスト:** リポジトリのルートの `GLOSSARY-MAP.md` に、コンテキスト、その所在、相互の関係を列挙する:

```md
# Glossary Map

## Contexts

- [Ordering](./src/ordering/GLOSSARY.md): 顧客の注文を受け付けて追跡する
- [Billing](./src/billing/GLOSSARY.md): 請求書を生成し、支払いを処理する
- [Fulfillment](./src/fulfillment/GLOSSARY.md): 倉庫でのピッキングと出荷を管理する

## Relationships

- **Ordering → Fulfillment**: Ordering が `OrderPlaced` イベントを発行し、Fulfillment がそれを消費してピッキングを開始する
- **Fulfillment → Billing**: Fulfillment が `ShipmentDispatched` イベントを発行し、Billing がそれを消費して請求書を生成する
- **Ordering ↔ Billing**: `CustomerId` と `Money` の共有型
```

どちらの構造が当てはまるかは、スキルが推論する:

- `GLOSSARY-MAP.md` があれば、それを読んでコンテキストを探す
- ルートの `GLOSSARY.md` だけがあれば、単一コンテキスト
- どちらもなければ、最初の用語が確定した時点でルートに `GLOSSARY.md` を遅延作成する

複数のコンテキストがある場合は、現在の話題がどれに関係するかを推論する。不明ならユーザーに尋ねる。
