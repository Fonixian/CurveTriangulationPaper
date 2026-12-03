#import "@preview/hydra:0.6.3": hydra

#let thesis(doc,
  lang: "hu",
  title : "Általános célú mintázott térbeli Bézier-görbék masszívan párhuzamos megjelenítése",
  authors: ( (name: "Hallgató Hanga", course: "Programtervező informatikus BSc"),),
  supervisors :( (name:"Dr. Témavezető Tamás", role : "Egyetemi adjunktus"), ),
  department : "Algoritmusok és Alkalmazásaik Tanszék",
  date : 2026,
  city : "Budapest"
) = {
  // Language
  set text(lang:lang)

  let txt-supervisor-singular = "Supervisor"
  let txt-author-singular = "Author"
  let txt-chapter = "Chapter"
  let txt-section = "Section"
  let txt-plural = "s"
  
  if lang == "hu"{
    txt-supervisor-singular = "Témavezető"
    txt-author-singular = "Szerző"
    txt-chapter = "Fejezet"
    txt-section = "Szakasz"
    txt-plural = "k"
  }

  // General text setup
  set par(leading: 14.5pt, spacing: 14.5pt, first-line-indent: 1.8em, justify: true)
  set text(font: "New Computer Modern",size: 12pt)
  show math.equation: set text(weight: "regular")
  show raw: set text(font: "New Computer Modern Mono", size:10pt)
  show raw.where(block: true): set par(leading: 0.75em)
  set list(indent: 1.5em)
  set enum(indent: 1.5em)

  // Tables: tighter rows (default inset is 5pt all around) and normal line spacing inside cells
  set table(inset: (x: 6pt, y: 2.5pt))
  show table: set par(leading: 0.65em, spacing: 0.65em)

  // Figures and tables: more room before and after, so the caption does not run into the next paragraph
  show figure: set block(above: 2em, below: 3em)

  // Heading setup
  set heading(numbering: "1.")
  show heading: set block(above: 1.4em, below: 1em)
  show heading.where(level : 1): set text(30pt)
  show heading.where(level : 1): set block(above: 100em, below: 3em)
  show heading.where(level : 1, numbering : "1."): it => block(above: 100em, below: 3em)[
    #set text(30pt)
    #v(3em)
    #if lang=="hu" [
      #counter(heading).display() Fejezet
    ]else[
      Chapter #counter(heading).display()
    ]#v(1em)
    #par(first-line-indent : 0em, it.body)
  ]
  show heading.where(level : 1) : set heading(supplement: txt-chapter)
  show heading.where(level : 2) : set heading(supplement: txt-section)
  show heading.where(level : 3) : set heading(supplement: txt-section)
  show heading.where(level : 4) : set heading(supplement: txt-section)
  show heading.where(level : 5) : set heading(supplement: txt-section)
  
  // Title page
  page(
    paper:"a4",
    margin : 4.0cm,
    {
      align(top+center)[
        #place(top+left, image("images/elte_cimer_szines.png",width: 27%))
        #place(top+right, text(size:13pt)[
            Eötvös Loránd Tudományegyetem \
            Informatikai Kar \
            Informatikatudományi Intézet \
            #department
          ])
      ]
      align(center+horizon)[
        #text(28pt)[#title]
      ]
      align(bottom+center)[
        #grid(columns: (50%,50%), gutter : 3em,
        align(top+left)[
          _ #txt-supervisor-singular#if supervisors.len()>1 [#txt-plural]: _\
          #for author in supervisors {
            text(size: 12pt,author.name+"\n") 
            text(size: 11pt,author.role)
          }
        ],
        align(top+right)[
          _ #txt-author-singular#if authors.len()>1 [#txt-plural]: _\
          #for author in authors {
            text(size: 12pt,author.name+"\n") 
            text(size: 11pt,author.course)
          }
        ])\
        #city, #date
      ]
    }
  )
    // General page setup
  set page(
      paper: "a4",
      columns: 1,
      margin : 2.5cm, //(top :2.5cm, bottom : 2.5cm, inside: 2.5cm, outside:2.5cm),
      binding: left,
      number-align: center,
      numbering : "1",
      header: context {
        if calc.odd(here().page()) {
          align(right, emph(hydra(1)))
        } else {
          align(left, emph(hydra(2)))
        }
        //line(length: 100%)
      }
    )

  //set heading(numbering: "1.1")
  show heading.where(level: 1): it => pagebreak(weak: true) + it
  // line numbering on code
  show raw.where(block: true): code => {
    grid(
      columns: (auto, auto),
      column-gutter: 1em,
      row-gutter: par.leading,
      align: (right, raw.align),
      ..for line in code.lines {
        (
          text(fill: gray)[#line.number],
          line.body,
        )
      },
    )
  }
  
  doc
}

#show: thesis.with(
  title: "Általános célú mintázott térbeli Bézier-görbék masszívan párhuzamos megjelenítése",
  authors : ((
    name: "Miklecz Mihály",
    course: "Programtervező informatikus MSc"
  ),),
  supervisors : ((
    name:"Dr. Bálint Csaba",
    role : "Egyetemi adjunktus"
  ),)
)

#outline()

= Abstract

// Tématerületn fontos..
// Királyi többes
// 3D működik
// Mozgás
// Mire készül általános implementáció.
// Teljesítmény számok is lehetnek.

A számítógépes grafika számos területén, például tervezőprogramokban, adatvizualizáció során és játékokban, gyakran kell két- és háromdimenziós görbéket megjelenítenünk. Valós idejű alkalmazásokban a görbék paraméterei és a kamera helyzete folyamatosan változhat, a görbéktől pedig sokszor nemcsak egyszínű megjelenést, hanem szaggatott vagy pontozott mintázatot is elvárunk. A grafikus API-k által nyújtott vonalprimitívek erre nem adnak megfelelő eszközt, mert a viselkedésük API-nként és driverenként is eltérhet. A meglévő platformfüggetlen algoritmusok pedig vagy csak bizonyos görbéket támogatnak, vagy nem elég gyorsak.

Dolgozatomban egy általános célú módszert mutatok be térbeli Bézier-görbék valós idejű megjelenítésére. A görbéken mintázat is megjeleníthető, a vonalvastagság változtatható, és a kamerától függetlenül, képernyőtérben adható meg. A bemutatott módszer csak olyan eszközökre épül, amelyek minden modern grafikus kártyán elérhetők. A számítások nagy részét, például az ívhossz kiszámítását és a geometria előállítását, a GPU végzi, mivel feltételezem, hogy a kamera és a görbék képkockáról képkockára változnak. A CPU feladata mindössze a GPU-memória lefoglalása, az adatok feltöltése és a shaderek meghívása, így a megjelenítés hatékony: 50 000 mozgó, mintázott, 7 pixel vastag görbe megjelenítése 0,26 ms CPU- és 4,7 ms GPU-időt igényel. A CPU-idő a GPU-ra történő feltöltés idejével arányos. A méréseket NVIDIA GeForce GTX 1060 videokártyán és AMD Ryzen 5 5500 processzoron végeztem.

= Bevezetés <intro>

A dolgozatomban másod- és harmadfokú Bézier-görbék valós idejű megjelenítésére mutatok be egy módszert. A célom az, hogy
- a görbéket három dimenzióban is megadhassam;
- a görbék vastagok legyenek, és a vastagságukat pixelben, a kamera távolságától függetlenül adhassam meg;
- az egyszerű szaggatásnál bonyolultabb mintázatokat is megjeleníthessek;
- a mintázat több, egymáshoz kapcsolódó görbén is folytonosan haladjon át;
- a mintázat stabil legyen, azaz kis kameramozgásnál a minták is csak kicsit mozduljanak el;
- átlátszó görbéket is megjeleníthessek;
- a számítások minél nagyobb részét a GPU-n végezzem.

Ezek a célok nem függetlenek egymástól, egyesek ütköznek is. Ha a vonalvastagságot és a minták hosszát a képernyőn rögzítem, felmerül a kérdés, mi történjen a mintázattal, amikor a kamera közelít a görbéhez, vagy távolodik tőle. Vastag, háromdimenziós görbénél pedig az a kérdés, hogyan érhetem el, hogy átlátszó görbénél is minimálisak legyenek a hibák. A folytonos mintázathoz minden pontról tudnom kell, milyen messze van a görbe elejétől. Ez az érték az összes korábbi pontból adódik, ezért nehezebb párhuzamosan kiszámolni, mint magukat a görbepontokat.

A fejezet további részében röviden bemutatom a Bézier-görbéket és a megjelenítésükre jelenleg használt módszereket. Ezután a görbék geometriájának előállítását, majd a mintázatok kiszámítását ismertetem, és megmutatom, hogyan kapcsolom össze a görbéket egyetlen folytonos vonallá. Végül a szélső eseteket és a méréseim eredményeit mutatom be.


// Bevezető dolgozat szerkezete, cél (vastag görbe, GPU, mintázatok, folytonos viselkedés (flicker free), 3d, átlászóság, harmadfokú bézier)


// (Régi) A dolgozatban másod- és harmadfokú térbeli Bézier-görbék megjelenítésével foglalkozom, pixelben megadott vonalvastagsággal, úgy, hogy a kamera mozoghat, a görbék pedig képkockáról képkockára változhatnak. Először összefoglalom a Bézier-görbék tulajdonságait, majd bemutatom a megjelenítésükre eddig használt módszereket.


== Bézier-görbék
// https://onlinelibrary.wiley.com/doi/10.1155/2013/171392
// https://books.google.hu/books?id=YmQy799flPkC&pg=PA264&redir_esc=y#v=onepage&q&f=false
// https://books.google.hu/books?id=TAYw3LEs5rgC&pg=PA404&redir_esc=y#v=onepage&q&f=false

Egy $n$-ed fokú Bézier-görbét $n+1$ kontrollponttal adunk meg: $bold(P)_0, dots, bold(P)_n$ @farin-cagd. A görbe pontjait a $t in [0, 1]$ paraméter függvényében számoljuk ki:

$ bold(B)(t) = sum_(i=0)^n b_(i,n)(t) bold(P)_i, quad b_(i,n)(t) = binom(n, i) t^i (1-t)^(n-i). $

A $b_(i,n)$ függvények a Bernstein-polinomok. Minden $t$ értéknél nemnegatívak, és az összegük egy, ezért a görbe minden pontja a kontrollpontok súlyozott átlaga. Ebből következik a konvex burok tulajdonság is.

A harmadfokú görbét négy kontrollpont határozza meg:

$ bold(B)(t) = (1-t)^3 bold(P)_0 + 3(1-t)^2 t bold(P)_1 + 3(1-t) t^2 bold(P)_2 + t^3 bold(P)_3. $

Ugyanez mátrixalakban, amely programkódban is tömören kiértékelhető:

$ bold(B)(t) = mat(1, t, t^2, t^3) mat(1, 0, 0, 0; -3, 3, 0, 0; 3, -6, 3, 0; -1, 3, -3, 1) vec(bold(P)_0, bold(P)_1, bold(P)_2, bold(P)_3). $

A de Casteljau-algoritmus ugyanezt a pontot lineáris interpolációk sorozatával számolja ki. Kezdetben $bold(P)_i^((0)) = bold(P)_i$, majd

$ bold(P)_i^((k)) = (1-t) bold(P)_i^((k-1)) + t bold(P)_(i+1)^((k-1)), $

és a görbe pontja $bold(B)(t) = bold(P)_0^((n))$. A közbenső pontokkal a görbe a $t$ helyen két Bézier-görbére osztható, és ezek kontrollpontjai éppen a $bold(P)_0^((k))$, illetve a $bold(P)_k^((n-k))$ pontok (@de_casteljau).

#figure(
  image("images/bezier_decasteljau.png", width: 70%),
  caption: [A de Casteljau-algoritmus lépései harmadfokú görbén, $t = 1/2$ mellett. Pontozott vonal: a kontrollpoligon, pont-vonal: az első, szaggatott: a második interpolációs lépés. A szaggatott szakaszon lévő pont $bold(B)(1/2)$.]
) <de_casteljau>

A harmadfokú görbe deriváltja:

$ bold(B)'(t) = 3 [(1-t)^2 (bold(P)_1 - bold(P)_0) + 2(1-t)t (bold(P)_2 - bold(P)_1) + t^2 (bold(P)_3 - bold(P)_2)]. $

A végpontokban ez $bold(B)'(0) = 3(bold(P)_1 - bold(P)_0)$ és $bold(B)'(1) = 3(bold(P)_3 - bold(P)_2)$, vagyis a görbe érintője a végpontokban a szomszédos kontrollponton halad át.

Kutatásom során Bézier-görbék megjelenítésével foglalkoztam, azon belül is a harmadfokú Bézier-görbékkel, mivel
- a Bézier-görbék a legelterjedtebbek a CAD- és a grafikai tervezőszoftverekben;
- az SVG specifikációja a másod- és a harmadfokú Bézier-görbéket tartalmazza;
- tetszőleges $n$-ed fokú polinom felírható $n$-ed fokú Bézier-görbe kontrollpontjaival;
- a pontok interpolálására és közelítésére használt Catmull-Rom-, Hermite- és harmadfokú B-spline-ok szakaszai egy-egy harmadfokú Bézier-görbeként is felírhatók.

A Bézier-görbéknek további hasznos tulajdonságai is vannak @farin-cagd:
- *Konvex burok tulajdonság.* A görbe minden pontja a kontrollpontok konvex burkán belül van.
- *Affin invariancia.* A görbe affin transzformáltja megegyezik a transzformált kontrollpontokkal megadott görbével.
- *Végpont-interpoláció.* A görbe kezdőpontja az első, végpontja az utolsó kontrollponttal egyezik meg.
- *Fokszámemelés.* Egy $n$-ed fokú Bézier-görbe pontosan felírható $(n+1)$-ed fokú Bézier-görbeként.

A fokszámemelés miatt elég a harmadfokú Bézier-görbék megjelenítését megvalósítanom: a lineáris és a másodfokú görbét harmadfokú alakra írom át, és ugyanúgy rajzolom ki.

```
LinearToCubic(P0, P1) {
    P0' = P0
    P1' = (2.0 * P0 + P1) / 3.0
    P2' = (P0 + 2.0 * P1) / 3.0
    P3' = P1
}

QuadraticToCubic(P0, P1, P2) {
    P0' = P0
    P1' = (P0 + 2.0 * P1) / 3.0
    P2' = (2.0 * P1 + P2) / 3.0
    P3' = P2
}
```

== Jelenlegi módszerek

Háromdimenziós görbék megjelenítésére több módszert vizsgáltam meg, ezeket három kategóriába sorolom: vonalprimitívre, vektorgrafikára és generált geometriára épülő módszerekre. Mindegyiknél azt vizsgálom, hogy
- a vastagság független-e a távolságtól, azaz megadhatom-e pixelekben;
- változtatható-e a vastagság azaz megjeleníthetek különböző vastagságú görbéket;
- támogatja-e a mintázatokat, azaz meg tudok-e jeleníteni szaggatott vagy pontozott görbét is;
- használható-e térben, azaz nemcsak egy síkban adhatom-e meg a görbét;
- API-agnosztikus-e, azaz független-e a használt grafikus API-tól.
/*lehet nem kell*/Más szempontok is vannak, például a színek és az átlátszóság kezelése, az élsimítás és a teljesítmény, de ezekre csak néhány helyen térek ki ebben a fejezetben.

=== Vonalprimitíven alapuló módszerek

Vonalprimitívekkel egyenes szakaszok rajzolhatók ki, ilyen primitív például a `GL_LINE_STRIP`, a `D3DPT_LINESTRIP` és a `VK_PRIMITIVE_TOPOLOGY_LINE_STRIP`. A Bézier-görbét ezért véges sok pontban kiértékeljük, és a pontokat vonalprimitívvel kötjük össze. A kapott törtvonal annál pontosabban közelíti a görbét, minél több pontban értékeljük ki.

- `glLineStipple`: a raszterizált mintázat egy tizenhat bites bitmaszkkal és egy faktorral adható meg. Nagy hátránya, hogy a legacy OpenGL fixed function pipeline része, amelyet a mai alkalmazások már nem használnak. Megjelenése hasonló a Vulkan-verzióéhoz (@vs_segment_curve).
- `VK_KHR_line_rasterization`: gyakorlatilag a `glLineStipple` utódja egy modern API-ban. A bővítményt elsősorban CAD-alkalmazásokban használják. Itt is bitmaszkkal és faktorral adható meg a mintázat, emellett a vonalraszterizációs algoritmus is kiválasztható. Nagy hátránya, hogy nem minden eszköz implementálja, vagy csak részben (@amd_impl_table). Ráadásul Vulkan-specifikus bővítmény.

#figure(
  image("images/vk_segment_curve_combined.png",width:100%),
  caption: [VK_KHR_line_rasterization (SmoothLine) használatával megjelenített szegmens és görbe.]
) <vs_segment_curve>

#figure(
  table(
    columns: 2,
    [Algoritmus], [Támogatott],
    [bresenhamLines], [Igen],
    [rectangularLines], [Nem],
    [smoothLines], [Nem],
    [stippledBresenhamLines], [Igen],
    [stippledRectangularLines], [Nem],
    [stippledSmoothLines], [Nem]
  ),
  caption: [Az AMD Radeon(TM) 610M (2022) által támogatott `VK_KHR_line_rasterization`-algoritmusok.],
) <amd_impl_table>

- Vertex és fragment shader: a legegyszerűbb megoldás, hogy a vertex shaderben kiszámoljuk a pont képernyőkoordinátáit, a fragment shaderben pedig az interpolált értékből meghatározzuk, mely fragmenseket dobjuk el. Az így kapott mintázat nem megfelelő, mert a szegmensek hossza nem egyezik meg a mintázat hosszával (@gl_segment_curve). Ez kiküszöbölhető, ha a CPU-n kiszámoljuk a görbe ívhosszát az egyes pontokig. Ezt viszont minden képkockában újra kell számolni, mert a mintázat képernyőtérben van, a kamera pedig mozoghat. Ekkor a Vulkan-verzióhoz hasonló képet kapunk (@vs_segment_curve).

#figure(
  image("images/gl_segment_curve_combined.png",width:100%),
  caption: [Vertex és fragment shader használatával megjelenített szegmens és görbe.]
) <gl_segment_curve>

Az ábrán (@vs_segment_curve) az is látszik, hogy a szaggatások a görbületnél rossz irányba állnak, és keresztezik egymást. Ennek oka, hogy a görbe egyenes szakaszokból áll, és a szaggatások ezekre a szakaszokra merőlegesek.

Összefoglalva, a vonalprimitíveknek három nagy hátránya van a görbék rajzolásakor:
+ A vonalvastagság támogatása nem garantált: OpenGL core profilban az 1-nél nagyobb vastagság nem feltétlenül működik, Vulkanban a vastag vonalhoz az opcionális `wideLines` funkcióra van szükség, DX11-ben pedig egyáltalán nem adható meg vonalvastagság.
+ A vertex és a fragment shader szempontjából a vonalnak nincs vastagsága. A vonal hossza mentén interpolált értékek adhatók meg, a szélessége mentén nem. Ezért csak különböző szaggatások hozhatók létre, a görbe vége viszont nem kerekíthető le.
+ Ha az egyszínű (solid) görbét vastag vonalakból állítjuk össze, az eredmény nem szép (@line_solid_curve): a szegmensek a két végpontjukon túl nem hosszabbíthatók meg, ezért az illesztéseknél rések maradnak. Ha pedig a szegmensek végpontjait eltoljuk, a sarkok túlnyúlnak a görbén.

#figure(
  image("images/vk_curve_thick_solid.png",width:80%),
  caption: [Vastag görbe vonalprimitívekkel kirajzolva. A külső oldalon rések maradnak a szegmensek csatlakozásainál.]
) <line_solid_curve>

// One large after every one
//A módszereket a @line_table táblázat foglalja össze a fejezet elején felsorolt szempontok //szerint.
//
//#figure(
//  table(
//    columns: 6,
//    align: (left, center, center, center, center, center),
//    [Módszer], [Pixelben megadott vastagság], [Változtatható vastagság], [Mintázat], //[Működik térben], [Portabilitás],
//    [glLineStipple], [Igen], [Eszközfüggő], [Igen], [Igen], [Nem],
//    [Vulkan], [Igen], [Eszközfüggő], [Igen], [Igen], [Nem],
//    [Vertex + Fragment], [Igen], [Eszközfüggő], [Részben], [Igen], [Igen],
//  ),
//  caption: [A vonalprimitíven alapuló módszerek összehasonlítása.]
//) <line_table>

=== Vektorgrafika

Több API is létezik GPU-val gyorsított vektorgrafikára, így Bézier-görbék megjelenítésére is, például az OpenVG és az NV_path_rendering @kilgard-path-rendering. Ezekkel SVG-útvonalak jeleníthetők meg, így az SVG-útvonalak teljes eszköztára használható. Az SVG-ben a `stroke-dasharray` attribútummal szaggatott vagy pontozott vonal adható meg: a `16 10` értékkel például 16 egység hosszú szakaszokat és 10 egység hosszú réseket kapunk, a `0 10` értékkel pedig kerek vonalvégek (`stroke-linecap="round"`) mellett pontokat. Egyetlen útvonalba több Bézier-görbe is felfűzhető (`C` és `S` parancsok), és a mintázat ilyenkor az útvonal ívhossza mentén az illesztéseknél is folyamatos marad.

Hátrányuk, hogy csak kétdimenziós megjelenítésre alkalmasak. Ez megkerülhető úgy, hogy a CPU-n kiszámoljuk a kontrollpontok képernyőkoordinátáit, Bézier-görbéknél azonban ez nem elég. A Bézier-görbék ugyan affin invariánsak, a 3D-s alkalmazásokban használt perspektív vetítés viszont nem affin transzformáció. Vetítés után racionális Bézier-görbét kapunk, amely ezekkel az API-kkal nem jeleníthető meg. Ezért két lehetőség marad: a görbét pontok sorozataként adjuk meg, vagy a de Casteljau-algoritmussal addig osztjuk kisebb Bézier-görbékre, amíg a hiba elég kicsi nem lesz. Mindkét megoldás sok CPU-időt igényel, mert minden képkockában újra kell számolni.

Emellett ezekkel az API-kkal az ábra elemei festőalgoritmussal, a megadás sorrendjében kerülnek a képre, ezért mélységet nem használhatunk, és azt az esetet sem tudjuk kezelni, amikor két görbe felváltva takarja egymást (@spiral). Az NV_path_rendering-gel ugyan megadhatunk mélységet, de ez csak az ábra síkjának mélységére vonatkozik, a benne lévő elemekére nem.

További probléma, hogy ezek az API-k változó geometria megjelenítésére nem alkalmasak. Affin transzformációk, például forgatás és eltolás, minimális költséggel alkalmazhatók az ábrára, a kontrollpontok módosítása viszont jelentős költséggel jár.

#figure(
  image("images/spiral.png",width:30%),
  caption: [Több Bézier-szegmensből álló spirál. Először a kék, majd a narancssárga elemeket rajzoltam ki.]
) <spiral>

//#figure(
//  image("images/nvpr_2d.png",width:80%),
//  caption: [NV_path_rendering használatával elkészített 2D Bézier görbék]
//) <nvpr_2d>

//#figure(
//  image("images/nvpr_3d.png",width:80%),
//  caption: [NV_path_rendering használatával elkészített 3D Bézier görbék]
//) <nvpr_3d>

=== Generált geometria

Mivel a grafikus API-k vonalprimitívei nem elegendők vastag görbék megjelenítésére, a görbe geometriáját magunknak kell előállítanunk, erre pedig több módszer is létezik. Ezeket két csoportba sorolom: az egyik a geometriával a lehető legpontosabban közelíti a görbe alakját, a másik csak nagyából közelíti, és a végleges alakot a pixel shaderben, fragmensek eldobásával alakítja ki.

Az egyik legegyszerűbb módszer a geometria shader használata: a bejövő görbe két szomszédos pontjából egy négyszöget állítunk elő, majd a pixel shaderben lekerekítjük a sarkokat. Geometria shader helyett elég csak vertex shadert használni, például az API-k instanced rajzolási parancsaival, ahol "ugyanazt" a négyszöget rajzoljuk ki különböző eltolásokkal.

A módszer egy másik változatában a sarkokat nem a pixel shaderben kerekítjük le, hanem négyszög helyett bonyolultabb alakzatot, például egy kétdimenziós kapszulát használunk, amelynek mindkét vége félkör alakú.

A két módszer problémája, hogy az átlátszóságot nem kezelik jól, mert a görbe két szomszédos szegmense fedi egymást. Ezért a görbén olyan pontok jelennek meg (@quad_blend), ahol az alpha blending a görbe színét kétszer keveri a háttérhez.
Emellett görbéknél az élsimításhoz is gyakran alpha blendinget használnak, és ilyenkor szintén megjelenhetnek hibák (@quad_aa). Az utóbbi hiba sorrendfüggetlen átlátszósággal (Order Independent Transparency) javítható.

#figure(
  image("images/quad_blend_problem.png",width:90%),
  caption: [Ha a görbe szegmenseit egyszerű négyszögekkel közelítjük, és alpha blendinget használunk, sötét pontok jelennek meg a görbén.]
) <quad_blend>

#figure(
  image("images/quad_aa_problem.png",width:90%),
  caption: [A görbe szegmenseit egyszerű négyszögekkel közelítjük, és az élsimításhoz alpha blendinget használunk. Ha mindig a legközelebbi szegmenst rajzoljuk ki először, a görbe belsejébe bekerül a háttér színe.]
) <quad_aa>

== Módszerek összefoglalása

A meglévő módszerek közül a vonalprimitíveken alapulók a legegyszerűbbek, de a felhasználhatóságuk nagyon korlátozott, és driverfüggők is. Az SVG-raszterizáción alapuló módszerek jó minőségű képet állítanak elő, de nem három dimenzióra tervezték őket.
A görbe háromszögelésén alapuló módszerek a háromdimenziós görbéket is kezelik, egyszerűbb változataik viszont nem kezelik jól az alpha blendinget.

A módszereket a fejezet elején felsorolt szempontok szerint a táblázat foglalja össze (@methods_table).

#page(flipped: true)[
  #figure(
    table(
      columns: (auto, 1fr, 1fr, 1fr),
      align: (left + horizon, left, left, left),
      inset: (x: 6pt, y: 5pt),
      table.header(
        [*Szempont*], [*Vonalprimitív*], [*Vektorgrafika*], [*Generált geometria*],
      ),
      [Pixelben megadható vastagság],
      [Igen, a raszterizáció képernyőtérben működik.],
      [Igen, ha a görbéket már a vetített pontjaikkal adjuk meg.],
      [Igen, a geometria képernyőtérben készül el.],

      [Változtatható vastagság],
      [Nem, mert az egy pixelnél nagyobb vonalvastagság nem garantált.],
      [Igen, az útvonalak szélessége megadható.],
      [Igen, attól függ, hogy milyen messzire toljuk el a csúcsokat a középvonaltól.],

      [Mintázatok],
      [Részben. Beépítve csak a `glLineStipple` és a `VK_KHR_line_rasterization` támogatja, és csak különböző szaggatásokat.],
      [Igen, minden, ami SVG-vel leírható.],
      [Igen, és a szaggatásnál bonyolultabb mintázatok is megvalósíthatók.],

      [Térbeli görbék],
      [Igen.],
      [Nem. Csak síkbeli ábrát rajzol, térbeli görbénél minden képkockában a CPU-n kellene vetíteni a görbét.],
      [Igen.],

      [API-agnosztikus],
      [Nem. A vastag vonal és a beépített mintázat támogatása API-tól és eszköztől függ.],
      [Nem. Az NV\_path\_rendering NVIDIA-specifikus OpenGL-bővítmény.],
      [Igen. Csak a grafikus API-k közös funkcióit használja.],
    ),
    caption: [A jelenlegi módszerek összehasonlítása a fejezet elején felsorolt szempontok szerint.],
  ) <methods_table>
]



//Mivel a vonalprimitívekkel nem lehet szép vastag görbét létrehozni, ezért nekünk kell elkészítenünk a geometriát.
//Rye Terrell által készített 


// Jelenlegi módszerek előnyök hátrányok képek (forrás)
//- opengl 2.0 api
//- https://wwwtyro.net/2019/11/18/instanced-lines.html (Összehasonlítás) (solid)
//- VK_KHR_line_rasterization
//- https://github.com/ocornut/imgui/wiki/Pixel-Perfect-Rendering
//- https://developer.nvidia.com/nv-path-rendering
//- https://developer.nvidia.com/gpugems/gpugems3/part-iv-image-effects///chapter-25-rendering-vector-art-gpu
//- http://artgrammer.blogspot.com/2011/07/drawing-polylines-by-tessellation.html
//- Előző munkám

A fentiek alapján a generált geometriát használó módszert valósítom meg. Az átlátszóság helyes kezeléséhez olyan háromszögelésre van szükség, amely minimalizálja a szegmensek átfedését, emellett a módszernek mintázatokat is támogatnia kell. Nem én vagyok az első, aki pontosabb háromszögeléssel közelíti a görbét. A Dear ImGui könyvtár a CPU-n számolja ki a törtvonal háromszögelését, mintázatokkal azonban nem foglalkozik @imgui-polyline. Rye Terrell a GPU-n végzi el a számításokat, de ő sem kezel mintázatot, és olyan szélső eseteket sem, mint amikor a szegmensek által bezárt szög nagyon kicsi, és a miter csúcs a végtelenbe tart @terrell-instanced-lines.

// https://web.archive.org/web/20260615000521/https://github.com/ocornut/imgui/wiki/Polyline-Rendering

== Görbeváltozatok

Kirajzolás szempontjából három görbetípust különböztetek meg: Solid, Dotted és Patterned (@3_renderer). Mindháromnál megadható a görbe két végének kupakja (Round, Square, Butt, Triangle In, Triangle Out), az interpolálandó színek, a vonalvastagság, valamint az, hogy a görbe csatlakozik-e az előzőhöz.
- Solid: folytonos görbe, kupak csak a két végén van.
- Dotted: pontozott görbe. Megadható a pontok távolsága, és egy pont a két megadott kupakból áll.
- Patterned: szaggatott görbe. A görbét szakaszokra osztom, és minden szakasz megkapja a kupakokat.

#figure(
  image("images/3_renderer.png",width:80%),
  caption: [A görbék három változata a mintázat alapján: Patterned, Solid és Dotted.]
) <3_renderer>

Az alkalmazásban a görbék jellemzői egy közös interfészen keresztül adhatók meg. A görbe típusát a `spacing` és a `dash_length` paraméter határozza meg: ha a `spacing` nulla, a görbe Solid, ha a `spacing` nem nulla, de a `dash_length` nulla, akkor Dotted, különben Patterned.

A görbeváltozatokra azért van szükség, mert így minimalizálható az elvégzendő munka. A Patterned görbénél például szükség van a görbe ívhosszára, a Solid görbénél viszont nincs. A Dotted görbénél pedig nem kell a görbe geometriáját előállítani, elég kiszámolni a pontok helyét, és oda négyszögeket rajzolni.

Végül az alkalmazásban használt görbéket a generált geometria módszerével készítem el. Az elsődleges célom a CPU-használat minimalizálása anélkül, hogy a funkciókat feláldoznám. Másodlagos célom, hogy a görbék könnyen bővíthetők legyenek más tulajdonságokkal, például új mintákkal vagy változó vonalvastagsággal.

= Geometriagenerálás

A görbéket futás közben szeretném módosítani, ezért a háromszögelésüket nem készíthetem el előre, és nem is számolhatom ki egyszer, hogy aztán újrafelhasználjam. Ugyanakkor minden görbe felbontását előre megadom, és ez a felbontás nem függ a görbe alakjától. Így minden mintapont feldolgozása független a többitől, és a feladatot könnyen párhuzamosíthatom.

== Görbe kiválasztása

A Bézier-görbék kiértékeléséhez szükség van a kontrollpontokra és a $t$ paraméterre. Ezért extra adatokat is fel kell töltenem a GPU-ra, amelyekből egy compute vagy vertex shader szál az azonosítója (id) alapján meg tudja határozni, melyik görbe kontrollpontjai és melyik paraméter tartozik hozzá. Ehhez két segédbuffert használok, a *SampleMap* és a *CurveIndices* buffert (@mapping).
- *SampleMap*: minden mintaponthoz tárolja, hogy hányadik görbéhez tartozik.
- *CurveIndices*: minden görbéhez tárolja a hozzá tartozó mintapontok indextartományát, azaz az első és az utolsó indexet.

#figure(
  image("images/mapping.png", width: 80%),
  caption: [A `SampleMap` minden mintapontnál megadja, melyik görbéhez tartozik, a `CurveIndices` pedig görbénként az első és az utolsó mintapont indexét.]
) <mapping>

Ezekből az értékekből könnyen megkapható, hogy az adott id melyik görbéhez és melyik paraméterhez tartozik, és ugyanígy a szomszédos paraméterek is (@curve_t). Az implementáció egyik lehetséges problémája, hogy a HLSL-fordító az $a/b$ osztást $a dot (1/b)$ alakban is megvalósíthatja, ekkor viszont nem garantált, hogy $a dot (1/a)$ értéke pontosan $1.0$, vagyis a görbe utolsó pontjában a $t$ paraméter nem feltétlenül pontosan egy. Mivel a tesztek során ebből adódó látható hibát nem tapasztaltam, az egyszerűbb alakot hagytam meg (a biztonságosabb változat a kódrészletben megjegyzésként szerepel).

#figure(
```GLSL
  uint current_index = SampleMap[instance_id];
  mat3x4 control_points = CurveControlPoints[current_index];
  uvec2 range = CurveIndices[current_index];
  float t = float(instance_id - range.x) / float(range.y - range.x);
  //float t = instance_id == range.y ? 1.0 : float(instance_id - range.x) / float(range.y - range.x);
```,
caption: [A kontrollpontok és a $t$ paraméter meghatározása az `instance_id` alapján.]
) <curve_t>

A változó felbontású módszernél a `CurveControlPoints` és a `CurveIndices` olvasásának címe a `SampleMap` olvasásának eredményétől függ, ami lassítja a végrehajtást. Ez elkerülhető, ha minden görbe azonos, rögzített felbontású: ekkor az id-ból közvetlenül megkapható a görbe indexe és a paraméter (@curve_t_fixed). Ennek a megoldásnak a hátránya, hogy azoknál a görbéknél, amelyekhez kisebb felbontás is elegendő, feleslegesen számolunk ki értékeket. Ha pedig egy görbéhez nagyobb felbontás kell, akkor előbb több Bézier-görbére kell bontani, ami a de Casteljau-algoritmussal könnyen megtehető. A C++ kódban a változó felbontású módszert valósítottam meg, mert nem akartam azzal korlátozni a felhasználást, hogy minden görbének azonos legyen a felbontása.
Ha viszont egy adott alkalmazásban tudjuk, hogy egy rögzített felbontás minden görbéhez elegendő, például elég minden görbét 32 helyen kiértékelni (@diff_res), akkor ez a módszer könnyen megvalósítható.

#figure(
```GLSL
  uint current_index = instance_id / CURVE_RESOLUTION;
  mat3x4 control_points = CurveControlPoints[current_index];
  float t = float(instance_id - current_index * CURVE_RESOLUTION) / float(CURVE_RESOLUTION - 1);
```,
caption: [A kontrollpontok és a $t$ paraméter meghatározása az `instance_id` alapján, rögzített görbefelbontás esetén.]
) <curve_t_fixed>

#figure(
  image("images/res_solid_combined.png",width:80%),
  caption: [Egy harmadfokú Bézier-görbe különböző felbontásokkal: 16, 32 és 256.]
) <diff_res>

== Szegmensek vágása

A raszterizálás során a GPU elvégzi a háromszögek és a szakaszok vágását, nekem azonban már a vertex shaderben szükségem van a vetített pontokra. A módszer ugyanis képernyő-koordináta-rendszerben állítja elő a geometriát, ezért a perspektív osztás utáni pontokkal kell számolnom. Ahhoz, hogy ezek helyesek legyenek, a szegmenseket a vetítés előtt nekem kell levágnom (@why_clip_re).
A vágás a mintázat előállításához is fontos, mert vágás nélkül a szegmensek hossza a vetítés után a végtelenhez tarthat (@long_screen_space_segment).

#figure(
  image("images/why_need_clipping.png",width:70%),
  caption: [Ha az AB szakaszt nem vágom el, a vetítés eredménye az XZ szakasz lesz, miközben a helyes eredmény az XY szakasz.]
) <why_clip_re>


Egy $(x, y, z, w)$ koordinátájú pont a látógúlán belül van, ha mind a hat síktól mért távolsága nemnegatív. Az oldalsíkoknál ezek a távolságok
$ w + x, quad w - x, quad w + y, quad w - y. $
A mélységnél a szokásos, $[0, 1]$ mélységtartományú vetítésben a közeli sík $z = 0$, a távoli sík pedig $z = w$ (ez a használt vetítési mátrixtól függ, reversed-Z esetén például a két sík felcserélődik), a két mélységi távolság tehát
$ z, quad w - z. $
Jelölje $D_k (bold(p))$ a $bold(p)$ pont $k$-adik síktól mért távolságát, azaz a fenti hat kifejezés közül a $k$-adikat. Mivel ezek a távolságok a vágási térben, azaz a homogén koordinátákban, a $w$-vel való osztás előtt lineárisak, a szegmens $bold(A)$ és $bold(B)$ végpontja között $bold(A) + t (bold(B) - bold(A))$ alakban mozogva a $k$-adik sík távolsága is lineárisan változik $D_k (bold(A))$ és $D_k (bold(B))$ között. A síkot ott metszi a szegmens, ahol
$ t_k = -(D_k (bold(A))) / (D_k (bold(B)) - D_k (bold(A))). $

A vágás a Liang--Barsky-algoritmust követi @liang-barsky. A szegmens helyzetétől függően három eset lehetséges.
+ Ha minden $k$-ra $D_k (bold(A)) >= 0$ és $D_k (bold(B)) >= 0$, akkor a szegmenst nem kell vágnom.
+ Ha van olyan $k$, amelyre $D_k (bold(A)) < 0$ és $D_k (bold(B)) < 0$, akkor a szegmenst eldobom: a csúcs pozíciója NaN lesz, így a raszterizáló az összes háromszögét eldobja. Ugyanígy dobom el a szegmenst akkor is, ha valamelyik végpontja már NaN.
+ Különben a $D_k (bold(B)) - D_k (bold(A)) > 0$ feltételű síkok $t_k$ értékei közül a legnagyobb adja $t_0$-t, a $D_k (bold(B)) - D_k (bold(A)) < 0$ feltételű síkoké közül a legkisebb pedig $t_1$-et, ahol $t_0$ legalább 0, $t_1$ pedig legfeljebb 1. Ha $t_0 >= t_1$, akkor nincs olyan $t$, amelyre minden $D_k$ nemnegatív, ezért ezt a szegmenst is eldobom. Egyébként az új végpontok $bold(A) + t_0 (bold(B) - bold(A))$ és $bold(A) + t_1 (bold(B) - bold(A))$.

A homogén koordinátákban végzett lineáris interpoláció a vetítés után is a szegmens egy pontját adja, ezért a vágott végpontokat ugyanúgy oszthatom el $w$-vel, mint az eredetieket. A görbe mentén interpolált többi értéket, például a színt és az ívhosszakat, szintén a $t_0$ és $t_1$ paraméterrel interpolálom a két végpont között.

A vágás a háromszögelést is befolyásolja. Ha $t_0 > 0$, akkor a szegmens kezdőpontját levágtam, és a kezdőpont előtti szomszédos pont már nem a sarok szomszédja; ugyanez igaz a végpontra, ha $t_1 < 1$. Ilyenkor úgy veszem, hogy abban a pontban véget ért a görbe.

A szomszédos pontot nem vágom a szegmenssel együtt, mert abból csak az irányt használom. Ha viszont a közeli sík mögé esik, akkor a perspektív osztás után rossz irányt adna (@why_clip_re), ezért a sarokpont felé húzom egészen a közeli síkig. A mélységi távolságokból számolom, hogy a sarokpont felé mekkora $t$ paraméternél éri el a síkot, és a szomszédos pontot $bold(N) + t (bold(C) - bold(N))$-re cserélem.

== Geometria előállítása

Egy 32-es felbontású görbénél a Bézier-görbét 32 helyen értékelem ki, és ezekből a pontokból 31 szegmenst kell létrehoznom. Egy szegmens alakjának meghatározásához elég négy szomszédos pontot ismerni (@4point_segment_re).

#figure(
  image("images/segment_from4point.png",width:80%),
  caption: [Egy szegmens előállításához csak négy szomszédos pont szükséges.]
) <4point_segment_re>

Egy szegmens végén legfeljebb három csúcs van, és ezek helye csak három szomszédos ponttól függ, ezért egyszerűbb a sarkokat külön vizsgálni. A sarkoknál négy, a görbe végével együtt öt esetet különböztetek meg, és ezek határozzák meg a háromszögelést.
- Egyenes eset: amikor három egymást követő pont egy egyenesbe esik.
- Tompaszög: amikor a három egymást követő pont tompaszöget zár be. Ilyenkor a szegmenseknél miter csatlakozást alkalmazok.
- Hegyesszög: amikor a három egymást követő pont hegyesszöget zár be. Ilyenkor a szegmenseknél bevel csatlakozást alkalmazok, pontosabban olyan bevelt, amelynek egyenese a saroktól a félvastagságnyi távolságra van.
- Overlap: ez az eset akkor fordul elő, amikor a görbe szakasza túl rövid az adott szög és vonalvastagság mellett. Ilyenkor a belső miter csúcs túlnyúlna a rövidebb szegmens másik végén, és elrontaná a háromszögelést. Ezért a sarokban a két szegmensből egy-egy, a sarkon túl meghosszabbított négyszöget készítek, a rövidebb szegmens belső oldali háromszögét eldobom.
- Görbe vég: ez az eset akkor áll fenn, amikor a görbe első vagy utolsó pontjánál nincs három egymást követő pont.

#figure(
  image("images/triangulation_combined.png",width:80%),
  caption: [A háromszögelés esetei: egyenes eset, tompaszög, hegyesszög és átfedés (overlap).]
) <triangulation_re>

Először a háromdimenziós pontokat képernyő-koordináta-rendszerbe képezem, mivel a görbék vastagságát pixelekben adom meg, és a háromszögelés is két dimenzióban történik. A $bold(p)$ világkoordinátájú pontból a nézeti-vetítési mátrixszal kapom az $(x, y, z, w)$ vágási koordinátát, majd a perspektív osztás után kapott $(x\/w, y\/w)$ pontot a $W times H$ méretű képernyőre képezem le:

$ bold(p)_"px" = (1/2 vec(x\/w, y\/w) + vec(1/2, 1/2)) * vec(W, H). $

Minden szegmenst egy ötcsúcsú háromszögsávként (triangle strip) rajzolok ki, így egy szegmens három háromszögből áll: $(0, 1, 2)$, $(1, 2, 3)$ és $(2, 3, 4)$. A 0-s és 1-es csúcs a szegmens kezdőpontjában, a 2-es, 3-as és 4-es csúcs a végpontjában van. A 4-es csúcs csak a hegyesszögű bevelnél kap saját helyet, minden más esetben egybeesik a 3-as csúccsal, ezért az utolsó háromszög elfajult, és a raszterizáló eldobja.

Minden csúcs a többitől függetlenül, csak a saját sarkát nézve számolja ki a helyét. Jelölje $bold(C)$ a csúcs sarkát, $bold(Q)$ a szegmens másik végpontját, $bold(N)$ pedig a sarkon túli szomszédos pontot. A kezdőpont csúcsainál a szegmenst visszafelé járom be: $bold(C) = bold(P)_i$, $bold(Q) = bold(P)_(i+1)$ és $bold(N) = bold(P)_(i-1)$; a végpont csúcsainál $bold(C) = bold(P)_(i+1)$, $bold(Q) = bold(P)_i$ és $bold(N) = bold(P)_(i+2)$. Így a szegmens mindkét végén ugyanazok a képletek érvényesek. A $w$ vonalvastagságból $h = w/2$ a félvastagság. A sarokba befutó és onnan kifutó irány:

$ bold(d)_"be" = (bold(C) - bold(Q)) / l_"be", quad bold(d)_"ki" = (bold(N) - bold(C)) / l_"ki", quad l_"be" = |bold(C) - bold(Q)|, quad l_"ki" = |bold(N) - bold(C)|. $

Mindkét irányvektort 90 fokkal az óramutató járásával megegyező irányba forgatom, így kapom meg az $bold(r)_"be"$ és $bold(r)_"ki"$ normálvektort, ahol $bold(r) = (d_y, -d_x)$. Az $alpha$ fordulási szöget a $cos alpha = bold(d)_"be" dot bold(d)_"ki"$ összefüggés adja meg: $cos alpha = 1$ egyenes haladást, $cos alpha = -1$ teljes visszafordulást jelent. A fordulási szög nem a két szegmens által bezárt szög, hanem annak kiegészítője: a bezárt szög $180 degree - alpha$.

A csúcs helye $bold(C) + h bold(o)$, ahol $bold(o)$ a félvastagság egységében mért eltolás. Az $s = plus.minus 1$ előjel megadja, hogy a csúcs a sarok saját koordináta-rendszerében a jobb ($s = 1$: 0-s, 3-as és 4-es csúcs) vagy a bal oldalon ($s = -1$: 1-es és 2-es csúcs) van. Mivel a kezdőpontot visszafelé nézem, a 0-s és a 2-es csúcs fizikailag a görbe ugyanazon oldalára kerül, az 1-es és a 3-as pedig a másikra. A pixelben kapott eltolást végül normalizált eszközkoordinátává alakítom, és hozzáadom a sarok vetített helyéhez: $bold(C)_"NDC" + (2h) / vec(W, H) dot.o bold(o)$.

*Tompaszög* ($cos alpha >= 0$, azaz $alpha <= 90 degree$). Mindkét oldalon miter csatlakozást alkalmazok:

$ bold(m) = (bold(r)_"be" + bold(r)_"ki") / (1 + cos alpha), quad bold(o) = s bold(m). $

Mivel $|bold(r)_"be" + bold(r)_"ki"| = 2 cos(alpha/2)$ és $1 + cos alpha = 2 cos^2(alpha/2)$, ezért $|bold(m)| = 1 / cos(alpha/2)$, és $bold(m)$ a két normális szögfelezőjébe mutat. A $bold(C) plus.minus h bold(m)$ pont tehát pontosan a két szegmens $h$ távolságra eltolt szélének metszéspontja, és ehhez sem normalizálásra, sem szögfüggvényre nincs szükségem. A sarokban találkozó két szegmens ugyanazt a két metszéspontot számolja ki, ezért köztük nem marad rés, és nem is fedik egymást. A 4-es csúcs egybeesik a 3-assal.

*Egyenes eset* ($cos alpha = 1$). Ekkor $bold(r)_"be" = bold(r)_"ki"$, ezért a miter képlete $bold(m) = (2 bold(r)_"be") / 2 = bold(r)_"be"$-re egyszerűsödik, és a csúcsok a $bold(C) plus.minus h bold(r)_"be"$ pontokba kerülnek. A szegmens egy $l_"be" times 2h$ méretű téglalap, amelyet a két háromszög átlósan oszt ketté (@triangulation_re, első sor). Az egyenes esetet tehát nem kezelem külön, a tompaszög képletéből adódik.

*Hegyesszög* ($cos alpha < 0$). Ahogy $alpha$ a 180 fokhoz közelít, $|bold(m)| = 1/cos(alpha/2)$ a végtelenhez tart, ezért a külső oldalon a miter csúcs túl messze kerülne a görbétől. A belső oldalon viszont a miter csúcs a görbén belül marad, ott továbbra is azt használom. A belső oldal az, amerre a görbe fordul: a sarok saját koordináta-rendszerében a jobb oldal, ha $bold(r)_"ki" dot bold(d)_"be" < 0$. Legyen $sigma = 1$, ha a belső oldal a jobb, különben $sigma = -1$. A belső oldali csúcs eltolása

$ bold(o) = sigma bold(m). $

A külső oldalon a bevel egyenese merőleges a $bold(b) = bold(m) \/ |bold(m)|$ szögfelezőre, és $h$ távolságra van $bold(C)$-től, vagyis érinti a kerek csatlakozás $h$ sugarú körét. Ennek az egyenesnek a metszéspontját keresem a befutó szegmens külső szélével, a $bold(C) - sigma h bold(r)_"be" + u bold(d)_"be"$ egyenessel. Mivel $bold(r)_"be" dot bold(b) = cos(alpha/2)$ és $-sigma bold(d)_"be" dot bold(b) = sin(alpha/2)$, a $(bold(x) - bold(C)) dot (-sigma bold(b)) = h$ feltételből

$ u = h (1 - cos(alpha/2)) / sin(alpha/2) = h tan(alpha/4). $

A külső oldali csúcs tehát a befutó szegmens szélén, a sarkon $h tan(alpha/4)$ távolsággal túl helyezkedik el, a 4-es csúcs pedig ugyanígy a kifutó szegmens szélén, a sarok előtt:

$ bold(o) = -sigma bold(r)_"be" + tan(alpha/4) bold(d)_"be", quad bold(o)_4 = -sigma bold(r)_"ki" - tan(alpha/4) bold(d)_"ki". $

A $tan(alpha/4)$ értékét sem szögfüggvénnyel számolom: $cos(alpha/2) = bold(r)_"be" dot bold(b)$, és $tan(alpha/4) = sqrt((1 - cos(alpha/2)) / (1 + cos(alpha/2)))$. A $(2, 3, 4)$ háromszög, amelynek csúcsai a belső miter csúcs és a két külső pont, tölti ki a két szegmens közötti éket (@triangulation_re, utolsó sor, kék). A következő szegmens kezdőpontjánál a saját koordináta-rendszerében $bold(d)'_"be" = -bold(d)_"ki"$, $bold(r)'_"be" = -bold(r)_"ki"$, és a fordulás iránya is megfordul, azaz $sigma' = -sigma$. A külső csúcsa így $-sigma' bold(r)'_"be" + tan(alpha/4) bold(d)'_"be" = bold(o)_4$, vagyis pontosan a 4-es csúcsra esik. Mivel a kezdőpontnál nincs 4-es csúcs, az éket csak a korábbi szegmens rajzolja ki, így ott sem rés, sem átfedés nem keletkezik.

*Overlap*. A belső miter csúcs a sarokból mindkét szegmens mentén $h tan(alpha/2)$ távolságra hátrál. Ha ez nagyobb, mint a rövidebb szegmens hossza, a belső csúcs a szegmens másik végén is túlnyúlik, és a háromszögsáv átfordul önmagán. A geometria előállításánál azonban csak a sarok szomszédos pontjait látom, a távolabbiakat nem, így azt sem tudom eldönteni, hogy a túlnyúlás a szegmens másik végén valóban hibát okoz-e. Ha már a szegmens hosszánál overlap esetre váltanék, olyan sarkok is overlapként rajzolódnának ki, ahol a bevel még helyes geometriát adna (@why_need_relaxed_overlap). Ezért a szegmens hosszához a félvastagságot is hozzáadom, és csak akkor váltok overlap esetre, ha

$ h tan(alpha/2) > min(l_"be", l_"ki") + h. $

#figure(
  image("images/why_need_relaxed_overlap.png", width: 70%),
  caption: [Rövid szegmens két éles fordulat között. A belső miter csúcs a rövid szegmens másik végén túlnyúlik, a háromszögelés a bevel csatlakozással mégis helyes. Ezt a sarok csúcsai a szomszédos pontokból nem láthatják, ezért a küszöböt $h$-val megnövelem.]
) <why_need_relaxed_overlap>

A $tan(alpha/2)$ értékét a $bold(d)_"ki"$ és a $bold(b)$ szögfelező közötti $beta = 90 degree - alpha/2$ szögből számolom: $cos beta = |bold(d)_"ki" dot bold(b)|$, és $tan(alpha/2) = cos beta \/ sqrt(1 - cos^2 beta)$. Közel teljes visszafordulásnál ($cos alpha <= -0.9996$) a miter vektor numerikusan is használhatatlan, ezért ezt degenerált esetnek tekintem. Overlap esetben és ebben a degenerált esetben is lemondok a csatlakozás geometriájáról. A sarokban a két szegmenst úgy kezelem, ahogy a geometria előállításánál bármelyik szegmenst: mindkettőből egy négyszöget készítek, amelyet a sarkon túl $h$ távolsággal meghosszabbítok:

$ bold(o) = bold(d)_"be" + s bold(r)_"be". $

A rövidebb szegmensnél azonban a négyszög két háromszöge közül a sarok felőli, belső oldali háromszöget el tudom dobni, így a két négyszög kevésbé fedi egymást. Ehhez a belső oldali csúcsot a külső oldali csúcs helyére teszem: a háromszög elfajul, és a raszterizáló eldobja. Mivel a sarok két oldalán ugyanaz a két hossz szerepel, csak felcserélve, a két szegmens ugyanarról dönt, és pontosan az egyikük dobja el a belső háromszögét; egyenlő hosszaknál egyikük sem.

A túlnyúló részt a pixel shader alakítja ki a csatlakozás típusa szerint: kerek csatlakozásnál a $bold(C)$ középpontú, $h$ sugarú félkört hagyja meg, szögletesnél a téglalapot változatlanul. A két szegmens ilyenkor is részben fedi egymást (@triangulation_re, bal alsó rész), ezért átlátszó színnél az átfedésben kétszer keverem be a görbe színét. Ezt elfogadom, mert csak rövid szegmenseknél és éles fordulóknál fordul elő, és az átfedés a rövidebb szegmens belső háromszögének eldobása miatt kis területre szorul.

*Görbe vég*. Ha a sarokban nincs szomszédos szegmens, mert a pont a görbe első vagy utolsó pontja, akkor a szomszédos pont helyére a szegmens másik végpontját teszem: $bold(N) = bold(Q)$. Ekkor $bold(d)_"ki" = -bold(d)_"be"$ és $cos alpha = -1$, vagyis a görbe vége a teljes visszafordulás esete, és külön elágazás nélkül az overlap képletét kapja:

$ bold(o) = bold(d)_"be" + s bold(r)_"be". $

== Numerikus hibák kezelése

Ahhoz, hogy a görbék nagy felbontásnál is helyesen jelenjenek meg, az egymás melletti szegmenseknek pontosan illeszkedniük kell: a közös sarokban a két szegmenshez kiszámolt csúcspozícióknak meg kell egyezniük. Különben a görbében lyukak jelennek meg (@res_holes).

#figure(
  image("images/1000_res_holes_zoomed.png",width:99%),
  caption: [1000-es felbontás mellett a görbén belül látható a háttér színe.]
) <res_holes>

A hibáknak két fő forrása van. Az egyik, hogy a két szegmens csúcsait ugyanabban az ágban számolom ki, de a kapott értékek eltérnek. A másik, hogy a két szegmenst különböző ágban dolgozom fel: például az egyik szegmensnél tompa, a másiknál hegyesszögként kezelem a sarkot.

Az első változat matematikailag és geometriailag helyes: pontos számolással a sarok két oldalán ugyanazokat a csúcsokat adná, a hibák kizárólag a lebegőpontos számolásból erednek. A sarok csúcsait ugyanis két külön kódrészlettel számoltam ki, egyszer a szegmens végpontjaként, egyszer a következő szegmens kezdőpontjaként, lebegőpontos számolásnál pedig csak akkor kapok bitre azonos eredményt, ha ugyanazokon az operandusokon ugyanazokat a műveleteket végzem el. Az irányvektorok a két oldalon bitre azonosak, vagy csak előjelben térnek el, és mivel az előjelváltás pontos, a lebegőpontos összeadás és szorzás pedig kommutatív, a $cos alpha$ érték, a két szegmenshossz és a miter vektor is megegyezik. A két kódrészlet azonban több helyen matematikailag egyenértékű, de más operandusokból álló kifejezést használt: az overlap vizsgálatához a $bold(b)$ szögfelezőt az egyik oldalon az előző, a másikon a következő szegmens irányával szoroztam, a bevel $cos(alpha/2) = bold(r) dot bold(b)$ értékét a két oldalon két különböző szegmens normálisával számoltam, közel egyenes haladásnál ($|cos alpha| > 0.9999$) pedig a miter vektor helyett a két oldalon két különböző szegmens normálisát vettem eltolásnak. Az eltérést a közelítő `inversesqrt` függvény tovább növelte, pontos visszafordulásnál pedig a bevel képlete $0 dot infinity$ alakú lett, így NaN értékű csúcsot kaptam.

A hibák méréséhez a háromszögelést átültettem Juliába, és egy tesztet készítettem, amely két szegmens közös sarkát vizsgálja. Egy 100 pixel hosszú szegmenst a közös végpontjuk körül forgattam körbe egy másik szegmenshez képest a $[0 degree, 360 degree]$ tartományban, 720 000 helyen kiértékelve. A $phi$ forgatási szögnél $phi = 0 degree$ az egyenes folytatás, $phi = 180 degree$ pedig a teljes visszafordulás. Minden szögnél a két szegmens sarokcsúcsait egymástól függetlenül, a shaderrel megegyező módon számoltam ki, és megmértem a távolságot azok között a csúcsok között, amelyeknek egybe kell esniük. Ezt a félvastagság 0,25 és 63,75 pixel közötti értékeire ismételtem meg. Ha mindkét szegmensnél az overlap esetet kapom, akkor nem mérek különbséget, mert ott a sarkok szándékosan különböznek.

Először az első változatot mértem meg (@naive_triangulation). Miter csatlakozásnál ($phi < 90 degree$ és $phi > 270 degree$) a csúcsok az egyenes folytatás közvetlen környezetét kivéve pontosan egyeznek, a bevel tartományban ($90 degree < phi < 270 degree$) viszont mindenhol $10^(-7)$ és $10^(-5)$ pixel közötti rések jelennek meg, mert ott a $tan(alpha/4)$ értéket a két oldalon különböző skalárszorzatból kaptam. Ezek a rések még nem láthatók, a nagy, akár többpixeles rések viszont igen. Ezek ott jelennek meg, ahol a két szegmenst különböző ágban dolgozom fel: az overlap küszöbénél, ahol az egyik szegmensnél már overlapot, a másiknál még bevelt kapok, valamint az egyenes folytatás közelében, ahol a miter vektor helyett a szegmensek normálisát használtam. Teljes visszafordulásnál ($phi = 180 degree$) NaN vagy végtelen értékű csúcs is keletkezik.

#figure(
  image("images/line_join_gap_sweep_naiv.png",width:100%),
  caption: [A háromszögelés naiv változata. Miter csatlakozásnál a csúcsok egyeznek, bevel csatlakozásnál kis hibák jelennek meg. A jelentős hibák az egyenes és a miter eset, valamint az overlap eset közötti váltásnál jelennek meg.]
) <naive_triangulation>

A javított változatban (@improved_code) minden csúcsot a saját sarkának koordináta-rendszerében számolok ki, ahogy a háromszögelésnél leírtam. A sarok két oldalán így ugyanazzal a kóddal számolok, a kezdőpontnak és a végpontnak nincs külön kódrészlete. Emellett minden elágazási feltételt és minden eltolást csak olyan mennyiségekből számolok, amelyek a sarok két oldalán bitre azonosak, vagy csak előjelben térnek el: a $cos alpha$ értékből, a két szegmenshosszból és a miter vektorból.

- *Overlap.* Az overlap vizsgálatát minden szögnél, elsőként végzem el, és a szögfelező helyett közvetlenül $cos alpha$-ból számolom:
  $ h tan(alpha/2) = h sqrt((1 - cos alpha) / (1 + cos alpha)) > min(l_"be", l_"ki") + h. $
  A két szegmenshossz a sarok két oldalán csak helyet cserél, a feltételben pedig mindkettővel összehasonlítom a $h tan(alpha/2)$ értéket, ezért a döntés mindkét szegmensnél azonos. Ugyanezért az is egyértelmű, melyik a rövidebb szegmens, amelyik a végét egy pontba futtatja. Mivel a vizsgálat a tompaszögekre is kiterjed, a rövid szegmensek tompaszögű sarkát is overlapként kezelem, így a belső miter csúcs ott sem nyúlik túl a szegmens másik végén.
- *Teljes visszafordulás.* A $cos alpha <= -0.9996$ feltételt ugyanebben a vizsgálatban, minden osztás előtt ellenőrzöm, ezért sosem osztok nullához közeli $1 + cos alpha$ értékkel, és nem keletkezik NaN vagy végtelen értékű csúcs.
- *Egyenes és miter eset.* A kettő között nincs külön elágazás, és közelítő normálist sem használok: $cos alpha = 1$ esetén a miter képlete pontosan az egyenes esetet adja. A miter vektor a két oldalon csak előjelben különbözik, ezért a két szegmens miter csúcsa bitre azonos.
- *Bevel.* A külső bevel csúcs $tan(alpha/4)$ értékét a félszögképletekkel közvetlenül $cos alpha$-ból számolom:
  $ tan(alpha/4) = sin(alpha/2) / (1 + cos(alpha/2)) = sqrt((1 - cos alpha) \/ 2) / (1 + sqrt((1 + cos alpha) \/ 2)). $
  Így a szögfelezőt nem kell normalizálnom, és a sarok két oldalán ugyanazt az értéket kapom. A belső oldal kiválasztásához a $bold(r)_"ki" dot bold(d)_"be"$ előjelét használom. Ezt csak hegyesszögnél és $cos alpha > -0.9996$ mellett számolom ki, ahol $|sin alpha|$ nagyságrendekkel nagyobb a kerekítési hibánál, így az előjele a két oldalon nem térhet el.

#figure(
```glsl
bool InnerMiterOverlaps(float cosTurn, float lengthAB, float lengthCB, float halfWidth) {
  if (cosTurn <= -0.9996) return true;
  float l = halfWidth * sqrt((1.0 - cosTurn) / (1.0 + cosTurn)); // h * tan(α/2)
  return l > lengthAB + halfWidth || l > lengthCB + halfWidth;
}

float cosTurn = dot(dirOut, dirIn);
bool overlaps = InnerMiterOverlaps(cosTurn, nextLength, currentLength, halfWidth);
// overlapnál a rövidebb szegmens belső csúcsa a külső csúcs helyére kerül
bool innerVertex = vertexId < 4u && (dot(rightOut, dirIn) < 0.0) == ((vertexId == 0u) || (vertexId == 3u));
if (overlaps && currentLength < nextLength && innerVertex) vertexId ^= 1u;
float sideSign = (vertexId == 1u || vertexId == 2u) ? -1.0 : 1.0;
vec2 offset;
if (overlaps) {
  // overlap és görbe vég
  offset = dirIn + sideSign * rightIn;
} else if (cosTurn >= 0.0) {
  // miter és egyenes eset
  offset = sideSign * ((rightOut + rightIn) / (1.0 + cosTurn));
} else {
  bool innerOnRight = dot(rightOut, dirIn) < 0.0;
  bool vertexOnRight = (vertexId == 0u) || (vertexId == 3u);
  if (vertexId == 4u || (vertexOnRight != innerOnRight)) {
    // külső bevel csúcs, tanHalf = tan(α/4)
    float tanHalf = sqrt(0.5 - 0.5 * cosTurn) / (1.0 + sqrt(0.5 + 0.5 * cosTurn));
    bool onNeighborEdge = vertexId >= 4u;
    vec2 edgeNormal = onNeighborEdge ? rightOut : rightIn;
    vec2 edgeDir = onNeighborEdge ? -dirOut : dirIn;
    offset = (innerOnRight ? -edgeNormal : edgeNormal) + tanHalf * edgeDir;
  } else {
    // belső miter csúcs
    vec2 miterRight = (rightOut + rightIn) / (1.0 + cosTurn);
    offset = innerOnRight ? miterRight : -miterRight;
  }
}
```,
caption: [A javított háromszögelés eltolásszámítása.]
) <improved_code>

A javított változatnál a teszt során egyetlen szögnél és félvastagságnál sem mértem különbséget (@improved_triangulation): a két szegmenst mindenhol ugyanabban az ágban dolgozom fel, és ugyanazokat a csúcsokat kapom.

#figure(
  image("images/line_join_gap_sweep_javitott.png",width:100%),
  caption: [A háromszögelés javított változata: a két egymást követő szegmenst mindenhol ugyanabban az ágban dolgozom fel, és ugyanazokat a csúcsokat kapom.]
) <improved_triangulation>

= Mintázat

A Dotted és a Patterned görbénél mintázatot is ki kell számolni. Az első kérdés az, hogy hogyan adjuk meg a mintázatot. Erre két fő lehetőség van. Az egyik, hogy a minták távolságát képernyőtérben adjuk meg, vagyis két egymást követő minta távolsága a képernyőn független a kamera távolságától. A másik, hogy a minták távolságát világtérben adjuk meg, vagyis két egymást követő minta távolsága a világtérben független a kamera távolságától.

Mindkét esetben két dolgot kell tudnom a görbe minden fragmenséről: hol van a görbe mentén, és milyen messze van a görbe középvonalától. Ehhez a görbe mentén egy helyi koordináta-rendszert alakítok ki, amelynek egyik tengelye a görbe hossza mentén, a másik arra merőlegesen halad (@coordinate_system). A hossz menti koordinátát a görbe ívhosszával adom meg, vagyis azzal, hogy a fragmens a görbe elejétől a görbe mentén mérve milyen messze van. Mivel a görbét mintavételezem, az ívhosszat csak a mintavételi pontokban számolom ki (@arc_length), a szegmenseken belül pedig a helyi koordináta-rendszerből kapom meg.

A legegyszerűbb megoldás a képernyőtérbeli mintázat. Ha $s$ a fragmens pixelben mért, képernyőtérbeli ívhossza, $p$ a mintázat periódusa, vagyis egy minta és az utána következő rés együttes hossza pixelben, $a$ pedig a minta hossza, akkor a fragmens a mintán belül van, ha

$ op("frac")(s / p) < a / p, $

ahol $op("frac")(x) = x - floor(x)$ a szám törtrésze. Ehhez a pixel shaderben csak a fragmens ívhosszára van szükségem, a minták helyét nem kell előre kiszámolnom. Ennek a módszernek az az előnye, hogy akármilyen közel kerül a kamera a görbéhez, a minták közötti távolság a képernyőn állandó marad, így a görbe nem tűnhet el két minta között. Hátránya viszont, hogy kis kameramozgásnál is drasztikusan elmozdulhatnak a minták (@screen_space_pattern). Ennek az az oka, hogy az ívhosszat a görbe elejétől mérem: ha a görbe eleje a vetítés után kicsit elmozdul vagy megnyúlik, akkor a mintázat a görbe teljes hosszán eltolódik, és ez az eltolódás a görbe vége felé halmozódik.

#figure(
  image("images/overlay_50.png",width:90%),
  caption: [Minimális kameramozgatással is drasztikusan változhat a minták helye.]
) <screen_space_pattern>

Emiatt egy másik megoldást valósítottam meg, amelyben a minták távolságát világtérben adom meg. Így ahelyett, hogy a kamera mozgásával egyre több vagy kevesebb minta lenne a görbén, a minták összenyomódnak vagy széthúzódnak. Ennek a módszernek az a hátránya, hogy nem alkalmas olyan esetekre, amikor a kamera nagyon közel kerül a görbéhez, és a nézet éppen két minta közé esik. Akkor sem ideális, ha nem szeretnénk minden görbéhez külön mintatávolságot megadni. Cserébe a mintázat mozgás közben stabil, a minták nem ugranak el drasztikusan.

A világtérbeli mintázatnál a minták középpontjait helyezem el világtérben: a $k$-adik középpont a görbe világtérbeli ívhossza mentén $k dot d$ távolságra van, ahol $d$ a mintatávolság. A mintát magát viszont képernyőtérben rajzolom ki. Minden középponthoz kiszámolom a képernyőtérbeli ívhosszát, a pixel shaderben pedig a fragmens képernyőtérbeli ívhosszát összevetem a két szomszédos középpontéval, és a közelebbi középpont köré egy pixelben megadott hosszúságú szakaszt rajzolok a görbe kupakjaival. Így a minták hossza és a vonal vastagsága a képernyőn állandó, csak a minták közötti távolság változik a kamera távolságával. Ha a kamera eltávolodik a görbétől, a középpontok annyira közel kerülhetnek egymáshoz, hogy a szomszédos minták összeérnének. Ilyenkor a mintát a kupakjaival együtt a két középpont távolságának 95%-ára nyomom össze, így a minták között mindig marad rés. A Dotted görbénél ugyanígy számolom a középpontokat, és mindegyikre egy pontot rajzolok.

A fejezet további részében először az ívhosszak, majd a középpontok kiszámítását mutatom be, végül azt, hogyan alakítom ki a görbe koordináta-rendszerét úgy, hogy a mintázat a szegmensek határán se törjön meg.

== Ívhosszak kiszámítása <arc_length>

Mivel a görbét mintavételezem és törtvonallal közelítem, elég minden mintavételi ponthoz kiszámolni az ívhosszat. A feladat triviális megoldása, hogy sorban végigmegyünk a szegmenseken, és összeadjuk a hosszukat. Mivel azonban a lehető legtöbb munkát a GPU-n szeretném elvégezni, és a görbék felbontása változó, más módszerre van szükség.

Két görbetípusnak van mintázata, a Dotted és a Patterned görbének. A Patterned görbénél egy minta hossza is megadható, amely képernyőtérben, pixelben értendő. Így a Dotted görbénél elég világtérben kiszámolni az ívhosszat, míg a Patterned görbénél világtérben és képernyőtérben is szükségem van rá.

Először minden szegmens hosszát kiszámolom. Világtérben ez a két szomszédos mintavételi pont távolsága:

$ l_i = |bold(P)_(i+1) - bold(P)_i|. $

Képernyőtérben ugyanezt a pixelbe vetített pontokkal számolom. A vetített hossz azonban nagyon elfajulhat: ha a szegmens egyik végpontja a közeli sík mögé kerül, a vetített hossza a végtelenhez tarthat (@long_screen_space_segment). Ezért ha a szegmens teljesen a közeli sík mögött van, akkor a képernyőtérbeli hosszát nullának veszem, ha pedig csak az egyik végpontja, akkor a szegmenst a közeli síkra vágom, és a vágott szegmens vetített hosszával számolok. Az oldalsíkokra szándékosan nem vágok: a képernyőn kívüli részek is beleszámítanak a képernyőtérbeli ívhosszba, így a mintázat nem ugrik el, amikor a görbe egy része kicsúszik a képből. Vágás után a képernyőtérbeli hosszat ugyanúgy kezelhetem, mint a világtérbelit.

#figure(
  image("images/length_towards_infinity.png",width:90%),
  caption: [Ha nem vágom el a szegmenst a közeli síknál, akkor a hossza a végtelenhez tarthat.]
) <long_screen_space_segment>

A hosszakon végzett prefix sum (prefixösszeg) művelet adja meg az egyes pontokhoz tartozó ívhosszat:

$ s_i = sum_(j < i) l_j. $

Az összeg exkluzív, vagyis a görbe első pontjában az ívhossz nulla. A számításhoz a párhuzamos prefix sum algoritmust használom, pontosabban annak szegmentált változatát (segmented parallel prefix sum). Mivel az összes görbe ívhosszát egy tömbben tárolom, a szegmentálás biztosítja, hogy két, nem összekapcsolt görbe ne legyen hatással egymás ívhosszaira: az összeg minden olyan görbe elején újraindul, amely nem kapcsolódik az előzőhöz, az összekapcsolt görbéken pedig folytatódik (@len_sum).

#figure(
  image("images/len_sum.png",width:90%),
  caption: [A görbe ívhosszának kiszámítása a mintavételi pontokban.]
) <len_sum>

== Mintázatok kiszámolása

// TODO miért kellet prefix sum atomic helyett

A minták középpontjai a világtérbeli ívhossz mentén egyenletesen helyezkednek el: a $k$-adik minta középpontja az $s = k dot d$ ívhossznál van, ahol $d$ a mintatávolság. Összekapcsolt görbéknél az ívhossz a görbék között folytatódik, ezért a mintázat is folytonos marad az illesztéseknél. Egy görbe azokat a középpontokat kapja meg, amelyek a görbe első és utolsó pontjának ívhossza közé esnek. Ha

$ N(s) = cases(floor(s \/ d) + 1 & "ha" s > 0, 0 & "különben,") $

akkor egy görbe mintáinak száma $N(s_"utolsó") - N(s_"első")$. Ezt minden görbére párhuzamosan kiszámolom, majd a darabszámokra egy exkluzív prefix sumot futtatok, így megkapom, hogy a görbe mintái hányadik helytől kezdődnek a közös mintatömbben, a tömb utolsó eleme pedig az összes minta száma (@pattern_count).

Az indexeket azért számolom prefix summal, és azért nem atomikus számlálóval foglalok helyet a mintáknak, mert így a minták sorrendje a tömbben determinisztikus, és megegyezik a görbék sorrendjével. A Patterned görbénél erre azért van szükségem, hogy egy görbe egymást követő mintái a tömbben is egymás után legyenek, így a pixel shader egy fragmenshez a szomszédos mintákat a szomszédos indexeken találja meg. A Dotted görbénél a minták sorrendje egyben a kirajzolás sorrendje is. Mivel az élsimítást alpha blendinggel oldom meg, és a keverés nem sorrendfüggetlen, ha a minták sorrendje képkockáról képkockára változna, az egymást fedő minták szélei vibrálnának.

#figure(
  image("images/pattern_count.png",width:90%),
  caption: [A görbénkénti mintaszámokon futtatott prefix sum adja meg a görbék első mintájának indexét és a minták teljes számát.]
) <pattern_count>

Ezután minden mintához megkeresem, melyik szegmensre esik. Mivel az $s_i$ ívhosszak egy görbén belül monoton nőnek, ezt bináris kereséssel teszem a görbe mintavételi pontjai között. A megtalált szegmensen belül a világtérbeli ívhossz alapján interpolálom a képernyőtérbeli ívhosszat, és ezt tárolom el a minta helyeként. Görbénként több szál dolgozik, mindegyik a görbe mintáinak egy részét számolja.

A mintatömb méretét viszont nem határozhatom meg a GPU-n, mert a GPU-n nem lehet memóriát foglalni: a buffert előre, a CPU-n kell lefoglalni. A pontos mintaszámot a GPU számolja ki, ennek visszaolvasása viszont várakoztatná a CPU-t a GPU-ra, amit el szeretnék kerülni. Ezért a CPU-n felülről becsülöm, hogy egy görbének legfeljebb hány mintája lehet. Mivel ezt minden alkalommal újra kell számolnom, amikor egy görbe alakja vagy mintatávolsága változik, a becslésnek gyorsnak kell lennie: nem értékelhetem ki a görbét, és nem számolhatok ívhosszat.

A felső becsléshez azt használom ki, hogy a Bézier-görbe $L$ ívhossza nem lehet nagyobb a kontrollpoligonja hosszánál @gravesen-arc-length (@upper_bound). Harmadfokú görbére, $bold(d)_i = bold(P)_(i+1) - bold(P)_i$ jelöléssel:

$ L <= |bold(d)_0| + |bold(d)_1| + |bold(d)_2|. $

Egy $L$ hosszú szakaszra legfeljebb $floor(L \/ d) + 1$ olyan pont eshet, amelynek ívhossza $d$ többszöröse, ezért egy görbe mintáinak száma legfeljebb

$ floor((|bold(d)_0| + |bold(d)_1| + |bold(d)_2|) / d) + 1. $

Ehhez görbénként csak három vektor hosszát kell kiszámolnom, amit a görbéken párhuzamosan végzek. A becslések összegét felfelé kerekítem a legközelebbi kettőhatványra, és ekkora mintatömböt foglalok. Csak akkor foglalom újra, ha a becslés már nem fér el benne, vagy a negyedére csökken, így a buffer mérete nem változik minden kis módosításnál.

#figure(
  image("images/upper_bound.png",width:90%),
  caption: [A Bézier görbe ívhosszára egy felső becslést adhatunk a kontrollpoligon hosszával.]
) <upper_bound>

== A görbe koordináta-rendszerének kialakítása <coordinate_system>

Ahhoz, hogy mintát tudjak végighúzni a görbén, egy koordináta-rendszert kell kialakítanom a görbe mentén.
Először a szegmensenkénti koordináta-rendszerekre van szükségem, hogy a görbe sarkait és végeit le tudjam kerekíteni. Ebben az $Y$ koordináta a görbe hossza mentén, az $X$ koordináta pedig a görbére merőlegesen, a görbe szélessége mentén változik.
Ettől a koordináta-rendszertől két dolgot várok el. Egyrészt legyen megkülönböztethető a szakasz eleje és vége, és lehessen eldönteni, hogy egy fragmens a szakaszon belül van-e, így a Solid görbe végeinél kiválasztható a megfelelő végkupak. Másrészt az $X$ koordinátából könnyen meghatározható legyen, hogy a fragmens milyen messze van a görbe középvonalától.

Az $bold(A)$ és $bold(B)$ pont közötti szegmens koordináta-rendszerében a szegmens pontjainak $Y$ koordinátája a $[ 0, |bold(B) - bold(A)| ]$ tartományba esik; az $bold(A)$ előtti pontoké negatív, a $bold(B)$ utániaké pedig $|bold(B) - bold(A)|$-nál nagyobb. A görbe széle mentén az $X$ a $[-h, +h]$ tartományban van, így $|X|$ megadja a görbe középvonalától való távolságot (@segment_coordinate).

#figure(
  image("images/segment_coordinate.png",width:90%),
  caption: [Az $bold(A)$ és $bold(B)$ közötti szegmens koordináta-rendszere.]
) <segment_coordinate>

=== A koordináták kiszámítása

A koordinátákat a vertex shaderben számolom, ugyanazokból a pixelbe vetített pontokból, amelyekből a háromszögelést is. Legyen $bold(A) = bold(P)_i$ és $bold(B) = bold(P)_(i+1)$ a szegmens vágott, pixelbe vetített kezdő- és végpontja, $l = |bold(B) - bold(A)|$ a szegmens képernyőtérbeli hossza, és

$ bold(t) = (bold(B) - bold(A)) / l, quad bold(n) = (-t_y, t_x) $

a szegmens iránya, illetve az óramutató járásával ellentétes irányba forgatott normálisa. A szegmens koordináta-rendszere az $bold(A)$ origójú, $(bold(n), bold(t))$ ortonormált bázisú derékszögű koordináta-rendszer, a képernyő egy $bold(x)$ pontjának koordinátái tehát

$ X(bold(x)) = (bold(x) - bold(A)) dot bold(n), quad Y(bold(x)) = (bold(x) - bold(A)) dot bold(t). $

Mindkét koordináta a képernyőpont affin függvénye. A raszterizáló a csúcsokban megadott értékeket a háromszögön belül lineárisan interpolálja, egy affin függvényt pedig a háromszög három csúcsában felvett értékeiből pontosan visszakap. Ha tehát minden csúcsnál a csúcs saját helyén kiértékelt $X$ és $Y$ értéket adom tovább, akkor a pixel shader minden fragmensnél a fragmens pontos koordinátáit kapja meg. Ez nemcsak a szegmens téglalapjában igaz, hanem a sarkon túl meghosszabbított részben és a csatlakozást kitöltő ékben is, ezért a pixel shadernek nem kell tudnia, melyik háromszögelési eset szerint készült a szegmens. Mivel a koordinátákat képernyőtérben számoltam, a képernyőtérben lineáris interpolációra van szükségem, ezért mindkettőt perspektív korrekció nélkül (`noperspective`) interpolálom.

A csúcsok helye az előző fejezet jelöléseivel $bold(C) + h bold(o)$, ahol $bold(C)$ a csúcs sarka. A kezdőpont csúcsainál (0, 1) $bold(C) = bold(A)$, és mivel ott a szegmenst visszafelé járom be, $bold(d)_"be" = -bold(t)$ és $bold(r)_"be" = bold(n)$. A végpont csúcsainál (2, 3, 4) $bold(C) = bold(B)$, $bold(d)_"be" = bold(t)$ és $bold(r)_"be" = -bold(n)$. A fenti képletbe behelyettesítve a hossz menti koordináta

$ Y = cases(-h (bold(o) dot bold(d)_"be") & "a kezdőpont csúcsainál,", l + h (bold(o) dot bold(d)_"be") & "a végpont csúcsainál.") $

Mindkét esetben $h (bold(o) dot bold(d)_"be")$ azt adja meg, hogy a csúcs mennyivel nyúlik túl a szegmens saját végén. Az overlap esetben és a görbe végén $bold(o) dot bold(d)_"be" = 1$, ezért ott $Y = -h$, illetve $Y = l + h$, a meghosszabbított részben tehát $Y < 0$, illetve $Y > l$.

Az oldalirányú koordináta ugyanígy $X = h (bold(o) dot bold(r)_"be")$ a kezdőpont és $X = -h (bold(o) dot bold(r)_"be")$ a végpont csúcsainál. A 0--3. csúcsnál azonban ezt nem kell kiszámolnom, mert a háromszögelés összes esetében $bold(o) dot bold(r)_"be" = s$, ahogy az alábbi esetek mutatják.
- Miter csatlakozásnál $bold(o) = s bold(m)$, és mivel $bold(r)_"be" dot bold(r)_"ki" = bold(d)_"be" dot bold(d)_"ki" = cos alpha$, ezért $bold(m) dot bold(r)_"be" = (1 + cos alpha) / (1 + cos alpha) = 1$. A miter csúcs tehát a két szegmens eltolt szélének metszéspontjaként mindkét szegmens szélére esik.
- Hegyesszögnél a belső csúcs ugyanez a miter csúcs, a külső csúcs eltolása $-sigma bold(r)_"be" + tan(alpha/4) bold(d)_"be"$, amelynek vetülete $-sigma$, vagyis a külső oldal előjele.
- Overlap esetben és a görbe végén $bold(o) = bold(d)_"be" + s bold(r)_"be"$, amelynek vetülete $s$.

Ezért a 0-s és 2-es csúcsnál $X = h$, az 1-es és 3-as csúcsnál $X = -h$, a vertex shader ezt a csúcs indexéből közvetlenül beállítja. Ez összhangban van azzal, hogy a 0-s és 2-es csúcs fizikailag a görbe ugyanazon oldalára kerül. Az egyetlen kivétel a hegyesszögű bevel 4-es csúcsa, amely nem a szegmens, hanem a kifutó szegmens szélén van, ezért ott a vetületet ki kell számolnom: $X_4 = -h (bold(o)_4 dot bold(r)_"be")$. Itt az előjelre is figyelnem kell. A pixel shader ugyan csak $|X|$-et használja, de az abszolút értéket az interpoláció után veszi, ezért ha a 4-es csúcs ellentétes előjelkonvenciót követne, a $(2, 3, 4)$ háromszögben hibás értékeket interpolálnék.

Az $X$ és $Y$ koordinátából már meghatározható a fragmens távolsága a szegmens középvonalától, azaz az $bold(A) bold(B)$ szakasztól. Ha

$ e = max(-Y, Y - l) $

a szegmens végein való túlnyúlás, akkor a távolság

$ delta = cases(|X| & "ha" e <= 0, sqrt(X^2 + e^2) & "különben.") $

A $delta - h$ előjeles távolság negatív a vonalon belül és pozitív azon kívül. Kerek csatlakozásnál ez a $bold(C)$ középpontú, $h$ sugarú félkört adja meg, és mivel a sarokban találkozó két szegmens ugyanabban a pontban, ugyanakkora sugárral kerekít, a csatlakozás folytonos. Az $e > 0$ tartományban az $Y$ előjele dönti el, hogy a fragmens a szegmens elején ($Y < 0$) vagy a végén ($Y > l$) nyúlik túl, vagyis melyik végkupakot kell alkalmaznom.

=== A pixel shadernek átadott értékek

A pixel shader a koordinátákon kívül néhány, a szegmensen belül állandó értéket is megkap (@segment_outputs). Az $X$, $Y$, $h$ és $l$ értéket egy `float4`-be csomagolva adom tovább. A $h$ és $l$ a szegmens minden csúcsában azonos, ezért az interpoláció nem változtat rajtuk, így nem kell külön interpolálatlan változót foglalnom nekik.

#figure(
  table(
    columns: 3,
    align: (left, left, left),
    [Érték], [Interpoláció], [Jelentés],
    [$X$], [`noperspective`], [oldalirányú koordináta, a sáv két szélén $plus.minus h$],
    [$Y$], [`noperspective`], [hossz menti koordináta, $bold(A)$-ban 0, $bold(B)$-ben $l$],
    [$h$], [állandó], [a vonal félvastagsága pixelben],
    [$l$], [állandó], [a vágott szegmens képernyőtérbeli hossza],
    [szín], [`noperspective`], [a végpontok színe között interpolálva],
    [kupak és csatlakozás], [`nointerpolation`], [elülső és hátsó kupak, csatlakozás típusa egy `uint`-be csomagolva],
    [szomszédok (Solid)], [`nointerpolation`], [van-e szomszédos szegmens a kezdő-, illetve a végpontnál],
    [ívhossz a görbe elején és végén (Patterned)], [`nointerpolation`], [$bold(A)$ képernyőtérbeli ívhossza és a görbe utolsó pontjának ívhossza],
  ),
  caption: [A vertex shader által a pixel shadernek átadott, a szegmens koordináta-rendszeréhez tartozó értékek.]
) <segment_outputs>

Az $Y < 0$ és az $Y > l$ tartomány nem mindig a görbe vége, lehet egy csatlakozás túlnyúló része is. A Solid görbénél ezt a két szomszédjelző dönti el: ha $Y < 0$ és a kezdőpontnál nincs szomszédos szegmens, akkor a fragmensre az elülső kupak, ha $Y > l$ és a végpontnál nincs szomszéd, akkor a hátsó kupak vonatkozik, minden más esetben a csatlakozás. A Patterned görbénél a szegmens koordinátáját a görbe ívhosszává alakítom: $s = s_bold(A) + Y$, ahol $s_bold(A)$ a kezdőpont képernyőtérbeli ívhossza a prefix sum eredményéből. A fragmens a görbe elé esik, ha $s < 0$, és mögé, ha $s$ nagyobb a görbe utolsó pontjának ívhosszánál. Mivel a vágásnál az ívhosszakat is $t_0$ és $t_1$ paraméterrel interpolálom, $s_bold(A)$ a vágott kezdőpont ívhossza, így a vágott szegmensnél is helyes értéket kapok. Ugyanezt az $s$ értéket használom a mintázat kiszámításához is, ezért a mintázat a szegmensek határán folytonos a görbe középvonala mentén.

=== A mintázat a szegmensek határán

A kiszámított koordináta-rendszereknek van egy problémája: ha két egymást követő szegmens közös pontjában megnézzük a kapott ívhosszakat, azt látjuk, hogy a csatlakozás csúcsaiban nem egyeznek meg (@not_matching_local). Emiatt a minta láthatóan megtörik, nem csupán eltorzul (@pattern_break).

#figure(
  image("images/not_matching_local.png", width: 90%),
  caption: [Ha minden szegmens a saját hossz menti koordinátáját kapja, akkor az illesztési élen az értékek nem egyeznek: a külső csúcsban 11 és 9, a belsőben 9 és 11, csak a középvonalon egyeznek meg (10).]
) <not_matching_local>

#figure(
  image("images/patternbreak.png", width: 90%),
  caption: [A görbe mintázata megtörik két szegmens határánál.]
) <pattern_break>

Az ívhosszat ezért úgy kell módosítanom, hogy a csatlakozásnál a két szegmens ugyanazt az értéket adja. Az eltérés a középvonaltól mért távolsággal arányos. A középvonalon a két szegmens értéke megegyezik, a szél felé egyre nagyobb a különbség, a két oldalon ellentétes előjellel. Legyen $alpha$ a csatlakozás fordulási szöge, amely pozitív, ha a görbe a $bold(n)$ normális oldalára fordul, és legyen $s_bold(B)$ az ívhossz a csatlakozás középpontjában. A csatlakozás élén az $X$ oldalirányú koordinátájú pontban a befutó és a kifutó szegmens ívhossza

$ s_"be" = s_bold(B) - X tan(alpha / 2), quad s_"ki" = s_bold(B) + X tan(alpha / 2), $

a különbségük tehát $2 X tan(alpha/2)$. Az ábrán (@not_matching_local) a külső csúcsban 11 és 9, a belsőben 9 és 11 szerepel.

*Nyírás.* A hossz menti koordinátát az oldalirányú koordinátával arányosan módosítom:

$ s' = s_bold(A) + Y + X sigma, quad sigma = (bold(n) dot bold(t)') / (1 + bold(t) dot bold(t)') = tan(alpha / 2). $

A $bold(t)'$ a szomszédos szegmens iránya: a végpontnál a következő szegmensé, a kezdőpontnál az előzőé. Így a végpontnál $sigma_1 = tan(alpha_1/2)$, a kezdőpontnál $sigma_0 = -tan(alpha_0/2)$. A csatlakozás élén így mindkét szegmens a középvonal $s_bold(B)$ értékét kapja, vagyis a két érték megegyezik. Az $s'$ izovonalai a szegmensre merőleges egyenesek helyett a szögfelezővel párhuzamosak, mert a nyírással $alpha / 2$ szöggel elforgatom őket. Az $s'$ az $X$ és $Y$ affin függvénye, és a gradiense, $sigma bold(n) + bold(t)$, mindkét szegmensnél ugyanaz: iránya a szögfelezőre merőleges, hossza $sqrt(1 + sigma^2)$. Ha két affin függvény gradiense megegyezik, és egy egyenes mentén azonos értéket vesznek fel, akkor mindenhol azonosak, ezért a nyírt ívhossz a csatlakozás körül mindenhol ugyanaz, ahol a két csík átfedi egymást. Egyenes haladásnál $sigma = 0$, így a nyírás nem változtat a mintázaton.

*A nyírás kiterjedése.* A $sigma_0$ és a $sigma_1$ általában nem egyezik meg, ezért a nyírást nem alkalmazhatom végig a szegmensen: a kezdőponthoz a $sigma_0$, a végponthoz a $sigma_1$ tartozik. A nyírással a csík szélén $h |sigma_k|$ értékkel módosítom az ívhosszat, ezért a csatlakozásoknál ekkora, $b_k = h |sigma_k|$ szélességű sávban a teljes nyírást használom, a két sáv között pedig lineárisan váltok át az egyikről a másikra:

$ w = "sat"((Y - b_0) / (l - b_0 - b_1)), quad s' = s_bold(A) + Y + X ((1 - w) sigma_0 + w sigma_1), $

ahol $"sat"$ a $[0, 1]$ tartományra vágja az értéket. Ha $b_0 + b_1$ nagyobb a szegmens hosszának $0.8$-szeresénél, akkor a két sávot arányosan lecsökkentem, hogy az átmenetre legalább a szegmens ötöde jusson. Egy folytonosan egy irányba forduló görbén a két csatlakozás ugyanarra az oldalra fordul, ezért a definíció miatt $sigma_0$ és $sigma_1$ előjele ellentétes, és a szegmens közepén a nyírás körülbelül eltűnik. Azt, hogy a szegmens mely részén melyik nyírást használom, a következő ábra mutatja (@compensate_affected_area).

#figure(
  image("images/compensate_affected_area.png", width: 90%),
  caption: [A szegmens koordináta-rendszere és a nyírás hatása. A zöld háromszög a kezdőpontnál, a lila háromszög a végpontnál használt teljes nyírás ($sigma_0$, illetve $sigma_1$) területe, a sárga rész a kettő közötti lineáris átmenet. A vastag vonal a szegmens középvonala, ahol a nyírás nem változtat az ívhosszon.]
) <compensate_affected_area>

*Vertex shader.* A $sigma_0$ és a $sigma_1$ értéket a vertex shaderben a szegmens saját, vágott, pixelbe vetített pontjaiból számolom, nem a csúcsonkénti sarok alapján, ezért mind az öt csúcs ugyanazt kapja, és `nointerpolation` módon adom tovább. Ehhez a Patterned görbénél mindkét szomszédos pontra szükségem van, a szegmens előttire és utánira is, a Solid görbénél viszont csak a csúcs saját oldalán lévőre. Ha nincs szomszéd, vagy a vágás levágta a szegmens adott végét, a szomszéd helyére a szegmens másik végpontját teszem. Ilyenkor $bold(t)' = -bold(t)$, a nevező nulla, és $sigma = 0$. Ugyanígy nullának veszem a nyírást, ha a görbe majdnem visszafordul ($1 + cos alpha <= 10^(-3)$), és $|sigma|$-t 8-ra korlátozom (ez $alpha approx 165.7 degree$ fordulási szögnek felel meg).

*Pixel shader.* A pixel shaderben a nyírt $s'$ értéket számolom ki a csúcsokból kapott $X$ és $Y$ koordinátából, valamint az $s_bold(A)$, $sigma_0$ és $sigma_1$ állandókból. A csatlakozásoknál a szegmens négyszöge túlnyúlik a sarkon ($Y < 0$ és $Y > l$), ahol a szegmens olyan ívhosszat számolna, amelyet a görbe ott nem fed le. Ezért ha a kezdőpontnál van szomszéd, az $s'$ értéket alulról $s_bold(A)$-ra, ha a végpontnál van szomszéd, felülről $s_bold(A) + l$-re korlátozom, vagyis a szegmens saját ívhossztartományára. A vágással levágott véget is szomszédosnak veszem. A görbe végén nem korlátozom az értéket, mert ott a végkupak az ívhosszon túl is rajzolhat mintázatot.

A nyírás után a két szegmens ívhossza a csatlakozásnál megegyezik, ezért a mintázat nem törik meg (@pattern_break_compensate).

#figure(
  image("images/pattern_break_compensate.png", width: 80%),
  caption: [A mintázat a nyírás után folytonos két szegmens határán.]
) <pattern_break_compensate>

= Összekapcsolt görbék

Szeretném, hogy a módszer spline-okkal is működjön. Egy Catmull-Rom- vagy Hermite-spline több harmadfokú Bézier-görbéből áll, ezeknek viszont egyetlen folytonos vonalként kell megjelenniük: közös vastagsággal, kupakokkal csak a spline két végén, és olyan mintázattal, amely az illesztéseken megszakítás nélkül halad át. Ezért a görbe megadásakor azt is jelezhetem, hogy a görbe az előzőleg hozzáadott görbe folytatása. Az így összekapcsolt görbék láncot alkotnak: a lánc görbéi egymás után helyezkednek el a bufferekben, az egész lánc görbetípusát pedig a lánc első görbéje határozza meg. Felteszem, hogy a csatlakozó görbék osztoznak a csatlakozási ponton, azaz az előző görbe $bold(P)_3$ kontrollpontja megegyezik a következő görbe $bold(P)_0$ kontrollpontjával. Az összekapcsolást két helyen kell külön kezelnem: a geometria előállításánál és a mintázat kiszámításánál.

== Folytonos geometria

Minden görbéhez a felbontásának megfelelő számú mintavételi pont tartozik, akkor is, ha összekapcsolt. A csatlakozási pontot ezért mindkét görbe mintavételezi, az előző görbe a $t = 1$, a következő a $t = 0$ paraméternél, és a két másolat ugyanott van a térben. A kettő közötti nulla hosszúságú szegmenst nem rajzolom ki: azt a szegmenst, amely egy görbe utolsó mintavételi pontján indulna, eldobom, így a lánc szegmensei pontosan úgy követik egymást, mint egy görbén belül.

A háromszögeléshez a sarkon túli szomszédos pontra is szükségem van. A lánc belsejében lévő csatlakozásnál ez a pont már a szomszédos görbén van, és mivel a csatlakozás kétszer szerepel, nem az $i-1$, illetve $i+2$, hanem az $i-2$, illetve $i+3$ indexű mintát veszem, és a szomszédos görbe saját paraméterezésével értékelem ki. Így a szomszéd pontosan az a mintavételi pont, amelyet a szomszédos szegmens a saját sarkaként használ: a csatlakozás két oldala ugyanazokból a vetített pontokból számolja a háromszögelést, ezért a sarok ugyanúgy illeszkedik, mint egy görbén belüli sarok.

Minden mintavételi ponthoz a görbe indexe mellett két jelzőbitet is tárolok: folytatódik-e a vonal a szegmens kezdete előtt, illetve a vége után. A lánc belső csatlakozásainál a vonal folytatódik, ezért a pixel shader oda csatlakozást rajzol, kupakot pedig csak a lánc két végére. A csatlakozásnál érintőfolytonosságot nem követelek meg: a lánc belső csatlakozása ugyanolyan sarok, mint a görbén belüliek, és a háromszögelés minden esete ott is ugyanúgy működik.

== Folytonos mintázat

A mintázathoz az ívhossznak a teljes láncon kell végigfutnia. A szegmentált prefix sum újraindítását jelző bitet ezért csak a láncok első görbéjének első pontjára teszem, az összekapcsolt görbék első pontjára nem, így a világ- és a képernyőtérbeli ívhossz a lánc elejétől mérve, a csatlakozásokon át folytonosan nő. A csatlakozási pont két másolata közötti szegmens hossza nulla, az összegen tehát nem változtat.

A minták középpontjai így a lánc közös rácsára kerülnek: a $k$-adik középpont a lánc elejétől mért $k dot d$ ívhossznál van, a $d$ mintatávolságot pedig a láncon belül egységesnek veszem. Minden görbe a saját ívhossztartományába eső középpontokat számolja ki, ahogyan a Mintázatok kiszámolása szakaszban leírtam, és a görbénkénti $N(s_"utolsó") - N(s_"első")$ darabszámok a láncon összegezve éppen a lánc teljes mintaszámát adják: minden középpont pontosan egy görbéhez kerül. Mivel a lánc görbéi a mintatömbben is egymás után következnek, a lánc középpontjai egyetlen folytonos, ívhossz szerint rendezett tartományt alkotnak, és a pixel shader a görbehatáron átnyúló szomszédos középpontot is a szomszédos indexen találja meg. A lánc utolsó középpontját külön megjelölöm, így a lánc végén álló görbe nem olvas át a következő lánc középpontjaira.

A csatlakozásoknál a mintázat folytonosságát ugyanaz a nyírás biztosítja, mint a görbén belüli sarkoknál: a $sigma$ értékét a szomszédos görbe mintavételi pontjából számolom, ezért a minta a lánc belső csatlakozásain sem törik meg. Mivel a belső csatlakozás mindkét oldalán van szomszédos szegmens, az ívhosszat ott a szegmens saját tartományára korlátozom, a görbevég esete pedig csak a lánc két végén fordulhat elő.

= Eredmények

A teljesítményt három esetben mértem: 50~000 görbét 16 mintavételi ponttal, 25~000 görbét 32 mintavételi ponttal, valamint ugyanezt a 25~000 görbét nulla vonalvastagsággal, amely a pixel shader terhelését a lehető legkisebbre csökkenti. Az első két esetben a mintavételi pontok száma azonos (800~000), így azt is látni, hogyan hat a futásidőre a görbék számának és a görbénkénti felbontásnak az aránya. A vonalvastagság 20 pixel, a szaggatás hossza 80 pixel, a szaggatások közötti távolság 0,35 egység volt, és minden görbe teljes egészében a képernyőn volt (@measurement_example).

#figure(
  image("images/measurement_example.png", width: 80%),
  caption: [50~000 mintázott görbe, ahol minden görbe teljes egészében látható.]
) <measurement_example>

A Patterned és a Solid görbéket négy, a Dotted görbéket két változatban mértem, mert a Dotted görbe vertex shadere nem a mintavételi pontokat olvassa. Az alapváltozatban a görbék felbontása tetszőleges, ezért a shaderek egy táblázatból keresik ki, melyik görbéhez tartozik egy mintavételi pont. A rögzített felbontású változatban minden görbe 32 pontból áll, így a görbe sorszáma és a paraméter közvetlenül a pont indexéből adódik. Az újrahasznált pozíciós változatban a vertex shader nem értékeli ki újra a görbét, hanem az első lépésben kiszámolt pozíciókat olvassa ki. A negyedik változat a kettő kombinációja.

A mért lépések a következők. A szegmenshossz lépés kiértékeli a görbét a mintavételi pontokban, és kiszámolja a szomszédos pontok közötti szegmensek hosszát. A segmented scan ezekből görbénként összegzi az ívhosszat (@arc_length). A mintázat lépés meghatározza a mintázatelemek, illetve a pontok helyét a görbén, a rajzolás pedig a geometria előállítását és a raszterizálást jelenti. A Solid görbéknél nincs ívhossz és mintázat, ott az újrahasznált pozíciós változatokban az első lépés csak a mintavételi pontok pozícióit számolja ki (@meres_patterned, @meres_dotted, @meres_solid).

#figure(
  table(
    columns: 5,
    align: (left + horizon,) + (right + horizon,) * 4,
    table.header(
      [*Lépés*], [*Alap*], [*Rögzített* \ *felbontás*], [*Újrahasznált* \ *pozíciók*], [*Mindkettő*],
    ),
    table.cell(colspan: 5, align: left)[_50~000 görbe, 16 mintavételi pont_],
    [Szegmenshossz], [0,487], [—], [0,488], [—],
    [Segmented scan], [0,161], [—], [0,161], [—],
    [Mintázat], [0,167], [—], [0,163], [—],
    [Rajzolás], [5,275], [—], [5,084], [—],
    [*Összesen*], [*6,090*], [—], [*5,896*], [—],
    table.cell(colspan: 5, align: left)[_25~000 görbe, 32 mintavételi pont_],
    [Szegmenshossz], [0,381], [0,125], [0,380], [0,178],
    [Segmented scan], [0,160], [0,152], [0,158], [0,152],
    [Mintázat], [0,108], [0,081], [0,108], [0,081],
    [Rajzolás], [4,215], [4,160], [4,036], [3,947],
    [*Összesen*], [*4,864*], [*4,518*], [*4,682*], [*4,358*],
    table.cell(colspan: 5, align: left)[_25~000 görbe, 32 mintavételi pont, 0 pixel vastagság_],
    [Szegmenshossz], [0,381], [0,125], [0,380], [0,178],
    [Segmented scan], [0,160], [0,152], [0,158], [0,152],
    [Mintázat], [0,108], [0,081], [0,108], [0,081],
    [Rajzolás], [2,640], [2,154], [2,546], [1,899],
    [*Összesen*], [*3,289*], [*2,512*], [*3,192*], [*2,310*],
  ),
  caption: [A Patterned görbék lépéseinek GPU-ideje ms-ban.]
) <meres_patterned>

#figure(
  table(
    columns: 3,
    align: (left + horizon,) + (right + horizon,) * 2,
    table.header(
      [*Lépés*], [*Alap*], [*Rögzített* \ *felbontás*],
    ),
    table.cell(colspan: 3, align: left)[_50~000 görbe, 16 mintavételi pont_],
    [Szegmenshossz], [0,486], [—],
    [Segmented scan], [0,113], [—],
    [Mintázat], [0,119], [—],
    [Rajzolás], [1,574], [—],
    [*Összesen*], [*2,292*], [—],
    table.cell(colspan: 3, align: left)[_25~000 görbe, 32 mintavételi pont_],
    [Szegmenshossz], [0,377], [0,108],
    [Segmented scan], [0,113], [0,106],
    [Mintázat], [0,068], [0,070],
    [Rajzolás], [0,908], [0,906],
    [*Összesen*], [*1,466*], [*1,190*],
    table.cell(colspan: 3, align: left)[_25~000 görbe, 32 mintavételi pont, 0 pixel vastagság_],
    [Szegmenshossz], [0,377], [0,108],
    [Segmented scan], [0,113], [0,106],
    [Mintázat], [0,068], [0,070],
    [Rajzolás], [0,278], [0,264],
    [*Összesen*], [*0,836*], [*0,548*],
  ),
  caption: [A Dotted görbék lépéseinek GPU-ideje ms-ban.]
) <meres_dotted>

#figure(
  table(
    columns: 5,
    align: (left + horizon,) + (right + horizon,) * 4,
    table.header(
      [*Lépés*], [*Alap*], [*Rögzített* \ *felbontás*], [*Újrahasznált* \ *pozíciók*], [*Mindkettő*],
    ),
    table.cell(colspan: 5, align: left)[_50~000 görbe, 16 mintavételi pont_],
    [Pozíciók], [—], [—], [0,485], [—],
    [Rajzolás], [2,308], [—], [2,265], [—],
    [*Összesen*], [*2,308*], [—], [*2,750*], [—],
    table.cell(colspan: 5, align: left)[_25~000 görbe, 32 mintavételi pont_],
    [Pozíciók], [—], [—], [0,380], [0,153],
    [Rajzolás], [2,130], [2,120], [2,116], [2,293],
    [*Összesen*], [*2,130*], [*2,120*], [*2,496*], [*2,446*],
    table.cell(colspan: 5, align: left)[_25~000 görbe, 32 mintavételi pont, 0 pixel vastagság_],
    [Pozíciók], [—], [—], [0,380], [0,153],
    [Rajzolás], [1,755], [0,998], [1,438], [1,345],
    [*Összesen*], [*1,755*], [*0,998*], [*1,818*], [*1,498*],
  ),
  caption: [A Solid görbék lépéseinek GPU-ideje ms-ban. Az alap és a rögzített felbontású változatban nincs pozíciószámító lépés, ott a vertex shader értékeli ki a görbét.]
) <meres_solid>

A mérések alapján a módszer hatékonyabb, ha ugyanannyi mintavételi pont kevesebb, de nagyobb felbontású görbén oszlik el: 25~000 görbe 32 ponttal mindhárom görbetípusnál gyorsabban jelenik meg, mint 50~000 görbe 16 ponttal. A pozíciók előre kiszámítása csak akkor éri meg, ha azokat az ívhosszakhoz amúgy is ki kell számolni, ahogy a Patterned görbéknél. A Solid görbéknél a külön lépés lassabb, mint ha a vertex shader újra kiértékelné a görbét, pedig így ugyanazt a pontot többször is kiszámolja.

== Szélső esetek

A görbék a legtöbb esetben helyesen jelennek meg, néhány szélső esetben azonban hibák is előfordulnak. Ha a görbe közel párhuzamos a kamera nézési irányával, a nem szimmetrikus mintázat kifordulhat (@assym). Ennek az az oka, hogy a mintázat iránya attól függ, merre halad a görbe a képernyőn (@assym2).

#figure(
  image("images/assym.png", width: 55%),
  caption: [Ha a mintázat a piros és a zöld oldal által meghatározott iránytól függ, a kamerával közel párhuzamos görbénél kifordulhat.]
) <assym>

#figure(
  image("images/swap_combined.png", width: 55%),
  caption: [Ugyanaz a görbe két szögből nézve. A kamera mindkét esetben a lekerekített véghez van közelebb, de a bal oldali képen jobbrább, a jobb oldalin balrább áll.]
) <assym2>

Átlátszó görbéknél egy másik hiba is megjelenhet. Az overlap eset háromszögelése nem teljesen átfedésmentes, ezért egyes pixelekre kétszer kerül rá a görbe színe (@alphaProb). Ez főleg a vastag, sok helyen kiértékelt görbéknél látszik.

#figure(
  image("images/alpha_problem.png", width: 50%),
  caption: [A görbe nagyjából párhuzamos a kamerával, ezért több mintavételi pontja közel egybeesik a képernyőn, és megjelennek az overlap esetek.]
) <alphaProb>

A megengedőbb overlap-feltételnek ára is van. Mivel a küszöböt $h$-val megnöveltem (@why_need_relaxed_overlap), olyan sarkoknál is bevel csatlakozást használok, ahol a belső miter csúcs a rövid szegmens másik végén már túlnyúlik. Ilyenkor a háromszögek egymásra fordulnak, és a geometria részben fedi önmagát (@relaxed_overlap_issue), ami átlátszó görbéknél az overlap esethez hasonlóan kétszeres színkeverést okoz.

#figure(
  image("images/relaxed_overlap_issue.png", width: 60%),
  caption: [A belső miter csúcs a rövid szegmens másik végén legfeljebb $h$-val nyúlik túl, ezért a bevel csatlakozást használom, ami itt már átfedést okoz.]
) <relaxed_overlap_issue>

Mivel a sarkoknál a mintázatot nyírással torzítom, kevés mintavételi pontnál és hegyes szögeknél a mintázat erősen eltorzulhat (@low_res_pattern). Ezen javítani lehet, ha egy megadott szögnél élesebb sarkoknál a mintázatot újrakezdjük, ahogy Rougier is teszi @rougier-polylines.

#figure(
  image("images/pattern_combined.png", width: 50%),
  caption: [Ugyanaz a szaggatott görbe 64, 8 és 4 mintavételi ponttal kiértékelve.]
) <low_res_pattern>

= Összefoglalás

Dolgozatomban egy módszert mutattam be másod- és harmadfokú, térbeli Bézier-görbék valós idejű megjelenítésére. A görbék vastagsága pixelben adható meg, a kamera távolságától függetlenül, és a görbéken folytonos, szaggatott vagy pontozott mintázat is megjeleníthető. A módszer csak olyan eszközöket használ, amelyek minden modern grafikus kártyán elérhetők, és a számítások nagy részét a GPU végzi, így a kamera és a görbék is szabadon változhatnak képkockáról képkockára.

A görbéket rögzített számú mintavételi pontban értékelem ki, ezért minden pont és minden szegmens a többitől függetlenül dolgozható fel. A geometriát a vertex shader állítja elő a szegmensek négy szomszédos pontjából, a vetítés előtt levágott, képernyőtérbe vetített pontokkal. A háromszögelés a csatlakozások szögétől függően miter, bevel vagy overlap esetet választ, és úgy számolja ki a csúcsokat, hogy a szomszédos szegmensek sarkai kerekítési hiba nélkül illeszkedjenek. A vonal végeit, a csatlakozásokat és a mintázatot a pixel shader a szegmens saját koordináta-rendszerében, előjeles távolságfüggvénnyel alakítja ki. A mintázathoz szükséges világ- és képernyőtérbeli ívhosszat szegmentált prefix sum számolja ki, a minták középpontjait pedig szintén a GPU helyezi el. A sarkoknál a mintázatot nyírással igazítom egymáshoz, így az nem törik meg a szegmensek határán. A görbék láncba is kapcsolhatók, így spline-ok is egyetlen folytonos vonalként jeleníthetők meg, közös mintázattal és kupakokkal csak a lánc két végén.

A mérések alapján a módszer nagy számú görbe megjelenítésére is alkalmas: 50~000 mozgó, mintázott görbe megjelenítése a GPU-n néhány milliszekundum alatt történik meg. A futásidő elsősorban a mintavételi pontok számától és a lefedett pixelektől függ, és ugyanannyi mintavételi pont mellett a kevesebb, de nagyobb felbontású görbe gyorsabb. A módszernek vannak korlátai is: a kamerával közel párhuzamos görbéknél a nem szimmetrikus mintázat kifordulhat, átlátszó görbéknél az overlap esetben egyes pixelekre kétszer kerül szín, kevés mintavételi pontnál pedig a sarkoknál a mintázat eltorzulhat. A módszer további fejlesztési lehetőségeit a következő fejezetben mutatom be.

= Fejlesztési lehetőségek

// TOOD szétszórni többi fejezetbe

A módszert több irányba is tovább lehetne fejleszteni. Ezeket nem valósítottam meg, mert olyan eszközt igényelnek, amely nem mindenhol elérhető, vagy további feltételezéseket kívánnak a használt görbékről.

== Mesh shaderek

A mesh shader a vertex, a tesszellációs és a geometria shader szakaszt helyettesítő programozható szakasz. A compute shaderhez hasonlóan szálcsoportokban fut, és egy szálcsoport közösen állít elő egy kisebb csúcs- és háromszögcsoportot, egy meshletet, amelyet közvetlenül a raszterizálónak ad át. A mesh shader előtt opcionálisan futhat egy amplification shader (Vulkanban task shader), amely eldönti, hogy hány mesh shader szálcsoport induljon el.

A mostani vertex shaderekben ugyanazokat az értékeket többször is kiszámolom: a görbe kiértékelt pontjait, a vektorokat és a szögeket, és két egymást követő szegmensnek két csúcsa is megegyezik. Ha a görbék felbontását is rögzítem, akkor olyan feladatot kapok, amelyre a mesh shaderek jól illeszkednek: egy szálcsoport például egy görbét dolgoz fel, minden pontot egyszer értékel ki, és az eredményt megosztott memórián keresztül adja tovább a csúcsoknak.

A mesh shaderekkel más optimalizációkat is el tudnék végezni. Mielőtt kirajzolok egy görbét, a kontrollpontok és a konvex burok tulajdonság alapján eldönthetem, hogy a görbe látható-e, és ha nem, az egészet eldobhatom. Ki tudnám számolni a görbének azt a részét is, amely teljes egészében a kamera látógúláján belül van, így a fix számú kiértékelési pont mind a látható részre esne, és egy meshlethez tartozó összes csúcsot egyszerre tudnám kiszámolni.

A módszer nagy hátránya, hogy nem minden videokártya és grafikus API támogatja. A DX11 például egyáltalán nem támogatja a mesh shadereket.

== Racionális Bézier-görbék

A racionális Bézier-görbe minden $bold(P)_i$ kontrollponthoz egy $w_i > 0$ súlyt is rendel:

$ bold(B)(t) = (sum_(i=0)^n b_(i,n)(t) w_i bold(P)_i) / (sum_(i=0)^n b_(i,n)(t) w_i). $

Ha minden súly egy, akkor a nevező is egy, és a közönséges Bézier-görbét kapom vissza. A görbét úgy is kiszámolhatom, hogy a kontrollpontokat homogén koordinátákban, $(w_i bold(P)_i, w_i)$ alakban adom meg, ezekből közönséges Bézier-görbét számolok, majd a kapott pont első koordinátáit elosztom az utolsóval, a $w$ koordinátával. Az eredmény éppen a fenti képlet @canton-rational-complex.

A perspektív vetítés ugyanígy működik. A kontrollpontok vágási koordinátái $(x_i, y_i, z_i, w_i)$ alakúak: ezekből közönséges Bézier-görbét számolok, majd a kapott ponton elvégzem a perspektív osztást. A vetített görbe ezért racionális Bézier-görbe, amelynek kontrollpontjai a vetített $(x_i \/ w_i, y_i \/ w_i)$ pontok, súlyai pedig a $w_i$ értékek @canton-rational-complex. Ez csak akkor igaz, ha a kontrollpontok a kamera előtt vannak, vagyis $w_i > 0$. A vetített kontrollpontok tehát a vetített görbének is kontrollpontjai, ezért a vertex shaderben elég két dimenzióban számolnom, a súlyokkal együtt.

Ennek a legnagyobb előnye, hogy olyan $t$ értékeknél értékelhetem ki a görbét, amelyeknél a vetített szegmensek közel egyenlő hosszúak. Közönséges Bézier-görbénél a $t$ szerint egyenletes kiértékelés után a vetített pontok nem feltétlenül vannak egyenlő távolságra egymástól, például ha a görbe a kamera felé halad: a világtérben jól megválasztott pontok a vetítés után már nem lesznek jók. Ezenkívül másodfokú racionális Bézier-görbékkel kúpszeleteket is le tudok írni, például köríveket, ellipsziseket és hiperbolákat, amelyeket a közönséges Bézier-görbe csak közelíteni tud.

Ezt azért vetettem el, mert elsősorban másod- és harmadfokú görbék megjelenítésével foglalkoztam, a racionális Bézier-görbék pedig extra számítást igényelnek. A jobb paraméterválasztáshoz, vagyis a $t$ értékek kiszámolásához ráadásul vagy külön shaderben kell előre kiszámolnom az értékeket, vagy mesh shadereket kell használnom, hogy a számítás ne ismétlődjön minden csúcsnál.


// END



// További részletek a @intro -ben és a @telepítés -ben.

// #lorem(30)

// == Telepítés <telepítés>

// #lorem(10)

// Rendszerkövetelmények:
// - Számítógép
//   - Processzor
// - Billentyűzet

// Lépések:
// + Bekapcs
// + Kikapcs

// == Felhasználói felület

// #lorem(30)

// #figure(
//   image("images/elte_cimer_szines.png",width:30%),
//   caption: [elte címer]
// ) <cimer>

// #lorem(30)

// Lásd @cimer.

// #lorem(500)

// = Fejlesztői dokumentáció: Elméleti háttér

// Képletek $a/b+sqrt(5)$
// $
// sum_nabla^pi (1/(1/alpha(x)+k) + 1)
// $

// Idézés: "asd"


// = Fejlesztői dokumentáció: Algoritmusok

// Használj tetszőleges typst package-et algoritmusokhoz, ami tetszik.


// = Fejlesztői dokumentáció: Implementáció

// #figure(
// ```cpp
// for(int i = 0; i < sqrt(n); i++)
// {
//   std::cout << i << std::endl;
// }
// ```,
// caption: [Forráskód]
// )

// #lorem(40)

// = Tesztelés

// = Összefoglalás

// Források: @harry és @electronic.

// == Továbbfejlesztési lehetőségek

// Van néhány @wwdc-network és @plaque.

#bibliography("bib.yaml")

//==================================
#set heading(numbering: none)

= Köszönetnyilvánítás

Köszönettel tartozom témavezetőmnek, Bálint Csabának a konzultációkért és a szakmai támogatásért.

A projekt a CAE Hungary Kft. és a Pázmány-Eötvös Természettudományi Információs Alapítvány támogatásával valósult meg.

= Appendix

== Mesterséges intelligencia felhasználása

#lorem(40)

== Saját hozzájárulás

#lorem(40)

== Rezümé

A számítógépes grafika számos területén, például tervezőprogramokban, adatvizualizáció során és játékokban, gyakran kell két- és háromdimenziós görbéket megjelenítenünk. Valós idejű alkalmazásokban a görbék paraméterei és a kamera helyzete folyamatosan változhat, a görbéktől pedig sokszor nemcsak egyszínű megjelenést, hanem szaggatott vagy pontozott mintázatot is elvárunk. A grafikus API-k által nyújtott vonalprimitívek erre nem adnak megfelelő eszközt, mert a viselkedésük API-nként és driverenként is eltérhet. A meglévő platformfüggetlen algoritmusok pedig vagy csak bizonyos görbéket támogatnak, vagy nem elég gyorsak.

Dolgozatomban egy általános célú módszert mutatok be térbeli Bézier-görbék valós idejű megjelenítésére. A görbéken mintázat is megjeleníthető, a vonalvastagság változtatható, és a kamerától függetlenül, képernyőtérben adható meg. A bemutatott módszer csak olyan eszközökre épül, amelyek minden modern grafikus kártyán elérhetők. A számítások nagy részét, például az ívhossz kiszámítását és a geometria előállítását, a GPU végzi, mivel feltételezem, hogy a kamera és a görbék képkockáról képkockára változnak. A CPU feladata mindössze a GPU-memória lefoglalása, az adatok feltöltése és a shaderek meghívása, így a megjelenítés hatékony: 50 000 mozgó, mintázott, 7 pixel vastag görbe megjelenítése 0,26 ms CPU- és 4,7 ms GPU-időt igényel. A CPU-idő a GPU-ra történő feltöltés idejével arányos. A méréseket NVIDIA GeForce GTX 1060 videokártyán és AMD Ryzen 5 5500 processzoron végeztem.