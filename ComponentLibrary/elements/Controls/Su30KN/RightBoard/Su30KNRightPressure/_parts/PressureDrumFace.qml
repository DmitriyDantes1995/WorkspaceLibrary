import QtQuick
import common_qml 1.0

Item {
    required property int wholeDrums
    required property real rollingDrum

    Item {
        id: face
        anchors.centerIn: parent
        width: parent.height
        height: parent.width
        rotation: -90

        readonly property real fraction: rollingDrum - Math.floor(rollingDrum)
        readonly property int digitSize: Math.max(1, Math.round(height * 0.26))

        AdaptiveSvgImage {
            anchors.fill: parent
            source: Qt.resolvedUrl("../housed-back.svg")
        }

        Text {
            objectName: "pressureFixedDigits"
            x: face.width * 0.222
            y: face.height * 0.38
            width: face.width * 0.264
            height: face.height * 0.24
            text: String(wholeDrums).padStart(2, "0")
            font.family: "Arial"
            font.pixelSize: face.digitSize
            font.features: ({ "tnum": 1 })
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            color: "#f6f5e9"
        }

        Item {
            id: drumWindow
            x: face.width * 0.491
            y: face.height * 0.38
            width: face.width * 0.124
            height: face.height * 0.24
            clip: true

            Repeater {
                model: 2
                Text {
                    required property int index
                    objectName: "pressureRollingDigit_" + index
                    y: (index - face.fraction) * drumWindow.height
                    width: drumWindow.width
                    height: drumWindow.height
                    text: String((Math.floor(rollingDrum) + index) % 10)
                    font.family: "Arial"
                    font.pixelSize: face.digitSize
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    color: "#f6f5e9"
                }
            }
        }

        Item {
            id: graduation
            x: face.width * 0.622
            y: face.height * 0.307
            width: face.width * 0.055
            height: face.height * 0.385
            clip: true

            Repeater {
                model: 9
                Rectangle {
                    required property int index
                    readonly property bool major: (Math.floor(rollingDrum) + index) % 4 === 3
                    width: graduation.width * (major ? 1 : 0.72)
                    height: graduation.height * (major ? 0.084 : 0.05)
                    y: (index - face.fraction) * graduation.height / 7
                    radius: height * 0.4
                    color: "#f2f2e7"
                }
            }
        }
    }
}
