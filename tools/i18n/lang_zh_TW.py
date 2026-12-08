# Traditional Chinese (zh_TW). Phase 6 machine-assisted translation: needs a native speaker's review.
UI_TEXT = r"""
common.close=關閉
common.ok=確定
common.cancel=取消
common.keep_playing=繼續遊戲
common.coming_soon=敬請期待
common.travel_pass=旅行通行證
common.traveling=旅行中
common.free=免費
common.on=開
common.off=關
home.title=沙之環球旅行
home.stamps=印章 %d / %d
home.start=開始旅行
home.continue=繼續旅行
home.see_map=查看世界地圖
home.map=世界地圖
home.album=相簿  %d
home.now=正在旅行
home.first=第一個目的地
home.record=旅行紀錄
home.all_done=已去過所有開放的目的地
map.title=世界地圖
map.hint=選擇大洲，看看有哪些目的地
map.hint2=地圖上只顯示免費目的地
map.card_info=%d 個地點 · 免費 %d · 可遊玩 %d · 印章 %d
map.card_soon=新目的地的明信片正在準備中
cont.sub=%s · %d 個地點
cont.legend=● 免費 · ○ 旅行通行證
cont.legend_classic=■ 免費 · ▫ 旅行通行證
cont.all=全部
cont.free=免費
cont.playable=可遊玩
cont.empty=暫時還沒有可以出發的目的地
sheet.premium=進階目的地
sheet.free=免費目的地
sheet.unbuilt=這個目的地還在準備中。明信片完成後就可以出發。
sheet.pass_built=使用旅行通行證開啟的進階目的地。
sheet.pass_unbuilt=進階目的地，明信片正在準備中。
sheet.pass_info=關於旅行通行證
sheet.where=要從哪裡開始逛呢？
sheet.album=在相簿中查看%s的明信片
sheet.postcard_soon=新明信片準備中
sheet.role_puzzle=拼圖 · %s
sheet.role_done=已獲得明信片 · %s
sheet.replay=再玩一次
sheet.go=出發！
sheet.locked=先完成上一張
album.title=旅行相簿
album.count=%d/%d
album.stamps=到訪印章 %d / %d 個地點
album.later=準備中的目的地 %d 個
album.page=%s · 明信片 %d/%d
album.page_pass= · 旅行通行證
album.not_visited=未到訪
album.got=已獲得
album.not_got=未獲得
album.soon_n=%d. 準備中
album.puzzle=拼圖：%s
album.tap_close=輕觸任意處關閉
game.load_error=無法載入關卡
game.back_to_dest=返回目的地
game.btn_leave=目的地
game.btn_restart=重來
game.btn_settings=設定
game.arrived=抵達%s！
game.got_postcard=獲得了%s明信片
game.recorded=已記錄到旅行相簿
game.all_three=3張明信片全部集齊！獲得到訪印章
game.next=下一關
game.new_postcard=發現新的旅行明信片！
game.postcard=旅行明信片
game.solved=完成的拼圖 · %s
game.already=這張明信片已在相簿中
game.dest_postcard=%s明信片
game.leave_title=要返回目的地嗎？
game.leave_body=目前拼圖的進度不會被儲存。
game.leave_ok=離開
game.restart_title=要從頭開始嗎？
game.restart_body=收集的沙子和移動過的方塊都會回到初始狀態。
game.restart_ok=重來
settings.title=設定
settings.sound=聲音：%s
settings.language=語言：%s
settings.help=遊戲玩法
settings.tutorial_reset=再次顯示第一關引導：%s
settings.restore=恢復購買
pass.title=旅行通行證
pass.body=進階目的地需要旅行通行證才能開啟。\n旅行通行證仍在準備中，目前無法購買。\n免費目的地隨時都可以出發。
store.no_ads=移除廣告
store.unavailable=暫時無法連線至商店，請稍後再試。
store.not_ready=購買功能仍在準備中。
store.restored=已恢復購買紀錄。
store.restored_none=沒有可恢復的購買紀錄。
store.cancelled=已取消購買。
store.failed=未能完成購買。如未扣款，請再試一次。
store.pending=正在等待付款確認，確認後會自動開啟。
help.title=遊戲玩法
help.1=用手指拖曳玻璃方塊來移動它。
help.2=方塊只收集同顏色的沙子。把方塊移到最上面一排，放在那種顏色的沙子下方。
help.3=收集下方的沙子後，上方的沙子會塌落下來。
help.4=方塊裝滿就完成了！收集全部沙子即可過關。
help.5=過關後可獲得旅行明信片，收藏在相簿裡。
help.6=卡住時，可以用下方的「重來」從頭開始。
tut.drag=拖曳玻璃方塊試試看
tut.color=方塊只收集同顏色的沙子。最上面一排，那種沙子的下方！
tut.gravity=收集下方的沙子，上方的沙子就會塌落下來
tut.full=裝滿的方塊就完成了！收集全部沙子即可過關
tut.restart=卡住了？下方的「重來」可以從頭開始
tut.postcard=過關後可獲得旅行明信片，收藏在相簿裡
tut.skip=略過引導
tut.step=%d / %d
lang.system=跟隨裝置
map.journey=旅行進度
map.journey_line=明信片 %d / %d · 完成目的地 %d / %d
map.next_stage=繼續旅行 · %s
map.card_postcards=明信片 %d/%d
cont.done=已完成
settings.sfx=音效\n%s
settings.music=音樂\n%s
settings.haptic=震動\n%s
settings.choose_language=選擇語言
save.recovered=存檔資料有問題，已從備份中恢復。
store.offline=未連上網路。請連線後再試。
ads.failed=暫時無法載入廣告，請稍後再試。
ads.removed=已移除廣告。
"""

CONT_TEXT = """
asia|亞洲
europe|歐洲
north_america|北美洲
south_america|南美洲
africa|非洲
oceania|大洋洲
"""

COUNTRY_TEXT = """
Korea|韓國
Japan|日本
China|中國
Taiwan|台灣
Hong Kong|香港
Thailand|泰國
Vietnam|越南
Cambodia|柬埔寨
Indonesia|印尼
Singapore|新加坡
Malaysia|馬來西亞
Philippines|菲律賓
India|印度
Nepal|尼泊爾
Sri Lanka|斯里蘭卡
Maldives|馬爾地夫
UAE|阿聯
Jordan|約旦
Türkiye|土耳其
Uzbekistan|烏茲別克
UK|英國
France|法國
Italy|義大利
Spain|西班牙
Portugal|葡萄牙
Netherlands|荷蘭
Belgium|比利時
Germany|德國
Switzerland|瑞士
Austria|奧地利
Czechia|捷克
Hungary|匈牙利
Greece|希臘
Croatia|克羅埃西亞
Norway|挪威
Iceland|冰島
Finland|芬蘭
Denmark|丹麥
Poland|波蘭
USA|美國
Canada|加拿大
Mexico|墨西哥
Cuba|古巴
Costa Rica|哥斯大黎加
Peru|秘魯
Brazil|巴西
Bolivia|玻利維亞
Chile|智利
Argentina|阿根廷
Ecuador|厄瓜多
Colombia|哥倫比亞
Venezuela|委內瑞拉
Egypt|埃及
Morocco|摩洛哥
Tanzania|坦尚尼亞
Kenya|肯亞
South Africa|南非
Namibia|納米比亞
Zambia · Zimbabwe|尚比亞 · 辛巴威
Australia|澳洲
New Zealand|紐西蘭
Fiji|斐濟
"""

DEST_TEXT = """
seoul|首爾|景福宮
gyeongju|慶州|新羅遺產（佛國寺、瞻星臺、東宮與月池）
jeju|濟州|城山日出峰
fuji|富士山|櫻花與五重塔
kyoto|京都|伏見稻荷大社
tokyo|東京|東京鐵塔
beijing|北京|長城
shanghai|上海|外灘夜景
zhangjiajie|張家界|砂岩石峰
taipei|台北|九份老街
victoria_harbour|維多利亞港|夜景天際線
bangkok|曼谷|鄭王廟
chiang_mai|清邁|金色寺廟
ha_long_bay|下龍灣|石灰岩群島
hoi_an|會安|燈籠街
siem_reap|暹粒|吳哥窟
bali|峇里島|水神廟
java|爪哇|婆羅浮屠
marina_bay|濱海灣|濱海灣花園
kuala_lumpur|吉隆坡|雙子星塔
bohol|薄荷島|巧克力山
agra|阿格拉|泰姬瑪哈陵
jaipur|齋浦爾|風之宮殿
himalaya|喜馬拉雅|聖母峰
sigiriya|錫吉里耶|獅子岩
maldives|環礁|水上屋
dubai|杜拜|哈里發塔
petra|佩特拉|岩石雕鑿之城
cappadocia|卡帕多奇亞|熱氣球
samarkand|撒馬爾罕|雷吉斯坦廣場
london|倫敦|大笨鐘
edinburgh|愛丁堡|愛丁堡城堡
paris|巴黎|艾菲爾鐵塔
mont_saint_michel|聖米歇爾山|修道院
rome|羅馬|競技場
venice|威尼斯|貢多拉與運河
pisa|比薩|斜塔
barcelona|巴塞隆納|聖家堂
granada|格拉納達|阿爾罕布拉宮
lisbon|里斯本|黃色電車
amsterdam|阿姆斯特丹|運河與腳踏車
bruges|布魯日|中世紀運河
fussen|福森|新天鵝堡
zermatt|策馬特|馬特洪峰
hallstatt|哈修塔特|湖畔小鎮
prague|布拉格|查理大橋
budapest|布達佩斯|國會大廈夜景
santorini|聖托里尼|藍頂小鎮
athens|雅典|帕德嫩神殿
dubrovnik|杜布羅夫尼克|城牆與大海
tromso|特羅姆瑟|北極光
skogafoss|斯科加瀑布|瀑布
rovaniemi|羅瓦涅米|雪林
copenhagen|哥本哈根|新港
krakow|克拉科夫|舊城廣場
hawaii|夏威夷|鑽石頭山與海灘
new_york|紐約|自由女神像
san_francisco|舊金山|金門大橋
arizona|亞利桑那|大峽谷
utah|猶他|紀念碑谷
yellowstone|黃石|大稜鏡溫泉
las_vegas|拉斯維加斯|霓虹大道
alaska|阿拉斯加|冰河與極光
seattle|西雅圖|太空針塔
florida|佛羅里達|基韋斯特
banff|班夫|夢蓮湖
niagara|尼加拉|瀑布
quebec|魁北克|芳堤娜城堡
chichen_itza|奇琴伊察|馬雅金字塔
guanajuato|瓜納華托|彩色小城
havana|哈瓦那|老爺車街道
arenal|阿雷納爾|火山與雨林
machu_picchu|馬丘比丘|印加遺址
cusco|庫斯科|山城
rio_de_janeiro|里約熱內盧|救世基督像
iguazu|伊瓜蘇|瀑布
uyuni|烏尤尼|鹽沼
atacama|阿塔卡馬|紅色沙漠
torres_del_paine|百內|花崗岩山峰
perito_moreno|莫雷諾|冰河
buenos_aires|布宜諾斯艾利斯|方尖碑
galapagos|加拉巴哥|象龜與火山島
cartagena|卡塔赫納|彩色老城
angel_falls|天使瀑布|巨型瀑布
giza|吉薩|金字塔與人面獅身像
luxor|路克索|卡納克神廟
marrakech|馬拉喀什|露天市集
chefchaouen|舍夫沙萬|藍色小城
serengeti|塞倫蓋蒂|長頸鹿與草原
kilimanjaro|吉力馬札羅|雪頂
maasai_mara|馬賽馬拉|野生動物之旅
cape_town|開普敦|桌山
sossusvlei|索蘇斯鹽沼|紅色沙丘
victoria_falls|維多利亞瀑布|瀑布與彩虹
sydney|雪梨|歌劇院
uluru|烏魯魯|紅岩
great_barrier_reef|大堡礁|珊瑚礁
queenstown|皇后鎮|瓦卡蒂普湖
milford_sound|米佛峽灣|峽灣
mamanuca|瑪瑪努卡群島|熱帶島嶼
"""

TITLE_TEXT = """
hawaii_01|第一片海灘
hawaii_02|椰樹樹蔭
hawaii_03|海浪聲
fuji_01|櫻花小路
fuji_02|五重塔
fuji_03|雪峰
london_01|傍晚的橋
london_02|紅色巴士
london_03|鐘樓之夜
gyeongju_01|佛國寺
gyeongju_02|瞻星臺
gyeongju_03|東宮與月池
"""

SUBJ_TEXT = """
Surfboard|衝浪板
Palm Tree|椰子樹
Hibiscus|朱槿花
Cherry Tree|櫻花樹
Five-Story Pagoda|五重塔
Mt. Fuji|富士山
Red Phone Box|紅色電話亭
London Eye|倫敦眼
Double-Decker Bus|雙層巴士
Big Ben|大笨鐘
Temple Gate|寺廟大門
Bulguksa|佛國寺
Cheomseongdae|瞻星臺
Silla Crown|新羅金冠
Donggung Pavilion|東宮月池樓閣
Taj Mahal|泰姬瑪哈陵
Peacock|孔雀
Lotus|蓮花
Windmill|風車
Tulips|鬱金香
Canal Houses|運河房屋
Tuk-tuk|嘟嘟車
Elephant|大象
Golden Temple|金色寺廟
Great Wall|長城
Panda|熊貓
Temple of Heaven|天壇
Maya Pyramid|馬雅金字塔
Cactus|仙人掌
Sombrero|墨西哥草帽
Pyramids|金字塔
Sphinx|人面獅身像
Camel|駱駝
Junk Boat|中式帆船
Limestone Islands|石灰岩島
Non La Hat|越南斗笠
Giraffe|長頸鹿
Lion|獅子
Acacia Tree|金合歡樹
Llama|駱馬
Mountain Ruins|山間遺址
Andean Textile|安地斯織物
Statue of Liberty|自由女神像
Yellow Taxi|黃色計程車
Skyscrapers|摩天大樓
Eiffel Tower|艾菲爾鐵塔
Croissant|可頌
Arc de Triomphe|凱旋門
Christ the Redeemer|救世基督像
Macaw|金剛鸚鵡
Cable Car|纜車
Colosseum|競技場
Gelato|義式冰淇淋
Scooter|小機車
Blue Dome Church|藍頂教堂
Olive|橄欖
Opera House|歌劇院
Koala|無尾熊
Kangaroo|袋鼠
Matterhorn|馬特洪峰
Mountain Train|登山火車
Chalet|木屋
"""
