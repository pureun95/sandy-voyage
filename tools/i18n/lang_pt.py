# Portuguese (pt, Brazilian usage). Phase 6 machine-assisted translation: needs a native speaker's review.
UI_TEXT = r"""
common.close=Fechar
common.ok=OK
common.cancel=Cancelar
common.keep_playing=Continuar jogando
common.coming_soon=Em breve
common.travel_pass=Passe de Viagem
common.traveling=Viajando
common.free=Grátis
common.on=Ligado
common.off=Desligado
home.title=Volta ao mundo na areia
home.stamps=Carimbos %d / %d
home.start=Começar a viagem
home.continue=Continuar a viagem
home.see_map=Abrir o mapa-múndi
home.map=Mapa-múndi
home.album=Álbum  %d
home.now=Viajando agora
home.first=Primeiro destino
home.record=Diário de viagem
home.all_done=Você visitou todos os destinos disponíveis
map.title=Mapa-múndi
map.hint=Escolha um continente para ver seus destinos
map.hint2=O mapa mostra só os destinos grátis
map.card_info=%d lugares · %d grátis · %d jogáveis · %d carimbos
map.card_soon=Cartões-postais de novos destinos estão a caminho
cont.sub=%s · %d lugares
cont.legend=● Grátis · ○ Passe de Viagem
cont.legend_classic=■ Grátis · ▫ Passe de Viagem
cont.all=Todos
cont.free=Grátis
cont.playable=Jogáveis
cont.empty=Ainda não há destinos disponíveis
sheet.premium=Destino premium
sheet.free=Destino grátis
sheet.unbuilt=Este destino ainda está sendo preparado. Você poderá ir quando os cartões estiverem prontos.
sheet.pass_built=Um destino premium liberado pelo Passe de Viagem.
sheet.pass_unbuilt=Um destino premium. Os cartões estão a caminho.
sheet.pass_info=Sobre o Passe de Viagem
sheet.where=Por onde começamos?
sheet.album=Ver os cartões de %s no álbum
sheet.postcard_soon=Novo cartão a caminho
sheet.role_puzzle=Quebra-cabeça · %s
sheet.role_done=Cartão obtido · %s
sheet.replay=Jogar de novo
sheet.go=Vamos lá!
sheet.locked=Primeiro o anterior
album.title=Álbum de viagem
album.count=%d/%d
album.stamps=Carimbos de visita %d / %d lugares
album.later=%d destinos em breve
album.page=%s · Cartões %d/%d
album.page_pass= · Passe de Viagem
album.not_visited=NÃO VISITADO
album.got=Obtido
album.not_got=Não obtido
album.soon_n=%d. Em breve
album.puzzle=Quebra-cabeça: %s
album.tap_close=Toque em qualquer lugar para fechar
game.load_error=Não foi possível carregar esta fase
game.back_to_dest=Voltar ao destino
game.btn_leave=Sair
game.btn_restart=Reiniciar
game.btn_settings=Ajustes
game.arrived=Bem-vindo a %s!
game.got_postcard=Você ganhou o cartão %s
game.recorded=Salvo no seu álbum de viagem
game.all_three=Os 3 cartões reunidos! Carimbo de visita obtido
game.next=Próxima fase
game.new_postcard=Novo cartão-postal encontrado!
game.postcard=Cartão-postal de viagem
game.solved=Quebra-cabeça resolvido · %s
game.already=Este cartão já está no seu álbum
game.dest_postcard=Cartão de %s
game.leave_title=Sair deste quebra-cabeça?
game.leave_body=O progresso deste quebra-cabeça não será salvo.
game.leave_ok=Sair
game.restart_title=Começar do início?
game.restart_body=A areia coletada e os blocos movidos voltam ao início.
game.restart_ok=Reiniciar
settings.title=Configurações
settings.sound=Som: %s
settings.language=Idioma: %s
settings.help=Como jogar
settings.tutorial_reset=Ver de novo o guia da primeira fase: %s
settings.restore=Restaurar compras
pass.title=Passe de Viagem
pass.body=Destinos premium abrem com o Passe de Viagem.\nO Passe de Viagem ainda não está à venda.\nDestinos grátis estão sempre abertos.
store.no_ads=Remover anúncios
store.unavailable=A loja não está disponível agora. Tente mais tarde.
store.not_ready=As compras ainda não estão disponíveis.
store.restored=Suas compras foram restauradas.
store.restored_none=Não há compras para restaurar.
store.cancelled=Compra cancelada.
store.failed=Não foi possível concluir a compra. Se não houve cobrança, tente de novo.
store.pending=Aguardando a confirmação do pagamento. A liberação será automática.
help.title=Como jogar
help.1=Arraste um bloco de vidro com o dedo para movê-lo.
help.2=Um bloco só coleta areia da sua cor. Leve-o à fileira de cima, embaixo dessa cor.
help.3=Quando a areia de baixo é coletada, a areia de cima desmorona.
help.4=Um bloco cheio está completo. Colete toda a areia para passar de fase.
help.5=Passe de fase para ganhar um cartão-postal para o seu álbum.
help.6=Travou? Use Reiniciar, embaixo, para começar de novo.
tut.drag=Arraste um bloco de vidro para movê-lo
tut.color=Blocos só coletam a sua cor. Fileira de cima, embaixo dessa areia!
tut.gravity=Colete a areia de baixo e a de cima desmorona
tut.full=Um bloco cheio está completo. Colete toda a areia para vencer!
tut.restart=Travou? Reiniciar, embaixo, recomeça o quebra-cabeça
tut.postcard=Passe de fase para ganhar um cartão para o seu álbum
tut.skip=Pular guia
tut.step=%d / %d
lang.system=Configuração do aparelho
map.journey=Sua viagem
map.journey_line=Cartões %d / %d · Destinos concluídos %d / %d
map.next_stage=Continuar · %s
map.card_postcards=Cartões %d/%d
cont.done=Concluídos
settings.sfx=Efeitos\n%s
settings.music=Música\n%s
settings.haptic=Vibração\n%s
settings.choose_language=Escolher idioma
save.recovered=Seu progresso salvo tinha um problema e foi restaurado de uma cópia de segurança.
store.offline=Sem conexão. Conecte-se à internet e tente de novo.
ads.failed=Não foi possível carregar um anúncio agora. Tente mais tarde.
ads.removed=Os anúncios foram removidos.
"""

CONT_TEXT = """
asia|Ásia
europe|Europa
north_america|América do Norte
south_america|América do Sul
africa|África
oceania|Oceania
"""

COUNTRY_TEXT = """
Korea|Coreia
Japan|Japão
China|China
Taiwan|Taiwan
Hong Kong|Hong Kong
Thailand|Tailândia
Vietnam|Vietnã
Cambodia|Camboja
Indonesia|Indonésia
Singapore|Singapura
Malaysia|Malásia
Philippines|Filipinas
India|Índia
Nepal|Nepal
Sri Lanka|Sri Lanka
Maldives|Maldivas
UAE|EAU
Jordan|Jordânia
Türkiye|Turquia
Uzbekistan|Uzbequistão
UK|Reino Unido
France|França
Italy|Itália
Spain|Espanha
Portugal|Portugal
Netherlands|Países Baixos
Belgium|Bélgica
Germany|Alemanha
Switzerland|Suíça
Austria|Áustria
Czechia|Tchéquia
Hungary|Hungria
Greece|Grécia
Croatia|Croácia
Norway|Noruega
Iceland|Islândia
Finland|Finlândia
Denmark|Dinamarca
Poland|Polônia
USA|EUA
Canada|Canadá
Mexico|México
Cuba|Cuba
Costa Rica|Costa Rica
Peru|Peru
Brazil|Brasil
Bolivia|Bolívia
Chile|Chile
Argentina|Argentina
Ecuador|Equador
Colombia|Colômbia
Venezuela|Venezuela
Egypt|Egito
Morocco|Marrocos
Tanzania|Tanzânia
Kenya|Quênia
South Africa|África do Sul
Namibia|Namíbia
Zambia · Zimbabwe|Zâmbia · Zimbábue
Australia|Austrália
New Zealand|Nova Zelândia
Fiji|Fiji
"""

DEST_TEXT = """
seoul|Seul|Palácio Gyeongbokgung
gyeongju||Herança de Silla (Bulguksa, Cheomseongdae, Donggung e Wolji)
jeju||Seongsan Ilchulbong
fuji|Monte Fuji|Cerejeiras e pagode
kyoto|Quioto|Santuário Fushimi Inari
tokyo|Tóquio|Torre de Tóquio
beijing|Pequim|Grande Muralha
shanghai|Xangai|O Bund à noite
zhangjiajie||Pilares de arenito
taipei||Rua antiga de Jiufen
victoria_harbour|Porto Vitória|Horizonte noturno
bangkok|Banguecoque|Wat Arun
chiang_mai||Templo dourado
ha_long_bay|Baía de Ha Long|Ilhas de calcário
hoi_an||Rua das lanternas
siem_reap||Angkor Wat
bali||Templo Ulun Danu
java||Borobudur
marina_bay||Gardens by the Bay
kuala_lumpur||Torres Petronas
bohol||Colinas de Chocolate
agra||Taj Mahal
jaipur||Hawa Mahal
himalaya|Himalaia|Everest
sigiriya||Rocha do Leão
maldives|Atóis|Bangalôs sobre a água
dubai||Burj Khalifa
petra||Cidade esculpida na rocha
cappadocia|Capadócia|Balões de ar quente
samarkand|Samarcanda|Praça Registan
london|Londres|Big Ben
edinburgh|Edimburgo|Castelo de Edimburgo
paris||Torre Eiffel
mont_saint_michel||Abadia
rome|Roma|Coliseu
venice|Veneza|Gôndolas e canais
pisa||Torre inclinada
barcelona||Sagrada Família
granada||Alhambra
lisbon|Lisboa|Bonde amarelo
amsterdam|Amsterdã|Canais e bicicletas
bruges||Canais medievais
fussen||Castelo de Neuschwanstein
zermatt||Matterhorn
hallstatt||Vilarejo à beira do lago
prague|Praga|Ponte Carlos
budapest|Budapeste|Parlamento à noite
santorini||Vila das cúpulas azuis
athens|Atenas|Partenon
dubrovnik||Muralhas e mar
tromso|Tromsø|Aurora boreal
skogafoss||Cachoeira
rovaniemi||Floresta nevada
copenhagen|Copenhague|Porto de Nyhavn
krakow|Cracóvia|Praça da cidade velha
hawaii|Havaí|Diamond Head e praia
new_york|Nova York|Estátua da Liberdade
san_francisco|São Francisco|Ponte Golden Gate
arizona||Grand Canyon
utah||Monument Valley
yellowstone||Grand Prismatic Spring
las_vegas||A Strip de neon
alaska||Geleiras e auroras
seattle||Space Needle
florida|Flórida|Key West
banff||Lago Moraine
niagara||Cataratas
quebec||Château Frontenac
chichen_itza||Pirâmide maia
guanajuato||Cidade colorida
havana|Havana|Ruas de carros antigos
arenal||Vulcão e floresta tropical
machu_picchu||Ruínas incas
cusco||Cidade nas montanhas
rio_de_janeiro||Cristo Redentor
iguazu|Foz do Iguaçu|Cataratas
uyuni||Salar
atacama||Deserto vermelho
torres_del_paine||Picos de granito
perito_moreno||Geleira
buenos_aires||Obelisco
galapagos||Tartarugas e ilhas vulcânicas
cartagena||Centro histórico colorido
angel_falls|Salto Ángel|Cachoeira gigante
giza|Gizé|Pirâmides e Esfinge
luxor||Templo de Karnak
marrakech|Marraquexe|Souk
chefchaouen||Cidade azul
serengeti||Girafas e savana
kilimanjaro||Cume nevado
maasai_mara||Safári
cape_town|Cidade do Cabo|Montanha da Mesa
sossusvlei||Dunas vermelhas
victoria_falls|Cataratas Vitória|Cataratas e arco-íris
sydney|Sydney|Ópera
uluru||Rocha vermelha
great_barrier_reef|Grande Barreira de Coral|Recife de coral
queenstown||Lago Wakatipu
milford_sound||Fiorde
mamanuca|Ilhas Mamanuca|Ilhas tropicais
"""

TITLE_TEXT = """
hawaii_01|Primeira praia
hawaii_02|Sombra de palmeira
hawaii_03|Som das ondas
fuji_01|Caminho das cerejeiras
fuji_02|Pagode de cinco andares
fuji_03|Cume nevado
london_01|Ponte ao entardecer
london_02|Ônibus vermelho
london_03|Noite do relógio
gyeongju_01|Bulguksa
gyeongju_02|Cheomseongdae
gyeongju_03|Donggung e Wolji
"""

SUBJ_TEXT = """
Surfboard|Prancha de surfe
Palm Tree|Palmeira
Hibiscus|Hibisco
Cherry Tree|Cerejeira
Five-Story Pagoda|Pagode de cinco andares
Mt. Fuji|Monte Fuji
Red Phone Box|Cabine vermelha
London Eye|London Eye
Double-Decker Bus|Ônibus de dois andares
Big Ben|Big Ben
Temple Gate|Portão do templo
Bulguksa|Bulguksa
Cheomseongdae|Cheomseongdae
Silla Crown|Coroa de Silla
Donggung Pavilion|Pavilhão Donggung
Taj Mahal|Taj Mahal
Peacock|Pavão
Lotus|Lótus
Windmill|Moinho de vento
Tulips|Tulipas
Canal Houses|Casas do canal
Tuk-tuk|Tuk-tuk
Elephant|Elefante
Golden Temple|Templo dourado
Great Wall|Grande Muralha
Panda|Panda
Temple of Heaven|Templo do Céu
Maya Pyramid|Pirâmide maia
Cactus|Cacto
Sombrero|Sombrero
Pyramids|Pirâmides
Sphinx|Esfinge
Camel|Camelo
Junk Boat|Junco
Limestone Islands|Ilhas de calcário
Non La Hat|Chapéu nón lá
Giraffe|Girafa
Lion|Leão
Acacia Tree|Acácia
Llama|Lhama
Mountain Ruins|Ruínas na montanha
Andean Textile|Tecido andino
Statue of Liberty|Estátua da Liberdade
Yellow Taxi|Táxi amarelo
Skyscrapers|Arranha-céus
Eiffel Tower|Torre Eiffel
Croissant|Croissant
Arc de Triomphe|Arco do Triunfo
Christ the Redeemer|Cristo Redentor
Macaw|Arara
Cable Car|Bondinho
Colosseum|Coliseu
Gelato|Gelato
Scooter|Lambreta
Blue Dome Church|Igreja de cúpula azul
Olive|Azeitona
Opera House|Ópera
Koala|Coala
Kangaroo|Canguru
Matterhorn|Matterhorn
Mountain Train|Trem de montanha
Chalet|Chalé
"""
