import QtQuick

Text {
    anchors.horizontalCenter: parent ? parent.horizontalCenter : undefined
    horizontalAlignment: Text.AlignHCenter
    color: "#eaf8ff"
    font.family: "Inter Display"
    font.features: { "tnum": 1 }
    textFormat: Text.PlainText
    renderType: Text.QtRendering          // anders springen letters per hele pixel tijdens het bewegen
}
