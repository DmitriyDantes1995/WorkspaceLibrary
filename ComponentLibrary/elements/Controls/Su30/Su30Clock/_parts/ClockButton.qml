import QtQuick 2.15
import common_qml 1.0

MomentaryButton {
    id: root
    property string label: ""
    implicitWidth: 34
    implicitHeight: 34
    Rectangle {
        id: bezel
        anchors.fill: parent
        radius: width / 2
        gradient: Gradient {
            GradientStop { position: 0; color: "#596167" }
            GradientStop { position: 0.48; color: "#31363b" }
            GradientStop { position: 1; color: "#111315" }
        }
        border.color: "#101214"
        border.width: 1
        Repeater {
            model: 32
            Rectangle {
                required property int index
                x: bezel.width / 2 - 0.5
                y: 1
                width: 1; height: 4
                color: index < 8 || index > 24 ? "#798085" : "#121518"
                radius: 0.5
                transform: Rotation { origin.x: 0.5; origin.y: 16; angle: index * 360 / 32 }
            }
        }
        Rectangle {
            anchors.centerIn: parent
            width: parent.width - (root.currentState ? 8 : 6)
            height: width
            radius: width / 2
            gradient: Gradient {
                GradientStop { position: 0; color: root.currentState ? "#272c30" : "#454b50" }
                GradientStop { position: 1; color: root.currentState ? "#181b1e" : "#272b2e" }
            }
            border.color: root.currentState ? "#4c5358" : "#70787d"
            Text {
                anchors.centerIn: parent
                text: root.label
                font.family: "Arial"
                font.pixelSize: 6
                color: "#eee7d2"
            }
        }
    }
}
