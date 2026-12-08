# Spanish (es). Phase 6 machine-assisted translation: needs a native speaker's review.
UI_TEXT = r"""
common.close=Cerrar
common.ok=Aceptar
common.cancel=Cancelar
common.keep_playing=Seguir jugando
common.coming_soon=Próximamente
common.travel_pass=Pase de viaje
common.traveling=De viaje
common.free=Gratis
common.on=Sí
common.off=No
home.title=Vuelta al mundo de arena
home.stamps=Sellos %d / %d
home.start=Empezar el viaje
home.continue=Seguir el viaje
home.see_map=Abrir el mapa del mundo
home.map=Mapa del mundo
home.album=Álbum  %d
home.now=Viajando ahora
home.first=Primer destino
home.record=Diario de viaje
home.all_done=Has visitado todos los destinos disponibles
map.title=Mapa del mundo
map.hint=Elige un continente para ver sus destinos
map.hint2=En el mapa solo aparecen los destinos gratuitos
map.card_info=%d lugares · %d gratis · %d jugables · %d sellos
map.card_soon=Estamos preparando postales de nuevos destinos
cont.sub=%s · %d lugares
cont.legend=● Gratis · ○ Pase de viaje
cont.legend_classic=■ Gratis · ▫ Pase de viaje
cont.all=Todos
cont.free=Gratis
cont.playable=Jugables
cont.empty=Aún no hay destinos a los que ir
sheet.premium=Destino prémium
sheet.free=Destino gratuito
sheet.unbuilt=Este destino aún se está preparando. Podrás ir cuando sus postales estén listas.
sheet.pass_built=Un destino prémium que se abre con el Pase de viaje.
sheet.pass_unbuilt=Un destino prémium. Sus postales están en camino.
sheet.pass_info=Sobre el Pase de viaje
sheet.where=¿Por dónde empezamos?
sheet.album=Ver las postales de %s en el álbum
sheet.postcard_soon=Nueva postal en camino
sheet.role_puzzle=Puzle · %s
sheet.role_done=Postal conseguida · %s
sheet.replay=Jugar otra vez
sheet.go=¡Vamos!
sheet.locked=Primero la anterior
album.title=Álbum de viaje
album.count=%d/%d
album.stamps=Sellos de visita %d / %d lugares
album.later=%d destinos próximamente
album.page=%s · Postales %d/%d
album.page_pass= · Pase de viaje
album.not_visited=SIN VISITAR
album.got=Conseguida
album.not_got=Sin conseguir
album.soon_n=%d. Próximamente
album.puzzle=Puzle: %s
album.tap_close=Toca en cualquier lugar para cerrar
game.load_error=No se pudo cargar este nivel
game.back_to_dest=Volver al destino
game.btn_leave=Salir
game.btn_restart=Reiniciar
game.btn_settings=Ajustes
game.arrived=¡Bienvenido a %s!
game.got_postcard=Has conseguido la postal %s
game.recorded=Guardado en tu álbum de viaje
game.all_three=¡Las 3 postales reunidas! Sello de visita conseguido
game.next=Siguiente nivel
game.new_postcard=¡Nueva postal encontrada!
game.postcard=Postal de viaje
game.solved=Puzle completado · %s
game.already=Esta postal ya está en tu álbum
game.dest_postcard=Postal de %s
game.leave_title=¿Salir de este puzle?
game.leave_body=El progreso de este puzle no se guardará.
game.leave_ok=Salir
game.restart_title=¿Empezar desde el principio?
game.restart_body=La arena recogida y los bloques movidos vuelven al inicio.
game.restart_ok=Reiniciar
settings.title=Ajustes
settings.sound=Sonido: %s
settings.language=Idioma: %s
settings.help=Cómo jugar
settings.tutorial_reset=Ver otra vez la guía del primer nivel: %s
settings.restore=Restaurar compras
pass.title=Pase de viaje
pass.body=Los destinos prémium se abren con el Pase de viaje.\nEl Pase de viaje aún no está a la venta.\nLos destinos gratuitos están siempre abiertos.
store.no_ads=Quitar anuncios
store.unavailable=La tienda no está disponible ahora. Inténtalo más tarde.
store.not_ready=Las compras aún no están disponibles.
store.restored=Se han restaurado tus compras.
store.restored_none=No hay compras que restaurar.
store.cancelled=Compra cancelada.
store.failed=No se pudo completar la compra. Si no se te ha cobrado, inténtalo de nuevo.
store.pending=Esperando la confirmación del pago. Se desbloqueará automáticamente.
help.title=Cómo jugar
help.1=Arrastra un bloque de cristal con el dedo para moverlo.
help.2=Un bloque solo recoge arena de su color. Llévalo a la fila de arriba, debajo de ese color.
help.3=Al recoger la arena de abajo, la de arriba se derrumba.
help.4=Un bloque lleno está completo. Recoge toda la arena para superar el nivel.
help.5=Supera un nivel para conseguir una postal de viaje para tu álbum.
help.6=¿Atascado? Usa Reiniciar abajo para empezar de nuevo.
tut.drag=Arrastra un bloque de cristal para moverlo
tut.color=Los bloques solo recogen su color. ¡Fila de arriba, debajo de esa arena!
tut.gravity=Recoge la arena de abajo y la de arriba se derrumba
tut.full=Un bloque lleno está completo. ¡Recoge toda la arena para ganar!
tut.restart=¿Atascado? Reiniciar, abajo, empieza el puzle de nuevo
tut.postcard=Supera un nivel para conseguir una postal para tu álbum
tut.skip=Saltar guía
tut.step=%d / %d
lang.system=Ajuste del dispositivo
map.journey=Tu viaje
map.journey_line=Postales %d / %d · Destinos completados %d / %d
map.next_stage=Continuar · %s
map.card_postcards=Postales %d/%d
cont.done=Completados
settings.sfx=Efectos\n%s
settings.music=Música\n%s
settings.haptic=Vibración\n%s
settings.choose_language=Elegir idioma
save.recovered=Tu partida tenía un problema y se ha restaurado desde una copia de seguridad.
store.offline=No hay conexión. Conéctate a internet e inténtalo de nuevo.
ads.failed=No se pudo cargar un anuncio ahora. Inténtalo más tarde.
ads.removed=Los anuncios están quitados.
"""

CONT_TEXT = """
asia|Asia
europe|Europa
north_america|América del Norte
south_america|América del Sur
africa|África
oceania|Oceanía
"""

COUNTRY_TEXT = """
Korea|Corea
Japan|Japón
China|China
Taiwan|Taiwán
Hong Kong|Hong Kong
Thailand|Tailandia
Vietnam|Vietnam
Cambodia|Camboya
Indonesia|Indonesia
Singapore|Singapur
Malaysia|Malasia
Philippines|Filipinas
India|India
Nepal|Nepal
Sri Lanka|Sri Lanka
Maldives|Maldivas
UAE|EAU
Jordan|Jordania
Türkiye|Turquía
Uzbekistan|Uzbekistán
UK|Reino Unido
France|Francia
Italy|Italia
Spain|España
Portugal|Portugal
Netherlands|Países Bajos
Belgium|Bélgica
Germany|Alemania
Switzerland|Suiza
Austria|Austria
Czechia|Chequia
Hungary|Hungría
Greece|Grecia
Croatia|Croacia
Norway|Noruega
Iceland|Islandia
Finland|Finlandia
Denmark|Dinamarca
Poland|Polonia
USA|EE. UU.
Canada|Canadá
Mexico|México
Cuba|Cuba
Costa Rica|Costa Rica
Peru|Perú
Brazil|Brasil
Bolivia|Bolivia
Chile|Chile
Argentina|Argentina
Ecuador|Ecuador
Colombia|Colombia
Venezuela|Venezuela
Egypt|Egipto
Morocco|Marruecos
Tanzania|Tanzania
Kenya|Kenia
South Africa|Sudáfrica
Namibia|Namibia
Zambia · Zimbabwe|Zambia · Zimbabue
Australia|Australia
New Zealand|Nueva Zelanda
Fiji|Fiyi
"""

DEST_TEXT = """
seoul|Seúl|Palacio Gyeongbokgung
gyeongju||Legado de Silla (Bulguksa, Cheomseongdae, Donggung y Wolji)
jeju||Seongsan Ilchulbong
fuji|Monte Fuji|Cerezos y pagoda
kyoto|Kioto|Santuario Fushimi Inari
tokyo|Tokio|Torre de Tokio
beijing|Pekín|Gran Muralla
shanghai|Shanghái|El Bund de noche
zhangjiajie||Pilares de arenisca
taipei|Taipéi|Calle antigua de Jiufen
victoria_harbour|Puerto Victoria|Horizonte nocturno
bangkok||Wat Arun
chiang_mai||Templo dorado
ha_long_bay|Bahía de Ha Long|Islas de piedra caliza
hoi_an||Calle de los farolillos
siem_reap||Angkor Wat
bali||Templo Ulun Danu
java||Borobudur
marina_bay||Gardens by the Bay
kuala_lumpur||Torres Petronas
bohol||Colinas de Chocolate
agra||Taj Mahal
jaipur||Hawa Mahal
himalaya|Himalaya|Everest
sigiriya||Roca del León
maldives|Atolones|Bungalós sobre el agua
dubai|Dubái|Burj Khalifa
petra||Ciudad tallada en la roca
cappadocia|Capadocia|Globos aerostáticos
samarkand|Samarcanda|Plaza de Registán
london|Londres|Big Ben
edinburgh|Edimburgo|Castillo de Edimburgo
paris|París|Torre Eiffel
mont_saint_michel|Monte Saint-Michel|Abadía
rome|Roma|Coliseo
venice|Venecia|Góndolas y canales
pisa||Torre inclinada
barcelona||Sagrada Familia
granada||Alhambra
lisbon|Lisboa|Tranvía amarillo
amsterdam|Ámsterdam|Canales y bicicletas
bruges|Brujas|Canales medievales
fussen||Castillo de Neuschwanstein
zermatt||Cervino
hallstatt||Pueblo junto al lago
prague|Praga|Puente de Carlos
budapest||Parlamento de noche
santorini||Pueblo de cúpulas azules
athens|Atenas|Partenón
dubrovnik||Murallas y mar
tromso|Tromsø|Auroras boreales
skogafoss||Cascada
rovaniemi||Bosque nevado
copenhagen|Copenhague|Puerto de Nyhavn
krakow|Cracovia|Plaza del casco antiguo
hawaii|Hawái|Diamond Head y playa
new_york|Nueva York|Estatua de la Libertad
san_francisco||Puente Golden Gate
arizona||Gran Cañón
utah||Monument Valley
yellowstone||Grand Prismatic Spring
las_vegas||El Strip de neón
alaska||Glaciares y auroras
seattle||Space Needle
florida||Cayo Hueso
banff||Lago Moraine
niagara||Cataratas
quebec|Quebec|Château Frontenac
chichen_itza||Pirámide maya
guanajuato||Ciudad colorida
havana|La Habana|Calles de coches clásicos
arenal||Volcán y selva tropical
machu_picchu||Ruinas incas
cusco||Ciudad de montaña
rio_de_janeiro|Río de Janeiro|Cristo Redentor
iguazu|Iguazú|Cataratas
uyuni||Salar
atacama||Desierto rojo
torres_del_paine||Picos de granito
perito_moreno||Glaciar
buenos_aires||Obelisco
galapagos||Tortugas e islas volcánicas
cartagena||Casco antiguo colorido
angel_falls|Salto Ángel|Cascada gigante
giza||Pirámides y Esfinge
luxor|Lúxor|Templo de Karnak
marrakech|Marrakech|Zoco
chefchaouen|Chauen|Pueblo azul
serengeti||Jirafas y sabana
kilimanjaro||Cumbre nevada
maasai_mara||Safari
cape_town|Ciudad del Cabo|Montaña de la Mesa
sossusvlei||Dunas rojas
victoria_falls|Cataratas Victoria|Cascadas y arcoíris
sydney|Sídney|Ópera
uluru||Roca roja
great_barrier_reef|Gran Barrera de Coral|Arrecife de coral
queenstown||Lago Wakatipu
milford_sound||Fiordo
mamanuca|Islas Mamanuca|Islas tropicales
"""

TITLE_TEXT = """
hawaii_01|Primera playa
hawaii_02|Sombra de palmera
hawaii_03|Rumor de las olas
fuji_01|Sendero de cerezos
fuji_02|Pagoda de cinco pisos
fuji_03|Cumbre nevada
london_01|Puente al atardecer
london_02|Autobús rojo
london_03|Noche del reloj
gyeongju_01|Bulguksa
gyeongju_02|Cheomseongdae
gyeongju_03|Donggung y Wolji
"""

SUBJ_TEXT = """
Surfboard|Tabla de surf
Palm Tree|Palmera
Hibiscus|Hibisco
Cherry Tree|Cerezo
Five-Story Pagoda|Pagoda de cinco pisos
Mt. Fuji|Monte Fuji
Red Phone Box|Cabina roja
London Eye|London Eye
Double-Decker Bus|Autobús de dos pisos
Big Ben|Big Ben
Temple Gate|Puerta del templo
Bulguksa|Bulguksa
Cheomseongdae|Cheomseongdae
Silla Crown|Corona de Silla
Donggung Pavilion|Pabellón de Donggung
Taj Mahal|Taj Mahal
Peacock|Pavo real
Lotus|Loto
Windmill|Molino de viento
Tulips|Tulipanes
Canal Houses|Casas del canal
Tuk-tuk|Tuk-tuk
Elephant|Elefante
Golden Temple|Templo dorado
Great Wall|Gran Muralla
Panda|Panda
Temple of Heaven|Templo del Cielo
Maya Pyramid|Pirámide maya
Cactus|Cactus
Sombrero|Sombrero
Pyramids|Pirámides
Sphinx|Esfinge
Camel|Camello
Junk Boat|Junco
Limestone Islands|Islas de caliza
Non La Hat|Sombrero nón lá
Giraffe|Jirafa
Lion|León
Acacia Tree|Acacia
Llama|Llama
Mountain Ruins|Ruinas de montaña
Andean Textile|Tejido andino
Statue of Liberty|Estatua de la Libertad
Yellow Taxi|Taxi amarillo
Skyscrapers|Rascacielos
Eiffel Tower|Torre Eiffel
Croissant|Cruasán
Arc de Triomphe|Arco del Triunfo
Christ the Redeemer|Cristo Redentor
Macaw|Guacamayo
Cable Car|Teleférico
Colosseum|Coliseo
Gelato|Helado
Scooter|Scooter
Blue Dome Church|Iglesia de cúpula azul
Olive|Aceituna
Opera House|Ópera
Koala|Koala
Kangaroo|Canguro
Matterhorn|Cervino
Mountain Train|Tren de montaña
Chalet|Chalé
"""
