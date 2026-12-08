# Japanese (ja). Phase 6 machine-assisted translation: needs a native speaker's review.
UI_TEXT = r"""
common.close=閉じる
common.ok=OK
common.cancel=キャンセル
common.keep_playing=続ける
common.coming_soon=準備中
common.travel_pass=トラベルパス
common.traveling=旅行中
common.free=無料
common.on=オン
common.off=オフ
home.title=砂の世界一周
home.stamps=スタンプ %d / %d
home.start=旅をはじめる
home.continue=旅をつづける
home.see_map=世界地図を見る
home.map=世界地図
home.album=アルバム  %d
home.now=いま旅行中
home.first=最初の旅先
home.record=旅の記録
home.all_done=用意された旅先をすべて訪れました
map.title=世界地図
map.hint=大陸を選んで旅先を見てみましょう
map.hint2=地図には無料の旅先だけが表示されます
map.card_info=%d か所 · 無料 %d · プレイ可 %d · スタンプ %d
map.card_soon=新しい旅先の絵はがきを準備中です
cont.sub=%s · %d か所
cont.legend=● 無料 · ○ トラベルパス
cont.legend_classic=■ 無料 · ▫ トラベルパス
cont.all=すべて
cont.free=無料
cont.playable=プレイ可
cont.empty=まだ出かけられる旅先がありません
sheet.premium=プレミアムの旅先
sheet.free=無料の旅先
sheet.unbuilt=この旅先は準備中です。絵はがきができたら出かけられます。
sheet.pass_built=トラベルパスで開くプレミアムの旅先です。
sheet.pass_unbuilt=プレミアムの旅先です。絵はがきを準備しています。
sheet.pass_info=トラベルパスについて
sheet.where=どこから見て回りますか？
sheet.album=アルバムで%sの絵はがきを見る
sheet.postcard_soon=新しい絵はがきを準備中
sheet.role_puzzle=パズル · %s
sheet.role_done=絵はがき獲得 · %s
sheet.replay=もう一度
sheet.go=出発！
sheet.locked=前の絵はがきが先
album.title=旅のアルバム
album.count=%d/%d
album.stamps=訪問スタンプ %d / %d か所
album.later=準備中の旅先 %d か所
album.page=%s · 絵はがき %d/%d
album.page_pass= · トラベルパス
album.not_visited=未訪問
album.got=獲得
album.not_got=未獲得
album.soon_n=%d. 準備中
album.puzzle=パズル：%s
album.tap_close=画面をタップすると閉じます
game.load_error=ステージを読み込めませんでした
game.back_to_dest=旅先に戻る
game.btn_leave=旅先へ
game.btn_restart=やり直す
game.btn_settings=設定
game.arrived=%sに到着！
game.got_postcard=%sの絵はがきを手に入れました
game.recorded=旅のアルバムに記録されました
game.all_three=絵はがき3枚を集めました！訪問スタンプ
game.next=次のステージ
game.new_postcard=新しい絵はがきを発見！
game.postcard=旅の絵はがき
game.solved=完成したパズル · %s
game.already=この絵はがきはもうアルバムにあります
game.dest_postcard=%sの絵はがき
game.leave_title=旅先に戻りますか？
game.leave_body=このパズルの進み具合は保存されません。
game.leave_ok=戻る
game.restart_title=最初からやり直しますか？
game.restart_body=集めた砂と動かしたブロックがすべて最初の状態に戻ります。
game.restart_ok=やり直す
settings.title=設定
settings.sound=サウンド：%s
settings.language=言語：%s
settings.help=遊び方
settings.tutorial_reset=最初のステージの案内をもう一度：%s
settings.restore=購入を復元
pass.title=トラベルパス
pass.body=プレミアムの旅先はトラベルパスで開きます。\nトラベルパスは準備中のため、まだ購入できません。\n無料の旅先はいつでも出かけられます。
store.no_ads=広告を削除
store.unavailable=ストアに接続できません。しばらくしてからもう一度お試しください。
store.not_ready=購入機能はまだ準備中です。
store.restored=購入履歴を復元しました。
store.restored_none=復元できる購入履歴がありません。
store.cancelled=購入をキャンセルしました。
store.failed=購入を完了できませんでした。請求されていなければ、もう一度お試しください。
store.pending=支払いの確認を待っています。確認されると自動で開きます。
help.title=遊び方
help.1=ガラスのブロックを指でドラッグして動かします。
help.2=ブロックは同じ色の砂だけを集めます。いちばん上の列、その色の砂の下に置きましょう。
help.3=下の砂を集めると、上の砂が崩れて落ちてきます。
help.4=ブロックがいっぱいになれば完了！砂をすべて集めるとクリアです。
help.5=クリアすると旅の絵はがきがもらえ、アルバムに集まります。
help.6=行き詰まったら下の「やり直す」で最初から始められます。
tut.drag=ガラスのブロックをドラッグして動かしてみましょう
tut.color=ブロックは同じ色の砂だけを集めます。いちばん上の列、その色の砂の下へ！
tut.gravity=下の砂を集めると上の砂が崩れて落ちてきます
tut.full=いっぱいになったブロックは完了！砂をすべて集めればクリア
tut.restart=行き詰まったら下の「やり直す」で最初から
tut.postcard=クリアすると旅の絵はがきがアルバムに集まります
tut.skip=案内をスキップ
tut.step=%d / %d
lang.system=端末の設定
map.journey=旅の進み具合
map.journey_line=絵はがき %d / %d · 訪問完了 %d / %d
map.next_stage=旅をつづける · %s
map.card_postcards=絵はがき %d/%d
cont.done=訪問完了
settings.sfx=効果音\n%s
settings.music=BGM\n%s
settings.haptic=振動\n%s
settings.choose_language=言語を選ぶ
save.recovered=セーブデータに問題があったため、バックアップから復元しました。
store.offline=インターネットに接続されていません。接続してからもう一度お試しください。
ads.failed=いまは広告を読み込めません。しばらくしてからもう一度お試しください。
ads.removed=広告の削除が適用されています。
"""

CONT_TEXT = """
asia|アジア
europe|ヨーロッパ
north_america|北アメリカ
south_america|南アメリカ
africa|アフリカ
oceania|オセアニア
"""

COUNTRY_TEXT = """
Korea|韓国
Japan|日本
China|中国
Taiwan|台湾
Hong Kong|香港
Thailand|タイ
Vietnam|ベトナム
Cambodia|カンボジア
Indonesia|インドネシア
Singapore|シンガポール
Malaysia|マレーシア
Philippines|フィリピン
India|インド
Nepal|ネパール
Sri Lanka|スリランカ
Maldives|モルディブ
UAE|アラブ首長国連邦
Jordan|ヨルダン
Türkiye|トルコ
Uzbekistan|ウズベキスタン
UK|イギリス
France|フランス
Italy|イタリア
Spain|スペイン
Portugal|ポルトガル
Netherlands|オランダ
Belgium|ベルギー
Germany|ドイツ
Switzerland|スイス
Austria|オーストリア
Czechia|チェコ
Hungary|ハンガリー
Greece|ギリシャ
Croatia|クロアチア
Norway|ノルウェー
Iceland|アイスランド
Finland|フィンランド
Denmark|デンマーク
Poland|ポーランド
USA|アメリカ
Canada|カナダ
Mexico|メキシコ
Cuba|キューバ
Costa Rica|コスタリカ
Peru|ペルー
Brazil|ブラジル
Bolivia|ボリビア
Chile|チリ
Argentina|アルゼンチン
Ecuador|エクアドル
Colombia|コロンビア
Venezuela|ベネズエラ
Egypt|エジプト
Morocco|モロッコ
Tanzania|タンザニア
Kenya|ケニア
South Africa|南アフリカ
Namibia|ナミビア
Zambia · Zimbabwe|ザンビア · ジンバブエ
Australia|オーストラリア
New Zealand|ニュージーランド
Fiji|フィジー
"""

DEST_TEXT = """
seoul|ソウル|景福宮
gyeongju|慶州|新羅の遺産（仏国寺・瞻星台・東宮と月池）
jeju|済州|城山日出峰
fuji|富士山|桜と五重塔
kyoto|京都|伏見稲荷大社
tokyo|東京|東京タワー
beijing|北京|万里の長城
shanghai|上海|外灘の夜景
zhangjiajie|張家界|砂岩の峰
taipei|台北|九份の老街
victoria_harbour|ビクトリア・ハーバー|夜景のスカイライン
bangkok|バンコク|ワット・アルン
chiang_mai|チェンマイ|黄金の寺院
ha_long_bay|ハロン湾|石灰岩の島々
hoi_an|ホイアン|ランタンの通り
siem_reap|シェムリアップ|アンコール・ワット
bali|バリ|ウルン・ダヌ寺院
java|ジャワ|ボロブドゥール
marina_bay|マリーナ・ベイ|ガーデンズ・バイ・ザ・ベイ
kuala_lumpur|クアラルンプール|ペトロナス・ツインタワー
bohol|ボホール|チョコレート・ヒルズ
agra|アーグラ|タージ・マハル
jaipur|ジャイプル|風の宮殿
himalaya|ヒマラヤ|エベレスト
sigiriya|シーギリヤ|ライオン・ロック
maldives|環礁|水上コテージ
dubai|ドバイ|ブルジュ・ハリファ
petra|ペトラ|岩を刻んだ都市
cappadocia|カッパドキア|気球
samarkand|サマルカンド|レギスタン広場
london|ロンドン|ビッグ・ベン
edinburgh|エディンバラ|エディンバラ城
paris|パリ|エッフェル塔
mont_saint_michel|モン・サン＝ミシェル|修道院
rome|ローマ|コロッセオ
venice|ヴェネツィア|ゴンドラと運河
pisa|ピサ|斜塔
barcelona|バルセロナ|サグラダ・ファミリア
granada|グラナダ|アルハンブラ宮殿
lisbon|リスボン|黄色い路面電車
amsterdam|アムステルダム|運河と自転車
bruges|ブルージュ|中世の運河
fussen|フュッセン|ノイシュヴァンシュタイン城
zermatt|ツェルマット|マッターホルン
hallstatt|ハルシュタット|湖畔の村
prague|プラハ|カレル橋
budapest|ブダペスト|夜の国会議事堂
santorini|サントリーニ|青いドームの村
athens|アテネ|パルテノン神殿
dubrovnik|ドゥブロヴニク|城壁と海
tromso|トロムソ|オーロラ
skogafoss|スコゥガフォス|滝
rovaniemi|ロヴァニエミ|雪の森
copenhagen|コペンハーゲン|ニューハウン
krakow|クラクフ|旧市街広場
hawaii|ハワイ|ダイヤモンドヘッドとビーチ
new_york|ニューヨーク|自由の女神
san_francisco|サンフランシスコ|ゴールデン・ゲート・ブリッジ
arizona|アリゾナ|グランド・キャニオン
utah|ユタ|モニュメント・バレー
yellowstone|イエローストーン|グランド・プリズマティック・スプリング
las_vegas|ラスベガス|ネオンのストリップ
alaska|アラスカ|氷河とオーロラ
seattle|シアトル|スペース・ニードル
florida|フロリダ|キーウェスト
banff|バンフ|モレーン湖
niagara|ナイアガラ|滝
quebec|ケベック|シャトー・フロンテナック
chichen_itza|チチェン・イッツァ|マヤのピラミッド
guanajuato|グアナフアト|カラフルな街
havana|ハバナ|クラシックカーの通り
arenal|アレナル|火山と熱帯雨林
machu_picchu|マチュ・ピチュ|インカの遺跡
cusco|クスコ|山の都
rio_de_janeiro|リオデジャネイロ|コルコバードのキリスト像
iguazu|イグアス|滝
uyuni|ウユニ|塩湖
atacama|アタカマ|赤い砂漠
torres_del_paine|トレス・デル・パイネ|花崗岩の峰
perito_moreno|ペリト・モレノ|氷河
buenos_aires|ブエノスアイレス|オベリスク
galapagos|ガラパゴス|ゾウガメと火山の島
cartagena|カルタヘナ|カラフルな旧市街
angel_falls|エンジェル・フォール|巨大な滝
giza|ギザ|ピラミッドとスフィンクス
luxor|ルクソール|カルナック神殿
marrakech|マラケシュ|スーク（市場）
chefchaouen|シャウエン|青い街
serengeti|セレンゲティ|キリンとサバンナ
kilimanjaro|キリマンジャロ|雪の山頂
maasai_mara|マサイマラ|サファリ
cape_town|ケープタウン|テーブル・マウンテン
sossusvlei|ソーサスフレイ|赤い砂丘
victoria_falls|ヴィクトリアの滝|滝と虹
sydney|シドニー|オペラハウス
uluru|ウルル|赤い岩
great_barrier_reef|グレート・バリア・リーフ|サンゴ礁
queenstown|クイーンズタウン|ワカティプ湖
milford_sound|ミルフォード・サウンド|フィヨルド
mamanuca|ママヌザ諸島|南の島々
"""

TITLE_TEXT = """
hawaii_01|はじめての浜辺
hawaii_02|ヤシの木陰
hawaii_03|波の音
fuji_01|桜の小道
fuji_02|五重塔
fuji_03|雪の峰
london_01|夕暮れの橋
london_02|赤いバス
london_03|時計塔の夜
gyeongju_01|仏国寺
gyeongju_02|瞻星台
gyeongju_03|東宮と月池
"""

SUBJ_TEXT = """
Surfboard|サーフボード
Palm Tree|ヤシの木
Hibiscus|ハイビスカス
Cherry Tree|桜の木
Five-Story Pagoda|五重塔
Mt. Fuji|富士山
Red Phone Box|赤い電話ボックス
London Eye|ロンドン・アイ
Double-Decker Bus|2階建てバス
Big Ben|ビッグ・ベン
Temple Gate|寺の門
Bulguksa|仏国寺
Cheomseongdae|瞻星台
Silla Crown|新羅の金冠
Donggung Pavilion|東宮と月池の楼閣
Taj Mahal|タージ・マハル
Peacock|クジャク
Lotus|ハス
Windmill|風車
Tulips|チューリップ
Canal Houses|運河沿いの家
Tuk-tuk|トゥクトゥク
Elephant|ゾウ
Golden Temple|黄金の寺院
Great Wall|万里の長城
Panda|パンダ
Temple of Heaven|天壇
Maya Pyramid|マヤのピラミッド
Cactus|サボテン
Sombrero|ソンブレロ
Pyramids|ピラミッド
Sphinx|スフィンクス
Camel|ラクダ
Junk Boat|ジャンク船
Limestone Islands|石灰岩の島
Non La Hat|ノンラー
Giraffe|キリン
Lion|ライオン
Acacia Tree|アカシアの木
Llama|リャマ
Mountain Ruins|山の遺跡
Andean Textile|アンデスの織物
Statue of Liberty|自由の女神
Yellow Taxi|イエローキャブ
Skyscrapers|高層ビル
Eiffel Tower|エッフェル塔
Croissant|クロワッサン
Arc de Triomphe|凱旋門
Christ the Redeemer|キリスト像
Macaw|コンゴウインコ
Cable Car|ロープウェイ
Colosseum|コロッセオ
Gelato|ジェラート
Scooter|スクーター
Blue Dome Church|青いドームの教会
Olive|オリーブ
Opera House|オペラハウス
Koala|コアラ
Kangaroo|カンガルー
Matterhorn|マッターホルン
Mountain Train|登山鉄道
Chalet|シャレー
"""
