import QtQuick

// Eén los onderdeel (ring, woord, spaak of maan). 'uit' 0 = op zijn plek, 1 = weggevlogen.
ShaderEffect {
    id: e
    property real soort; property real straal; property real dik: 2; property real zaad: 1; property real aantal: 5
    property real hoek: 0; property real r3: 0; property real uit: 0; property real nr: 0; property real keer: 0
    property int wijze: 0                  // hoe hij wegvliegt: 0 los, 1 wervel, 2 uitdijen, 3 krimpen, 4 kantelen, 5 op een rij
    property real wis: 1
    property real zicht: 1; property color kleur; property color accent: kleur
    property real vaag: 0.45               // hoeveel er van de helderheid afgaat als hij weg is
    function h(n) { const x = Math.sin(n * 127.1) * 43758.5453; return x - Math.floor(x) }
    readonly property real basis: zaad * 3.3 + nr * 1.7 + keer * 0.77
    readonly property real richting: h(basis) * 2 * Math.PI
    readonly property real ver: 240 + 520 * h(basis + 5)
    // onderdelen vertrekken en landen na elkaar, met een klein tikje doorschieten bij het landen
    readonly property real u: Math.max(0, Math.min(1, uit * 1.45 - nr * 0.11))
    readonly property real weg: u * u * (3 - 2 * u) - 0.035 * Math.sin(Math.PI * Math.min(1, u * 5)) * (u < 0.2 ? 1 : 0)
    readonly property real maat: 2 * (straal * 1.22 + 16)
    width: maat; height: maat
    readonly property real pad: wijze === 1 ? richting + 4.2 * weg : richting
    readonly property real afstand: wijze === 0 ? ver : wijze === 1 ? ver * 0.8 : wijze === 4 ? 60 : 0
    x: -maat / 2 + (wijze === 5 ? (nr - 2) * straal * 0.95 : Math.cos(pad) * afstand) * weg
    y: -maat / 2 + Math.sin(pad) * afstand * weg * 0.75
    transform: Rotation {
        origin.x: e.maat / 2; origin.y: e.maat / 2; axis { x: Math.cos(e.richting); y: Math.sin(e.richting); z: 0 }
        angle: e.wijze === 4 ? 180 * e.weg : 0
    }
    rotation: hoek + weg * (wijze === 5 ? 90 : wijze === 4 ? 0 : wijze === 3 ? 360 : 200) * (nr % 2 ? 1 : -1)
    scale: Math.max(0.02, 1 + weg * (wijze === 2 ? 0.35 + 0.22 * nr : wijze === 3 ? -0.8 + 0.06 * nr : wijze === 5 ? -0.55 : 0.35 * (h(basis + 9) - 0.35)))
    opacity: wis * (1 - Math.max(vaag, wijze === 2 ? 0.75 : 0) * weg)
    // segmentringen en spaken veranderen niet van vorm: een keer tekenen, daarna alleen het plaatje draaien
    readonly property bool vast: soort === 1 || soort === 3 || soort > 4
    layer.enabled: vast; layer.smooth: true; layer.mipmap: false
    layer.textureSize: { const m = Math.ceil(maat * Math.max(1, Math.min(1.6, 205 / straal))); return Qt.size(m, m) }
    fragmentShader: Qt.resolvedUrl("../shaders/deel.qsb")
}
