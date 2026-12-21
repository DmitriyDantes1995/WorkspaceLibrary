pragma ComponentBehavior: Bound
import QtQuick 2.15
import common_qml 1.0
import "../Su27Selector/Handles.js" as SelectorHandles
import "../Su27Selector/_parts"

RotaryAnalog {
    id: root
    my_type: "Su27AnalogKnob"
    my_subtype: "Su27AnalogKnob"
    previewSource: "preview.svg"
    componentPath: "elements/Controls/Su27/Su27AnalogKnob/Su27AnalogKnob.qml"
    implicitWidth: 148
    implicitHeight: 148
    property string profile: "volume"
    property string handleStyle: "auto"
    readonly property var catalogVariantProperties: ["profile"]
    readonly property string catalogSection: profileData?.scaleMarks === false ? "bare" : "scaled"
    readonly property var pressureLabels: [{ ru: "МИН", en: "MIN" }, "", "", "", "", { ru: "МАКС", en: "MAX" }]
    readonly property var profiles: ({
        temperature: { minimum: 15, maximum: 25, labels: ["15", "17", "19", "21", "23", "25"], handle: "arrow" },
        volume: { minimum: 0, maximum: 65535,
            labels: [{ ru: "МЕНЬШЕ", en: "LESS" }, "", "", "", "", { ru: "БОЛЬШЕ", en: "MORE" }], handle: "fluted" },
        sduKsh: { minimum: 0, maximum: 65535, labels: ["0.5", "1", "1.5", "2", "2.5", "3"], handle: "fluted" },
        lighting: { minimum: 0, maximum: 65535, labels: ["", "", "", "", "", ""], handle: "arrow", taperedScale: true },
        pressure: { minimum: 0, maximum: 65535, labels: pressureLabels, handle: "fluted" },
        pressureSetting: { minimum: 5255, maximum: 8062, labels: pressureLabels, handle: "fluted" },
        magneticDeclination: { minimum: 0, maximum: 3600, labels: ["0", "60", "120", "180", "240", "300", "360"], handle: "fluted" },
        sduCheck: { minimum: -60, maximum: 60, minimumAngle: -60, maximumAngle: 60,
            labels: ["13", "15", "17", "30", "50"], angles: [-110, -80, -50, 50, 80], handle: "arrow" },
        calibrationScrew: { minimum: 0, maximum: 360, minimumAngle: 0, maximumAngle: 360,
            labels: [], scaleMarks: false, handle: "screw" }
    })
    readonly property var profileData: profiles[profile]
    minimumValue: profileData ? profileData.minimum : 0
    value: minimumValue
    maximumValue: profileData ? profileData.maximum : 1
    minimumAngle: startAngleFor(profileData)
    maximumAngle: endAngleFor(profileData)
    wheelStep: (maximumValue - minimumValue) / 100
    enabled: profileData !== undefined
    customProperties: (handleStyle !== "auto"
                       ? { profile: profile, value: value, handleStyle: handleStyle }
                       : { profile: profile, value: value })
    propertySchema: ({
        profile: { displayName: "Profile", type: "enum", bindable: false,
            previewComponent: knobPreview,
            values: Object.keys(profiles).map(function(name) { return { label: name, value: name } }) },
        handleStyle: { hidden: true, bindable: false },
        value: { displayName: "Value", type: "number", bindable: true, access: "readWrite", min: minimumValue, max: maximumValue, step: wheelStep }
    })
    function synchronizePropertyMap() {
        // Range normalization can run before this derived map is initialized.
        if (!customProperties) return
        if (customProperties.profile !== profile || customProperties.value !== value
                || customProperties.handleStyle !== (handleStyle !== "auto" ? handleStyle : undefined)) {
            customProperties.profile = profile
            customProperties.value = value
            if (handleStyle !== "auto")
                customProperties.handleStyle = handleStyle
            else
                delete customProperties.handleStyle
            customPropertiesChanged()
        }
    }
    onProfileChanged: synchronizePropertyMap()
    onHandleStyleChanged: synchronizePropertyMap()

    function startAngleFor(definition) {
        return definition && definition.minimumAngle !== undefined ? definition.minimumAngle : -135
    }

    function endAngleFor(definition) {
        return definition && definition.maximumAngle !== undefined ? definition.maximumAngle : 135
    }

    KnobFace {
        anchors.fill: parent
        definition: root.profileData
        handleStyle: root.handleStyle
        visualAngle: root.visualAngle
    }

    Component {
        id: knobPreview
        KnobFace {
            property string previewValue: "volume"
            definition: root.profiles[previewValue]
            visualAngle: startAngle
        }
    }

    component KnobFace: RotaryFace {
        id: face
        property var definition: null
        property string handleStyle: "auto"
        property real visualAngle: 0
        readonly property real startAngle: root.startAngleFor(definition)
        readonly property real endAngle: root.endAngleFor(definition)

        labels: definition ? definition.labels : []
        angles: {
            if (!definition) return []
            if (definition.angles) return definition.angles
            var result = []
            for (var i = 0; i < labels.length; ++i)
                result.push(startAngle + i * (endAngle - startAngle) / Math.max(1, labels.length - 1))
            return result
        }
        scaleMarks: !definition || definition.scaleMarks !== false
        taperedScale: !!definition && definition.taperedScale === true

        Loader {
            id: grip
            objectName: "analogKnobGrip"
            anchors.centerIn: parent
            readonly property bool guidance: face.handleStyle === "guidance"
            width: Math.min(face.width, face.height) * (guidance ? 0.9 : 1)
            height: width
            rotation: face.visualAngle
            sourceComponent: guidance ? guidanceHandle : originalHandle

            Component {
                id: guidanceHandle
                AdaptiveSvgImage {
                    source: Qt.resolvedUrl("../Su27Selector/" + SelectorHandles.entries.guidance.source)
                    fillMode: Image.PreserveAspectFit
                }
            }

            Component {
                id: originalHandle
                RotaryHandle { handle: face.definition?.handle || "arrow" }
            }
        }
    }
}
