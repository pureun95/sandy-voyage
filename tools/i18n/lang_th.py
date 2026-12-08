# Thai (th). Phase 6 machine-assisted translation: needs a native speaker's review.
UI_TEXT = r"""
common.close=ปิด
common.ok=ตกลง
common.cancel=ยกเลิก
common.keep_playing=เล่นต่อ
common.coming_soon=เร็วๆ นี้
common.travel_pass=บัตรผ่านท่องเที่ยว
common.traveling=กำลังเดินทาง
common.free=ฟรี
common.on=เปิด
common.off=ปิด
home.title=ท่องโลกด้วยทราย
home.stamps=ตราประทับ %d / %d
home.start=เริ่มการเดินทาง
home.continue=เดินทางต่อ
home.see_map=เปิดแผนที่โลก
home.map=แผนที่โลก
home.album=อัลบั้ม  %d
home.now=กำลังเดินทาง
home.first=จุดหมายแรก
home.record=บันทึกการเดินทาง
home.all_done=คุณไปเยือนจุดหมายที่เปิดอยู่ครบแล้ว
map.title=แผนที่โลก
map.hint=เลือกทวีปเพื่อดูจุดหมาย
map.hint2=แผนที่แสดงเฉพาะจุดหมายฟรี
map.card_info=%d แห่ง · ฟรี %d · เล่นได้ %d · ตรา %d
map.card_soon=โปสการ์ดของจุดหมายใหม่กำลังมา
cont.sub=%s · %d แห่ง
cont.legend=● ฟรี · ○ บัตรผ่าน
cont.legend_classic=■ ฟรี · ▫ บัตรผ่าน
cont.all=ทั้งหมด
cont.free=ฟรี
cont.playable=เล่นได้
cont.empty=ยังไม่มีจุดหมายที่ไปได้
sheet.premium=จุดหมายพรีเมียม
sheet.free=จุดหมายฟรี
sheet.unbuilt=จุดหมายนี้ยังเตรียมอยู่ ไปได้เมื่อโปสการ์ดพร้อมแล้ว
sheet.pass_built=จุดหมายพรีเมียมที่เปิดด้วยบัตรผ่านท่องเที่ยว
sheet.pass_unbuilt=จุดหมายพรีเมียม โปสการ์ดกำลังเดินทางมา
sheet.pass_info=เกี่ยวกับบัตรผ่านท่องเที่ยว
sheet.where=เริ่มที่ไหนดี?
sheet.album=ดูโปสการ์ด %s ในอัลบั้ม
sheet.postcard_soon=โปสการ์ดใหม่กำลังมา
sheet.role_puzzle=ปริศนา · %s
sheet.role_done=ได้โปสการ์ดแล้ว · %s
sheet.replay=เล่นอีกครั้ง
sheet.go=ไปกันเลย!
sheet.locked=ผ่านด่านก่อนหน้าก่อน
album.title=อัลบั้มการเดินทาง
album.count=%d/%d
album.stamps=ตราเยือน %d / %d แห่ง
album.later=อีก %d จุดหมายเร็วๆ นี้
album.page=%s · โปสการ์ด %d/%d
album.page_pass= · บัตรผ่าน
album.not_visited=ยังไม่เยือน
album.got=ได้แล้ว
album.not_got=ยังไม่ได้
album.soon_n=%d. เร็วๆ นี้
album.puzzle=ปริศนา: %s
album.tap_close=แตะที่ใดก็ได้เพื่อปิด
game.load_error=โหลดด่านนี้ไม่ได้
game.back_to_dest=กลับไปที่จุดหมาย
game.btn_leave=ออก
game.btn_restart=เริ่มใหม่
game.btn_settings=ตั้งค่า
game.arrived=ยินดีต้อนรับสู่ %s!
game.got_postcard=คุณได้รับโปสการ์ด %s
game.recorded=บันทึกในอัลบั้มการเดินทางแล้ว
game.all_three=ครบ 3 โปสการ์ดแล้ว! ได้รับตราเยือน
game.next=ด่านถัดไป
game.new_postcard=พบโปสการ์ดใหม่!
game.postcard=โปสการ์ดการเดินทาง
game.solved=ไขปริศนาสำเร็จ · %s
game.already=โปสการ์ดนี้อยู่ในอัลบั้มแล้ว
game.dest_postcard=โปสการ์ดจาก %s
game.leave_title=ออกจากปริศนานี้?
game.leave_body=ความคืบหน้าของปริศนานี้จะไม่ถูกบันทึก
game.leave_ok=ออก
game.restart_title=เริ่มต้นใหม่ทั้งหมด?
game.restart_body=ทรายที่เก็บและบล็อกที่ย้ายจะกลับไปจุดเริ่มต้น
game.restart_ok=เริ่มใหม่
settings.title=การตั้งค่า
settings.sound=เสียง: %s
settings.language=ภาษา: %s
settings.help=วิธีเล่น
settings.tutorial_reset=ดูคำแนะนำด่านแรกอีกครั้ง: %s
settings.restore=กู้คืนการซื้อ
pass.title=บัตรผ่านท่องเที่ยว
pass.body=จุดหมายพรีเมียมเปิดด้วยบัตรผ่านท่องเที่ยว\nบัตรผ่านท่องเที่ยวยังไม่เปิดขาย\nจุดหมายฟรีเปิดอยู่เสมอ
store.no_ads=ลบโฆษณา
store.unavailable=ร้านค้าไม่พร้อมใช้งานตอนนี้ โปรดลองใหม่ภายหลัง
store.not_ready=ยังซื้อไม่ได้ในขณะนี้
store.restored=กู้คืนการซื้อแล้ว
store.restored_none=ไม่มีการซื้อที่ต้องกู้คืน
store.cancelled=ยกเลิกการซื้อแล้ว
store.failed=ซื้อไม่สำเร็จ หากยังไม่ถูกเรียกเก็บเงิน โปรดลองใหม่
store.pending=กำลังรอยืนยันการชำระเงิน จะปลดล็อกให้อัตโนมัติ
help.title=วิธีเล่น
help.1=ลากบล็อกแก้วด้วยนิ้วเพื่อย้าย
help.2=บล็อกเก็บได้เฉพาะทรายสีเดียวกัน วางไว้แถวบนสุดใต้สีนั้น
help.3=เมื่อเก็บทรายด้านล่าง ทรายด้านบนจะร่วงลงมา
help.4=บล็อกที่เต็มคือเสร็จแล้ว เก็บทรายให้หมดเพื่อผ่านด่าน
help.5=ผ่านด่านเพื่อรับโปสการ์ดเข้าอัลบั้ม
help.6=ติดอยู่หรือ? กดเริ่มใหม่ด้านล่างเพื่อเล่นใหม่
tut.drag=ลากบล็อกแก้วเพื่อย้าย
tut.color=บล็อกเก็บได้แค่สีของตัวเอง วางแถวบนสุด ใต้ทรายสีนั้น!
tut.gravity=เก็บทรายด้านล่าง ทรายด้านบนจะร่วงลงมา
tut.full=บล็อกเต็มคือเสร็จ เก็บทรายให้หมดเพื่อชนะ!
tut.restart=ติดอยู่หรือ? กดเริ่มใหม่ด้านล่างเพื่อเริ่มปริศนาใหม่
tut.postcard=ผ่านด่านเพื่อรับโปสการ์ดเข้าอัลบั้ม
tut.skip=ข้ามคำแนะนำ
tut.step=%d / %d
lang.system=ตามเครื่อง
map.journey=การเดินทางของคุณ
map.journey_line=โปสการ์ด %d / %d · จุดหมายที่ครบ %d / %d
map.next_stage=เล่นต่อ · %s
map.card_postcards=โปสการ์ด %d/%d
cont.done=ครบแล้ว
settings.sfx=เอฟเฟกต์\n%s
settings.music=เพลง\n%s
settings.haptic=การสั่น\n%s
settings.choose_language=เลือกภาษา
save.recovered=ข้อมูลบันทึกมีปัญหาและถูกกู้คืนจากข้อมูลสำรองแล้ว
store.offline=ไม่มีการเชื่อมต่อ โปรดเชื่อมต่ออินเทอร์เน็ตแล้วลองใหม่
ads.failed=โหลดโฆษณาไม่ได้ตอนนี้ โปรดลองใหม่ภายหลัง
ads.removed=ลบโฆษณาแล้ว
"""

CONT_TEXT = """
asia|เอเชีย
europe|ยุโรป
north_america|อเมริกาเหนือ
south_america|อเมริกาใต้
africa|แอฟริกา
oceania|โอเชียเนีย
"""

COUNTRY_TEXT = """
Korea|เกาหลี
Japan|ญี่ปุ่น
China|จีน
Taiwan|ไต้หวัน
Hong Kong|ฮ่องกง
Thailand|ไทย
Vietnam|เวียดนาม
Cambodia|กัมพูชา
Indonesia|อินโดนีเซีย
Singapore|สิงคโปร์
Malaysia|มาเลเซีย
Philippines|ฟิลิปปินส์
India|อินเดีย
Nepal|เนปาล
Sri Lanka|ศรีลังกา
Maldives|มัลดีฟส์
UAE|ยูเออี
Jordan|จอร์แดน
Türkiye|ตุรกี
Uzbekistan|อุซเบกิสถาน
UK|สหราชอาณาจักร
France|ฝรั่งเศส
Italy|อิตาลี
Spain|สเปน
Portugal|โปรตุเกส
Netherlands|เนเธอร์แลนด์
Belgium|เบลเยียม
Germany|เยอรมนี
Switzerland|สวิตเซอร์แลนด์
Austria|ออสเตรีย
Czechia|เช็กเกีย
Hungary|ฮังการี
Greece|กรีซ
Croatia|โครเอเชีย
Norway|นอร์เวย์
Iceland|ไอซ์แลนด์
Finland|ฟินแลนด์
Denmark|เดนมาร์ก
Poland|โปแลนด์
USA|สหรัฐอเมริกา
Canada|แคนาดา
Mexico|เม็กซิโก
Cuba|คิวบา
Costa Rica|คอสตาริกา
Peru|เปรู
Brazil|บราซิล
Bolivia|โบลิเวีย
Chile|ชิลี
Argentina|อาร์เจนตินา
Ecuador|เอกวาดอร์
Colombia|โคลอมเบีย
Venezuela|เวเนซุเอลา
Egypt|อียิปต์
Morocco|โมร็อกโก
Tanzania|แทนซาเนีย
Kenya|เคนยา
South Africa|แอฟริกาใต้
Namibia|นามิเบีย
Zambia · Zimbabwe|แซมเบีย · ซิมบับเว
Australia|ออสเตรเลีย
New Zealand|นิวซีแลนด์
Fiji|ฟิจิ
"""

DEST_TEXT = """
seoul|โซล|พระราชวังคย็องบก
gyeongju|คย็องจู|มรดกซิลลา (พุลกุกซา ช็อมซ็องแด ทงกุงและวอลจี)
jeju|เชจู|ซองซานอิลชุลบง
fuji|ภูเขาไฟฟูจิ|ซากุระและเจดีย์
kyoto|เกียวโต|ศาลเจ้าฟุชิมิอินาริ
tokyo|โตเกียว|โตเกียวทาวเวอร์
beijing|ปักกิ่ง|กำแพงเมืองจีน
shanghai|เซี่ยงไฮ้|เดอะบันด์ยามค่ำ
zhangjiajie|จางเจียเจี้ย|เสาหินทราย
taipei|ไทเป|ถนนเก่าจิ่วเฟิ่น
victoria_harbour|อ่าววิกตอเรีย|วิวเมืองยามค่ำ
bangkok|กรุงเทพฯ|วัดอรุณ
chiang_mai|เชียงใหม่|วัดสีทอง
ha_long_bay|อ่าวฮาลอง|เกาะหินปูน
hoi_an|ฮอยอัน|ถนนโคมไฟ
siem_reap|เสียมราฐ|นครวัด
bali|บาหลี|วัดอูลันดานู
java|ชวา|บุโรพุทโธ
marina_bay|มารีนาเบย์|การ์เดนส์บายเดอะเบย์
kuala_lumpur|กัวลาลัมเปอร์|ตึกแฝดปิโตรนาส
bohol|โบโฮล|เนินช็อกโกแลต
agra|อักรา|ทัชมาฮาล
jaipur|ชัยปุระ|ฮาวามาฮาล
himalaya|หิมาลัย|เอเวอเรสต์
sigiriya|สิกิริยา|ผาสิงโต
maldives|อะทอลล์|บังกะโลกลางน้ำ
dubai|ดูไบ|เบิร์จคาลิฟา
petra|เพตรา|เมืองแกะสลักหิน
cappadocia|คัปปาโดเกีย|บอลลูนลมร้อน
samarkand|ซามาร์คันด์|จัตุรัสเรกิสถาน
london|ลอนดอน|บิ๊กเบน
edinburgh|เอดินบะระ|ปราสาทเอดินบะระ
paris|ปารีส|หอไอเฟล
mont_saint_michel|มงแซ็งมีแชล|อาราม
rome|โรม|โคลอสเซียม
venice|เวนิส|กอนโดลาและคลอง
pisa|ปิซา|หอเอน
barcelona|บาร์เซโลนา|ซากราดาฟามีเลีย
granada|กรานาดา|อาลัมบรา
lisbon|ลิสบอน|รถรางสีเหลือง
amsterdam|อัมสเตอร์ดัม|คลองและจักรยาน
bruges|บรูจส์|คลองยุคกลาง
fussen|ฟุสเซิน|ปราสาทนอยชวานชไตน์
zermatt|แซร์มัทท์|มัทเทอร์ฮอร์น
hallstatt|ฮัลล์ชตัทท์|หมู่บ้านริมทะเลสาบ
prague|ปราก|สะพานชาร์ลส์
budapest|บูดาเปสต์|รัฐสภายามค่ำ
santorini|ซานโตรินี|หมู่บ้านโดมสีฟ้า
athens|เอเธนส์|พาร์เธนอน
dubrovnik|ดูบรอฟนิก|กำแพงเมืองและทะเล
tromso|ทรอมโซ|แสงเหนือ
skogafoss|สโกกาฟอส|น้ำตก
rovaniemi|โรวาเนียมิ|ป่าหิมะ
copenhagen|โคเปนเฮเกน|ท่าเรือนีฮาวน์
krakow|คราคูฟ|จัตุรัสเมืองเก่า
hawaii|ฮาวาย|ไดมอนด์เฮดและชายหาด
new_york|นิวยอร์ก|เทพีเสรีภาพ
san_francisco|ซานฟรานซิสโก|สะพานโกลเดนเกต
arizona|แอริโซนา|แกรนด์แคนยอน
utah|ยูทาห์|โมนูเมนต์แวลลีย์
yellowstone|เยลโลว์สโตน|แกรนด์ปริซมาติกสปริง
las_vegas|ลาสเวกัส|ถนนสตริปแสงนีออน
alaska|อะแลสกา|ธารน้ำแข็งและแสงเหนือ
seattle|ซีแอตเทิล|สเปซนีดเดิล
florida|ฟลอริดา|คีย์เวสต์
banff|แบนฟ์|ทะเลสาบมอเรน
niagara|ไนแอการา|น้ำตก
quebec|ควิเบก|ชาโตฟรงเตอนัก
chichen_itza|ชิเชนอิตซา|พีระมิดมายา
guanajuato|กวานาวาโต|เมืองหลากสี
havana|ฮาวานา|ถนนรถคลาสสิก
arenal|อาเรนัล|ภูเขาไฟและป่าฝน
machu_picchu|มาชูปิกชู|ซากเมืองอินคา
cusco|กุสโก|เมืองบนภูเขา
rio_de_janeiro|รีโอเดจาเนโร|พระเยซูผู้ไถ่
iguazu|อิกวาซู|น้ำตก
uyuni|อูยูนี|ทะเลเกลือ
atacama|อาตากามา|ทะเลทรายสีแดง
torres_del_paine|ตอร์เรสเดลไปเน|ยอดหินแกรนิต
perito_moreno|เปริโตโมเรโน|ธารน้ำแข็ง
buenos_aires|บัวโนสไอเรส|เสาโอเบลิสก์
galapagos|กาลาปากอส|เต่ายักษ์และเกาะภูเขาไฟ
cartagena|การ์ตาเฮนา|เมืองเก่าหลากสี
angel_falls|น้ำตกแองเจิล|น้ำตกยักษ์
giza|กีซา|พีระมิดและสฟิงซ์
luxor|ลักซอร์|วิหารคาร์นัก
marrakech|มาร์ราเกช|ตลาดซุก
chefchaouen|เชฟชาอูน|เมืองสีฟ้า
serengeti|เซเรงเกติ|ยีราฟและทุ่งหญ้า
kilimanjaro|คิลิมันจาโร|ยอดเขาหิมะ
maasai_mara|มาไซมารา|ซาฟารี
cape_town|เคปทาวน์|เทเบิลเมาน์เทน
sossusvlei|ซอสซุสฟเลย์|เนินทรายแดง
victoria_falls|น้ำตกวิกตอเรีย|น้ำตกและรุ้ง
sydney|ซิดนีย์|โรงอุปรากร
uluru|อูลูรู|หินแดง
great_barrier_reef|เกรตแบร์ริเออร์รีฟ|แนวปะการัง
queenstown|ควีนส์ทาวน์|ทะเลสาบวาคาทีปู
milford_sound|มิลฟอร์ดซาวด์|ฟยอร์ด
mamanuca|หมู่เกาะมามานูกา|เกาะเขตร้อน
"""

TITLE_TEXT = """
hawaii_01|ชายหาดแรก
hawaii_02|ร่มเงาต้นปาล์ม
hawaii_03|เสียงคลื่น
fuji_01|ทางซากุระ
fuji_02|เจดีย์ห้าชั้น
fuji_03|ยอดเขาหิมะ
london_01|สะพานยามเย็น
london_02|รถบัสสีแดง
london_03|ค่ำคืนหอนาฬิกา
gyeongju_01|พุลกุกซา
gyeongju_02|ช็อมซ็องแด
gyeongju_03|ทงกุงและวอลจี
"""

SUBJ_TEXT = """
Surfboard|กระดานโต้คลื่น
Palm Tree|ต้นปาล์ม
Hibiscus|ชบา
Cherry Tree|ต้นซากุระ
Five-Story Pagoda|เจดีย์ห้าชั้น
Mt. Fuji|ภูเขาไฟฟูจิ
Red Phone Box|ตู้โทรศัพท์สีแดง
London Eye|ลอนดอนอาย
Double-Decker Bus|รถบัสสองชั้น
Big Ben|บิ๊กเบน
Temple Gate|ประตูวัด
Bulguksa|พุลกุกซา
Cheomseongdae|ช็อมซ็องแด
Silla Crown|มงกุฎซิลลา
Donggung Pavilion|ศาลาทงกุง
Taj Mahal|ทัชมาฮาล
Peacock|นกยูง
Lotus|ดอกบัว
Windmill|กังหันลม
Tulips|ทิวลิป
Canal Houses|บ้านริมคลอง
Tuk-tuk|ตุ๊กตุ๊ก
Elephant|ช้าง
Golden Temple|วัดสีทอง
Great Wall|กำแพงเมืองจีน
Panda|แพนด้า
Temple of Heaven|หอฟ้าเทียนถาน
Maya Pyramid|พีระมิดมายา
Cactus|กระบองเพชร
Sombrero|หมวกซอมเบรโร
Pyramids|พีระมิด
Sphinx|สฟิงซ์
Camel|อูฐ
Junk Boat|เรือสำเภา
Limestone Islands|เกาะหินปูน
Non La Hat|หมวกงอบโนนลา
Giraffe|ยีราฟ
Lion|สิงโต
Acacia Tree|ต้นอะเคเชีย
Llama|ลามะ
Mountain Ruins|ซากเมืองบนเขา
Andean Textile|ผ้าทอแอนดีส
Statue of Liberty|เทพีเสรีภาพ
Yellow Taxi|แท็กซี่สีเหลือง
Skyscrapers|ตึกระฟ้า
Eiffel Tower|หอไอเฟล
Croissant|ครัวซองต์
Arc de Triomphe|ประตูชัย
Christ the Redeemer|พระเยซูผู้ไถ่
Macaw|นกมาคอว์
Cable Car|กระเช้าลอยฟ้า
Colosseum|โคลอสเซียม
Gelato|เจลาโต
Scooter|สกูตเตอร์
Blue Dome Church|โบสถ์โดมสีฟ้า
Olive|มะกอก
Opera House|โรงอุปรากร
Koala|โคอาลา
Kangaroo|จิงโจ้
Matterhorn|มัทเทอร์ฮอร์น
Mountain Train|รถไฟภูเขา
Chalet|กระท่อมชาเลต์
"""
