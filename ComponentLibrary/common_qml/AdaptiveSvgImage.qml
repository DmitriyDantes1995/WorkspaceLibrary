pragma ComponentBehavior: Bound

import QtQuick 2.15
import QtQuick.Window 2.15

Item {
    id: root

    // Marker used by tests and diagnostics without exposing the inner Image.
    readonly property bool adaptiveSvgImage: true

    // A local url property preserves the caller's URL context. Aliasing the
    // inner Image.source would resolve "background.svg" relative to this
    // helper instead of relative to the component using it.
    property url source
    property alias fillMode: image.fillMode
    property alias mipmap: image.mipmap
    property alias cache: image.cache
    property bool asynchronous: false
    property alias autoTransform: image.autoTransform
    property alias horizontalAlignment: image.horizontalAlignment
    property alias verticalAlignment: image.verticalAlignment
    property alias mirror: image.mirror
    // Qt 6.11 can deadlock while reading qmlcache entries containing aliases
    // to these newer Image properties. Plain properties preserve the public
    // API while the bindings below avoid the broken alias metadata.
    property bool mirrorVertically: false
    property bool retainWhileLoading: false
    property alias sourceClipRect: image.sourceClipRect

    readonly property alias sourceSize: image.sourceSize
    readonly property alias paintedWidth: image.paintedWidth
    readonly property alias paintedHeight: image.paintedHeight
    readonly property alias status: image.status
    readonly property alias progress: image.progress

    // 32 px upward buckets avoid undersampling and greatly reduce SVG reloads
    // during a resize gesture. 4096 px keeps a single RGBA texture near 64 MiB
    // and is supported by the graphics backends targeted by this project.
    property int renderSizeBucket: 32
    property int renderDebounceInterval: 90
    property int maximumTextureSize: 4096
    property real renderOversampling: 1

    // The Constructor exposes its live zoom state. Runtime windows use the
    // existing render size buckets and caller-provided loading options.
    readonly property var _zoomWindow: {
        const window = root.Window.window
        return window && ("zoomPreviewActive" in window) ? window : null
    }

    // Set with the transform observers so only scene content uses viewport culling.
    property Item _sceneViewport: null

    // Partial overlap counts. Hidden and unsized items are never visible.
    function _intersectsViewport(viewport) {
        if (!root.visible || root.width <= 0 || root.height <= 0
                || viewport.width <= 0 || viewport.height <= 0)
            return false
        // The bounding rectangle covers scale, rotation, scroll and pan.
        const bounds = root.mapToItem(viewport, 0, 0, root.width, root.height)
        return bounds.x < viewport.width && bounds.y < viewport.height
                && bounds.x + bounds.width > 0 && bounds.y + bounds.height > 0
    }

    property real _naturalImplicitWidth: 0
    property real _naturalImplicitHeight: 0

    // Image.sourceSize also changes Image.implicitWidth/implicitHeight. Keep
    // the first natural SVG size so replacing Image never changes a component
    // whose root geometry is based on image.implicitWidth/implicitHeight.
    implicitWidth: _naturalImplicitWidth > 0
                   ? _naturalImplicitWidth : image.implicitWidth
    implicitHeight: _naturalImplicitHeight > 0
                    ? _naturalImplicitHeight : image.implicitHeight

    property var _transformObservers: []

    function devicePixelRatio() {
        if (root.Screen.devicePixelRatio > 0)
            return root.Screen.devicePixelRatio
        return 1
    }

    function mappedRenderSize() {
        if (root.width <= 0 || root.height <= 0)
            return Qt.size(0, 0)

        // Mapping two local basis vectors into scene coordinates captures the
        // complete QQuickItem transform chain: component scale, visualRoot
        // Scale objects, Constructor scene zoom and qt_cab root zoom.
        var origin = root.mapToItem(null, 0, 0)
        var horizontal = root.mapToItem(null, root.width, 0)
        var vertical = root.mapToItem(null, 0, root.height)
        var horizontalX = horizontal.x - origin.x
        var horizontalY = horizontal.y - origin.y
        var verticalX = vertical.x - origin.x
        var verticalY = vertical.y - origin.y
        var ratio = devicePixelRatio()

        return Qt.size(Math.sqrt(horizontalX * horizontalX
                                 + horizontalY * horizontalY) * ratio,
                       Math.sqrt(verticalX * verticalX
                                 + verticalY * verticalY) * ratio)
    }

    function bucketedSize(value) {
        var bucket = Math.max(1, renderSizeBucket)
        return Math.ceil(Math.max(1, value) / bucket) * bucket
    }

    function captureNaturalImplicitSize() {
        if (_naturalImplicitWidth <= 0 && image.implicitWidth > 0)
            _naturalImplicitWidth = image.implicitWidth
        if (_naturalImplicitHeight <= 0 && image.implicitHeight > 0)
            _naturalImplicitHeight = image.implicitHeight
    }

    function updateSourceSize() {
        // Library previews may instantiate an item only to read its metadata.
        // Its natural dimensions are available without a screen-sized raster.
        if (!root.Window.window || (_zoomWindow && _zoomWindow.zoomPreviewActive))
            return
        if (_sceneViewport && !_intersectsViewport(_sceneViewport))
            return
        // Let the first load complete at the SVG's natural size. Besides
        // preserving Image-compatible implicit geometry, this only happens
        // once; all later renders use the adaptive target.
        if ((_naturalImplicitWidth <= 0 || _naturalImplicitHeight <= 0)
                && image.status !== Image.Ready)
            return
        captureNaturalImplicitSize()

        var mapped = mappedRenderSize()
        if (mapped.width <= 0 || mapped.height <= 0)
            return

        var limit = Math.max(1, maximumTextureSize)
        var targetWidth = Math.min(limit, bucketedSize(mapped.width))
        var targetHeight = Math.min(limit, bucketedSize(mapped.height))
        if (_zoomWindow) {
            const ratio = devicePixelRatio()
            const baseWidth = root.width * ratio
            const baseHeight = root.height * ratio
            // An unsized item has no meaningful display scale yet. Keep the
            // current raster instead of assigning a NaN or zero sourceSize.
            if (!(baseWidth > 0) || !(baseHeight > 0)
                    || !(mapped.width > 0) || !(mapped.height > 0))
                return
            const displayScale = Math.max(mapped.width / baseWidth, mapped.height / baseHeight)
            // Power-of-two steps in both directions: a zoomed-out scene gets a
            // smaller raster (down to 1/4) instead of being downsampled from a
            // base-size texture. Above 8x the doubling continues so small SVGs
            // stay sharp at maximum zoom.
            const exponent = Math.ceil(Math.log2(Math.max(1e-6, displayScale - 1e-9)))
            const step = Math.pow(2, Math.max(-2, exponent))
            limit = Math.min(4096, limit)
            targetWidth = Math.max(1, Math.min(limit, Math.ceil(baseWidth * step)))
            targetHeight = Math.max(1, Math.min(limit, Math.ceil(baseHeight * step)))
        }
        targetWidth = Math.min(limit, Math.ceil(targetWidth * renderOversampling))
        targetHeight = Math.min(limit, Math.ceil(targetHeight * renderOversampling))

        // Staying in the same bucket means the currently cached SVG raster is
        // already sufficient. Avoid assigning sourceSize and reloading it.
        if (image.sourceSize.width === targetWidth
                && image.sourceSize.height === targetHeight)
            return

        image.sourceSize = Qt.size(targetWidth, targetHeight)
    }

    function scheduleSourceSizeUpdate() {
        // Committing exchanges the preview transform for an equivalent scene
        // transform. It must not extend the wait from the last visible change.
        if (root.Window.window && !(_zoomWindow && _zoomWindow.zoomPreviewCommitting))
            renderSizeTimer.restart()
    }

    Connections {
        target: root._zoomWindow
        ignoreUnknownSignals: true

        function onZoomPreviewActiveChanged() {
            if (!root._zoomWindow.zoomPreviewActive && !renderSizeTimer.running)
                renderSizeTimer.restart()
        }

        // Emitted once after scrolling, panning or resizing the scene stops.
        // One grouped update replaces per-SVG tracking of the scene position.
        function onSceneViewportSettled() {
            if (root._sceneViewport && !renderSizeTimer.running)
                root.updateSourceSize()
        }
    }

    function rebuildTransformObservers() {
        var targets = new Set()
        if (root.Window.window) {
            targets.add(root.Window.window)
            for (var item = root; item; item = item.parent) {
                targets.add(item)
                for (var transform of item.transform)
                    targets.add(transform)
            }
        }
        const viewport = _zoomWindow ? _zoomWindow.zoomSceneViewport : null
        _sceneViewport = viewport && targets.has(viewport.contentItem) ? viewport : null

        var observers = []
        for (var observer of _transformObservers) {
            if (targets.delete(observer.observedObject))
                observers.push(observer)
            else
                observer.destroy()
        }
        for (var target of targets) {
            var added = transformObserverFactory.createObject(root, { observedObject: target })
            if (added)
                observers.push(added)
        }
        _transformObservers = observers
        scheduleSourceSizeUpdate()
    }

    function scheduleObserverRebuild() {
        if ((root.Window.window || _transformObservers.length) && !observerRebuildTimer.running)
            observerRebuildTimer.start()
    }

    Component {
        id: transformObserverFactory

        Connections {
            required property var observedObject
            target: observedObject
            ignoreUnknownSignals: true

            function changed() { root.scheduleSourceSizeUpdate() }

            function onWidthChanged() { changed() }
            function onHeightChanged() { changed() }
            function onScaleChanged() { changed() }
            function onRotationChanged() { changed() }
            function onTransformOriginChanged() { changed() }
            function onTransformChanged() { root.scheduleObserverRebuild() }
            function onXScaleChanged() { changed() }
            function onYScaleChanged() { changed() }
            function onZScaleChanged() { changed() }
            function onAngleChanged() { changed() }
            function onOriginChanged() { changed() }
            function onParentChanged() { root.scheduleObserverRebuild() }
            function onWindowChanged() { root.scheduleObserverRebuild() }
            function onScreenChanged() { changed() }
            function onDevicePixelRatioChanged() { changed() }
        }
    }

    Timer {
        id: observerRebuildTimer
        interval: 0
        onTriggered: root.rebuildTransformObservers()
    }

    Timer {
        id: renderSizeTimer
        interval: root._zoomWindow ? 250 : Math.max(0, root.renderDebounceInterval)
        repeat: false
        onTriggered: root.updateSourceSize()
    }

    Image {
        id: image
        anchors.fill: parent
        source: root.source
        smooth: root.smooth
        antialiasing: root.antialiasing
        asynchronous: root.asynchronous
                      || (root._zoomWindow !== null && root._naturalImplicitWidth > 0
                          && root._naturalImplicitHeight > 0)
        mirrorVertically: root.mirrorVertically
        retainWhileLoading: root.retainWhileLoading || root._zoomWindow !== null
        onStatusChanged: {
            if (status === Image.Ready) {
                const hadNaturalSize = root._naturalImplicitWidth > 0
                                       && root._naturalImplicitHeight > 0
                root.captureNaturalImplicitSize()
                if (!root._zoomWindow)
                    root.updateSourceSize()
                else if (!hadNaturalSize)
                    root.scheduleSourceSizeUpdate()
            }
        }
    }

    onSourceChanged: scheduleSourceSizeUpdate()
    onRenderOversamplingChanged: scheduleSourceSizeUpdate()
    // A scene SVG shown again may need the raster it skipped while hidden.
    onVisibleChanged: if (visible && _sceneViewport) scheduleSourceSizeUpdate()
    Window.onWindowChanged: scheduleObserverRebuild()
    Screen.onDevicePixelRatioChanged: scheduleSourceSizeUpdate()

    Component.onCompleted: {
        scheduleObserverRebuild()
        // Runtime windows keep their synchronous initial sizing.
        if (image.status === Image.Ready) {
            captureNaturalImplicitSize()
            if (!_zoomWindow)
                updateSourceSize()
        }
    }
}
