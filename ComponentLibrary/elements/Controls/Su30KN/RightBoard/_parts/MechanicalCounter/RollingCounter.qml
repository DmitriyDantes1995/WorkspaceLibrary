import QtQuick 2.15
import common_qml 1.0

BaseSceneComponent {
    id: root

    required property int operatingMinimum
    required property int maximumValue
    required property url artworkDirectory
    required property var fixedDigits
    required property var wheelWindow
    required property var wheelStrip
    required property var wheelTravel
    required property var testArea
    property rect counterArea: Qt.rect(0, 0, 1, 1)
    property Component counterArtwork: null

    property bool runtimeMode: false
    property real value: 0
    readonly property int displayValue: value === -1 ? 0
                                        : Math.max(operatingMinimum, Math.min(maximumValue, Math.floor(value)))
    readonly property real rollingDigit: (displayValue % 100) / 10
    preserveAspectRatio: true
    previewSource: "preview.svg"
    customProperties: ({ value: value })
    propertySchema: counterPropertySchema
    readonly property var counterPropertySchema: ({ value: {
        displayName: "Value", type: "number", bindable: true,
        access: "readWrite", min: -1, max: maximumValue, step: 1
    } })

    onValueChanged: {
        if (customProperties.value !== value) {
            customProperties.value = value
            customPropertiesChanged()
        }
    }

    Item {
        id: counterFace
        x: root.counterArea.x * root.width
        y: root.counterArea.y * root.height
        width: root.counterArea.width * root.width
        height: root.counterArea.height * root.height
    }

    AdaptiveSvgImage {
        parent: counterFace
        z: 0
        anchors.fill: parent
        visible: root.counterArtwork === null
        source: root.counterArtwork === null ? root.artworkDirectory + "back.svg" : ""
    }

    Repeater {
        parent: counterFace
        model: root.counterArtwork === null ? root.fixedDigits : []
        delegate: AdaptiveSvgImage {
            required property int index
            required property var modelData

            z: 1
            x: modelData[0] * counterFace.width
            y: modelData[1] * counterFace.height
            width: modelData[2] * counterFace.width
            height: modelData[3] * counterFace.height
            readonly property int digit: Math.floor(root.displayValue / (index === 0 ? 1000 : 100)) % 10
            source: Qt.resolvedUrl("digit_" + digit + ".svg")
        }
    }

    Item {
        parent: counterFace
        z: 2
        visible: root.counterArtwork === null
        x: root.wheelWindow[0] * counterFace.width
        y: root.wheelWindow[1] * counterFace.height
        width: root.wheelWindow[2] * counterFace.width
        height: root.wheelWindow[3] * counterFace.height
        clip: true

        AdaptiveSvgImage {
            objectName: "rollingStrip"
            x: (root.wheelStrip[0] - root.wheelWindow[0] + root.wheelTravel[0] * root.rollingDigit) * counterFace.width
            y: (root.wheelStrip[1] - root.wheelWindow[1] + root.wheelTravel[1] * root.rollingDigit) * counterFace.height
            width: root.wheelStrip[2] * counterFace.width
            height: root.wheelStrip[3] * counterFace.height
            source: root.counterArtwork === null ? root.artworkDirectory + "strip.svg" : ""
        }
    }

    AdaptiveSvgImage {
        parent: counterFace
        z: 3
        anchors.fill: parent
        visible: root.counterArtwork === null
        source: root.counterArtwork === null ? root.artworkDirectory + "front.svg" : ""
    }

    Loader {
        parent: counterFace
        z: 3
        anchors.fill: parent
        sourceComponent: root.counterArtwork
    }

    MouseArea {
        parent: counterFace
        z: 4
        x: root.testArea[0] * counterFace.width
        y: root.testArea[1] * counterFace.height
        width: root.testArea[2] * counterFace.width
        height: root.testArea[3] * counterFace.height
        enabled: root.runtimeMode
        cursorShape: Qt.PointingHandCursor
        onPressed: {
            const next = Math.min(root.maximumValue,
                                  Math.max(root.operatingMinimum, Math.floor(root.value) + 1))
            if (next === root.value)
                return
            root.value = next
            root.userPropertyChanged("value", next)
        }
    }
}
