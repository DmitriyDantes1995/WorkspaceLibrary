import QtQuick
import common_qml 1.0
import "../../Controls/simple/Buttons/UniversalLampButton" as Buttons

BaseSceneComponent {
    id: root

    my_type: "Visual"
    my_subtype: "StaticLampButtonFace"
    previewSource: Qt.resolvedUrl("../../Controls/simple/Buttons/UniversalLampButton/state_0.svg")
    implicitWidth: face.implicitWidth
    implicitHeight: face.implicitHeight
    preserveAspectRatio: true

    property alias labelTop: face.labelTop
    property alias labelTopTranslations: face.labelTopTranslations
    property alias labelTopFontSize: face.labelTopFontSize
    property alias labelTopOffsetX: face.labelTopOffsetX
    property alias labelTopOffsetY: face.labelTopOffsetY
    property alias markingRotation: face.markingRotation
    // The local simulation can drive the indicator on decorative button faces.
    property alias lamp: face.lamp

    customProperties: ({
        labelTop: root.labelTop,
        labelTopTranslations: root.labelTopTranslations,
        labelTopFontSize: root.labelTopFontSize,
        labelTopOffsetX: root.labelTopOffsetX,
        labelTopOffsetY: root.labelTopOffsetY,
        markingRotation: root.markingRotation,
        lamp: root.lamp
    })

    propertySchema: ({
        labelTop: face.propertySchema.labelTop,
        labelTopTranslations: face.propertySchema.labelTopTranslations,
        labelTopFontSize: face.propertySchema.labelTopFontSize,
        labelTopOffsetX: face.propertySchema.labelTopOffsetX,
        labelTopOffsetY: face.propertySchema.labelTopOffsetY,
        markingRotation: face.propertySchema.markingRotation,
        lamp: face.propertySchema.lamp
    })

    Buttons.UniversalLampButton {
        id: face
        objectName: "staticButtonArtwork"
        anchors.fill: parent
        enabled: false
    }
}
