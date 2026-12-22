import QtQuick
import common_qml 1.0
import "../../Controls/Su27/Su27Annunciator" as Displays

BaseSceneComponent {
    id: root

    my_type: "Visual"
    my_subtype: "StaticPanelDetail"
    previewSource: artworkUrl
    implicitWidth: 42
    implicitHeight: 42

    property string appearance: "lever"
    property string labelText: ""
    property var labelTranslations: ({})
    property real fontSize: 10
    readonly property bool hasLabel: appearance === "annunciator"
    readonly property var artworks: ({
        lever: {
            label: qsTr("Metal lever"),
            file: "simple/Tumblers/2Position/UniversalToggleSwitch/_art/silverHorizontal/state_0_clean.svg"
        },
        lightHandle: {
            label: qsTr("Light selector handle"),
            file: "Su27/Su27Selector/_parts/_art/sau-sdu-handle.svg",
            extent: 2.75
        },
        darkHandle: {
            label: qsTr("Dark selector handle"),
            file: "Su27/Su27Selector/_parts/_art/spoSource/handle.svg",
            extent: 2.63
        },
        taperedHandle: {
            label: qsTr("Tapered selector handle"),
            file: "Su27/Su27Selector/_parts/_art/tksRangeOriginal/handle.svg",
            extent: 2
        },
        roundButton: {
            label: qsTr("Round button face"),
            file: "Su27/Su27UBRightButtonSpoReceiveTest/state_0.svg"
        },
        ribbedKnob: {
            label: qsTr("Ribbed knob"),
            file: "simple/Rotaries/KnurledKnob/_art/radialRibs/body.png"
        },
        annunciator: {
            label: qsTr("Annunciator face"),
            file: "Su27/Su27Annunciator/preview.svg"
        }
    })
    readonly property var artwork: artworks[appearance] || artworks.lever
    readonly property url artworkUrl: Qt.resolvedUrl("../../Controls/" + artwork.file)

    customProperties: root.hasLabel ? ({
        appearance: root.appearance,
        labelText: root.labelText,
        labelTranslations: root.labelTranslations,
        fontSize: root.fontSize
    }) : ({ appearance: root.appearance })

    propertySchema: ({
        appearance: { displayName: qsTr("Appearance"), type: "enum", bindable: false, order: -1,
            values: Object.keys(root.artworks).map(function(key) {
                const entry = root.artworks[key]
                return { label: entry.label, value: key,
                         previewSource: Qt.resolvedUrl("../../Controls/" + entry.file) }
            }) },
        labelText: { displayName: qsTr("Text"), type: "string", multiline: true, bindable: false,
                     hidden: !root.hasLabel },
        labelTranslations: { hidden: true, bindable: false },
        fontSize: { displayName: qsTr("Font size"), type: "number", min: 1, max: 72, step: 1,
                    bindable: false, hidden: !root.hasLabel }
    })

    AdaptiveSvgImage {
        anchors.centerIn: parent
        visible: !root.hasLabel
        source: visible ? root.artworkUrl : ""
        readonly property real squareSize: Math.max(root.width, root.height) * (root.artwork.extent || 1)
        width: root.artwork.extent ? squareSize : root.width
        height: root.artwork.extent ? squareSize : root.height
        fillMode: Image.PreserveAspectFit
    }

    Loader {
        anchors.fill: parent
        active: root.hasLabel
        enabled: false
        sourceComponent: Displays.Su27Annunciator {
            labelText: root.labelText
            labelTranslations: root.labelTranslations
            fontSize: root.fontSize
        }
    }
}
