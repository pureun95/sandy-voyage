# Simplified Chinese (zh_CN). Phase 6 machine-assisted translation: needs a native speaker's review.
UI_TEXT = r"""
common.close=关闭
common.ok=确定
common.cancel=取消
common.keep_playing=继续游戏
common.coming_soon=敬请期待
common.travel_pass=旅行通行证
common.traveling=旅行中
common.free=免费
common.on=开
common.off=关
home.title=沙之环球旅行
home.stamps=印章 %d / %d
home.start=开始旅行
home.continue=继续旅行
home.see_map=查看世界地图
home.map=世界地图
home.album=相册  %d
home.now=正在旅行
home.first=第一个目的地
home.record=旅行记录
home.all_done=已去过所有开放的目的地
map.title=世界地图
map.hint=选择大洲，看看有哪些目的地
map.hint2=地图上只显示免费目的地
map.card_info=%d 个地点 · 免费 %d · 可游玩 %d · 印章 %d
map.card_soon=新目的地的明信片正在准备中
cont.sub=%s · %d 个地点
cont.legend=● 免费 · ○ 旅行通行证
cont.legend_classic=■ 免费 · ▫ 旅行通行证
cont.all=全部
cont.free=免费
cont.playable=可游玩
cont.empty=暂时还没有可以出发的目的地
sheet.premium=高级目的地
sheet.free=免费目的地
sheet.unbuilt=这个目的地还在准备中。明信片完成后就可以出发。
sheet.pass_built=使用旅行通行证开启的高级目的地。
sheet.pass_unbuilt=高级目的地，明信片正在准备中。
sheet.pass_info=关于旅行通行证
sheet.where=从哪里开始逛呢？
sheet.album=在相册中查看%s的明信片
sheet.postcard_soon=新明信片准备中
sheet.role_puzzle=拼图 · %s
sheet.role_done=已获得明信片 · %s
sheet.replay=再玩一次
sheet.go=出发！
sheet.locked=先完成上一张
album.title=旅行相册
album.count=%d/%d
album.stamps=到访印章 %d / %d 个地点
album.later=准备中的目的地 %d 个
album.page=%s · 明信片 %d/%d
album.page_pass= · 旅行通行证
album.not_visited=未到访
album.got=已获得
album.not_got=未获得
album.soon_n=%d. 准备中
album.puzzle=拼图：%s
album.tap_close=点击任意处关闭
game.load_error=无法载入关卡
game.back_to_dest=返回目的地
game.btn_leave=目的地
game.btn_restart=重来
game.btn_settings=设置
game.arrived=抵达%s！
game.got_postcard=获得了%s明信片
game.recorded=已记录到旅行相册
game.all_three=3张明信片全部集齐！获得到访印章
game.next=下一关
game.new_postcard=发现新的旅行明信片！
game.postcard=旅行明信片
game.solved=完成的拼图 · %s
game.already=这张明信片已在相册中
game.dest_postcard=%s明信片
game.leave_title=要返回目的地吗？
game.leave_body=当前拼图的进度不会被保存。
game.leave_ok=离开
game.restart_title=要从头开始吗？
game.restart_body=收集的沙子和移动过的方块都会回到初始状态。
game.restart_ok=重来
settings.title=设置
settings.sound=声音：%s
settings.language=语言：%s
settings.help=游戏玩法
settings.tutorial_reset=再次显示第一关指引：%s
settings.restore=恢复购买
pass.title=旅行通行证
pass.body=高级目的地需要旅行通行证才能开启。\n旅行通行证仍在准备中，目前无法购买。\n免费目的地随时都可以出发。
store.no_ads=移除广告
store.unavailable=暂时无法连接商店，请稍后再试。
store.not_ready=购买功能仍在准备中。
store.restored=已恢复购买记录。
store.restored_none=没有可恢复的购买记录。
store.cancelled=已取消购买。
store.failed=未能完成购买。如未扣款，请再试一次。
store.pending=正在等待付款确认，确认后会自动开启。
help.title=游戏玩法
help.1=用手指拖动玻璃方块来移动它。
help.2=方块只收集同颜色的沙子。把方块移到最上面一排，放在那种颜色的沙子下方。
help.3=收集下方的沙子后，上方的沙子会塌落下来。
help.4=方块装满就完成了！收集全部沙子即可过关。
help.5=过关后可获得旅行明信片，收藏在相册里。
help.6=卡住时，可以用下方的“重来”从头开始。
tut.drag=拖动玻璃方块试试看
tut.color=方块只收集同颜色的沙子。最上面一排，那种沙子的下方！
tut.gravity=收集下方的沙子，上方的沙子就会塌落下来
tut.full=装满的方块就完成了！收集全部沙子即可过关
tut.restart=卡住了？下方的“重来”可以从头开始
tut.postcard=过关后可获得旅行明信片，收藏在相册里
tut.skip=跳过指引
tut.step=%d / %d
lang.system=跟随设备
map.journey=旅行进度
map.journey_line=明信片 %d / %d · 完成目的地 %d / %d
map.next_stage=继续旅行 · %s
map.card_postcards=明信片 %d/%d
cont.done=已完成
settings.sfx=音效\n%s
settings.music=音乐\n%s
settings.haptic=振动\n%s
settings.choose_language=选择语言
save.recovered=存档数据有问题，已从备份中恢复。
store.offline=未连接到互联网。请连接后再试。
ads.failed=暂时无法加载广告，请稍后再试。
ads.removed=已移除广告。
"""

CONT_TEXT = """
asia|亚洲
europe|欧洲
north_america|北美洲
south_america|南美洲
africa|非洲
oceania|大洋洲
"""

COUNTRY_TEXT = """
Korea|韩国
Japan|日本
China|中国
Taiwan|中国台湾
Hong Kong|中国香港
Thailand|泰国
Vietnam|越南
Cambodia|柬埔寨
Indonesia|印度尼西亚
Singapore|新加坡
Malaysia|马来西亚
Philippines|菲律宾
India|印度
Nepal|尼泊尔
Sri Lanka|斯里兰卡
Maldives|马尔代夫
UAE|阿联酋
Jordan|约旦
Türkiye|土耳其
Uzbekistan|乌兹别克斯坦
UK|英国
France|法国
Italy|意大利
Spain|西班牙
Portugal|葡萄牙
Netherlands|荷兰
Belgium|比利时
Germany|德国
Switzerland|瑞士
Austria|奥地利
Czechia|捷克
Hungary|匈牙利
Greece|希腊
Croatia|克罗地亚
Norway|挪威
Iceland|冰岛
Finland|芬兰
Denmark|丹麦
Poland|波兰
USA|美国
Canada|加拿大
Mexico|墨西哥
Cuba|古巴
Costa Rica|哥斯达黎加
Peru|秘鲁
Brazil|巴西
Bolivia|玻利维亚
Chile|智利
Argentina|阿根廷
Ecuador|厄瓜多尔
Colombia|哥伦比亚
Venezuela|委内瑞拉
Egypt|埃及
Morocco|摩洛哥
Tanzania|坦桑尼亚
Kenya|肯尼亚
South Africa|南非
Namibia|纳米比亚
Zambia · Zimbabwe|赞比亚 · 津巴布韦
Australia|澳大利亚
New Zealand|新西兰
Fiji|斐济
"""

DEST_TEXT = """
seoul|首尔|景福宫
gyeongju|庆州|新罗遗产（佛国寺、瞻星台、东宫与月池）
jeju|济州|城山日出峰
fuji|富士山|樱花与五重塔
kyoto|京都|伏见稻荷大社
tokyo|东京|东京塔
beijing|北京|长城
shanghai|上海|外滩夜景
zhangjiajie|张家界|砂岩石峰
taipei|台北|九份老街
victoria_harbour|维多利亚港|夜景天际线
bangkok|曼谷|郑王庙
chiang_mai|清迈|金色寺庙
ha_long_bay|下龙湾|石灰岩群岛
hoi_an|会安|灯笼街
siem_reap|暹粒|吴哥窟
bali|巴厘岛|水神庙
java|爪哇|婆罗浮屠
marina_bay|滨海湾|滨海湾花园
kuala_lumpur|吉隆坡|双子塔
bohol|薄荷岛|巧克力山
agra|阿格拉|泰姬陵
jaipur|斋浦尔|风之宫殿
himalaya|喜马拉雅|珠穆朗玛峰
sigiriya|锡吉里耶|狮子岩
maldives|环礁|水上屋
dubai|迪拜|哈利法塔
petra|佩特拉|岩石雕凿之城
cappadocia|卡帕多奇亚|热气球
samarkand|撒马尔罕|雷吉斯坦广场
london|伦敦|大本钟
edinburgh|爱丁堡|爱丁堡城堡
paris|巴黎|埃菲尔铁塔
mont_saint_michel|圣米歇尔山|修道院
rome|罗马|斗兽场
venice|威尼斯|贡多拉与运河
pisa|比萨|斜塔
barcelona|巴塞罗那|圣家堂
granada|格拉纳达|阿尔罕布拉宫
lisbon|里斯本|黄色电车
amsterdam|阿姆斯特丹|运河与自行车
bruges|布鲁日|中世纪运河
fussen|富森|新天鹅堡
zermatt|采尔马特|马特洪峰
hallstatt|哈尔施塔特|湖畔小镇
prague|布拉格|查理大桥
budapest|布达佩斯|国会大厦夜景
santorini|圣托里尼|蓝顶小镇
athens|雅典|帕特农神庙
dubrovnik|杜布罗夫尼克|城墙与大海
tromso|特罗姆瑟|北极光
skogafoss|斯科加瀑布|瀑布
rovaniemi|罗瓦涅米|雪林
copenhagen|哥本哈根|新港
krakow|克拉科夫|老城广场
hawaii|夏威夷|钻石头山与海滩
new_york|纽约|自由女神像
san_francisco|旧金山|金门大桥
arizona|亚利桑那|大峡谷
utah|犹他|纪念碑谷
yellowstone|黄石|大棱镜泉
las_vegas|拉斯维加斯|霓虹大道
alaska|阿拉斯加|冰川与极光
seattle|西雅图|太空针塔
florida|佛罗里达|基韦斯特
banff|班夫|梦莲湖
niagara|尼亚加拉|瀑布
quebec|魁北克|芳堤娜城堡
chichen_itza|奇琴伊察|玛雅金字塔
guanajuato|瓜纳华托|彩色小城
havana|哈瓦那|老爷车街道
arenal|阿雷纳尔|火山与雨林
machu_picchu|马丘比丘|印加遗址
cusco|库斯科|山城
rio_de_janeiro|里约热内卢|救世基督像
iguazu|伊瓜苏|瀑布
uyuni|乌尤尼|盐沼
atacama|阿塔卡马|红色沙漠
torres_del_paine|百内|花岗岩山峰
perito_moreno|莫雷诺|冰川
buenos_aires|布宜诺斯艾利斯|方尖碑
galapagos|加拉帕戈斯|象龟与火山岛
cartagena|卡塔赫纳|彩色老城
angel_falls|天使瀑布|巨型瀑布
giza|吉萨|金字塔与狮身人面像
luxor|卢克索|卡纳克神庙
marrakech|马拉喀什|露天市集
chefchaouen|舍夫沙万|蓝色小城
serengeti|塞伦盖蒂|长颈鹿与草原
kilimanjaro|乞力马扎罗|雪顶
maasai_mara|马赛马拉|野生动物之旅
cape_town|开普敦|桌山
sossusvlei|索苏斯盐沼|红色沙丘
victoria_falls|维多利亚瀑布|瀑布与彩虹
sydney|悉尼|歌剧院
uluru|乌鲁鲁|红岩
great_barrier_reef|大堡礁|珊瑚礁
queenstown|皇后镇|瓦卡蒂普湖
milford_sound|米尔福德峡湾|峡湾
mamanuca|玛玛努卡群岛|热带岛屿
"""

TITLE_TEXT = """
hawaii_01|第一片海滩
hawaii_02|椰树树荫
hawaii_03|海浪声
fuji_01|樱花小路
fuji_02|五重塔
fuji_03|雪峰
london_01|傍晚的桥
london_02|红色巴士
london_03|钟楼之夜
gyeongju_01|佛国寺
gyeongju_02|瞻星台
gyeongju_03|东宫与月池
"""

SUBJ_TEXT = """
Surfboard|冲浪板
Palm Tree|椰子树
Hibiscus|木槿花
Cherry Tree|樱花树
Five-Story Pagoda|五重塔
Mt. Fuji|富士山
Red Phone Box|红色电话亭
London Eye|伦敦眼
Double-Decker Bus|双层巴士
Big Ben|大本钟
Temple Gate|寺庙大门
Bulguksa|佛国寺
Cheomseongdae|瞻星台
Silla Crown|新罗金冠
Donggung Pavilion|东宫月池楼阁
Taj Mahal|泰姬陵
Peacock|孔雀
Lotus|莲花
Windmill|风车
Tulips|郁金香
Canal Houses|运河房屋
Tuk-tuk|嘟嘟车
Elephant|大象
Golden Temple|金色寺庙
Great Wall|长城
Panda|熊猫
Temple of Heaven|天坛
Maya Pyramid|玛雅金字塔
Cactus|仙人掌
Sombrero|墨西哥草帽
Pyramids|金字塔
Sphinx|狮身人面像
Camel|骆驼
Junk Boat|中式帆船
Limestone Islands|石灰岩岛
Non La Hat|越南斗笠
Giraffe|长颈鹿
Lion|狮子
Acacia Tree|金合欢树
Llama|羊驼
Mountain Ruins|山间遗址
Andean Textile|安第斯织物
Statue of Liberty|自由女神像
Yellow Taxi|黄色出租车
Skyscrapers|摩天大楼
Eiffel Tower|埃菲尔铁塔
Croissant|可颂
Arc de Triomphe|凯旋门
Christ the Redeemer|救世基督像
Macaw|金刚鹦鹉
Cable Car|缆车
Colosseum|斗兽场
Gelato|意式冰淇淋
Scooter|小摩托
Blue Dome Church|蓝顶教堂
Olive|橄榄
Opera House|歌剧院
Koala|考拉
Kangaroo|袋鼠
Matterhorn|马特洪峰
Mountain Train|登山火车
Chalet|木屋
"""
