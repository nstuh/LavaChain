import QtQuick
import org.kde.plasma.private.mpris as Mpris

// Apart bestand: als deze Plasma-module ooit verandert, valt alleen de muziekcirkel weg.
Item {
    id: m
    property var nu: null
    readonly property var p: model.currentPlayer
    readonly property bool speelt: !!p && p.playbackStatus === Mpris.PlaybackStatus.Playing && !!p.track
    readonly property string sleutel: speelt ? p.track + "|" + p.artist + "|" + p.artUrl + "|" + p.length : ""
    Mpris.Mpris2Model { id: model }
    function zet() {
        nu = speelt ? { titel: p.track, artiest: p.artist || p.identity || "", hoes: String(p.artUrl || ""), duur: (p.length || 0) / 1e6,
                        positie: (p.position || 0) / 1e6, op: Date.now() / 1000 } : null
    }
    onSleutelChanged: Qt.callLater(zet)
    Connections { target: m.p; ignoreUnknownSignals: true; function onPositionChanged() { if (m.speelt) m.zet() } }
    Component.onCompleted: zet()
}
