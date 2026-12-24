pragma ComponentBehavior: Bound
import QtQuick 2.15
import common_qml 1.0
import "../../Buttons/RoundButton" as Buttons
import "../../../../../common_qml/CockpitTranslations.js" as Translations
import "Looks.js" as Looks

ControlState {
    id: root
    my_type: "GuardedControl"
    my_subtype: my_type
    property alias oN: root.value
    preserveAspectRatio: !stretchArtwork && !!look.stretch
    property string appearance: "horizontal"
    property bool mirrorHorizontally: false
    property bool mirrorVertically: false
    property bool stretchArtwork: false
    readonly property var catalogVariantProperties: ["appearance"]
    // Old scenes may still refer to artwork with baked-in markings.
    property string marking: "standard"
    property string coverLegendKey: look.legendKey || ""
    property var coverText: null
    property var coverTranslations: ({})
    property int coverTextRotation: look.legend?.rotation || 0
    property real coverTextFontSize: 0
    property real coverTextOffsetX: 0
    property real coverTextOffsetY: 0
    property int cover: 0
    property string coverPropertyName: "cover"
    property bool guardOpen: false
    readonly property bool usesGuardOpen: coverPropertyName === "guardOpen"
    readonly property bool isCoverOpen: usesGuardOpen ? guardOpen : cover === 1
    // Optional hardware codes in the same order as the artwork frames.
    property var positionValues: []
    property int fire: 0
    readonly property var look: Looks.resolve(appearance, marking)
    readonly property bool hasPresetLegend: (look.legend?.keys?.length || 0) > 0
    readonly property bool supportsCoverText: marking === "standard" && look.legend?.editable === true
    readonly property bool supportsCoverTextLayout: supportsCoverText || hasPresetLegend
    readonly property string legacyCoverText: coverTranslations.ru || coverTranslations.en || ""
    readonly property string presetCoverText: look.legend?.keys?.includes(coverLegendKey)
        ? Translations.legend(coverLegendKey, Qt.uiLanguage) : ""
    readonly property string coverLegendText: supportsCoverText
        ? (coverText ?? Translations.forLanguage(coverTranslations, Qt.uiLanguage,
                                                 legacyCoverText || presetCoverText))
        : presetCoverText
    readonly property bool hasFireButton: !!look.fire
    readonly property string catalogSection: look.button ? "coveredButtons" : "covered"
    readonly property int catalogPositions: stateCount
    readonly property int frameIndex: positionValues.length ? positionValues.indexOf(currentState) : currentState
    readonly property var coverValue: usesGuardOpen ? guardOpen : cover
    implicitWidth: look.width
    implicitHeight: look.height
    maximumValue: look.maximum
    previewSource: look.closed[0]

    customProperties: {
        const values = { appearance: root.appearance, [root.valuePropertyName]: root.value,
                         [root.coverPropertyName]: root.coverValue }
        if (root.valuePropertyName !== "value")
            values.valuePropertyName = root.valuePropertyName
        if (root.mirrorHorizontally)
            values.mirrorHorizontally = true
        if (root.mirrorVertically)
            values.mirrorVertically = true
        if (root.stretchArtwork)
            values.stretchArtwork = true
        if (root.coverPropertyName !== "cover")
            values.coverPropertyName = root.coverPropertyName
        if (root.positionValues.length)
            values.positionValues = root.positionValues
        if (root.marking !== "standard")
            values.marking = root.marking
        if (root.hasPresetLegend || root.coverLegendKey)
            values.coverLegendKey = root.coverLegendKey
        if (root.supportsCoverText || root.coverText != null)
            values.coverText = root.coverText ?? undefined
        if (root.coverText == null && Object.keys(root.coverTranslations).length)
            values.coverTranslations = root.coverTranslations
        if (root.supportsCoverTextLayout) {
            values.coverTextRotation = root.coverTextRotation
            values.coverTextFontSize = root.coverTextFontSize
            values.coverTextOffsetX = root.coverTextOffsetX
            values.coverTextOffsetY = root.coverTextOffsetY
        }
        if (hasFireButton)
            values.fire = root.fire
        return values
    }
    propertySchema: ({
        appearance: { displayName: qsTr("Guard"), type: "enum", bindable: false, order: 0,
            values: Object.keys(Looks.entries).map(function(key) {
                const style = Looks.entries[key]
                return { label: style.label, value: key,
                         previewSource: Qt.resolvedUrl(style.closed[0]) }
            }) },
        marking: { hidden: true, bindable: false },
        mirrorHorizontally: { hidden: true, bindable: false },
        mirrorVertically: { hidden: true, bindable: false },
        stretchArtwork: { hidden: true, bindable: false },
        coverLegendKey: { displayName: qsTr("Cover inscription"), type: "enum", bindable: false, order: 1,
            group: "Надпись на крышке",
            visibleWhen: { property: "hasPresetLegend", equals: true },
            values: [{ label: qsTr("None"), value: "" }]
                .concat((root.look.legend?.keys || []).map(function(key) {
                    return { label: Translations.legend(key, Qt.uiLanguage).replace(/\n/g, " "), value: key }
                })) },
        coverText: { displayName: "Cover text", type: "string", bindable: false, order: 1,
            group: "Надпись на крышке",
            multiline: true,
            editorValue: root.coverLegendText,
            visibleWhen: { property: "supportsCoverText", equals: true } },
        coverTranslations: { hidden: true, bindable: false },
        coverTextFontSize: { displayName: "Cover font size (0 = auto)", type: "number", bindable: false,
            group: "Надпись на крышке",
            min: 0, max: coverLabel.item?.maximumFontSize ?? 0, step: 1, wheelEnabled: true,
            editorValue: coverLabel.item?.fontSize ?? 0, unit: "px", order: 2,
            visibleWhen: { property: "supportsCoverTextLayout", equals: true } },
        coverTextRotation: { displayName: "Cover text rotation", type: "enum", bindable: false, order: 3,
            group: "Надпись на крышке",
            values: [{ label: "0°", value: 0 }, { label: "90°", value: 90 }, { label: "−90°", value: -90 }],
            visibleWhen: { property: "supportsCoverTextLayout", equals: true } },
        coverTextOffsetX: { displayName: "Cover text offset X", type: "number", bindable: false,
            group: "Надпись на крышке",
            min: coverLabel.item?.offsetX.min ?? 0, max: coverLabel.item?.offsetX.max ?? 0,
            editorValue: coverLabel.item?.offsetX.value ?? 0, step: 0.5, wheelEnabled: true, unit: "px", order: 4,
            visibleWhen: { property: "supportsCoverTextLayout", equals: true } },
        coverTextOffsetY: { displayName: "Cover text offset Y", type: "number", bindable: false,
            group: "Надпись на крышке",
            min: coverLabel.item?.offsetY.min ?? 0, max: coverLabel.item?.offsetY.max ?? 0,
            editorValue: coverLabel.item?.offsetY.value ?? 0, step: 0.5, wheelEnabled: true, unit: "px", order: 5,
            visibleWhen: { property: "supportsCoverTextLayout", equals: true } },
        valuePropertyName: { hidden: true, bindable: false },
        coverPropertyName: { hidden: true, bindable: false },
        positionValues: { hidden: true, bindable: false },
        [root.valuePropertyName]: { displayName: qsTr("Position"), type: "number", bindable: true, access: "readWrite",
            min: 0, max: root.maximumValue, step: 1, order: 6 },
        [root.coverPropertyName]: { displayName: qsTr("Guard open"),
            type: root.usesGuardOpen ? "bool" : "number", bindable: true,
            access: "readWrite", min: 0, max: 1, step: 1, order: 7 },
        fire: { displayName: qsTr("Fire extinguisher"), type: "number", bindable: true,
            access: "readWrite", min: 0, max: 1, step: 1, order: 8,
            visibleWhen: { property: "hasFireButton", equals: true } }
    })

    function setCoverFromUser(open) {
        if (isCoverOpen === open) return
        if (usesGuardOpen)
            guardOpen = open
        else
            cover = open ? 1 : 0
        userPropertyChanged(coverPropertyName, coverValue)
    }

    AdaptiveSvgImage {
        id: artwork
        anchors.fill: parent
        source: Qt.resolvedUrl((root.isCoverOpen ? root.look.open : root.look.closed)[root.frameIndex])
        fillMode: root.stretchArtwork || root.look.stretch ? Image.Stretch : Image.PreserveAspectFit
        mirror: root.mirrorHorizontally
        mirrorVertically: root.mirrorVertically
    }

    Item {
        id: hitSurface
        anchors.centerIn: parent
        width: artwork.paintedWidth
        height: artwork.paintedHeight
        transform: Scale {
            origin.x: hitSurface.width / 2
            origin.y: hitSurface.height / 2
            xScale: root.mirrorHorizontally ? -1 : 1
            yScale: root.mirrorVertically ? -1 : 1
        }

        Loader {
            id: coverLabel
            readonly property var layout: root.look.legend
            active: root.supportsCoverTextLayout
            visible: active && !root.isCoverOpen
            anchors.centerIn: parent
            width: root.look.width
            height: root.look.height
            scale: Math.min(hitSurface.width / width, hitSurface.height / height)

            sourceComponent: Item {
                id: coverArtwork
                clip: true
                readonly property var layout: coverLabel.layout
                // The old item can still be evaluated while the Loader switches to a cover without a legend.
                readonly property real centerX: width * (layout?.center[0] ?? 0.5)
                readonly property real centerY: height * (layout?.center[1] ?? 0.5)
                readonly property real nominalWidth: width * (layout?.size[0] ?? 1)
                readonly property real nominalHeight: height * (layout?.size[1] ?? 1)
                readonly property real inset: layout?.plate ? nominalHeight * 0.12 : 0
                readonly property real edgePadding: 1
                // Leave room for half-pixel offset steps even when fitted text fills a dimension.
                readonly property real roomX: width - 2 * edgePadding - 1
                readonly property real roomY: height - 2 * edgePadding - 1
                readonly property real angleRadians: root.coverTextRotation * Math.PI / 180
                readonly property real cosine: Math.abs(Math.cos(angleRadians))
                readonly property real sine: Math.abs(Math.sin(angleRadians))
                readonly property bool vertical: sine > cosine
                readonly property real availableLineWidth: vertical ? roomY : roomX
                readonly property real lineWidth: fontSize > 0 ? availableLineWidth
                    : Math.min(availableLineWidth, nominalWidth - 2 * inset)
                readonly property real lineHeight: vertical ? roomX : roomY
                readonly property real fitScale: Math.min(1, roomX / rotatedWidth(lineWidth, lineHeight),
                    roomY / rotatedHeight(lineWidth, lineHeight))
                readonly property int maximumFontSize: Math.max(1, Math.floor(Math.min(nominalHeight, roomX, roomY)))
                readonly property real fontSize: Math.max(0, Math.min(maximumFontSize, root.coverTextFontSize))
                readonly property real textWidth: Math.min(legend.contentWidth, legend.width)
                readonly property real textHeight: Math.min(legend.contentHeight, legend.height)
                readonly property var offsetX: offsetRange(centerX, width,
                    rotatedWidth(textWidth, textHeight), root.coverTextOffsetX)
                readonly property var offsetY: offsetRange(centerY, height,
                    rotatedHeight(textWidth, textHeight), root.coverTextOffsetY)

                function rotatedWidth(w, h) { return cosine * w + sine * h }
                function rotatedHeight(w, h) { return sine * w + cosine * h }

                function offsetRange(center, artworkExtent, textExtent, requestedOffset) {
                    const halfExtent = textExtent / 2 + edgePadding
                    const minimum = Math.ceil(2 * (halfExtent - center)) / 2
                    const maximum = Math.floor(2 * (artworkExtent - halfExtent - center)) / 2
                    return { min: minimum, max: maximum,
                             value: Math.max(minimum, Math.min(maximum, requestedOffset)) }
                }

                Rectangle {
                    width: coverArtwork.nominalWidth
                    height: coverArtwork.nominalHeight
                    x: coverArtwork.centerX - width / 2
                    y: coverArtwork.centerY - height / 2
                    visible: coverArtwork.layout?.plate === true && root.coverLegendText.length > 0
                    radius: height * 0.1
                    gradient: Gradient {
                        GradientStop { position: 0; color: "#d51d11" }
                        GradientStop { position: 1; color: "#bb1308" }
                    }
                }

                CockpitLegend {
                    id: legend
                    objectName: "coverLegend"
                    clip: true
                    x: coverArtwork.centerX - width / 2 + coverArtwork.offsetX.value
                    y: coverArtwork.centerY - height / 2 + coverArtwork.offsetY.value
                    width: coverArtwork.lineWidth * coverArtwork.fitScale
                    height: coverArtwork.lineHeight * coverArtwork.fitScale
                    rotation: root.mirrorHorizontally !== root.mirrorVertically
                              ? -root.coverTextRotation : root.coverTextRotation
                    // The inscription follows the mirrored cover and keeps its reading direction.
                    transform: Scale {
                        origin.x: legend.width / 2
                        origin.y: legend.height / 2
                        xScale: root.mirrorHorizontally ? -1 : 1
                        yScale: root.mirrorVertically ? -1 : 1
                    }
                    text: root.coverLegendText.replace(/[ \t]+$/gm, "")
                    color: coverArtwork.layout?.color || "#f3ecd5"
                    font.bold: coverArtwork.layout?.bold === true
                    font.pixelSize: Math.max(1, Math.round(coverArtwork.fontSize ||
                        (coverArtwork.nominalHeight - 2 * coverArtwork.inset)
                            * (coverArtwork.layout?.fontScale || 0.72)))
                }
            }
        }

        Repeater {
            model: root.look.regions
            MouseArea {
                required property var modelData
                x: hitSurface.width * modelData.x
                y: hitSurface.height * modelData.y
                width: hitSurface.width * modelData.width
                height: hitSurface.height * modelData.height
                enabled: root.acceptsInput && (modelData.action === "open" ? !root.isCoverOpen
                        : root.isCoverOpen && (modelData.action !== "close" || root.usesGuardOpen || root.value !== 1))
                preventStealing: true
                cursorShape: Qt.PointingHandCursor
                onPressed: {
                    if (modelData.action === "open") root.setCoverFromUser(true)
                    else if (modelData.action === "close") root.setCoverFromUser(false)
                    else root.commitFromUser(root.positionValues.length
                                             ? root.positionValues[modelData.state] : modelData.state)
                }
            }
        }
    }

    Loader {
        parent: hitSurface
        readonly property var region: root.look.button || [0, 0, 0, 0]
        active: !!root.look.button
        x: parent.width * region[0]
        y: parent.height * region[1]
        width: parent.width * region[2]
        height: parent.height * region[3]
        sourceComponent: MomentaryButton {
            runtimeMode: root.acceptsInput && root.isCoverOpen
            onUserPropertyChanged: function(name, value) { root.commitFromUser(value) }
        }
    }

    Loader {
        parent: hitSurface
        readonly property var region: root.look.fire || [0, 0, 0, 0, 0]
        active: root.hasFireButton
        x: parent.width * region[0]
        y: parent.height * region[1]
        width: parent.width * region[2]
        height: parent.height * region[3]
        rotation: region[4]
        sourceComponent: Buttons.RoundButton {
            id: fireButton
            appearance: "red"
            valuePropertyName: "oN"
            runtimeMode: root.acceptsInput
            Binding { fireButton.oN: root.fire }
            onUserPropertyChanged: function(name, value) {
                root.fire = value
                root.userPropertyChanged("fire", value)
            }
        }
    }
}
