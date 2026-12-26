import QtQuick

// Ronde meter: vaste kern (boog + tekst) met daaromheen losse, bewegende onderdelen.
Item {
    id: w
    property real cx; property real cy
    property real straal: 100
    property string shader: "meter"
    property real zicht: 1; property real uit: 0; property real keer: 0; property real kern_: 1; property real vaag: 0.45
    property color kleur; property color accent; property color tekst: "#fff4e0"
    property string titel; property string groot; property string eenheid; property string sub; property string sub2
    property real letter: straal * 0.36
    property real a1: 0; property real a2: -1; property real fase: 0; property real zaad: 0
    property matrix4x4 kern
    property bool klok: false               // de klok tekent zijn eigen kern
    // Het ontwerp: elk nummer geeft een andere combinatie van ringen. Bij een nieuw nummer vervagen de oude onderdelen eerst.
    property int gedaante: 0; property int beeld: 0; property int wijze: 0; property real zwaai: 0; property real wis: 1
    Component.onCompleted: beeld = gedaante
    onGedaanteChanged: ombouw.restart()
    SequentialAnimation {
        id: ombouw
        NumberAnimation { target: w; property: "wis"; to: 0; duration: 550; easing.type: Easing.InOutQuad }
        ScriptAction { script: w.beeld = w.gedaante }
        NumberAnimation { target: w; property: "wis"; to: 1; duration: 900; easing.type: Easing.InOutQuad }
    }
    function lot(n, van) { const x = Math.sin((beeld + 1) * 12.9898 + n * 78.233) * 43758.5453; return Math.floor((x - Math.floor(x)) * van) }
    readonly property int rand_: [0, 0, 0, 5, 9][lot(1, 5)]
    readonly property int buiten_: [1, 1, 6, 10][lot(2, 4)]
    readonly property int binnen_: [2, 2, 7, 8, 5, 9][lot(3, 6)]
    readonly property int spaak_: [3, 3, 11, 0][lot(4, 4)]
    readonly property int extra_: [1, 10, 6, 1, 0][lot(5, 5)]

    // slotbeweging: draai een stap, schiet iets door, val stil
    function klik(f, per, stap) {
        const u = f / per, g = Math.floor(u), x = Math.min(1, (u - g) * 1.9)
        return ((g + 1 - Math.exp(-5.5 * x) * Math.cos(7.5 * x)) * stap) % 360
    }
    readonly property real f: visible ? fase + zaad * 1.31 : 0      // onzichtbaar = niet elk beeld doorrekenen
    readonly property real r3: (f * 0.9) % (2 * Math.PI)
    readonly property real d1: klik(f, 3.4, 40) + (f * 2) % 360
    readonly property real d2: -(f * 11) % 360
    readonly property real d3: klik(f + 1.6, 4.3, -60)
    x: cx; y: cy; width: 0; height: 0

    ShaderEffect {
        visible: !w.klok
        readonly property real maat: w.straal / 0.40
        width: maat; height: maat; x: -maat / 2; y: -maat / 2; opacity: w.kern_
        property real zicht: w.zicht
        property color kleur: w.kleur; property color accent: w.accent
        property real a1: w.a1; property real a2: w.a2
        property real r1: w.f * 0.07 % (2 * Math.PI)
        property matrix4x4 kern: w.kern
        fragmentShader: Qt.resolvedUrl("../shaders/" + w.shader + ".qsb")
    }
    component D: Deel { zaad: w.zaad + 1 + w.beeld % 97; wijze: w.wijze; wis: w.wis; uit: w.uit; keer: w.keer; kleur: w.kleur; r3: vast ? 0 : w.r3; vaag: w.vaag }
    D { nr: 0; soort: w.rand_; straal: w.straal * (1); dik: Math.max(1.8, w.straal * 0.016); aantal: soort === 9 ? 3 + w.lot(7, 2) : 3 + w.lot(7, 4); hoek: w.d1 + w.zwaai; visible: !w.klok && w.shader !== "kernen" }
    D { nr: 1; soort: w.buiten_; straal: w.straal * (w.klok ? 0.955 : 1.075); dik: 1.1; aantal: soort === 6 ? 2 + w.lot(8, 3) : soort === 1 ? 2 + w.lot(8, 4) : 3 + w.lot(8, 4); hoek: w.d2 - w.zwaai }
    D { nr: 2; soort: w.binnen_; straal: w.straal * (w.klok ? 0.88 : soort === 7 ? 0.82 : 0.745); dik: 1.5; aantal: soort === 8 ? 6 + w.lot(9, 3) : 4 + w.lot(9, soort === 2 ? 5 : 3); hoek: w.d3 + w.zwaai }
    D { nr: 3; soort: w.spaak_ || 3; straal: w.straal; dik: soort === 11 ? 1.4 : 2.2; aantal: soort === 11 ? 2 + w.lot(10, 3) : 1 + w.lot(10, 3); hoek: -w.d1 * 0.5 + w.d2 + w.zwaai * 0.5; visible: w.spaak_ > 0 }
    D { nr: 4; soort: w.extra_ || 1; straal: w.straal * (w.klok ? 1.225 : 1.15); dik: 0.8; aantal: 2 + w.lot(11, 3); hoek: -w.d2 * 0.7 - w.zwaai; visible: w.extra_ > 0 && w.straal > 150 }

    // donker vlakje achter de tekst, zodat er nooit een lijn doorheen loopt
    Rectangle {
        visible: !w.klok
        anchors.centerIn: kolom; width: w.straal * 1.12; height: w.straal * 0.94; radius: height / 2
        color: "#060a12"; opacity: 0.78 * kolom.opacity
    }
    Column {
        id: kolom
        visible: !w.klok
        anchors.centerIn: parent
        opacity: Math.max(0, Math.min(1, w.zicht * 2 - 1)) * w.kern_
        spacing: 1
        Tekst { text: w.titel; font.pixelSize: Math.max(11, w.straal * 0.10); font.letterSpacing: 2.2; font.weight: Font.Medium; color: w.accent }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            Tekst { id: g; anchors.horizontalCenter: undefined; text: w.groot; color: w.tekst; font.pixelSize: w.letter; font.weight: Font.Light }
            Tekst { anchors.horizontalCenter: undefined; anchors.baseline: g.baseline; text: w.eenheid; color: w.tekst; font.pixelSize: w.letter * 0.42; opacity: 0.75; leftPadding: 3 }
        }
        Tekst { visible: text !== ""; text: w.sub; color: w.tekst; font.pixelSize: Math.max(11, w.straal * 0.10); opacity: 0.9 }
        Tekst { visible: text !== ""; text: w.sub2; color: w.tekst; font.pixelSize: Math.max(11, w.straal * 0.10); opacity: 0.7 }
    }
}
