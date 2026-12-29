import QtQuick

// Zwervende cirkel met eigen inhoud (weer, bezigheid, muziek).
Item {
    Connections { target: s; function onTChanged() { const q = s.toon[wie]; if (q) { x = q.x; y = q.y } } }
    id: b
    property var s; property int wie
    property real basis: 150; property real zaad: 1; property real fase: 0; property real a1: 0; property real a2: -1
    property color kleur: s.wit; property color accent: s.cyaan
    default property alias inhoud: kol.data
    readonly property var p: (void s.t, s.toon[wie])
    readonly property real er: s.er[wie]
    x: p.x; y: p.y; scale: p.r / basis; width: 0; height: 0; visible: er > 0.01
    Wijzer {
        cx: 0; cy: 0; straal: b.basis; zaad: b.zaad; fase: b.fase; a1: b.a1; a2: b.a2; kleur: b.kleur; accent: b.accent
        uit: b.s.uitVan(b.wie, 0.3 + b.wie * 0.3); keer: b.s.evWie === b.wie ? b.s.evKeer : 0
        gedaante: b.s.gedaantes[b.wie]; wijze: b.s.wijzen[b.wie]; zwaai: b.s.zwaaiVan(b.wie)
        zicht: b.s.zichtNa(0.8 + b.wie * 0.3); kern_: b.er; vaag: b.er < 1 ? 1 : 0.45
    }
    Column { id: kol; anchors.centerIn: parent; width: b.basis * 1.12; spacing: 1; opacity: b.er * b.s.zichtNa(1.6 + b.wie * 0.3) }
}
