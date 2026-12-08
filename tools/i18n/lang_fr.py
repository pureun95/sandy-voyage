# French (fr). Phase 6 machine-assisted translation: needs a native speaker's review.
UI_TEXT = r"""
common.close=Fermer
common.ok=OK
common.cancel=Annuler
common.keep_playing=Continuer
common.coming_soon=Bientôt
common.travel_pass=Pass Voyage
common.traveling=En voyage
common.free=Gratuit
common.on=Activé
common.off=Désactivé
home.title=Tour du monde de sable
home.stamps=Tampons %d / %d
home.start=Commencer le voyage
home.continue=Continuer le voyage
home.see_map=Ouvrir la carte du monde
home.map=Carte du monde
home.album=Album  %d
home.now=En voyage
home.first=Première destination
home.record=Carnet de voyage
home.all_done=Vous avez visité toutes les destinations disponibles
map.title=Carte du monde
map.hint=Choisissez un continent pour voir ses destinations
map.hint2=Seules les destinations gratuites figurent sur la carte
map.card_info=%d lieux · %d gratuits · %d jouables · %d tampons
map.card_soon=Les cartes postales de nouvelles destinations arrivent
cont.sub=%s · %d lieux
cont.legend=● Gratuit · ○ Pass Voyage
cont.legend_classic=■ Gratuit · ▫ Pass Voyage
cont.all=Tout
cont.free=Gratuit
cont.playable=Jouable
cont.empty=Aucune destination disponible pour l'instant
sheet.premium=Destination premium
sheet.free=Destination gratuite
sheet.unbuilt=Cette destination est en préparation. Vous pourrez y aller quand ses cartes postales seront prêtes.
sheet.pass_built=Une destination premium ouverte par le Pass Voyage.
sheet.pass_unbuilt=Une destination premium. Ses cartes postales arrivent bientôt.
sheet.pass_info=À propos du Pass Voyage
sheet.where=Par où commencer ?
sheet.album=Voir les cartes de %s dans l'album
sheet.postcard_soon=Nouvelle carte à venir
sheet.role_puzzle=Puzzle · %s
sheet.role_done=Carte obtenue · %s
sheet.replay=Rejouer
sheet.go=C'est parti !
sheet.locked=La précédente d'abord
album.title=Album de voyage
album.count=%d/%d
album.stamps=Tampons de visite %d / %d lieux
album.later=%d destinations à venir
album.page=%s · Cartes %d/%d
album.page_pass= · Pass Voyage
album.not_visited=PAS ENCORE
album.got=Obtenue
album.not_got=Non obtenue
album.soon_n=%d. Bientôt
album.puzzle=Puzzle : %s
album.tap_close=Touchez n'importe où pour fermer
game.load_error=Impossible de charger ce niveau
game.back_to_dest=Retour à la destination
game.btn_leave=Quitter
game.btn_restart=Recommencer
game.btn_settings=Réglages
game.arrived=Bienvenue à %s !
game.got_postcard=Vous avez obtenu la carte « %s »
game.recorded=Enregistré dans votre album de voyage
game.all_three=Les 3 cartes réunies ! Tampon de visite obtenu
game.next=Niveau suivant
game.new_postcard=Nouvelle carte postale !
game.postcard=Carte postale de voyage
game.solved=Puzzle terminé · %s
game.already=Cette carte est déjà dans votre album
game.dest_postcard=Carte de %s
game.leave_title=Quitter ce puzzle ?
game.leave_body=La progression de ce puzzle ne sera pas enregistrée.
game.leave_ok=Quitter
game.restart_title=Recommencer depuis le début ?
game.restart_body=Le sable collecté et les blocs déplacés reviennent au départ.
game.restart_ok=Recommencer
settings.title=Réglages
settings.sound=Son : %s
settings.language=Langue : %s
settings.help=Comment jouer
settings.tutorial_reset=Revoir le guide du premier niveau : %s
settings.restore=Restaurer les achats
pass.title=Pass Voyage
pass.body=Les destinations premium s'ouvrent avec le Pass Voyage.\nLe Pass Voyage n'est pas encore en vente.\nLes destinations gratuites sont toujours ouvertes.
store.no_ads=Supprimer les pubs
store.unavailable=La boutique est indisponible pour le moment. Réessayez plus tard.
store.not_ready=Les achats ne sont pas encore disponibles.
store.restored=Vos achats ont été restaurés.
store.restored_none=Aucun achat à restaurer.
store.cancelled=Achat annulé.
store.failed=L'achat n'a pas pu aboutir. Si vous n'avez pas été débité, réessayez.
store.pending=En attente de confirmation du paiement. Le déblocage sera automatique.
help.title=Comment jouer
help.1=Faites glisser un bloc de verre avec le doigt pour le déplacer.
help.2=Un bloc ne collecte que le sable de sa couleur. Placez-le sur la rangée du haut, sous cette couleur.
help.3=Quand le sable du bas est collecté, le sable du dessus s'écroule.
help.4=Un bloc plein est terminé. Collectez tout le sable pour finir le niveau.
help.5=Terminez un niveau pour obtenir une carte postale pour votre album.
help.6=Bloqué ? Utilisez Recommencer en bas pour repartir de zéro.
tut.drag=Faites glisser un bloc de verre pour le déplacer
tut.color=Un bloc ne prend que sa couleur. Rangée du haut, sous ce sable !
tut.gravity=Collectez le sable du bas et celui du dessus s'écroule
tut.full=Un bloc plein est terminé. Collectez tout le sable pour gagner !
tut.restart=Bloqué ? Recommencer, en bas, relance le puzzle
tut.postcard=Terminez un niveau pour gagner une carte pour votre album
tut.skip=Passer le guide
tut.step=%d / %d
lang.system=Réglage de l'appareil
map.journey=Votre voyage
map.journey_line=Cartes %d / %d · Destinations terminées %d / %d
map.next_stage=Continuer · %s
map.card_postcards=Cartes %d/%d
cont.done=Terminées
settings.sfx=Effets\n%s
settings.music=Musique\n%s
settings.haptic=Vibrations\n%s
settings.choose_language=Choisir la langue
save.recovered=Votre sauvegarde avait un problème et a été restaurée depuis une copie.
store.offline=Vous êtes hors ligne. Connectez-vous à Internet et réessayez.
ads.failed=Impossible de charger une publicité pour le moment. Réessayez plus tard.
ads.removed=Les publicités sont supprimées.
"""

CONT_TEXT = """
asia|Asie
europe|Europe
north_america|Amérique du Nord
south_america|Amérique du Sud
africa|Afrique
oceania|Océanie
"""

COUNTRY_TEXT = """
Korea|Corée
Japan|Japon
China|Chine
Taiwan|Taïwan
Hong Kong|Hong Kong
Thailand|Thaïlande
Vietnam|Viêt Nam
Cambodia|Cambodge
Indonesia|Indonésie
Singapore|Singapour
Malaysia|Malaisie
Philippines|Philippines
India|Inde
Nepal|Népal
Sri Lanka|Sri Lanka
Maldives|Maldives
UAE|Émirats arabes unis
Jordan|Jordanie
Türkiye|Turquie
Uzbekistan|Ouzbékistan
UK|Royaume-Uni
France|France
Italy|Italie
Spain|Espagne
Portugal|Portugal
Netherlands|Pays-Bas
Belgium|Belgique
Germany|Allemagne
Switzerland|Suisse
Austria|Autriche
Czechia|Tchéquie
Hungary|Hongrie
Greece|Grèce
Croatia|Croatie
Norway|Norvège
Iceland|Islande
Finland|Finlande
Denmark|Danemark
Poland|Pologne
USA|États-Unis
Canada|Canada
Mexico|Mexique
Cuba|Cuba
Costa Rica|Costa Rica
Peru|Pérou
Brazil|Brésil
Bolivia|Bolivie
Chile|Chili
Argentina|Argentine
Ecuador|Équateur
Colombia|Colombie
Venezuela|Venezuela
Egypt|Égypte
Morocco|Maroc
Tanzania|Tanzanie
Kenya|Kenya
South Africa|Afrique du Sud
Namibia|Namibie
Zambia · Zimbabwe|Zambie · Zimbabwe
Australia|Australie
New Zealand|Nouvelle-Zélande
Fiji|Fidji
"""

DEST_TEXT = """
seoul|Séoul|Palais Gyeongbokgung
gyeongju||Héritage de Silla (Bulguksa, Cheomseongdae, Donggung et Wolji)
jeju||Seongsan Ilchulbong
fuji|Mont Fuji|Cerisiers et pagode
kyoto||Sanctuaire Fushimi Inari
tokyo||Tour de Tokyo
beijing|Pékin|Grande Muraille
shanghai|Shanghai|Le Bund la nuit
zhangjiajie||Piliers de grès
taipei|Taipei|Vieille rue de Jiufen
victoria_harbour|Port Victoria|Panorama nocturne
bangkok||Wat Arun
chiang_mai||Temple doré
ha_long_bay|Baie d'Along|Îles calcaires
hoi_an|Hội An|Rue des lanternes
siem_reap||Angkor Vat
bali||Temple Ulun Danu
java||Borobudur
marina_bay||Gardens by the Bay
kuala_lumpur||Tours Petronas
bohol||Collines de chocolat
agra||Taj Mahal
jaipur||Hawa Mahal
himalaya|Himalaya|Everest
sigiriya||Rocher du Lion
maldives|Atolls|Bungalows sur pilotis
dubai|Dubaï|Burj Khalifa
petra|Pétra|Cité taillée dans la roche
cappadocia|Cappadoce|Montgolfières
samarkand|Samarcande|Place du Régistan
london|Londres|Big Ben
edinburgh|Édimbourg|Château d'Édimbourg
paris||Tour Eiffel
mont_saint_michel||Abbaye
rome||Colisée
venice|Venise|Gondoles et canaux
pisa|Pise|Tour penchée
barcelona|Barcelone|Sagrada Família
granada|Grenade|Alhambra
lisbon|Lisbonne|Tramway jaune
amsterdam||Canaux et vélos
bruges||Canaux médiévaux
fussen||Château de Neuschwanstein
zermatt||Cervin
hallstatt||Village au bord du lac
prague||Pont Charles
budapest||Parlement la nuit
santorini|Santorin|Village aux dômes bleus
athens|Athènes|Parthénon
dubrovnik||Remparts et mer
tromso|Tromsø|Aurores boréales
skogafoss||Cascade
rovaniemi||Forêt enneigée
copenhagen|Copenhague|Port de Nyhavn
krakow|Cracovie|Place de la vieille ville
hawaii|Hawaï|Diamond Head et plage
new_york||Statue de la Liberté
san_francisco||Golden Gate Bridge
arizona||Grand Canyon
utah||Monument Valley
yellowstone||Grand Prismatic Spring
las_vegas||Le Strip et ses néons
alaska||Glaciers et aurores
seattle||Space Needle
florida|Floride|Key West
banff||Lac Moraine
niagara||Chutes
quebec||Château Frontenac
chichen_itza||Pyramide maya
guanajuato||Ville colorée
havana|La Havane|Rues aux voitures anciennes
arenal||Volcan et forêt tropicale
machu_picchu||Ruines incas
cusco||Ville de montagne
rio_de_janeiro||Christ Rédempteur
iguazu||Chutes
uyuni||Désert de sel
atacama||Désert rouge
torres_del_paine||Pics de granit
perito_moreno||Glacier
buenos_aires||Obélisque
galapagos||Tortues et îles volcaniques
cartagena|Carthagène|Vieille ville colorée
angel_falls|Salto Ángel|Chute géante
giza|Gizeh|Pyramides et Sphinx
luxor|Louxor|Temple de Karnak
marrakech||Souk
chefchaouen||Ville bleue
serengeti||Girafes et savane
kilimanjaro||Sommet enneigé
maasai_mara||Safari
cape_town|Le Cap|Montagne de la Table
sossusvlei||Dunes rouges
victoria_falls|Chutes Victoria|Chutes et arc-en-ciel
sydney||Opéra
uluru||Rocher rouge
great_barrier_reef|Grande Barrière de corail|Récif de corail
queenstown||Lac Wakatipu
milford_sound||Fjord
mamanuca|Îles Mamanuca|Îles tropicales
"""

TITLE_TEXT = """
hawaii_01|Première plage
hawaii_02|À l'ombre des palmiers
hawaii_03|Le bruit des vagues
fuji_01|Allée des cerisiers
fuji_02|Pagode à cinq étages
fuji_03|Sommet enneigé
london_01|Pont du soir
london_02|Bus rouge
london_03|Nuit de l'horloge
gyeongju_01|Bulguksa
gyeongju_02|Cheomseongdae
gyeongju_03|Donggung et Wolji
"""

SUBJ_TEXT = """
Surfboard|Planche de surf
Palm Tree|Palmier
Hibiscus|Hibiscus
Cherry Tree|Cerisier
Five-Story Pagoda|Pagode à cinq étages
Mt. Fuji|Mont Fuji
Red Phone Box|Cabine rouge
London Eye|London Eye
Double-Decker Bus|Bus à impériale
Big Ben|Big Ben
Temple Gate|Porte du temple
Bulguksa|Bulguksa
Cheomseongdae|Cheomseongdae
Silla Crown|Couronne de Silla
Donggung Pavilion|Pavillon de Donggung
Taj Mahal|Taj Mahal
Peacock|Paon
Lotus|Lotus
Windmill|Moulin à vent
Tulips|Tulipes
Canal Houses|Maisons du canal
Tuk-tuk|Tuk-tuk
Elephant|Éléphant
Golden Temple|Temple doré
Great Wall|Grande Muraille
Panda|Panda
Temple of Heaven|Temple du Ciel
Maya Pyramid|Pyramide maya
Cactus|Cactus
Sombrero|Sombrero
Pyramids|Pyramides
Sphinx|Sphinx
Camel|Chameau
Junk Boat|Jonque
Limestone Islands|Îles calcaires
Non La Hat|Chapeau nón lá
Giraffe|Girafe
Lion|Lion
Acacia Tree|Acacia
Llama|Lama
Mountain Ruins|Ruines de montagne
Andean Textile|Tissu andin
Statue of Liberty|Statue de la Liberté
Yellow Taxi|Taxi jaune
Skyscrapers|Gratte-ciel
Eiffel Tower|Tour Eiffel
Croissant|Croissant
Arc de Triomphe|Arc de triomphe
Christ the Redeemer|Christ Rédempteur
Macaw|Ara
Cable Car|Téléphérique
Colosseum|Colisée
Gelato|Glace italienne
Scooter|Scooter
Blue Dome Church|Église au dôme bleu
Olive|Olive
Opera House|Opéra
Koala|Koala
Kangaroo|Kangourou
Matterhorn|Cervin
Mountain Train|Train de montagne
Chalet|Chalet
"""
