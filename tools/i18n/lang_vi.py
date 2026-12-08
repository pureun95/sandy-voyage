# Vietnamese (vi). Phase 6 machine-assisted translation: needs a native speaker's review.
UI_TEXT = r"""
common.close=Đóng
common.ok=OK
common.cancel=Hủy
common.keep_playing=Chơi tiếp
common.coming_soon=Sắp ra mắt
common.travel_pass=Vé Du Lịch
common.traveling=Đang du lịch
common.free=Miễn phí
common.on=Bật
common.off=Tắt
home.title=Vòng quanh thế giới bằng cát
home.stamps=Con dấu %d / %d
home.start=Bắt đầu hành trình
home.continue=Tiếp tục hành trình
home.see_map=Mở bản đồ thế giới
home.map=Bản đồ thế giới
home.album=Album  %d
home.now=Đang du lịch
home.first=Điểm đến đầu tiên
home.record=Nhật ký du lịch
home.all_done=Bạn đã ghé thăm mọi điểm đến hiện có
map.title=Bản đồ thế giới
map.hint=Chọn một châu lục để xem các điểm đến
map.hint2=Bản đồ chỉ hiện các điểm đến miễn phí
map.card_info=%d nơi · %d miễn phí · %d chơi được · %d con dấu
map.card_soon=Bưu thiếp của điểm đến mới đang được chuẩn bị
cont.sub=%s · %d nơi
cont.legend=● Miễn phí · ○ Vé Du Lịch
cont.legend_classic=■ Miễn phí · ▫ Vé Du Lịch
cont.all=Tất cả
cont.free=Miễn phí
cont.playable=Chơi được
cont.empty=Chưa có điểm đến nào
sheet.premium=Điểm đến cao cấp
sheet.free=Điểm đến miễn phí
sheet.unbuilt=Điểm đến này vẫn đang được chuẩn bị. Bạn có thể đến khi bưu thiếp sẵn sàng.
sheet.pass_built=Điểm đến cao cấp được mở bằng Vé Du Lịch.
sheet.pass_unbuilt=Điểm đến cao cấp. Bưu thiếp đang trên đường tới.
sheet.pass_info=Về Vé Du Lịch
sheet.where=Bắt đầu từ đâu nhỉ?
sheet.album=Xem bưu thiếp %s trong album
sheet.postcard_soon=Bưu thiếp mới sắp có
sheet.role_puzzle=Câu đố · %s
sheet.role_done=Đã có bưu thiếp · %s
sheet.replay=Chơi lại
sheet.go=Lên đường!
sheet.locked=Hoàn thành màn trước
album.title=Album du lịch
album.count=%d/%d
album.stamps=Dấu ghé thăm %d / %d nơi
album.later=%d điểm đến sắp ra mắt
album.page=%s · Bưu thiếp %d/%d
album.page_pass= · Vé Du Lịch
album.not_visited=CHƯA GHÉ
album.got=Đã có
album.not_got=Chưa có
album.soon_n=%d. Sắp ra mắt
album.puzzle=Câu đố: %s
album.tap_close=Chạm bất kỳ đâu để đóng
game.load_error=Không thể tải màn này
game.back_to_dest=Quay lại điểm đến
game.btn_leave=Rời đi
game.btn_restart=Chơi lại
game.btn_settings=Cài đặt
game.arrived=Chào mừng đến %s!
game.got_postcard=Bạn nhận được bưu thiếp %s
game.recorded=Đã lưu vào album du lịch
game.all_three=Đủ 3 bưu thiếp! Nhận được dấu ghé thăm
game.next=Màn tiếp theo
game.new_postcard=Tìm thấy bưu thiếp mới!
game.postcard=Bưu thiếp du lịch
game.solved=Đã giải câu đố · %s
game.already=Bưu thiếp này đã có trong album
game.dest_postcard=Bưu thiếp %s
game.leave_title=Rời câu đố này?
game.leave_body=Tiến độ của câu đố này sẽ không được lưu.
game.leave_ok=Rời đi
game.restart_title=Bắt đầu lại từ đầu?
game.restart_body=Cát đã thu và các khối đã di chuyển sẽ trở về ban đầu.
game.restart_ok=Chơi lại
settings.title=Cài đặt
settings.sound=Âm thanh: %s
settings.language=Ngôn ngữ: %s
settings.help=Cách chơi
settings.tutorial_reset=Xem lại hướng dẫn màn đầu: %s
settings.restore=Khôi phục giao dịch
pass.title=Vé Du Lịch
pass.body=Điểm đến cao cấp được mở bằng Vé Du Lịch.\nVé Du Lịch chưa được bán.\nĐiểm đến miễn phí luôn mở.
store.no_ads=Gỡ quảng cáo
store.unavailable=Cửa hàng hiện không khả dụng. Vui lòng thử lại sau.
store.not_ready=Chưa thể mua hàng.
store.restored=Đã khôi phục giao dịch của bạn.
store.restored_none=Không có giao dịch nào để khôi phục.
store.cancelled=Đã hủy giao dịch.
store.failed=Không thể hoàn tất giao dịch. Nếu chưa bị trừ tiền, vui lòng thử lại.
store.pending=Đang chờ xác nhận thanh toán. Sẽ tự động mở khóa.
help.title=Cách chơi
help.1=Kéo khối kính bằng ngón tay để di chuyển.
help.2=Mỗi khối chỉ thu cát cùng màu. Đặt nó ở hàng trên cùng, ngay dưới màu đó.
help.3=Khi cát bên dưới được thu, cát phía trên sẽ đổ xuống.
help.4=Khối đầy là hoàn thành. Thu hết cát để qua màn.
help.5=Qua màn để nhận bưu thiếp cho album của bạn.
help.6=Bị kẹt? Nhấn Chơi lại ở dưới để bắt đầu lại.
tut.drag=Kéo khối kính để di chuyển
tut.color=Khối chỉ thu màu của nó. Hàng trên cùng, dưới lớp cát đó!
tut.gravity=Thu cát bên dưới, cát phía trên sẽ đổ xuống
tut.full=Khối đầy là xong. Thu hết cát để thắng!
tut.restart=Bị kẹt? Chơi lại ở dưới sẽ bắt đầu lại câu đố
tut.postcard=Qua màn để nhận bưu thiếp vào album
tut.skip=Bỏ qua hướng dẫn
tut.step=%d / %d
lang.system=Theo thiết bị
map.journey=Hành trình của bạn
map.journey_line=Bưu thiếp %d / %d · Điểm đến hoàn thành %d / %d
map.next_stage=Tiếp tục · %s
map.card_postcards=Bưu thiếp %d/%d
cont.done=Hoàn thành
settings.sfx=Hiệu ứng\n%s
settings.music=Nhạc\n%s
settings.haptic=Rung\n%s
settings.choose_language=Chọn ngôn ngữ
save.recovered=Dữ liệu lưu gặp sự cố và đã được khôi phục từ bản sao lưu.
store.offline=Không có kết nối. Hãy kết nối internet rồi thử lại.
ads.failed=Hiện không tải được quảng cáo. Vui lòng thử lại sau.
ads.removed=Đã gỡ quảng cáo.
"""

CONT_TEXT = """
asia|Châu Á
europe|Châu Âu
north_america|Bắc Mỹ
south_america|Nam Mỹ
africa|Châu Phi
oceania|Châu Đại Dương
"""

COUNTRY_TEXT = """
Korea|Hàn Quốc
Japan|Nhật Bản
China|Trung Quốc
Taiwan|Đài Loan
Hong Kong|Hồng Kông
Thailand|Thái Lan
Vietnam|Việt Nam
Cambodia|Campuchia
Indonesia|Indonesia
Singapore|Singapore
Malaysia|Malaysia
Philippines|Philippines
India|Ấn Độ
Nepal|Nepal
Sri Lanka|Sri Lanka
Maldives|Maldives
UAE|UAE
Jordan|Jordan
Türkiye|Thổ Nhĩ Kỳ
Uzbekistan|Uzbekistan
UK|Anh
France|Pháp
Italy|Ý
Spain|Tây Ban Nha
Portugal|Bồ Đào Nha
Netherlands|Hà Lan
Belgium|Bỉ
Germany|Đức
Switzerland|Thụy Sĩ
Austria|Áo
Czechia|Séc
Hungary|Hungary
Greece|Hy Lạp
Croatia|Croatia
Norway|Na Uy
Iceland|Iceland
Finland|Phần Lan
Denmark|Đan Mạch
Poland|Ba Lan
USA|Mỹ
Canada|Canada
Mexico|Mexico
Cuba|Cuba
Costa Rica|Costa Rica
Peru|Peru
Brazil|Brazil
Bolivia|Bolivia
Chile|Chile
Argentina|Argentina
Ecuador|Ecuador
Colombia|Colombia
Venezuela|Venezuela
Egypt|Ai Cập
Morocco|Maroc
Tanzania|Tanzania
Kenya|Kenya
South Africa|Nam Phi
Namibia|Namibia
Zambia · Zimbabwe|Zambia · Zimbabwe
Australia|Úc
New Zealand|New Zealand
Fiji|Fiji
"""

DEST_TEXT = """
seoul||Cung Gyeongbokgung
gyeongju||Di sản Silla (Bulguksa, Cheomseongdae, Donggung và Wolji)
jeju||Seongsan Ilchulbong
fuji|Núi Phú Sĩ|Hoa anh đào và chùa tháp
kyoto||Đền Fushimi Inari
tokyo||Tháp Tokyo
beijing|Bắc Kinh|Vạn Lý Trường Thành
shanghai|Thượng Hải|Bến Thượng Hải về đêm
zhangjiajie|Trương Gia Giới|Cột đá sa thạch
taipei|Đài Bắc|Phố cổ Cửu Phần
victoria_harbour|Cảng Victoria|Đường chân trời về đêm
bangkok||Wat Arun
chiang_mai||Đền vàng
ha_long_bay|Vịnh Hạ Long|Đảo đá vôi
hoi_an|Hội An|Phố đèn lồng
siem_reap||Angkor Wat
bali||Đền Ulun Danu
java||Borobudur
marina_bay||Gardens by the Bay
kuala_lumpur||Tháp đôi Petronas
bohol||Đồi Sô-cô-la
agra||Taj Mahal
jaipur||Hawa Mahal
himalaya|Himalaya|Everest
sigiriya||Núi Đá Sư Tử
maldives|Đảo san hô|Nhà nổi trên mặt nước
dubai||Burj Khalifa
petra||Thành phố tạc vào đá
cappadocia||Khinh khí cầu
samarkand||Quảng trường Registan
london|Luân Đôn|Big Ben
edinburgh||Lâu đài Edinburgh
paris||Tháp Eiffel
mont_saint_michel||Tu viện
rome||Đấu trường La Mã
venice||Thuyền gondola và kênh đào
pisa||Tháp nghiêng
barcelona||Sagrada Família
granada||Alhambra
lisbon|Lisbon|Xe điện vàng
amsterdam||Kênh đào và xe đạp
bruges||Kênh đào trung cổ
fussen||Lâu đài Neuschwanstein
zermatt||Matterhorn
hallstatt||Làng bên hồ
prague|Praha|Cầu Charles
budapest||Tòa Quốc hội về đêm
santorini||Làng mái vòm xanh
athens|Athens|Đền Parthenon
dubrovnik||Tường thành và biển
tromso|Tromsø|Cực quang
skogafoss||Thác nước
rovaniemi||Rừng tuyết
copenhagen||Cảng Nyhavn
krakow|Kraków|Quảng trường phố cổ
hawaii||Diamond Head và bãi biển
new_york||Tượng Nữ thần Tự do
san_francisco||Cầu Cổng Vàng
arizona||Grand Canyon
utah||Monument Valley
yellowstone||Suối Grand Prismatic
las_vegas||Đại lộ đèn neon
alaska||Sông băng và cực quang
seattle||Space Needle
florida||Key West
banff||Hồ Moraine
niagara||Thác nước
quebec||Château Frontenac
chichen_itza||Kim tự tháp Maya
guanajuato||Thành phố sặc sỡ
havana||Phố xe cổ
arenal||Núi lửa và rừng mưa
machu_picchu||Tàn tích Inca
cusco||Thành phố trên núi
rio_de_janeiro||Tượng Chúa Cứu Thế
iguazu||Thác nước
uyuni||Sa mạc muối
atacama||Sa mạc đỏ
torres_del_paine||Đỉnh đá granit
perito_moreno||Sông băng
buenos_aires||Đài tưởng niệm Obelisco
galapagos||Rùa và đảo núi lửa
cartagena||Phố cổ sặc sỡ
angel_falls|Thác Angel|Thác nước khổng lồ
giza||Kim tự tháp và tượng Nhân sư
luxor||Đền Karnak
marrakech||Chợ souk
chefchaouen||Thành phố xanh
serengeti||Hươu cao cổ và thảo nguyên
kilimanjaro||Đỉnh núi tuyết
maasai_mara||Safari
cape_town|Cape Town|Núi Bàn
sossusvlei||Đồi cát đỏ
victoria_falls|Thác Victoria|Thác nước và cầu vồng
sydney||Nhà hát Opera
uluru||Tảng đá đỏ
great_barrier_reef|Rạn san hô Great Barrier|Rạn san hô
queenstown||Hồ Wakatipu
milford_sound||Vịnh hẹp
mamanuca|Quần đảo Mamanuca|Đảo nhiệt đới
"""

TITLE_TEXT = """
hawaii_01|Bãi biển đầu tiên
hawaii_02|Bóng dừa
hawaii_03|Tiếng sóng
fuji_01|Con đường anh đào
fuji_02|Tháp năm tầng
fuji_03|Đỉnh núi tuyết
london_01|Cây cầu lúc chiều tà
london_02|Xe buýt đỏ
london_03|Đêm tháp đồng hồ
gyeongju_01|Bulguksa
gyeongju_02|Cheomseongdae
gyeongju_03|Donggung và Wolji
"""

SUBJ_TEXT = """
Surfboard|Ván lướt sóng
Palm Tree|Cây cọ
Hibiscus|Hoa dâm bụt
Cherry Tree|Cây anh đào
Five-Story Pagoda|Tháp năm tầng
Mt. Fuji|Núi Phú Sĩ
Red Phone Box|Bốt điện thoại đỏ
London Eye|London Eye
Double-Decker Bus|Xe buýt hai tầng
Big Ben|Big Ben
Temple Gate|Cổng chùa
Bulguksa|Bulguksa
Cheomseongdae|Cheomseongdae
Silla Crown|Vương miện Silla
Donggung Pavilion|Đình Donggung
Taj Mahal|Taj Mahal
Peacock|Chim công
Lotus|Hoa sen
Windmill|Cối xay gió
Tulips|Hoa tulip
Canal Houses|Nhà ven kênh
Tuk-tuk|Xe tuk-tuk
Elephant|Voi
Golden Temple|Đền vàng
Great Wall|Vạn Lý Trường Thành
Panda|Gấu trúc
Temple of Heaven|Thiên Đàn
Maya Pyramid|Kim tự tháp Maya
Cactus|Xương rồng
Sombrero|Mũ sombrero
Pyramids|Kim tự tháp
Sphinx|Tượng Nhân sư
Camel|Lạc đà
Junk Boat|Thuyền buồm
Limestone Islands|Đảo đá vôi
Non La Hat|Nón lá
Giraffe|Hươu cao cổ
Lion|Sư tử
Acacia Tree|Cây keo
Llama|Lạc đà không bướu
Mountain Ruins|Tàn tích trên núi
Andean Textile|Vải dệt Andes
Statue of Liberty|Tượng Nữ thần Tự do
Yellow Taxi|Taxi vàng
Skyscrapers|Nhà chọc trời
Eiffel Tower|Tháp Eiffel
Croissant|Bánh sừng bò
Arc de Triomphe|Khải Hoàn Môn
Christ the Redeemer|Chúa Cứu Thế
Macaw|Vẹt đuôi dài
Cable Car|Cáp treo
Colosseum|Đấu trường La Mã
Gelato|Kem Ý
Scooter|Xe tay ga
Blue Dome Church|Nhà thờ mái vòm xanh
Olive|Ô liu
Opera House|Nhà hát Opera
Koala|Gấu koala
Kangaroo|Chuột túi
Matterhorn|Matterhorn
Mountain Train|Tàu leo núi
Chalet|Nhà gỗ trên núi
"""
